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
	for i in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/gallery_" + id + ".png")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 3
	g.options.configure(g.world)
	g.act("new_hist")
	if g.hud.page == "overwrite":
		g.act("begin_chronicle")
	await shot("council")
	g.act("scouts")
	g.director.tick(g, 4.7)
	await shot("river_guard")
	g.act("skip")
	for index in range(2, 11):
		var save = g.mission.story.read_slot(100 + index, 11)
		if not save:
			continue
		g.launch(save)
		g.page("arrival")
		g.director.tick(g, 1.3)
		await shot("scene_" + str(index))
		g.act("skip")
		g.cam.follow(g.mission.hero, .1)
		g.mission.hud(g.hud, g.cam)
		await shot("play_" + str(index))
		if index == 2:
			for q in [1, 2, 3, 4]:
				g.options.profile = q
				g.options.configure(g.world)
				await shot("profile" + str(q))
			g.options.profile = 3
			g.options.configure(g.world)
		if index == 3:
			g.act("pause")
			g.act("company")
			await shot("company")
		if index == 9:
			g.act("pause")
			g.act("records")
			await shot("council_log")
			g.act("vita")
			await shot("vita")
		if index == 10:
			g.act("pause")
			g.act("atlas")
			await shot("atlas")
			g.act("basin")
			await shot("basin")
	g.music.silence()
	OS.delay_msec(130)
	for i in range(8):
		await process_frame
	quit()
