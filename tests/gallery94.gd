extends SceneTree
# Capture the shipped HUD in deterministic fixtures. No screenshots are composited.
var g
var frames := OS.get_environment("ROMA_FRAMES")
var errors := 0


func _initialize():
	if (
		not frames
		or not OS.get_environment("ROMA_TEST_HOME")
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func photo(id: String):
	if g.hud.page == "write_error":
		printerr("FAIL unexpected checkpoint error " + id)
		errors += 1
		return
	for i in range(6):
		await process_frame
	await RenderingServer.frame_post_draw
	var output = root.get_texture().get_image()
	if output.save_jpg(frames + "/" + id + ".jpg", .96) != OK:
		errors += 1
	print("CAPTURE ", id, " ", g.hud.page, " ", output.get_size())


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	g.options.touch = true
	g.options.english = false
	g.launch()
	var m = g.mission
	m.story.stage = 4
	m.story.coins = 198
	m.story.loyalty = 3
	m.story.service = m.Service.fresh()
	m.story.service.drill = 4
	m.story.service.wear = 42
	g.act("onward")
	if "layouts" in OS.get_cmdline_user_args():
		await compare(m)
		return
	for vendor in [0, 2, 3, 4, 1]:
		m.hero.position = m.trader(4 + vendor).position + Vector3.BACK
		g.act("use")
		var w = g.hud.panel
		for i in range(w.items.size()):
			if w.items[i] == "repair":
				continue
			w.select(i)
			if vendor == 1 and i == 1:
				await photo("armour")
			g.act("purchase")
		if vendor == 1:
			w.select(w.items.size() - 1)
			await photo("repair")
			w.command("confirm")
			w.select(3)
			w.command("sell")
			await photo("shield")
		w.command("close")
	if m.story.cargo.bag.size() != 15:
		errors += 1
	g.options.english = true
	g.act("use")
	await photo("armour-en")
	g.hud.panel.command("close")
	g.options.english = false
	g.act("return_title")
	g.act("chronicles")
	g.act("new_alt")
	if g.hud.page == "overwrite":
		g.act("begin_chronicle")
	g.act("scouts")
	g.act("skip")
	m.story.saga.flags["ford"] = 0
	m.Annals.travel(m, "capitol")
	await photo("arrival")
	g.act("result_save")
	await photo("slots")
	g.act("write1")
	g.act("pause")
	g.act("records")
	g.act("vita")
	for i in range(g.register.VITA.size()):
		var key = g.register.VITA.keys()[g.register.index]
		if key in ["pompey", "antony", "agrippa", "caesar", "cleopatra", "octavian", "augustus"]:
			await photo(key)
		g.act("vita_next")
	m.Annals.travel(m, "basin")
	g.act("skip")
	m.arc.advance(m)
	for t in range(17):
		m.simulate(1. / 60., Vector3.FORWARD, false, g.cam)
		g.cam.follow(m.hero, 1. / 60.)
		m.hud(g.hud, g.cam)
	await photo("soundings")
	g.act("pause")
	g.act("leave")
	g.act("chronicles")
	await photo("archive")
	g.music.silence()
	print("GALLERY FAILED ", errors)
	quit(int(errors > 0))


func compare(m):
	for size in [Vector2i(960, 540), Vector2i(1600, 720)]:
		root.size = size
		await process_frame
		m.hero.position = m.trader(5).position + Vector3.BACK
		g.page("play")
		g.act("use")
		var w = g.hud.panel
		w.select(1)
		await photo("market" + str(size.x))
		if w.overflow or g.hud.page != "goods":
			errors += 1
		w.command("close")
	root.size = Vector2i(1280, 720)
	await process_frame
	g.hud.hud_on = false
	for i in [1, 2, 3, 4, 0]:
		g.options.profile = i
		g.options.configure(g.world)
		m.prepare(g.world, {"stage": 5, "new_map": true})
		m.story.stage = 5
		g.page("play")
		g.cam.position = Vector3(1.64, 1.81, 10.43)
		g.cam.look_at(Vector3(-.6, 1.46, 3.8))
		g.cam.reset_physics_interpolation()
		await photo(g.options.PRESETS[i])
	g.music.silence()
	print("COMPARISON FAILED ", errors)
	quit(int(errors > 0))
