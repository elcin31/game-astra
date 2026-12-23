extends SceneTree


# Cross-process checks. Both invocations must use the same disposable directory.
func _initialize():
	if (
		OS.get_environment("XDG_DATA_HOME").is_empty()
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func run():
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var mode = OS.get_cmdline_user_args()[0]
	var ok = false
	if mode == "write":
		game.launch()
		game.mission.hero.position = Vector3(0, 0, 1.1)
		var key = InputEventKey.new()
		key.physical_keycode = KEY_E
		key.pressed = true
		game._input(key)
		if game.hud.page == "brief":
			game.act("pay")
			var joy = InputEventJoypadButton.new()
			joy.button_index = JOY_BUTTON_START
			joy.pressed = true
			game._input(joy)
			game.act("language")
			ok = game.options.english and game.mission.save(1)
			var old = game.mission.story.capture(game.mission.roster, 0, Vector3.ZERO)
			for k in ["treasury", "decree", "pila", "grain", "levy", "fleet"]:
				old.erase(k)
			ok = ok and game.mission.story.save(2, old)
	else:
		game.act("continue")
		ok = game.mission.story.stage == 1 and game.mission.story.coins == 16 and game.options.english
		game.act("load2")
		ok = (
			ok
			and game.mission.story.stage == 1
			and game.mission.story.pila == 2
			and game.mission.hero.position.z > 1.0
		)
		game.mission.hero.hp = 0
		for i in range(41):
			await physics_frame
		ok = ok and game.hud.page == "lost"
		game.act("continue")
		ok = ok and game.mission.hero.hp == 100 and game.hud.page == "play"
	game.music._exit_tree()
	OS.delay_msec(150)
	for i in range(8):
		await process_frame
	print("RESTART ", mode, " ", ok)
	quit(0 if ok else 1)
