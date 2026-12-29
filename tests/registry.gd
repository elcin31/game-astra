extends "res://tests/run.gd"
# Chapter handoffs with both choices, full and skipped readings, repeated inputs,
# a failed write and a save/load between pickup and acknowledgement.
var captures := OS.get_environment("ROMA_FRAMES")
var quick := "preview" in OS.get_cmdline_user_args()


func shot(label: String):
	if captures.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	expect(
		root.get_texture().get_image().save_jpg(captures + "/" + label + ".jpg", .96) == OK, label
	)


func walk(goal: Vector3):
	var m = g.mission
	g.cam.yaw = atan2(m.hero.position.x - goal.x, m.hero.position.z - goal.z)
	g.cam.pitch = .17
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
		printerr("FAIL setup ",site," ",mode," ",a.task," ",g.hud.page," ",s.saga)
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
	g.launch(pending)
	await physics_frame
	a = m.arc
	s = m.story
	var regs = a.registry
	expect(regs.offering and regs.desks.size() == 2, site + " both destinations")
	expect(not "receipts" in s.saga, site + " no early credit")
	var goal = regs.points[side]
	g.cam.yaw = 0.
	g.cam.pitch = .11
	g.cam.follow(m.hero, .6)
	m.hud(g.hud, g.cam)
	if quick and site == "will":
		await shot("choice")
	await walk(goal)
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
			for i in range(4):
				expect(g.director.caption.text.length() > 32, "bilingual line")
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
