extends "res://tests/civic_input.gd"


# Exercise the running scene with stick, look and use. Drive the second path
# across the aisle, away from the destination that is closest at pickup.
func delivery(side: int, px: Vector2i):
	root.size = px
	g.options.english = side == 1
	g.options.southpaw = side == 1
	g.options.size = 1.16 if side else .8
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	m.Annals.travel(m, "will")
	g.act("skip")
	await process_frame
	await process_frame
	expect(await approach(), "approach pickup")
	tap("use")
	await process_frame
	await process_frame
	var registry = m.arc.registry
	expect(registry.offering and not "hit" in g.hud.controls(), "civic buttons")
	var goal: Vector3 = registry.points[side]
	expect(await approach(goal), "approach counter")
	await process_frame
	await process_frame
	expect(m.prompt == "handoff" and registry.nearest(m) == side, "correct desk")
	expect(m.arc.goal(m, side == 1).contains(registry.BENEFIT.will[side][side]), "benefit in HUD")
	tap("use")
	expect(g.hud.page == "cinema" and g.director.key == "recital", "reading")
	var take = g.director.session
	for beat in range(4):
		for _frame in range(4):
			await process_frame
		var text: Array = take.COMMON[beat] if beat < 2 else take.ANSWERS[side][beat - 2]
		expect(
			g.director.caption.text == text[side],
			"localized film beat " + str(beat) + " at " + str(take.elapsed)
		)
		var area = Rect2(Vector2.ZERO, g.hud.size)
		for child in g.hud.panel.get_children():
			if child is Button or child is Label:
				expect(area.encloses(child.get_global_rect()), "visible " + child.text)
		if beat < 3:
			g.director.tick(g, (beat + 1.1) * take.BEAT - take.elapsed)
	g.act("skip")
	await process_frame
	expect(g.hud.page == "play" and m.story.saga.receipts.will == side, "no replay")
	print(
		"TOUCH ",
		px,
		" ",
		registry.LABELS.will[side][side],
		" step=",
		m.story.saga.step,
		" errors=",
		errors
	)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	g.options.profile = 1
	g.options.configure(g.world)
	for side in [0, 1]:
		for px in [Vector2i(1280, 720), Vector2i(960, 540), Vector2i(1600, 720)]:
			await delivery(side, px)
			if errors:
				break
	g.music.silence()
	print("DELIVERY_TOUCH ", checks, " FAILED ", errors)
	quit(int(errors > 0))
