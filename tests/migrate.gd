extends SceneTree
# Read legacy slots in place, write the new schema under an isolated prefix.
var checked := 0
var failed := 0


func _initialize():
	if (
		not OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func verify(ok: bool, id: String):
	checked += 1
	if not ok:
		failed += 1
		printerr("FAIL ", id)


func run():
	var g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	var m = g.mission
	var schema = 5 if "5" in OS.get_cmdline_user_args() else 4
	var prior = m.Campaign.new()
	for mode in ["line", "hist", "alt"]:
		prior.path = prior.Archive.PATHS[mode]
		var slots = (
			[1] if mode == "line" else [0, 1, 2, 3, 97, 102, 103, 104, 105, 106, 107, 108, 109, 110]
		)
		for slot in slots:
			var id = mode + " " + str(slot)
			var original = prior.read_slot(slot, 11)
			verify(original.get("version") == schema, "old slot " + id)
			if not original:
				continue
			g.launch(original)
			await physics_frame
			verify(m.story.path == prior.path, "campaign " + id)
			if slot == 2:
				verify(m.navy != null and m.navy.hull == original.fleet.hull, "fleet " + id)
			if mode == "line":
				verify(
					m.story.service.name == "Гай" and m.story.service.gear[6] == 2, "custom soldier"
				)
			if slot == 0:
				verify(g.hud.page == "laurels", "completed " + id)
			m.story.path = "user://conversion_" + mode + "_"
			verify(m.save(slot), "write " + id)
			var saved = m.story.read_slot(slot, 11)
			verify(saved.get("version") == m.Campaign.VERSION, "new schema " + id)
			for k in [
				"service",
				"cargo",
				"stage",
				"coins",
				"people",
				"loyalty",
				"decree",
				"pila",
				"treasury"
			]:
				verify(saved.get(k) == original.get(k), id + " " + k)
			for k in ["flags", "place", "step", "mode", "done", "fund", "seen"]:
				verify(saved.get("saga", {}).get(k) == original.saga.get(k), id + " " + k)
			if saved:
				g.launch(saved)
				verify(m.story.path == prior.path, "restore " + id)
	g.music.silence()
	print("UPGRADE ", "0.9.1 " if schema == 4 else "0.9.2 ", checked, " FAILED ", failed)
	quit(int(failed > 0))
