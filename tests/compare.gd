extends SceneTree
var game


func _initialize():
	run.call_deferred()


func run():
	if (
		OS.get_environment("XDG_DATA_HOME").is_empty()
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.launch()
	game.set_physics_process(false)
	game.hud.hud_on = false
	game.options.profile = 3
	game.options.configure(game.world)
	var h = game.mission.hero
	h.position = Vector3(0, 0, 6.7)
	h.rotation.y = PI
	for id in ["face", "gear", "guard", "cut", "hearth", "plants"]:
		game.cam.position = Vector3(.32, 1.67, 7.44)
		game.cam.look_at(Vector3(0, 1.62, 6.7))
		if id in ["gear", "guard", "cut"]:
			h.defend(id == "guard")
			if id == "cut":
				h.attack(true)
			for i in range(28):
				h.tick(.01667, [], 0)
			game.cam.position = Vector3(1.34, 1.25, 8.33)
			game.cam.look_at(Vector3(0, 1.08, 6.7))
		if id == "hearth":
			game.cam.position = Vector3(1.5, 1.11, 5.62)
			game.cam.look_at(Vector3(3.4, .59, 4))
		if id == "plants":
			game.cam.position = Vector3(2.1, .84, -11.3)
			game.cam.look_at(Vector3(10, 1.57, -16))
		for i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/" + id + ".png")
	game.music._exit_tree()
	quit()
