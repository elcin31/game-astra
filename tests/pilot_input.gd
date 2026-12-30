extends "res://tests/civic_input.gd"


# Drive the actual touch dispatcher and scene physics, including two fingers
# steering at once and repeated taps while the tackle is still running.
func sound_channel(side: int, px: Vector2i):
	root.size = px
	g.options.english = side == 1
	g.options.southpaw = side == 1
	g.options.size = 1.16 if side else .8
	g.launch()
	var m = g.mission
	var mode: String = ["hist", "alt"][side]
	m.story.saga = m.story.Archive.begin(mode)
	m.story.path = m.story.Archive.PATHS[mode]
	m.Annals.travel(m, "basin")
	g.act("skip")
	await process_frame
	await process_frame
	expect(await approach(), "stick to winch")
	tap("use")
	for tick in range(110):
		await physics_frame
		if m.arc.task[0] == "sound":
			break
	await process_frame
	expect(m.arc.task[0] == "sound", "operate winch")
	tap("orders")
	await process_frame
	expect(m.arc.state.invoked, "extra hands")
	var survey = m.arc.mandate.survey
	var readings = []
	for i in [0, 1, 2] if side == 0 else [2, 0, 1]:
		expect(await approach(survey.MARKS[i]), "stick to rig")
		await process_frame
		await process_frame
		expect(m.prompt == "measure" and m.objective() == survey.MARKS[i], "selected rig")
		tap("use")
		for tick in range(220):
			await physics_frame
			if tick == 6:
				expect(survey.running == i, "visible line")
				tap("use")
			if tick > 6 and survey.running < 0:
				break
		readings.append(i)
		var data = m.story.read_slot(0, 11)
		expect(data.saga.get("soundings", []) == readings, "each reading saved once")
		await process_frame
	expect(m.arc.task[0] == "talk", "finished all three stations")
	var coins = m.story.coins
	g.act("return_title")
	await process_frame
	g.act("chronicles")
	g.act("resume_" + mode)
	await physics_frame
	expect(m.arc.task[0] == "talk" and m.story.saga.soundings == readings, "menu resume")
	expect(m.story.coins == coins and m.arc.state.invoked and m.hero.subjective, "resume state")
	print("LEAD_TOUCH ", px, " ", mode, " ", readings, " errors=", errors)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	g.options.profile = 1
	g.options.configure(g.world)
	for side in [0, 1]:
		for px in [Vector2i(1280, 720), Vector2i(960, 540), Vector2i(1600, 720)]:
			await sound_channel(side, px)
			if errors:
				break
	g.music.silence()
	print("LEAD_TOUCH ", checks, " FAILED ", errors)
	quit(int(errors > 0))
