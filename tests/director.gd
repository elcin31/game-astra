extends SceneTree
var g
var checks := 0
var failed := 0


func _initialize():
	if (
		OS.get_environment("XDG_DATA_HOME") == ""
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func verify(ok: bool, what: String):
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", what)


func shot(key: String):
	if DisplayServer.get_name() == "headless":
		return
	for i in range(10):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/" + key + ".png")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	var m = g.mission
	var previous = m.story.read_slot(0, 11)
	for mode in ["hist", "alt"]:
		g.act("chronicles")
		await shot("paths1")
		g.act("new_" + mode)
		await shot("portrait")
		if g.hud.page == "overwrite":
			g.act("begin_chronicle")
		g.act("scouts")
		verify(g.hud.page == "cinema" and m.story.pila == 4, "staged")
		g.act("roll")
		verify(m.hero.evade <= 0, "cinematic blocked")
		g.director.tick(g, 4.7)
		verify(g.director.caption.text == g.director.lines[1], "subtitle")
		await shot("camp1")
		if mode == "hist":
			g.director.tick(g, 3.4)
		else:
			g.act("skip")
		verify(g.hud.page == "play" and m.story.saga.seen == ["camp"], "both endings")
		var count = 0
		while m.hero.position.z > 1.3 and count < 180:
			await physics_frame
			m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
			count += 1
		g.act("use")
		g.act("men")
		verify(g.hud.page == "cinema" and m.story.stage == 1, "river event")
		g.director.tick(g, 2.)
		await shot("river1")
		if mode == "alt":
			g.director.tick(g, 6.1)
		else:
			g.act("skip")
		var data = m.story.read_slot(0, 11)
		verify(
			data.saga.mode == mode and data.saga.seen == ["camp", "river"] and data.loyalty == 1,
			"crossing"
		)
		g.page("pause")
		g.act("leave")
	for mode in ["alt", "hist"]:
		g.act("resume_" + mode)
		verify(m.story.saga.mode == mode and m.story.pila == 4 and m.story.stage == 1, "resume")
		g.page("pause")
		g.act("leave")
	verify(previous == m.story.read_slot(0, 11), "separate saves")
	print("DIRECTOR ", checks, " FAILED ", failed)
	g.music.silence()
	OS.delay_msec(130)
	for i in range(8):
		await process_frame
	quit(int(failed > 0))
