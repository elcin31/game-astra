extends SceneTree
var g
var checks := 0
var failed := 0
const Market = preload("res://game/market.gd")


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


func frame(key: String):
	for i in range(6):
		await process_frame
	verify(Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.panel.get_rect()), "safe panel " + key)
	if "capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/" + key + ".png")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.launch()
	var m = g.mission
	g.act("tasks")
	g.act("track_letter")
	for p in [Vector3(-3.9, 0, 6.1), Vector3(1.81, 0, -6)]:
		m.hero.position = p
		g.act("use")
	verify(m.story.cargo.jobs.get("letter") == 2 and m.story.coins == 7, "letter reward")
	g.act("use")
	verify(m.story.coins == 7, "no duplicate")
	m.story.stage = 4
	g.act("onward")
	var s = m.story
	var i = 0
	for actor in m.roster.slice(4, 9):
		m.hero.position = actor.position + Vector3.BACK
		g.act("use")
		verify(g.hud.page == "goods" and g.quarter.shop == i, "approach vendor " + str(i))
		await frame("merchant" + str(i))
		g.act("play")
		i += 1
	m.hero.position = m.roster[4].position + Vector3.BACK
	g.act("use")
	g.act("purchase")
	g.act("purchase")
	verify(s.coins == 1 and s.cargo.bag.get("ensis") == 1, "stock and coins")
	g.act("nextgood")
	g.act("purchase")
	verify(s.coins == 1 and not s.cargo.bag.has("hasta"), "insufficient funds")
	g.act("prevgood")
	g.act("usegood")
	g.act("resell")
	verify(
		s.coins == 1 and m.hero.outfit.blade.mesh == m.hero.outfit.pieces.Blade1, "worn cannot sell"
	)
	g.act("play")
	verify(m.save(2), "save")
	g.act("load2")
	verify(m.hero.outfit.blade.mesh == m.hero.outfit.pieces.Blade1, "restore kit")
	g.act("use")
	g.act("usegood")
	g.act("resell")
	g.act("resell")
	verify(m.story.coins == 3 and m.story.cargo.bag.get("ensis") == 0, "sell once")
	g.act("play")
	for lang in [false, true]:
		g.options.english = lang
		for key in ["tasks", "map", "inventory"]:
			g.act(key)
			await frame(key + str(int(lang)))
	g.music._exit_tree()
	OS.delay_msec(150)
	for j in range(5):
		await process_frame
	print("TRADE ", checks, " FAILED ", failed)
	quit(int(failed > 0))
