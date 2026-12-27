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


func shot(id: String):
	for i in range(2):
		await process_frame
	await RenderingServer.frame_post_draw
	var folder = OS.get_environment("ROMA_FRAMES")
	if folder.is_empty():
		folder = ProjectSettings.globalize_path("res://build")
	var out = folder.path_join("view93_" + id + ".jpg")
	verify(root.get_texture().get_image().save_jpg(out, .94) == OK, "save " + id)
	print("SHOT ", id)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 2
	g.options.configure(g.world)
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	for id in [
		"triumph",
		"winter",
		"accounts",
		"harbour",
		"petition",
		"brundisium",
		"names",
		"survey",
		"aqueduct"
	]:
		m.Annals.travel(m, id)
		if g.director.session:
			g.director.tick(g, 2.4)
			await shot(id + "_wide")
			g.director.tick(g, 5.6)
			await shot(id + "_reverse")
		g.act("skip")
		g.cam.reset(0.)
		for j in range(8):
			await physics_frame
			m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
			g.cam.follow(m.hero, .016)
		m.hud(g.hud, g.cam)
		await shot(id)
		if id == "brundisium":
			for q in [1, 2, 3, 4, 0]:
				g.options.profile = q
				g.options.configure(g.world)
				if m.crowd.maximum != m.world.population:
					m.crowd.populate(m.world, m.world.population)
				m.hud(g.hud, g.cam)
				await shot("profile" + str(q))
			g.options.profile = 2
			g.options.configure(g.world)
		if id in ["triumph", "winter", "accounts"]:
			while m.arc.task[0] != "talk":
				m.arc.advance(m)
			g.page("debate")
			await shot(id + "_bust")
			g.page("play")
	m.story.saga = m.story.Archive.begin("alt")
	m.story.path = m.story.Archive.PATHS.alt
	m.story.saga.flags["fleet_side"] = 1
	m.Annals.travel(m, "breakout")
	g.act("skip")
	m.arc.advance(m)
	verify(not m.crowd.is_visible_in_tree(), "no land crowd")
	for t in range(650):
		await physics_frame
		var waiting = m.navy.awaiting_pilots() and m.navy.lead.position.z < -53.
		if waiting:
			g.act("brake")
		if t % 6 == 0:
			g.act("hit")
			if not waiting:
				g.act("roll")
		m.simulate(1. / 60., Vector3.FORWARD, false, g.cam)
		m.navy.camera(g.cam, 1. / 60.)
		m.hud(g.hud, g.cam)
		if t == 170:
			await shot("breakout")
		if waiting and m.navy.rescue_time > .41:
			await shot("rescue")
			break
	verify(m.navy.rescue_time > .41, "approach")
	for end in ["treaty", "consuls"]:
		m.story.saga = m.story.Archive.begin("alt")
		if end == "treaty":
			m.story.saga.flags["fleet_side"] = 1
		else:
			m.story.saga.flags["restore"] = 1
		m.Annals.travel(m, end)
		g.act("skip")
		await shot(end)
	g.music.silence()
	print("STILLS ", checks, " FAILED ", failed)
	quit(int(failed > 0))
