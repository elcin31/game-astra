extends "res://tests/run.gd"
# Exercise both branches through use/record and follow the two individual escorts.
var output := OS.get_environment("ROMA_FRAMES")
var film := "film" in OS.get_cmdline_user_args()
var preview := "preview" in OS.get_cmdline_user_args()
var peak := 0.


func shot(label: String):
	if output.is_empty() or DisplayServer.get_name() == "headless":
		return
	g.cam.reset_physics_interpolation()
	await process_frame
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_jpg(output + "/" + label + ".jpg", .96) == OK, label)


func step_to(dest: Vector3, follow := -1) -> bool:
	var m = g.mission
	var a = m.arc
	var idx = a.state.step
	var dt := 1. / 60.
	for tick in range(1200):
		await physics_frame
		var goal = dest
		if follow >= 0 and m.roster[follow].position.distance_to(m.hero.position) > 3.96:
			goal = m.roster[follow].position
		var delta: Vector3 = goal - m.hero.position
		var arrived: bool = delta.length() < 1.47
		var move = Vector3.ZERO if arrived else delta.normalized()
		if not arrived:
			g.cam.yaw = lerp_angle(g.cam.yaw, atan2(-delta.x, -delta.z), .082)
		g.cam.pitch = lerpf(g.cam.pitch, .22, .07)
		m.simulate(dt, move, false, g.cam)
		if a != m.arc or idx != m.arc.state.step:
			return follow >= 0
		if (
			a.state.place == "perusia"
			and a.registry.bakery.weight == 1.
			and m.roster[5].elapsed == 0.
			and m.roster[5].picture.visible
		):
			var miller = m.roster[5].motion
			var mill = a.registry.bakery
			var distance = miller.hand.to_global(miller.PALM).distance_to(
				mill.wheel.to_global(mill.PEG)
			)
			peak = maxf(peak, distance)
		g.cam.follow(m.hero, dt)
		m.hud(g.hud, g.cam)
		if arrived and follow < 0:
			return true
		if tick == 92 and m.hero.motion.carried:
			await shot("crossing")
	if follow >= 0:
		print("ESCORT ", m.roster[follow].position, " >> ", dest)
	print("BLOCKED ", a.state.place, " ", idx, " ", m.hero.position, " >> ", dest)
	return false


func intro():
	var director = g.director
	expect(g.hud.page == "cinema" and director.key == "perusia", "Perusia scene")
	var original = director.saved
	for i in range(4):
		var count := 70 if film else 2
		for j in range(count):
			director.tick(g, 4.7 / count)
			if j == count / 2 - 1:
				await shot("panis" + str(i))
			elif film:
				await process_frame
		if preview and i == 3:
			break
	if g.hud.page == "cinema":
		g.act("skip")
	expect(g.cam.transform.is_equal_approx(original) and g.mission.arc.icon.visible, "restore")


