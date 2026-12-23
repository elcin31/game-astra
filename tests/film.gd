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


# Capture from the test campaign using Godot Movie Maker. No external images.
func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.options.profile = 2
	g.options.configure(g.world)
	var m = g.mission
	var c = g.cam
	var history = m.Campaign.new()
	history.path = history.Archive.PATHS.hist
	var harbour = history.read_slot(2, 11)
	if not harbour or not harbour.fleet:
		printerr("Run tests/run.gd and tests/tour.gd -- hist first")
		quit(2)
		return
	g.act("create")
	for i in range(154):
		await physics_frame
		g.atelier.turn = .54 * sin(.031 * i)
		if i in [31, 76, 108]:
			g.atelier.change(0, 1)
			g.atelier.change(1, 1)
			g.atelier.change(3, 1)
	g.atelier.finish(true)
	g.options.touch = true
	for i in range(82):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD * .73, false, c)
		c.follow(m.hero, 1. / 60)
	g.act("bout5")
	g.act("lock")
	for i in range(370):
		await physics_frame
		if g.hud.page != "play":
			break
		var enemy = m.ai.nearest(m.hero, m.enemies, 50.)
		var d = Vector3.ZERO
		if enemy:
			var offset = enemy.position - m.hero.position
			d = offset.normalized() if offset.length() > 1.45 else m.hero.basis.x * .34
		if i in [9, 122, 235]:
			m.hero.dodge(Vector3.LEFT if i != 122 else Vector3.RIGHT)
		if i in [34, 67, 103, 158, 199, 258, 297, 344]:
			g.act("hit")
		m.simulate(1. / 60, d, i in range(80, 98) or i in range(300, 332), c)
		c.follow(m.hero, 1. / 60)
	print("REEL hits ", m.hero.zone_hits)
	g.launch(history.read_slot(1, 11))
	for i in range(260):
		await physics_frame
		var v = m.roster[4].position - m.hero.position
		if v.length() < 1.66:
			break
		m.simulate(1. / 60, v.normalized(), false, c)
		c.follow(m.hero, 1. / 60)
	g.act("use")
	verify(g.hud.page == "goods", "shop visible")
	g.act("nextgood")
	for i in range(168):
		await physics_frame
		if i == 42:
			g.act("purchase")
		if i == 102:
			g.act("usegood")
	verify(m.story.cargo.gear[6] == 2, "hasta equipped")
	g.act("play")
	for i in range(88):
		await physics_frame
		c.yaw += .019
		m.simulate(1. / 60, Vector3.ZERO, false, c)
		c.follow(m.hero, 1. / 60)
	g.launch(history.read_slot(102, 11))
	g.page("arrival")
	for i in range(354):
		await physics_frame
	g.act("skip")
	for i in range(108):
		await physics_frame
		c.yaw -= .009
		m.simulate(1. / 60, Vector3.FORWARD, false, c)
		c.follow(m.hero, 1. / 60)
	g.launch(harbour)
	for i in range(282):
		await physics_frame
		if i % 45 == 0:
			g.act("hit")
		if not m.navy:
			break
		c.yaw = .3 * sin(i * .021)
		m.simulate(1. / 60, Vector3(.34 * sin(i * .043), 0, -.8), false, c)
		if m.navy:
			m.navy.camera(c, 1. / 60)
	for i in [108, 110]:
		g.launch(history.read_slot(i, 11))
		for j in range(133):
			await physics_frame
			c.yaw = .32 * sin(j * .033)
			m.simulate(1. / 60, Vector3.FORWARD * .86, false, c)
			c.follow(m.hero, 1. / 60)
	print("FILM ", checks, " FAILED ", failed)
	g.music._exit_tree()
	for i in range(6):
		await process_frame
	quit(int(failed > 0))
