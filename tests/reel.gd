extends SceneTree
# Deterministic game footage for Godot Movie Maker. Only disposable storage.
var game


func _initialize():
	if (
		not OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
	):
		quit(2)
		return
	film.call_deferred()


func film():
	game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.options.profile = 2
	game.options.configure(game.world)
	game.options.touch = false
	game.options.overlay = false
	game.act("create")
	var editor = game.atelier
	for i in range(244):
		await physics_frame
		editor.turn = .72 * sin(i * .036)
		if i in [51, 82, 107]:
			editor.change(0, 1)
			editor.change(1, 1)
			editor.change(3, 1)
		if i == 146:
			editor.tab()
		if i == 179:
			editor.change(1, 1)
		if i == 203:
			editor.change(8, 1)
		if i == 222:
			editor.change(5, 1)
	game.close_editor(false, {})
	game.launch()
	game.set_physics_process(false)
	var m = game.mission
	var c = game.cam
	game.hud.hud_on = false
	for i in range(296):
		await physics_frame
		var forward = Vector3.FORWARD.rotated(Vector3.UP, sin(i * .042) * .34)
		m.simulate(1. / 60, forward * (.34 if i < 113 else 1. if i < 256 else 0.), false, c)
		c.yaw = .75 * sin(i * .021)
		c.follow(m.hero, 1. / 60)
	game.launch()
	m.hero.position = Vector3(0, 0, -23.4)
	m.story.stage = 2
	m.story.escort = true
	m.friends[1].position = Vector3(2., 0, -22.3)
	m.friends[2].position = Vector3(-2., 0, -22.3)
	game.act("o2")
	game.act("lock")
	game.hud.hud_on = true
	c.distance = 3.1
	c.follow(m.hero, .1)
	c.reset_physics_interpolation()
	for i in range(481):
		await physics_frame
		if i in [38, 83, 133, 244, 312, 356, 411]:
			game.act("hit")
		if i in [180, 286, 395]:
			game.act("heavy")
		if i == 220:
			m.hero.dodge(Vector3.LEFT)
		var d := Vector3.ZERO
		var foe = m.ai.nearest(m.hero, m.enemies, 50.)
		if foe and m.hero.position.distance_to(foe.position) > 1.65:
			d = m.hero.position.direction_to(foe.position)
		m.simulate(1. / 60, d, i < 35 or i in range(105, 132) or i in range(321, 352), c)
		if game.hud.page != "play":
			break
		if not c.locked and foe:
			game.act("lock")
		c.follow(m.hero, 1. / 60)
	game.music._exit_tree()
	for i in range(5):
		await process_frame
	quit()
