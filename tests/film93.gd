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


# Use the shipped resources with physics at 60 Hz. The camera follows player input.
func walk_to_goal(id: String, limit: int):
	var m = g.mission
	var c = g.cam
	m.Annals.travel(m, id)
	g.act("skip")
	c.reset(0.)
	var finished = 0
	for tick in range(limit):
		await physics_frame
		var diff = m.objective() - m.hero.position
		var dir = diff.normalized()
		var d = diff.length()
		if finished:
			dir = Vector3.ZERO
			finished += 1
			c.yaw -= .004
		else:
			if d < 1.78:
				dir = Vector3.ZERO
				if m.arc.task[0] == "staff":
					g.act("use")
				finished = 1
			c.yaw = lerp_angle(c.yaw, atan2(-diff.x, -diff.z), .067)
			c.pitch = lerpf(c.pitch, .099, .063)
		m.simulate(1. / 60., dir, false, c)
		c.follow(m.hero, 1. / 60.)
		if finished > 90:
			break
	verify(finished > 0, id + " reached")
	print("WALK ", id, " ", m.hero.position)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 2
	g.options.configure(g.world)
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	await walk_to_goal("harbour", 320)
	await walk_to_goal("brundisium", 320)
	m.Annals.travel(m, "accounts")
	for tick in range(564):
		await physics_frame
	verify(g.hud.page == "cinema", "Nola")
	g.act("skip")
	for tick in range(140):
		await physics_frame
		m.simulate(1. / 60., Vector3(-.25, 0, -.8), false, g.cam)
		g.cam.follow(m.hero, 1. / 60.)
	m.story.saga = m.story.Archive.begin("alt")
	m.story.path = m.story.Archive.PATHS.alt
	m.story.saga.flags["fleet_side"] = 1
	m.Annals.travel(m, "breakout")
	g.act("skip")
	m.arc.advance(m)
	verify(m.story.read_slot(0, 11).get("saga", {}) == m.story.saga, "aboard")
	for tick in range(780):
		await physics_frame
		var waiting = m.navy.awaiting_pilots() and m.navy.lead.position.z < -53.
		if waiting:
			g.act("brake")
		if tick % 6 == 0:
			g.act("hit")
			if not waiting:
				g.act("roll")
		m.simulate(1. / 60., Vector3.FORWARD, false, g.cam)
		if not m.navy:
			break
		m.navy.camera(g.cam, 1. / 60.)
		if not m.navy.awaiting_pilots() and m.navy.lead.position.z < -72.:
			break
	verify(m.navy != null and not m.navy.awaiting_pilots(), "rescue")
	verify(m.story.read_slot(0, 11).get("fleet", {}).get("pilots", 0.) == 1., "pilots saved")
	print("FILM ", checks, " FAILED ", failed)
	g.music.silence()
	quit(int(failed > 0))
