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


func shot(id: String):
	for i in range(2):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/view92_" + id + ".jpg", .94)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 2
	g.options.configure(g.world)
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	for id in [
		"nile",
		"cistern",
		"survey",
		"triumph",
		"funeral",
		"passage",
		"signals",
		"beach",
		"settlement",
		"aqueduct",
		"witnesses",
		"causeway",
		"procession"
	]:
		m.Annals.travel(m, id)
		if id in ["nile", "settlement", "procession"]:
			for t in range(4):
				g.director.tick(g, 2.4 if t == 0 else 4.7)
				await shot(id + str(t))
				if t in [0, 3]:
					g.hud.hide()
					await shot(id + "wide" + str(t))
					g.hud.show()
		g.act("skip")
		g.cam.reset(0.)
		for j in range(5):
			await physics_frame
			m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
			g.cam.follow(m.hero, .016)
		m.hud(g.hud, g.cam)
		await shot(id)
		if id == "signals":
			for q in [1, 2, 3, 4]:
				g.options.profile = q
				g.options.configure(g.world)
				await shot("profile" + str(q))
			g.options.profile = 2
			g.options.configure(g.world)
	g.music.silence()
	quit()
