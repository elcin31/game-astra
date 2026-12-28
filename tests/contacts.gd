extends SceneTree
# Contact and visitor behavior, including the shipped joint offsets and stalls.
var errors := 0
var checks := 0


func expect(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ", label)
		errors += 1


func _initialize():
	if (
		OS.get_environment("XDG_DATA_HOME") == ""
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func arms(u):
	var horizontal := 0.
	var shortest := INF
	var lowest := INF
	var samples := 0
	for weapon in range(3):
		var kit = u.outfit.kit.duplicate()
		kit[6] = weapon
		u.outfit.apply(u, u.outfit.shape, kit)
		var blade = u.outfit.blade
		var point := Vector3.UP * float([.74, .61, 1.37][weapon])
		var base := Vector3.DOWN * (.72 if weapon == 2 else .124)
		for hz in [30., 60.]:
			var dt: float = 1. / hz
			for i in range(24):
				u.motion.animate(u, dt, 0.)
			var stowed = u.outfit.sheath
			expect(stowed.to_global(base).y > 0. and stowed.to_global(point).y > 0., "stowed clear")
			for move in ["thrust", "heavy", "charge", "left", "right", "riposte"]:
				u.action(move, .23, .5)
				var inspected := false
				for f in range(ceili(.85 * hz)):
					u.action_time = maxf(0., u.action_time - dt)
					u.motion.animate(u, dt, 0.)
					var tip: Vector3 = u.to_local(blade.to_global(point))
					lowest = minf(lowest, tip.y)
					if not inspected and u.action_duration - u.action_time >= u.contact:
						inspected = true
						samples += 1
						horizontal = maxf(horizontal, absf(tip.x))
						shortest = minf(shortest, -tip.z)
						var label: String = str(weapon) + " " + move + " " + str(hz)
						expect(
							absf(tip.x) < .26 and tip.y > .67 and tip.y < 1.38,
							"line of aim " + label
						)
						expect(-tip.z > (1.83 if weapon == 2 else 1.17), "extension " + label)
						expect(
							blade.transform.is_equal_approx(Transform3D.IDENTITY),
							"hand attachment " + label
						)
				expect(inspected, "contact sampled")
	expect(lowest > .12, "blade above ground")
	print(
		"WEAPONS ",
		samples,
		" contacts, max lateral m ",
		horizontal,
		" minimum reach m ",
		shortest,
		" minimum tip y ",
		lowest
	)


func visit(m, w, id: String):
	if id == "brundisium":
		m.story.saga = m.story.Archive.begin("hist")
		m.story.path = m.story.Archive.PATHS.hist
		m.Annals.travel(m, id)
	else:
		var stage := 5 if id == "arim" else 15
		m.prepare(w, {"stage": stage, "new_map": true})
		m.story.stage = stage
	m.hero.position = Vector3(0, 0, 6)
	var vendor = m.trader(6)
	var start: Vector3 = vendor.position
	var customer = m.crowd.residents[5 if m.arc else 1]
	var origin: Vector3 = customer.position
	m.daylight.hour = 12.
	for grain in [true, false]:
		m.story.cargo.stock[id + "far"] = 3 if grain else 0
		var before = m.story.cargo.duplicate(true)
		var balance = m.story.coins
		m.crowd.phase = 2.
		var destination := 2 if grain else 3
		for i in range(340):
			await physics_frame
			m.crowd.tick(1. / 30., m)
		expect(m.crowd.visiting == destination, id + " customer destination " + str(destination))
		var stall = m.trader(destination + 4)
		expect(customer.position.distance_to(stall.position) < 1.53, id + " approaches")
		m.hero.position = stall.position + Vector3.BACK
		stall.acknowledge()
		for i in range(52):
			await physics_frame
			m.crowd.tick(1. / 30., m)
			if not m.arc:
				stall.tick(1. / 30., [], 1.)
		expect(customer.position.distance_to(stall.position) > 2.1, id + " gives way")
		expect(stall.motion.handover == 0., id + " finished gesture")
		m.daylight.hour = 22.
		for i in range(305):
			await physics_frame
			m.crowd.tick(1. / 30., m)
		expect(customer.position.distance_to(origin) < .28, id + " night return")
		expect(vendor.position == start, id + " keeps location")
		expect(m.story.cargo == before and balance == m.story.coins, id + " no ambient transaction")
		m.daylight.hour = 12.
		m.hero.position = Vector3(0, 0, 6)
	print("VISIT ", id)


func run():
	var w = preload("res://world/valley.gd").new()
	root.add_child(w)
	var m = preload("res://game/mission.gd").new()
	root.add_child(m)
	await process_frame
	m.prepare(w)
	arms(m.hero)
	Engine.physics_ticks_per_second = 30
	w.population = 6
	for id in ["arim", "rome", "brundisium"]:
		await visit(m, w, id)
	print("CONTACTS ", checks, " FAILED ", errors)
	quit(int(errors > 0))
