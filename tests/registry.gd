extends "res://tests/run.gd"
# Chapter handoffs with both choices, full and skipped readings, repeated inputs,
# a failed write and a save/load between pickup and acknowledgement.
var captures := OS.get_environment("ROMA_FRAMES")
var portrait := "courier" in OS.get_cmdline_user_args()
var film := "film" in OS.get_cmdline_user_args()
var quick := film or "preview" in OS.get_cmdline_user_args()


func shot(label: String):
	if captures.is_empty() or DisplayServer.get_name() == "headless":
		return
	g.cam.reset_physics_interpolation()
	for j in range(1 if film else 5):
		await process_frame
	await RenderingServer.frame_post_draw
	expect(
		root.get_texture().get_image().save_jpg(captures + "/" + label + ".jpg", .96) == OK, label
	)


func walk(goal: Vector3):
	var m = g.mission
	g.cam.yaw = atan2(m.hero.position.x - goal.x, m.hero.position.z - goal.z)
	g.cam.pitch = .17
	if film:
		for i in range(600):
			await physics_frame
			var diff: Vector3 = goal - m.hero.position
			var arrived := diff.length() < 1.52
			g.cam.yaw = lerp_angle(g.cam.yaw, atan2(-diff.x, -diff.z), .075)
			g.cam.pitch = lerpf(g.cam.pitch, .29 if arrived else .144, .08)
			m.simulate(1. / 60., Vector3.ZERO if arrived else diff.normalized(), false, g.cam)
			g.cam.follow(m.hero, 1. / 60.)
			m.hud(g.hud, g.cam)
			if arrived:
				break
		return
	await walk_to(goal, 1.52)
	g.cam.follow(m.hero, .6)
	m.hud(g.hud, g.cam)


