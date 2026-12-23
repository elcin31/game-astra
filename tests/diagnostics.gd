extends SceneTree
var game
var failed := 0


func expect(yes: bool, label: String):
	if not yes:
		printerr("FAIL: ", label)
		failed += 1


func _initialize():
	if (
		not OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func run():
	game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.launch()
	var capture: bool = "capture" in OS.get_cmdline_user_args()
	var diag = game.diagnostic
	game.act("escape")
	game.act("settings")
	var old = game.mission.hero.position
	var saved = game.mission.story.read_slot(0, 11)
	for key in ["monitor", "advanced", "custom2", "adjust"]:
		game.act(key)
		await process_frame
		await process_frame
		expect(
			(
				game.hud.page == key
				and Rect2(Vector2.ZERO, game.hud.size).encloses(game.hud.panel.get_rect())
			),
			key
		)
		game.act("settings")
	game.act("adjust")
	game.act("southpaw")
	var stick = game.hud.controls().move
	expect(stick.x > game.hud.size.x / 2, "flipped layout")
	game.act("southpaw")
	game.act("settings")
	game.act("advanced")
	game.act("shadows")
	expect(not game.world.sun.shadow_enabled, "shadow override")
	game.act("defaults")
	game.act("settings")
	game.act("monitor")
	game.act("overlay")
	diag.seconds = 10 if capture else .05
	game.act("probe")
	expect(diag.active and game.hud.page == "benchmark", "start in settings")
	var limit := Time.get_ticks_msec() + 90000
	var shot := false
	while diag.active and Time.get_ticks_msec() < limit:
		await process_frame
		if diag.sequence == 1 and not shot and capture:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://build/metrics.png")
			shot = true
	expect(not diag.active and diag.finished and diag.report.runs.size() == 4, "all four timings")
	if diag.active:
		game.stop_probe()
	await process_frame
	expect(
		game.mission.hero.position == old and saved == game.mission.story.read_slot(0, 11),
		"preserve live play and slot"
	)
	print(diag.recent)
	game.act("probe")
	game.act("escape")
	expect(game.hud.page == "monitor" and not diag.active, "cancel")
	game.act("settings")
	game.act("back")
	game.act("play")
	await physics_frame
	expect(game.cam.current and game.hud.page == "play", "camera after probe")
	print("DIAGNOSTICS FAILED ", failed)
	game.music._exit_tree()
	OS.delay_msec(150)
	for i in range(6):
		await process_frame
	quit(mini(failed, 1))
