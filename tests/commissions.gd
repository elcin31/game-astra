extends "res://tests/run.gd"

# Per-zone fixtures isolate optional missions from the through-campaign test.
const Jobs = preload("res://game/errands.gd")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var m = g.mission
	for id in Jobs.ROWS:
		if id in Jobs.LOCAL:
			continue
		var s = m.Campaign.new()
		s.stage = Jobs.ROWS[id][0][0]
		s.escort = true
		g.launch({"stage": s.stage, "session": s, "new_map": true})
		await physics_frame
		g.page("pause")
		g.act("tasks")
		g.act("track_" + id)
		expect(s.cargo.tracking == id, "tracking " + id)
		await walk_to(Jobs.location(s, id), 1.53)
		g.act("use")
		expect(s.cargo.jobs.get(id) == 1, "accept " + id)
		expect(m.save(3), "save " + id)
		g.act("load3")
		await physics_frame
		s = m.story
		expect(s.cargo.tracking == id and s.cargo.jobs.get(id) == 1, "restore " + id)
		match id:
			"letter":
				await walk_to(Vector3(0, 0, 4))
			"bread":
				await walk_to(m.trader(6).position, 1.3)
				g.act("use")
				expect(g.hud.page == "goods" and g.quarter.shop == 2, "food vendor")
				g.act("purchase")
				expect(s.cargo.bag.get("far") == 1, "spelt bought")
				g.act("play")
			"ledger":
				await walk_to(Vector3(3.2, 0, -6.8))
			"petitioners":
				await walk_to(Vector3(0., 0., 7.))
			"pila":
				g.act("o2")
				await walk_to(Vector3(.5, 0, -11))
				await walk_to(Vector3(.8, 0, -16))
		var coins = s.coins
		await walk_to(Jobs.location(s, id), 1.84)
		g.act("use")
		expect(s.cargo.jobs.get(id) == 2 and s.cargo.tracking == "", "deliver " + id)
		expect(s.coins == coins + Jobs.ROWS[id][3], "reward " + id)
		if id == "bread":
			expect(s.cargo.bag.get("far") == 0, "spelt consumed")
		expect(m.story.read_slot(0, 11).cargo.jobs[id] == 2, "completion checkpoint " + id)
		expect(not Jobs.step(m, id), "prevent duplicate " + id)
		print("COMMISSION ", id, " complete at ", m.hero.position)
	g.music.silence()
	OS.delay_msec(150)
	for i in range(8):
		await process_frame
	print("COMMISSIONS ", checks, " FAILED ", errors)
	quit(int(errors > 0))