func play_case(site: String, mode: String, side: int, fail_write := false):
	var m = g.mission
	g.options.english = side == 1
	m.story.saga = m.story.Archive.begin(mode)
	m.story.path = m.story.Archive.PATHS[mode]
	if site == "truce":
		m.story.saga.flags["rescue"] = 0
	if site == "nola" and mode == "alt":
		m.story.saga.flags["widows"] = 1
	m.Annals.travel(m, site)
	g.act("skip")
	var a = m.arc
	var s = m.story
	# Only set up preceding tasks. Go through the normal controls for both transfers.
	for _stage in range(5):
		if a.task[0] == "cargo":
			break
		if a.task[0] == "talk":
			a.choose(m, 0)
		else:
			a.advance(m)
	await physics_frame
	if a.task[0] != "cargo" or m.unsaved:
		printerr("FAIL setup ", site, " ", mode, " ", a.task, " ", g.hud.page, " ", s.saga)
		quit(1)
		return
	var cash = s.coins
	var stock = s.cargo.duplicate(true)
	var old_people = s.people
	var old_senate = s.saga.senate
	await walk(m.objective())
	expect(m.prompt == "collect", site + " ready")
	g.act("use")
	var pending = s.read_slot(0, 11)
	expect(pending.saga.step == s.saga.step and a.registry.offering, site + " carry")
	if not film:
		g.launch(pending)
	await physics_frame
	a = m.arc
	s = m.story
	var regs = a.registry
	expect(regs.offering and regs.desks.size() == 2, site + " both destinations")
	expect(not "receipts" in s.saga, site + " no early credit")
	var goal = regs.points[side]
	g.cam.yaw = -.34
	g.cam.pitch = .11
	g.cam.follow(m.hero, .6)
	m.hud(g.hud, g.cam)
	if quick and site == "will":
		await shot("choice")
		if film:
			for i in range(15):
				await process_frame
	if portrait:
		var actor = m.hero
		await walk(actor.position.lerp(goal, .48))
		g.cam.position = (
			actor.position - actor.basis.z * 3.2 + actor.basis.x * 1.7 + Vector3.UP * 1.45
		)
		g.cam.look_at(actor.position + Vector3.UP * 1.02)
		g.cam.fov = 37.
		m.hud(g.hud, g.cam)
		await shot("courier")
	await walk(goal)
	if site == "nola":
		var mo = m.hero.motion
		expect("hit" not in g.hud.areas() and "use" in g.hud.areas(), "courier controls")
		expect(
			not m.hero.subjective and mo.carried and not m.hero.outfit.guard.visible,
			"both hands occupied"
		)
		g.act("stow")
		g.act("hit")
		expect(not m.hero.draw, "cannot draw while holding seal")
		for t in range(24):
			mo.animate(m.hero, .016, .06)
			for side_sign in [-1., 1.]:
				var handle = mo.carried.to_global(Vector3(side_sign * .434, .19, 0.))
				var gap = minf(
					handle.distance_to(mo.grip.global_position),
					handle.distance_to(mo.offhand.global_position)
				)
				expect(gap < .002, "contact " + str(gap))
	expect(m.prompt == "handoff" and a.objective(m).is_equal_approx(goal), site + " location")
	if quick:
		await shot(site + str(side))
	var saved_path = s.path
	if fail_write:
		s.path = "user://absent-registry-folder/slot"
	g.act("use")
	if fail_write:
		expect(g.hud.page == "write_error" and not m.unsaved.is_empty(), "hold on error")
		s.path = saved_path
		expect(s.read_slot(0, 11).saga == pending.saga, "preserve pre-delivery slot")
		g.act("retry_save")
	else:
		g.act("use")
	var committed = m.story.read_slot(0, 11)
	expect(committed.saga.get("receipts", {}).get(site) == side, site + " selected receipt")
	expect(m.story.coins == cash + 4 and m.story.cargo == stock, site + " exactly one reward")
	if site == "will":
		expect(
			(
				m.story.people == old_people + int(side == 0)
				and m.story.saga.senate == old_senate + int(side == 1)
			),
			"bequest"
		)
		expect(committed.saga.step == 2 and m.arc.task[0] == "talk", "ready for council")
		if not fail_write:
			expect(g.hud.page == "cinema" and g.director.key == "recital", "reading")
			var frame = g.director.saved
			var clerk = g.director.session
			var actor = clerk.visitor
			var origin = clerk.home
			expect(
				(-actor.basis.z).dot((clerk.origin - actor.position).normalized()) > .9,
				"look at reader"
			)
			if film:
				for j in range(284):
					if g.hud.page == "cinema":
						g.director.tick(g, 1. / 15.)
					if j in [58, 110, 175, 250]:
						await shot("recital" + str(int(j / 70.)))
					else:
						await process_frame
			for i in range(0 if film else 4):
				expect(g.director.caption.text.length() > 32, "bilingual line")
				if i == 0:
					var peak = 0.
					for j in range(72):
						g.director.tick(g, 1. / 30.)
						if j >= 22:
							var mo = clerk.reader.motion
							peak = maxf(
								peak,
								mo.hand.to_global(mo.PALM).distance_to(
									clerk.cover.to_global(clerk.edge)
								)
							)
					print("LID ", side, " ", peak)
					expect(peak < .003, "reader palm")
				else:
					g.director.tick(g, 2.4)
				if quick:
					await shot("recital" + str(i))
				if mode == "alt" and i == 1:
					g.act("result_save")
					expect(g.hud.page == "save", "save while skipping")
					g.act("write2")
					if g.hud.page == "overwrite":
						g.act("write2")
					break
				g.director.tick(g, 2.31)
			expect(g.hud.page == "play", "release")
			expect(clerk.reader.transform.is_equal_approx(clerk.reading_spot), "reader restoration")
			expect(actor.transform.is_equal_approx(origin), "actor restoration")
			expect(is_equal_approx(g.cam.fov, 67.), "lens restoration")
			expect(g.cam.position.is_equal_approx(frame.origin), "camera restoration")
			expect(is_equal_approx(clerk.cover.rotation.x, -1.62), "open after skip")
		expect(m.story.saga.step == 2, "no repeated delivery")
		var bad = committed.duplicate(true)
		bad.saga.receipts[site] = 2
		expect(not m.story.valid(bad, 11), "reject unknown beneficiary")
	elif site == "truce":
		var guard = m.arc.place[8][1]
		expect(
			m.arc.state.place == "mutiny" and guard[5] == 5 - side and guard[6] == 10 + side * 5,
			"mutiny"
		)
	else:
		expect(
			m.arc.state.place == "witnesses" and m.objective().x == (4 if side == 0 else -4), "copy"
		)
	g.launch(committed)
	await physics_frame
	expect(m.story.saga.receipts[site] == side and m.story.coins == cash + 4, "resume " + site)
	expect(m.story.cargo == stock and g.hud.page == "play", "no replay")
	if site == "will":
		expect(
			m.hero.subjective and m.arc.registry.desks[side].get_node("Cover").visible,
			"open after restore"
		)
		await walk(m.objective())
		g.act("use")
		expect(g.hud.page == "debate", "council reachable after handoff")
		g.act("escape")
	print(
		"DELIVERY ",
		mode,
		" ",
		site,
		" ",
		side,
		" retry=",
		fail_write,
		" coins=",
		m.story.coins,
		" errors=",
		errors
	)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.launch()
	if portrait:
		await play_case("nola", "hist", 0)
		g.music.silence()
		print("COURIER ", checks, " FAILED ", errors)
		quit(int(errors > 0))
		return
	for mode in ["hist", "alt"]:
		for side in [0, 1]:
			await play_case("will", mode, side)
			if quick:
				break
			if mode == "alt":
				await play_case("truce", mode, side)
			await play_case("nola", mode, side)
		if quick:
			break
	if not quick:
		await play_case("will", "hist", 0, true)
	g.music.silence()
	print("REGISTRY ", checks, " FAILED ", errors)
	quit(int(errors > 0))
