extends "res://tests/run.gd"
const Orders = preload("res://game/command.gd")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.launch()
	var m = g.mission
	m.story.path = m.story.Archive.PATHS.hist
	m.story.saga = m.story.Archive.begin("hist")
	var effects = []
	for id in ["nile", "tarsus", "pact", "actium", "marble", "accession", "rhine"]:
		m.story.bandages = 0
		m.story.people = 2
		m.Annals.travel(m, id)
		g.act("skip")
		await physics_frame
		if id == "actium":
			m.arc.advance(m)
			m.navy.rowers = 37.
		var leader = m.arc.place[3]
		effects.append(leader)
		var fund = m.story.saga.fund
		expect(Orders.eligible(m), leader + " enabled")
		g.act("pause")
		g.act("company")
		g.act("issue_commander")
		expect(g.hud.page == "company" and m.story.saga.get("issued", false), leader + " issued")
		var slot = m.story.read_slot(0, 11)
		expect(not slot.is_empty() and slot.saga.issued, leader + " checkpoint")
		if slot.is_empty():
			continue
		g.launch(slot)
		await physics_frame
		var copy = m.story.saga.duplicate(true)
		Orders.issue(m)
		expect(not Orders.eligible(m) and m.story.saga == copy, leader + " locked after reload")
		match leader:
			"caesar":
				expect(m.ai.order == 5 and m.story.pila >= 4, "reserve")
			"antony":
				expect(m.story.saga.ration == 1 and m.friends[1].perks[6] == 1, "rations")
			"octavian":
				expect(m.story.people == 1 and m.story.saga.fund == fund + 2, "loan")
			"agrippa":
				expect(m.navy.reserve and m.navy.rowers == 100., "shift")
			"augustus":
				expect(m.story.bandages == 3 and m.story.saga.fund == fund - 1, "surgeons")
			"tiberius":
				expect(m.story.saga.fund == fund + 1, "funds")
			"germanicus":
				expect(m.ai.order == 3 and m.story.bandages == 2, "screen")
	expect(
		(
			effects.size() == Orders.ORDERS.size()
			and Orders.ORDERS.keys().all(func(k): return k in effects)
		),
		"all commanders"
	)
	g.music.silence()
	print("COMMAND ", effects, " ", checks, " FAILED ", errors)
	quit(int(errors > 0))
