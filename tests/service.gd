extends SceneTree
var game
var failures := 0
var checks := 0
var mode := ""


func _initialize():
	if (
		OS.get_environment("XDG_DATA_HOME").is_empty()
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	mode = OS.get_cmdline_user_args()[0]
	run.call_deferred()


func expect(value: bool, what: String):
	checks += 1
	if not value:
		printerr("FAIL: ", what)
		failures += 1


func frame(key: String):
	for j in range(4):
		await process_frame
	if mode == "capture":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/" + key + ".png")


func run():
	game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	var m = game.mission
	var ui = game.hud
	if mode == "read":
		game.act("load1")
		expect(m.story.service.name == "Гай", "persist name")
		expect(
			m.story.service.gear[6] == 2 and m.hero.outfit.blade.mesh == m.hero.outfit.pieces.Hasta,
			"persist spear"
		)
		expect(m.story.service.face[1] == 4 and m.story.service.face[9] == 1, "persist features")
		expect(m.story.service.drill == 4, "persist training")
		await finish()
		return
	game.act("start")
	if ui.page == "confirm":
		game.act("fresh")
	expect(ui.page == "paths", "paths")
	await frame("paths")
	game.act("create")
	var editor = game.atelier
	editor.fields.name.text = "Гай"
	editor.rename_character("Гай", "name")
	await frame("enlist")
	for host in [editor.column, editor.right]:
		print("bounds ", host.get_rect(), " screen ", ui.size)
		expect(Rect2(Vector2.ZERO, ui.size).encloses(host.get_rect()), "editor safe bounds")
	for i in range(12):
		editor.change(i, 1)
	editor.turn = -.34
	editor.zoom = 1.
	await frame("portrait")
	expect(
		editor.record.age == 28 and editor.record.origin == 1 and editor.record.trade == 1,
		"background"
	)
	editor.tab()
	editor.zoom = 0.
	for i in range(9):
		editor.change(i, 1)
	await frame("armoury")
	expect(editor.actor.outfit.kit == editor.record.gear, "displayed kit")
	editor.tab()
	editor.finish(true)
	expect(ui.page == "play" and m.story.service.name == "Гай", "creation")
	await physics_frame
	m.hero.position = m.leader.position + Vector3.BACK * 1.6
	game.act("use")
	expect(ui.page == "recruit", "oath")
	game.act("past")
	expect(m.story.bandages == 2 and m.story.service.drill == 1, "background dialogue")
	m.hero.position = m.roster[2].position + Vector3.BACK * 1.38
	game.act("use")
	expect(ui.page == "training", "training")
	game.act("spar")
	for i in range(189):
		await physics_frame
		m.simulate(1. / 60, Vector3.ZERO, true, game.cam)
		if m.story.service.drill == 3:
			break
	expect(m.story.service.drill == 3 and m.hero.hp == 100, "blocked real training attack")
	m.simulate(1. / 60, Vector3.ZERO, false, game.cam)
	game.act("hit")
	for i in range(45):
		await physics_frame
		m.simulate(1. / 60, Vector3.ZERO, false, game.cam)
	expect(m.story.service.drill == 4 and m.roster[2].hp == 80, "safe counterattack")
	game.page("pause")
	game.act("armoury")
	game.atelier.change(6, 1)
	game.atelier.finish(true)
	expect(m.story.service.gear[6] == 2, "swap spear")
	expect(m.save(1), "save recruit")
	game.act("play")
	m.hero.position = m.leader.position + Vector3.BACK * 1.6
	game.act("use")
	game.act("men")
	expect(m.story.stage == 1 and m.story.service.achievements == [1], "join campaign")
	var legacy = m.story.capture(m.roster, 0, Vector3.ZERO)
	legacy.erase("service")
	legacy.version = 1
	expect(m.story.valid(legacy, 11), "v1 readable")
	var malformed = m.story.capture(m.roster, 0, Vector3.ZERO)
	malformed.service.face[0] = 100
	expect(not m.story.valid(malformed, 11), "invalid appearance rejected")
	for stage in [4, 8, 12, 14, 18, 21, 24]:
		# Stage 14 requires a real fleet snapshot, even in this isolated rank fixture.
		if stage == 14:
			m.embark()
		elif stage == 18:
			m.to_rome()
		m.story.stage = stage
		expect(m.checkpoint(), "valid result " + str(stage))
		var earned = m.story.coins
		m.checkpoint()
		expect(m.story.coins == earned, "no duplicate reward")
		if stage == 4:
			game.act("onward")
			expect(m.hero.outfit.kit == m.story.service.gear, "next map carries kit")
	expect(m.story.service.rank == 2, "two appointments")
	game.launch(legacy)
	expect(not m.story.service and m.story.stage == 1, "legacy restore")
	game.launch()
	game.set_physics_process(false)
	m.hero.position = Vector3(-4.3, 0, 6)
	game.act("use")
	expect(
		game.world.dressing.opened and not game.world.dressing.doorpost.collision_layer, "tent door"
	)
	game.cam.position = Vector3(-4.78, 1.27, 5.99)
	game.cam.look_at(Vector3(-8.1, 1.28, 6))
	ui.hud_on = false
	await frame("interior")
	await finish()


func finish():
	print("SERVICE ", mode, " CHECKS ", checks, " FAILED ", failures)
	game.music.silence()
	OS.delay_msec(150)
	for j in range(6):
		await process_frame
	quit(mini(1, failures))
