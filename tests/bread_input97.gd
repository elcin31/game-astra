extends "res://tests/civic_input.gd"


# Exercise the running scene with stick, look and use. Drive the second path
# across the yard, away from the destination that is closest at pickup.
func delivery(side: int, px: Vector2i):
	root.size = px
	g.options.english = side == 1
	g.options.southpaw = side == 1
	g.options.size = 1.16 if side else .8
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	m.Annals.travel(m, "perusia")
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
	expect(
		m.arc.goal(m, side == 1).contains(registry.BENEFIT.perusia[side][side]), "benefit in HUD"
	)
	var old = m.story.coins
	tap("use")
	await process_frame
	await process_frame
	expect(m.arc.task[0] == "escort" and not m.hero.motion.carried, "hands free after tap")
	expect(m.story.coins == old + 2 and m.story.saga.receipts.perusia == side, "only chosen stall")
	var auto = m.story.read_slot(0, 11)
	g.act("return_title")
	await process_frame
	g.act("chronicles")
	g.act("resume_hist")
	await physics_frame
	expect(g.hud.page == "play" and m.story.saga.receipts.perusia == side, "menu resume")
	expect(
		m.story.cargo == auto.cargo and m.story.coins == old + 2 and m.arc.task[0] == "escort",
		"after return"
	)
	print("RATIONS_TOUCH ", px, " ", registry.LABELS.perusia[side][side], " errors=", errors)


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
	print("RATIONS_TOUCH ", checks, " FAILED ", errors)
	quit(int(errors > 0))