func journey(side: int, route: String, fail: bool):
	var m = g.mission
	g.launch()
	g.options.english = side == 0
	m.story.saga = m.story.Archive.begin(route)
	m.story.path = m.story.Archive.PATHS[route]
	m.Annals.travel(m, "perusia")
	if route == "hist":
		await intro()
	else:
		g.act("skip")
	var cash = m.story.coins
	var stock = m.story.cargo.duplicate(true)
	var old = m.story.people
	var trust = m.story.saga.trust
	expect(await step_to(m.objective()), "pickup")
	await shot("basket")
	g.act("use")
	var held = m.story.read_slot(0, 11)
	expect(held.saga.step == 1 and not held.saga.has("receipts"), "pickup slot")
	if not film:
		g.launch(held)
	await physics_frame
	var mo = m.hero.motion
	expect(mo.carried and not m.hero.outfit.guard.visible and not m.hero.subjective, "wear")
	g.act("hit")
	g.act("stow")
	expect(not m.hero.draw, "safe to carry")
	for tick in range(21):
		mo.animate(m.hero, .016, .06)
		for s in [-1, 1]:
			var pt = mo.carried.to_global(Vector3(s * .434, .19, 0))
			expect(
				(
					minf(
						pt.distance_to(mo.grip.global_position),
						pt.distance_to(mo.offhand.global_position)
					)
					< .002
				),
				"grip"
			)
	var target = m.arc.registry.points[side]
	expect(await step_to(target), "transfer")
	expect(m.prompt == "handoff", "in reach")
	await shot("stall" + str(side))
	if not output.is_empty():
		var own = g.cam.transform
		var fov = g.cam.fov
		g.cam.position = (
			m.hero.position - m.hero.basis.z * 2.85 + m.hero.basis.x * 1.63 + Vector3.UP * 1.47
		)
		g.cam.look_at(m.hero.position + Vector3.UP * .99)
		g.cam.fov = 39.
		await shot("porter")
		if film:
			for i in range(32):
				await process_frame
				m.simulate(1. / 15., Vector3.ZERO, false, g.cam)
				g.cam.position += m.hero.basis.x * .022
				g.cam.look_at(m.hero.position + Vector3.UP * .994)
				m.hud(g.hud, g.cam)
		g.cam.transform = own
		g.cam.fov = fov
		g.cam.reset_physics_interpolation()
	var path = m.story.path
	if fail:
		m.story.path = "user://missing-rations-folder/save"
	g.act("use")
	if fail:
		m.story.path = path
		expect(
			g.hud.page == "write_error" and held.saga == m.story.read_slot(0, 11).saga,
			"retry protects basket"
		)
		g.act("retry_save")
	g.act("use")
	var delivered = m.story.read_slot(0, 11)
	expect(delivered.saga.receipts.perusia == side and delivered.saga.step == 2, "route")
	expect(m.story.coins == cash + 4 and m.story.cargo == stock, "no second credit or stock change")
	expect(m.story.people == old + 1 - side and m.story.saga.trust == trust + side, "costs")
	expect(not mo.carried and m.hero.outfit.guard.visible, "release hands")
	var invalid = held.duplicate(true)
	invalid.saga.receipts = {"perusia": side}
	expect(not m.story.valid(invalid, 11), "reject early credit")
	if not film:
		g.launch(delivered)
	expect(m.arc.registry.bakery.basket.visible and not m.hero.motion.carried, "basket stays")
	expect(m.objective().x == (-4 if side == 0 else 4), "different exit")
	if film or preview:
		m.hud(g.hud, g.cam)
		await shot("shared")
		for i in range(18):
			await process_frame
		if preview:
			return
	expect(await step_to(m.objective(), 4), "porter exits")
	if m.arc.state.place != "winter":
		quit(1)
		return
	if film:
		for i in range(104):
			g.director.tick(g, 1. / 15.)
			if i == 91:
				await shot("memory")
			else:
				await process_frame
	else:
		g.director.tick(g, 5.)
	expect(g.director.caption.text.contains(["gate", "бирки"][side]), "witness response")
	g.act("skip")
	expect(m.hero.subjective and m.objective().x == (4 if side == 0 else -4), "Octavian roll")
	expect(await step_to(m.objective()), "find tally")
	g.act("use")
	expect(
		(
			g.hud.page == "evidence"
			and m.arc.task[5 + int(g.options.english)].contains(["scarred", "бирки"][side])
		),
		"evidence"
	)
	if film:
		await shot("proof")
		for i in range(46):
			await process_frame
		return
	g.act("record")
	var evidence = m.story.read_slot(0, 11)
	g.launch(evidence)
	expect(m.arc.state.step == 1 and m.arc.state.receipts.perusia == side, "roll saved")
	expect(await step_to(m.objective(), 5), "miller reunion")
	expect(await step_to(m.objective()), "ransom")
	g.act("use")
	expect(g.hud.page == "debate", "ransom choice")
	print("RATIONS ", route, " side=", side, " retry=", fail, " errors=", errors)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	if film or preview:
		await journey(1, "hist", false)
	else:
		for route in ["hist", "alt"]:
			for side in [0, 1]:
				await journey(side, route, route == "alt" and side == 1)
	g.music.silence()
	print("PEG ", peak)
	expect(peak > 0. and peak < .003, "mill contact")
	print("PANIS ", checks, " FAILED ", errors)
	quit(int(errors > 0))
