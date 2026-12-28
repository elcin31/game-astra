extends "res://tests/run.gd"


# Called in a NEW Godot process after a continuous tour. Restore each captured
# checkpoint via the same main-menu choice players use, with no simulation ticks.
func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	var m = g.mission
	var mode = "alt" if "alt" in OS.get_cmdline_user_args() else "hist"
	var storage = m.Campaign.new()
	storage.path = storage.Archive.PATHS[mode]
	var n = 0
	var final = storage.read_slot(0, 11)
	expect(final.saga.get("done", false), "completed tour on disk")
	var slots = []
	for i in [1, 2, 3]:
		slots.append(storage.read_slot(i, 11))
	var result = {
		4: "end",
		8: "finale",
		12: "victory",
		14: "escaped",
		18: "settled",
		21: "withdraw",
		24: "chapter"
	}
	for stage in result:
		var record = storage.read_slot(400 + stage, 11)
		expect(record and storage.save(0, record), "I stage " + str(stage))
		g.act("chronicles")
		g.act("resume_" + mode)
		expect(
			(
				g.hud.page == result[stage]
				and m.story.coins == record.coins
				and m.story.cargo == record.cargo
				and m.story.fleet == record.fleet
			),
			"result " + str(stage)
		)
		g.act("return_title")
		await process_frame
	for j in range(500):
		var source = storage.read_slot(500 + j, 11)
		if not source or source.saga.get("done", false):
			break
		var place = source.saga.place + " " + str(source.saga.step)
		expect(storage.save(0, source), "stage " + place)
		g.act("chronicles")
		g.act("resume_" + mode)
		var resumed = m.snapshot()
		for k in [
			"saga",
			"stage",
			"coins",
			"people",
			"loyalty",
			"bandages",
			"pila",
			"treasury",
			"decree",
			"service",
			"cargo",
			"fleet",
			"order"
		]:
			expect(source[k] == resumed[k], k + " " + place)
		expect(
			m.hero.position.is_equal_approx(source.army[0][0]) and m.hero.hp == source.army[0][2],
			"spawn " + place
		)
		expect(m.hero.subjective == (source.saga.place in m.arc.mandate.ROLES), "role " + place)
		expect(g.hud.page == "play", "play " + place)
		n += 1
		g.act("return_title")
		await process_frame
	expect(n > 0 and storage.save(0, final), "restore ending")
	g.act("resume_" + mode)
	expect(g.hud.page == "laurels", "ending")
	for i in [1, 2, 3]:
		expect(storage.read_slot(i, 11) == slots[i - 1], "manual slot " + str(i))
	print("REENTRY ", mode, " ", n, " steps ", checks, " FAILED ", errors)
	g.music.silence()
	quit(int(errors > 0))
