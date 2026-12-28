extends "res://tests/run.gd"
# Isolated cause/effect tests. Full routes with continuous movement are in tour.gd.
const Mandate = preload("res://game/mandate.gd")
const Fleet = preload("res://game/naval.gd")


func visit(id: String):
	var m = g.mission
	m.Annals.travel(m, id)
	g.act("skip")
	await physics_frame
	expect(g.hud.page == "play" and m.story.saga.place == id, "visit " + id)
	var s = m.story.read_slot(0, 11)
	expect(not s.is_empty(), "slot " + id)
	g.launch(s)
	await physics_frame
	expect(m.story.saga == s.saga, "load " + id)


func economy():
	var m = g.mission
	var s = m.story
	for answer in [0, 1]:
		s.saga = s.Archive.begin("hist")
		s.saga.flags["miller"] = answer
		var balance = s.saga.fund
		await visit("brundisium")
		expect(s.saga.fund == balance + 1 - answer, "grain bond")
		expect(m.Market.left(m.story, "far") == 6 - 3 * answer, "imports " + str(answer))
		m.story.cargo.jobs["bond"] = 2
		expect(m.Market.left(m.story, "far") == 9, "mill")
		m.story.cargo.jobs.erase("bond")
		var price = m.Market.price(m.story, "linum")
		m.story.saga.flags["berth"] = 0
		expect(m.Market.price(m.story, "linum") == price + 1, "sailcloth price")
		m.story.cargo.jobs["freight"] = 2
		await visit("naulochus")
		m.arc.choose(m, 1)
		expect(m.navy != null and m.navy.reserve and not m.navy.relief, "crew earns reserve")
		var slot = m.story.read_slot(0, 11)
		g.launch(slot)
		expect(m.navy.reserve and m.story.cargo.jobs.freight == 2, "crew save")
		s = m.story
		s.cargo.jobs.erase("freight")


func careers():
	var m = g.mission
	for id in Mandate.ROLES:
		var s = m.story
		s.saga = s.Archive.begin("alt")
		s.path = s.Archive.PATHS.alt
		if id == "capitol":
			s.saga.flags["ford"] = 0
		if id == "truce":
			s.saga.flags["rescue"] = 0
		if id == "consuls":
			s.saga.flags["restore"] = 1
		s.saga.career = {"caesar": 2, "octavian": 7, "antony": 4, "agrippa": 3, "pompey": 1}
		await visit(id)
		var a = m.arc
		expect(m.hero.subjective and a.mandate.role == Mandate.ROLES[id], id + " perspective")
		expect(a.mandate.rank(a.state) == s.saga.career[a.mandate.lineage()], id + " rank")
		for left in [false, true]:
			g.options.southpaw = left
			for factor in [.8, 1., 1.16]:
				g.options.size = factor
				m.hud(g.hud, g.cam)
				var areas = g.hud.controls()
				expect("move" in areas and "use" in areas and "hit" not in areas, id + " hand")
				expect(("orders" in areas) == a.mandate.available(a), id + " ability")
				for key in areas:
					var p: Vector3 = areas[key]
					for other in areas:
						if str(other) <= str(key):
							continue
						var q: Vector3 = areas[other]
						expect(
							Vector2(p.x, p.y).distance_to(Vector2(q.x, q.y)) >= p.z + q.z,
							id + " " + key + " " + other
						)
		expect(not m.hero.picture.visible, "no avatar " + id)


func strait():
	var m = g.mission
	m.story.saga = m.story.Archive.begin("alt")
	m.story.path = m.story.Archive.PATHS.alt
	m.story.saga.flags["fleet_side"] = 1
	await visit("breakout")
	m.arc.advance(m)
	expect(not m.crowd.is_visible_in_tree() and not m.crowd.residents.is_empty(), "no cast at sea")
	var f = m.navy
	f.lead.position = f.tender.position + Vector3.LEFT * 5.
	f.speed = 3.
	f.assist(2.)
	expect(f.rescue_time == 0., "too fast")
	f.speed = 0.
	f.assist(.4)
	expect(m.save(1), "moored")
	g.launch(m.story.read_slot(1, 11))
	f = m.navy
	expect(is_equal_approx(f.rescue_time, .4), "partial progress")
	f.lead.position.z += 11.
	f.assist(.1)
	expect(f.rescue_time == 0., "line breaks")
	f.lead.position.z -= 11.
	f.assist(1.1)
	expect(not f.awaiting_pilots() and not f.tender.visible, "rescue complete")
	var state = f.snapshot()
	for invalid in [NAN, -.01, 1.01, 1, "1"]:
		state.pilots = invalid
		expect(not Fleet.valid(state), "reject " + str(invalid))
	var resume = m.story.read_slot(0, 11)
	expect(resume.fleet.pilots == 1., "auto rescue")
	g.launch(resume)
	expect(not m.navy.awaiting_pilots(), "permanent rescue")
	expect(not m.crowd.is_visible_in_tree(), "crew hidden after loading")
	m.arc.advance(m)
	await physics_frame
	expect(m.navy == null and m.crowd.is_visible_in_tree(), "restore crowd on shore")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 1
	g.options.configure(g.world)
	g.launch()
	g.mission.story.path = g.mission.story.Archive.PATHS.hist
	await economy()
	await careers()
	await strait()
	g.music.silence()
	print("CONSEQUENCES ", checks, " FAILED ", errors)
	quit(int(errors > 0))
