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


func finger(idx: int, point: Vector2, cancel := false):
	var e = InputEventScreenTouch.new()
	e.position = point
	e.index = idx
	e.canceled = cancel
	e.pressed = not cancel
	g._input(e)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.options.touch = true
	var m = g.mission
	var original = m.story.read_slot(0, 11)
	for i in range(9):
		g.act("bout0")
		await physics_frame
		var h = m.hero
		var direction = Vector2.UP.rotated(i * PI / 4) if i < 8 else Vector2.ZERO
		var pad: Vector3 = g.hud.controls().move
		var roll: Vector3 = g.hud.controls().roll
		g.cam.yaw = .59
		finger(0, Vector2(pad.x, pad.y) + direction * pad.z * .8)
		finger(1, Vector2(roll.x, roll.y))
		var wish: Vector3 = (
			Vector3(direction.x, 0, direction.y).rotated(Vector3.UP, .59) if i < 8 else h.basis.z
		)
		verify(h.evade > 0 and wish.dot(h.direction) > .99, "first input direction " + str(i))
		finger(0, Vector2.ZERO, true)
		verify(g.hud.stick == Vector2.ZERO, "cancel")
		var start: Vector3 = h.position
		for j in range(23):
			await physics_frame
			h.tick(1. / 60, [], 0.)
		verify(h.evade == 0 and (h.position - start).dot(wish) > 1.38, "travel " + str(i))
		g.act("escape")
		verify(g.hud.page == "yard_pause" and g.hud.fingers.is_empty(), "pause clears")
	for n in range(6):
		g.act("bout" + str(n))
		await physics_frame
		for j in range(30):
			await physics_frame
			m.simulate(1. / 60, Vector3.ZERO, false, g.cam)
		verify(m.yard.style == n and not m.save(1), "yard isolated")
	g.act("bout0")
	var h = m.hero
	for j in range(12):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	g.act("hit")
	verify(h.move_id == "charge", "running strike")
	var prior = h.position
	for j in range(10):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	verify(h.position.z < prior.z - .68, "running motion")
	g.act("return_title")
	verify(original == m.story.read_slot(0, 11), "previous campaign unchanged")
	var foe = m.enemies[0]
	h = m.hero
	h.position = Vector3(0, 0, 6)
	foe.position = h.position + Vector3.FORWARD * 1.6
	m.world.box(h.position + Vector3(0, 1, -.8), Vector3(3, 2, .15))
	await physics_frame
	verify(not h.can_reach(foe), "no strike through wall")
	h.dodge(Vector3.FORWARD)
	for j in range(24):
		await physics_frame
		h.tick(1. / 60, [], 0)
	verify(h.position.z > 5.3, "no dodge through wall")
	print("COMBAT ", checks, " FAILED ", failed)
	g.music._exit_tree()
	OS.delay_msec(130)
	for i in range(8):
		await process_frame
	quit(int(failed > 0))
