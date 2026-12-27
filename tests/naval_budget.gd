extends "res://tests/run.gd"
# Reload the same operation on each preset. Inspect Godot's generated triangles
# in the real water mesh, not a formula or a synthetic scene's default setting.


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("alt")
	m.story.path = m.story.Archive.PATHS.alt
	m.story.saga.flags["fleet_side"] = 1
	m.Annals.travel(m, "breakout")
	g.act("skip")
	m.arc.advance(m)
	var slot = m.story.read_slot(0, 11)
	var sizes := []
	for index in [1, 2, 3, 4, 0]:
		g.options.profile = index
		g.options.configure(g.world)
		g.launch(slot)
		await physics_frame
		var fleet = m.navy
		var water := 0
		var triangles := 0
		for child in fleet.get_children():
			if child is MeshInstance3D and child.material_override == fleet.sea:
				water += 1
				expect(child.mesh.size.is_equal_approx(Vector2(350, 320)), "sea extent")
				triangles = child.mesh.get_faces().size() / 3
		expect(water == 1 and triangles > 0, "one sea surface")
		expect(not m.crowd.is_visible_in_tree() and fleet.awaiting_pilots(), "still aboard")
		expect(fleet.snapshot() == slot.fleet, "same navigation and mission state")
		var tier: int = g.options.tier("poses")
		if index > 0:
			sizes.append(triangles)
		else:
			expect(triangles == sizes[tier], "automatic geometry matches selected tier")
		print("WATER ", g.options.PRESETS[index], " tier=", tier, " triangles=", triangles)
	expect(sizes[0] * 3 < sizes[1], "reduced Low geometry")
	expect(sizes[1] == sizes[2] and sizes[2] == sizes[3], "shared full geometry")
	g.music.silence()
	print("NAVAL_BUDGET ", checks, " FAILED ", errors)
	quit(int(errors > 0))
