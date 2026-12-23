extends SceneTree
# Run only with disposable local storage. Captures are actual root viewport pixels.
var game


func _initialize():
	run.call_deferred()


func shot(key: String):
	for i in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	print(key, " ", pic.get_size(), " ", game.hud.page)
	pic.save_png("res://build/" + key + ".png")


func run():
	if (
		OS.get_environment("XDG_DATA_HOME").is_empty()
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		printerr("Provide a disposable XDG_DATA_HOME and matching ROMA_TEST_HOME")
		quit(2)
		return
	game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.options.profile = 3
	game.options.configure(game.world)
	await shot("title")
	game.launch()
	var m = game.mission
	var h = m.hero
	await shot("march")
	h.position = Vector3(0, 0, 1.28)
	game.act("use")
	await shot("brief")
	game.act("men")
	h.position.z = -14.4
	game.cam.yaw = .75
	game.cam.pitch = .22
	game.options.touch = true
	await shot("river")
	game.options.touch = false
	game.cam.yaw = 0
	h.position.z = -22.9
	game.act("use")
	game.act("fight")
	await shot("duel")
	game.page("pause")
	game.act("journal")
	await shot("journal")
	game.launch()
	game.set_physics_process(false)
	game.hud.hud_on = false
	game.cam.position = Vector3(-3.1, 1.18, 9.3)
	game.cam.look_at(Vector3(0, 1.46, 5.6))
	await shot("camp")
	game.cam.position = Vector3(4., 1.41, -10.9)
	game.cam.look_at(Vector3(-.2, .9, -17))
	await shot("bridge")
	game.hud.hud_on = true
	m.story.stage = 4
	game.act("onward")
	game.set_physics_process(true)
	await shot("forum")
	game.set_physics_process(false)
	game.hud.hud_on = false
	game.cam.position = Vector3(-5.96, 2.48, -4.72)
	game.cam.look_at(Vector3(-.18, 4., -17.5))
	await shot("temple")
	game.hud.hud_on = true
	m.story.stage = 8
	m.story.grain = 2
	game.act("depart")
	game.set_physics_process(true)
	await shot("fort")
	m.story.stage = 12
	game.act("embark")
	m.navy.throttle = Vector2(0, -1)
	await shot("port")
	game.set_physics_process(false)
	game.hud.hud_on = false
	game.cam.position = Vector3(10, 4.2, 17)
	game.cam.look_at(Vector3(-2, 3.8, 8))
	await shot("navis")
	game.hud.hud_on = true
	m.story.stage = 14
	game.act("rome")
	game.set_physics_process(true)
	await shot("rome")
	m.daylight.hour = 23.
	m.daylight.next = 0.
	await shot("night")
	game.act("journal")
	await shot("codex")
	m.story.stage = 18
	game.act("east")
	await shot("coast")
	m.story.stage = 21
	game.act("plain")
	await shot("plain")
	game.set_physics_process(false)
	game.hud.hud_on = false
	game.cam.position = Vector3(1., 2.23, -19.)
	game.cam.look_at(Vector3(-2., 1.4, -25.1))
	await shot("riders")
	if "presets" in OS.get_cmdline_user_args():
		game.launch()
		game.hud.hud_on = false
		for i in [1, 2, 3, 4, 0]:
			game.options.profile = i
			game.options.configure(game.world)
			await shot(game.options.PRESETS[i])
	game.music._exit_tree()
	for i in range(4):
		await process_frame
	quit()
