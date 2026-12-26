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


# Movie Maker advances at a fixed rate while input is fed at the usual physics rate.
func fieldwork(id: String, steps: int):
	var m = g.mission
	var c = g.cam
	m.Annals.travel(m, id)
	g.act("skip")
	c.reset(0.)
	var linger = 0
	for tick in range(1200):
		await physics_frame
		var offset: Vector3 = m.objective() - m.hero.position
		var d = offset.length()
		var dir = offset.normalized()
		if m.story.saga.step >= steps:
			dir = Vector3.ZERO
			c.yaw -= .007
			linger += 1
		else:
			if d < (1.87 if m.arc.work.action == "bridge" else 1.53) or m.arc.work.working > 0:
				dir = Vector3.ZERO
				if m.arc.work.working <= 0:
					g.act("use")
			var azimuth = atan2(-offset.x, -offset.z)
			c.yaw = lerp_angle(c.yaw, azimuth, .051)
			c.pitch = lerpf(c.pitch, .24 if d > 2.6 else .34, .07)
		m.simulate(1. / 60., dir, false, c)
		c.follow(m.hero, 1. / 60.)
		if linger > 49:
			break
	print("FIELD ", id, " ", m.story.saga.step)
	verify(m.story.saga.step == steps, id + " work")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.options.profile = 2
	g.options.touch = true
	g.options.configure(g.world)
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	await fieldwork("cistern", 3)
	await fieldwork("signals", 1)
	m.Annals.travel(m, "settlement")
	for tick in range(1170):
		await physics_frame
		if g.hud.page == "play":
			break
	verify(g.hud.page == "play", "cinematic end")
	for tick in range(140):
		await physics_frame
		m.simulate(1. / 60., Vector3(-.25, 0, -.8), false, g.cam)
		g.cam.follow(m.hero, 1. / 60.)
	await fieldwork("causeway", 3)
	print("FILM ", checks, " FAILED ", failed)
	g.music.silence()
	quit(int(failed > 0))
