extends "res://tests/harbour_menu.gd"
# Keep the old binary responsible for creating the fixtures. New processes
# select the old slot, then later recover its successor through Continue.
const STARTS = {
	"hist": ["harbour", "will", "accounts"],
	"alt": ["tarsus", "basin", "capitol"],
}
const EXPECTED = {
	"hist": ["caesar", "octavian", "augustus"], "alt": ["antony", "agrippa", "pompey"]
}


func create_slots(mode: String):
	var m = g.mission
	g.act("chronicles")
	g.act("new_" + mode)
	g.act("scouts")
	g.act("skip")
	for i in range(3):
		if mode == "alt":
			m.story.saga.flags["ford"] = 0
		m.Annals.travel(m, STARTS[mode][i])
		g.act("skip")
		await physics_frame
		expect(m.arc.mandate.role == EXPECTED[mode][i], "fixture identity")
		expect(m.save(i + 1), "fixture " + STARTS[mode][i])
	g.act("return_title")


func assert_role(mode: String, i: int):
	var m = g.mission
	var office = EXPECTED[mode][i]
	expect(g.hud.page == "play", "playing " + office)
	expect(m.story.saga.mode == mode and m.story.saga.place == STARTS[mode][i], "save identity")
	expect(m.hero.office == office and m.arc.mandate.role == office, "role " + office)
	expect(m.hero.subjective and not m.hero.picture.visible, "first person")
	expect("hit" not in g.hud.areas(), "no combat in office")
	var old = m.story.read_slot(i + 1, 11)
	expect(old.coins == m.story.coins and old.cargo == m.story.cargo, "inventory")
	print("ROLE ", mode, " ", m.story.saga.place, " ", office, " step=", m.story.saga.step)


func visit(mode: String):
	var m = g.mission
	for i in [2, 1, 0]:
		var en = mode == "alt"
		g.options.english = en
		root.size = [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(960, 540)][i]
		await click("HISTORICA   /   ALTERNATIVA")
		await click("ALTERNATIVA   ·   Load" if en else "HISTORICA   ·   Загрузить")
		for button in g.hud.panel.get_children():
			if button is Button:
				expect(g.hud.get_global_rect().encloses(button.get_global_rect()), "slot bounds")
		await click(
			(
				("Slot " if en else "Слот ")
				+ str(i + 1)
				+ "   ·   "
				+ m.story.Archive.ROLES[EXPECTED[mode][i]][int(en)]
			)
		)
		assert_role(mode, i)
		if i == 0:
			# Physical steering, proximity interaction, then suspend.
			if mode == "hist":
				tap("orders")
				expect(m.story.saga.get("invoked", false), "muster")
				for j in range(240):
					await physics_frame
				tap("use")
				expect(m.story.saga.get("posts", []).size() == 1, "first official")
			g.cam.yaw = .72 if en else -.61
			g.cam.pitch = .33
			g.cam.distance = 4.12
			await settle()
			g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			g._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			expect(g.hud.page == "pause", "suspended")
			expect(m.story.read_slot(0, 11).has("orbit"), "orbit saved")
		g.act("return_title")


func resume(mode: String):
	var en = mode == "alt"
	g.options.english = en
	var m = g.mission
	await click("HISTORICA   /   ALTERNATIVA")
	await click("ALTERNATIVA   ·   Continue" if en else "HISTORICA   ·   Продолжить")
	assert_role(mode, 0)
	var saved = m.story.read_slot(0, 11)
	var expected = Vector3(.72 if en else -.61, .33, 4.12)
	expect(m.hero.view_angles.is_equal_approx(expected), "restored aim")
	expect(m.hero.position.distance_to(saved.army[0][0]) < .001, "restored position")
	for invalid in ["NaN", Vector3.INF, Vector3(0, 0, 9), Vector3(0, 4, 3.2)]:
		var bad = saved.duplicate(true)
		bad.orbit = invalid
		expect(not m.story.valid(bad, 11), "invalid camera")
	if not en:
		expect(saved.saga.posts.size() == 1, "steward reloaded")
		expect("orders" not in g.hud.controls(), "muster button spent")
		g.act("orders")
		expect(m.story.saga == saved.saga, "no repeated power")
		tap("use")
		expect(m.story.saga.step == 1 and m.story.coins == saved.coins + 2, "appoint second")
		expect(m.story.read_slot(0, 11).saga.step == 1, "success committed")
	g.act("return_title")


func run():
	var phase = OS.get_cmdline_user_args()[0]
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	for mode in ["hist", "alt"]:
		match phase:
			"seed":
				await create_slots(mode)
			"visit":
				await visit(mode)
			"resume":
				await resume(mode)
			_:
				quit(2)
				return
	g.music.silence()
	OS.delay_msec(190)
	print("CAREER ", phase, " ", checks, " FAILED ", errors)
	quit(int(errors > 0))
