extends "res://tests/run.gd"
const Catalog = preload("res://game/books/catalog.gd")
const Mandate = preload("res://game/mandate.gd")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.launch()
	var m = g.mission
	for id in ["harbour", "winter", "accounts", "saltus"]:
		m.story.saga = m.story.Archive.begin("hist")
		m.story.path = m.story.Archive.PATHS.hist
		m.Annals.travel(m, id)
		g.act("skip")
		await physics_frame
		var h = m.hero
		var pov = id != "saltus"
		expect(h.subjective == pov, id + " role")
		var begin = h.position
		for i in range(16):
			m.simulate(1. / 60., Vector3.FORWARD, false, g.cam)
			g.cam.follow(h, 1. / 60.)
			await physics_frame
		m.hud(g.hud, g.cam)
		expect(h.position.z < begin.z - .5 and h.picture.visible != pov, id + " travel")
		expect(("hit" in g.hud.areas()) != pov and "use" in g.hud.areas(), id + " controls")
		if not pov:
			continue
		expect(is_equal_approx(g.cam.position.y, 1.61), id + " eye level")
		if id == "accounts":
			m.arc.advance(m)
			m.arc.choose(m, 0)
		var before = m.story.saga.fund
		var original = m.roster[3].position
		g.act("orders")
		var saved = m.story.read_slot(0, 11)
		expect(saved.saga.get("invoked", false), id + " invoke")
		g.launch(saved)
		await physics_frame
		g.act("orders")
		expect(m.story.saga == saved.saga and m.hero.subjective, id + " reload once")
		if id == "harbour":
			for i in range(360):
				m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
				await physics_frame
			expect(m.roster[3].position.distance_to(original) > 1.5, "rally resumes")
			g.act("use")
			expect(m.story.saga.get("posts", []).size() == 1, "appoint official")
		elif id == "winter":
			expect(m.story.saga.fund == before + 2, "surety")
		else:
			expect(
				m.story.saga.posts.size() == 1 and m.arc.mandate.lineage() == "octavian", "Augustus"
			)
		for data in [{"posts": [1, 1]}, {"career": {"augustus": -2}}, {"rally": Vector3.INF}]:
			var bad = saved.saga.duplicate(true)
			bad.merge(data, true)
			expect(not Catalog.valid(bad), "invalid " + str(data))
	for place in Catalog.Mandates.EAST + Catalog.Mandates.REPUBLIC + ["ballot", "strait"]:
		var state = m.story.Archive.begin("hist")
		state.place = place
		expect(not Catalog.valid(state), "not historical " + place)
	m.story.saga = m.story.Archive.begin("line")
	m.story.path = m.story.Archive.PATHS.line
	m.Annals.travel(m, "harbour")
	g.act("skip")
	expect(not m.hero.subjective, "line stays third person")
	g.music.silence()
	print("MANDATES ", checks, " FAILED ", errors)
	quit(int(errors > 0))
