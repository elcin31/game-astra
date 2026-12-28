extends "res://tests/run.gd"
const Scenes = preload("res://game/books/hearings.gd").SCENES
const Jobs = preload("res://game/errands.gd")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.launch()
	var m = g.mission
	m.story.path = m.story.Archive.PATHS.hist
	for id in Scenes:
		var baseline
		for fast in [false, true]:
			var mode := "alt" if id == "capitol" else "hist"
			m.story.saga = m.story.Archive.begin(mode)
			m.story.path = m.story.Archive.PATHS[mode]
			if id == "capitol":
				m.story.saga.flags["ford"] = 0
			g.options.english = fast
			var money = m.story.coins
			m.Annals.travel(m, id)
			var shot = g.director
			var session = shot.session
			if not session:
				printerr("FAIL hearing ", id, " HUD ", g.hud.page, " ", m.story.saga)
				quit(1)
				return
			expect(g.hud.page == "cinema" and session != null, id + " stage")
			var camera = shot.saved
			var lens = shot.original_fov
			for i in range(4):
				expect(shot.caption.text == Scenes[id][i][int(fast)], id + " caption " + str(i))
				if fast and i == 1:
					g.act("skip")
					break
				var previous = g.cam.position
				shot.tick(g, 2.)
				expect(g.cam.position.distance_to(previous) > .025, id + " tracking")
				shot.tick(g, 2.701)
			shot.tick(g, 1.)
			shot.finish(g)
			expect(g.hud.page == "play" and m.story.coins == money, id + " return")
			expect(
				g.cam.transform.is_equal_approx(camera) and is_equal_approx(g.cam.fov, lens),
				id + " restore camera"
			)
			for i in range(3):
				expect(
					m.roster[3 + i].transform.is_equal_approx(session.snapshot[i][0]),
					id + " restore actor"
				)
			expect(m.story.saga.seen == [id] and m.story.saga.step == 0, id + " seen once")
			var data = m.story.read_slot(0, 11)
			expect(data.saga == m.story.saga, id + " checkpoint")
			if fast:
				expect(baseline == data.saga, id + " skip parity")
			else:
				baseline = data.saga
			await physics_frame
		print("SCENE ", id, " complete and skipped")
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	for key in Jobs.LOCAL:
		var place = Jobs.LOCAL[key][0]
		m.Annals.travel(m, place)
		g.act("skip")
		await physics_frame
		g.act("pause")
		g.act("tasks")
		expect(g.hud.page == "tasks" and key in Jobs.available(m.story), key + " list")
		g.act("track_" + key)
		var before = m.story.saga.step
		await walk_to(Jobs.location(m.story, key), 1.6)
		g.act("use")
		expect(m.story.cargo.jobs.get(key) == 1, key + " accept")
		var slot = m.story.read_slot(0, 11)
		expect(slot.cargo.jobs.get(key) == 1, key + " autosave")
		g.launch(slot)
		await physics_frame
		var cost = Jobs.LOCAL[key][1]
		await walk_to(Jobs.location(m.story, key), 1.7)
		var price = m.story.coins
		if cost in ["far", "linum", "acetum"]:
			g.act("use")
			expect(
				m.story.coins == price and m.story.cargo.jobs.get(key) == 1, key + " missing goods"
			)
			m.story.cargo.bag[cost] = 1
		g.act("use")
		expect(m.story.coins == price + 7 and m.story.cargo.jobs.get(key) == 2, key + " pay once")
		expect(m.story.saga.step == before and not Jobs.step(m, key), key + " main quest")
		expect(m.story.read_slot(0, 11).cargo.jobs.get(key) == 2, key + " done checkpoint")
		print("LOCAL ", key, " ", m.hero.position)
	m.Annals.travel(m, "signals")
	g.act("skip")
	await physics_frame
	for i in [0, 2, 0, 1, 2]:
		await walk_to(m.arc.work.SITES[i], 1.41)
		g.act("use")
		for t in range(80):
			await physics_frame
			m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
		if i == 2 and m.story.saga.step == 0:
			expect(
				m.story.saga.get("signals") == 0 and m.story.saga.mistakes == 1, "wrong order reset"
			)
		if m.story.saga.step == 0:
			var slot = m.story.read_slot(0, 11)
			expect(slot.saga == m.story.saga, "beacons saved")
			g.launch(slot)
	expect(m.story.saga.step == 1 and m.story.saga.mistakes == 1, "recovered")
	g.music.silence()
	print("TABLEAUX ", checks, " FAILED ", errors)
	quit(int(errors > 0))
