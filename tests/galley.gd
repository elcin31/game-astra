extends "res://tests/run.gd"


# Isolated routes with and without a Perusian supply contract. Exercise
# commodity stock and rowing fatigue through actual missions after delivery.
func trial(mode: String):
	g.launch()
	var m = g.mission
	var s = m.story
	s.path = s.Archive.PATHS[mode]
	s.saga = s.Archive.begin(mode)
	s.saga.flags["miller"] = 0 if mode == "hist" else 1
	s.saga.receipts = {"perusia": 1}
	m.Annals.travel(m, "basin")
	g.act("skip")
	await physics_frame
	g.act("pause")
	g.act("tasks")
	g.act("track_vigilia")
	expect(m.story.cargo.tracking == "vigilia", "journal")
	await walk_to(m.Jobs.location(m.story, "vigilia"), 1.41)
	g.act("use")
	var taken = m.story.read_slot(0, 11)
	expect(taken.cargo.jobs.vigilia == 1, "basket")
	g.launch(taken)
	await physics_frame
	expect(m.hero.get_node_or_null("Dispatch") != null, "cargo restored")
	await walk_to(m.Jobs.location(m.story, "vigilia"), 1.46)
	var coins = m.story.coins
	var path = m.story.path
	if mode == "alt":
		m.story.path = "user://missing-vigilia-directory/failed"
	g.act("use")
	if mode == "alt":
		m.story.path = path
		expect(g.hud.page == "write_error" and m.story.read_slot(0, 11).coins == coins, "rollback")
		g.act("retry_save")
	g.act("use")
	await physics_frame
	var saved = m.story.read_slot(0, 11)
	expect(saved.cargo.jobs.vigilia == 2 and saved.coins == coins + 7, "one reward")
	g.launch(saved)
	await physics_frame
	expect(
		m.arc.mandate.survey.galley.serving.visible and not m.hero.has_node("Dispatch"), "served"
	)
	var bonus = 2 if mode == "hist" else 1
	m.Annals.travel(m, "naulochus")
	g.act("skip")
	m.arc.choose(m, 1)
	g.launch(m.story.read_slot(0, 11))
	expect(m.navy.rations == bonus, "reserve")
	m.navy.rowers = 50.
	for i in range(60):
		m.navy.steer(1. / 60.)
	expect(absf(m.navy.rowers - 55. - bonus) < .001, "recovery")
	var measured = m.navy.rowers
	m.Annals.travel(m, "marble")
	g.act("skip")
	var left = m.Market.left(m.story, "far")
	expect(left == (9 if mode == "hist" else 7), "provision")
	m.story.cargo.stock["marblefar"] = 0
	expect(m.Market.left(m.story, "far") == 0, "no replenish")
	print("SUPPLY ", mode, " stamina=", measured, " stock=", left)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	for mode in ["hist", "alt"]:
		await trial(mode)
	g.music.silence()
	OS.delay_msec(190)
	print("GALLEY ", checks, " FAILED ", errors)
	quit(int(errors > 0))
