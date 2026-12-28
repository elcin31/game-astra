extends "res://tests/run.gd"


# Inject actual write/open and backup-rotation failures inside a disposable Godot home.
func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	var m = g.mission
	for mode in ["hist", "alt"]:
		g.act("chronicles")
		g.act("new_" + mode)
		if g.hud.page == "overwrite":
			g.act("begin_chronicle")
		g.act("scouts")
		g.act("skip")
		var s = m.story
		var file = ProjectSettings.globalize_path(s.path + "0")
		var before = s.read_slot(0, 11)
		expect(DirAccess.make_dir_absolute(file + ".new") == OK, "inject open failure")
		s.stage = 3
		s.complete()
		var balance = s.coins
		expect(not m.checkpoint(), "blocked")
		g.page("end")
		g.act("onward")
		expect(g.hud.page == "write_error" and s.stage == 4, "freeze progression")
		expect(s.read_slot(0, 11) == before and not m.save(1), "primary intact")
		g.act("retry_save")
		expect(m.unsaved.coins == balance, "preserve exact snapshot")
		DirAccess.remove_absolute(file + ".new")
		g.act("retry_save")
		expect(g.hud.page == "end" and m.story.coins == balance, "retry result")
		g.act("save")
		g.act("write1")
		expect(g.hud.page == "end" and m.story.read_slot(1, 11).stage == 4, "result manual")
		g.act("leave")
		g.act("chronicles")
		g.act("slots_" + mode)
		g.act("load1")
		expect(g.hud.page == "end" and m.story.saga.mode == mode, "main menu manual")
		var old = m.story.read_slot(1, 11)
		expect(DirAccess.make_dir_absolute(file + ".new") == OK, "inject rollback")
		m.story.coins += 9
		m.checkpoint()
		g.act("rollback")
		expect(m.story.coins == balance and g.hud.page == "end", "rollback")
		DirAccess.remove_absolute(file + ".new")
		m.Annals.travel(m, "nile")
		expect(g.hud.page == "cinema", "arrival")
		g.act("result_save")
		g.act("write2")
		expect(
			g.hud.page == "play" and m.story.read_slot(2, 11).saga.place == "nile", "arrival manual"
		)
		g.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
		g.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
		expect(g.hud.page == "pause", "background")
		g.act("leave")
		g.act("resume_" + mode)
		expect(m.story.saga.place == "nile" and m.story.coins == balance, "resume")
		expect(m.story.read_slot(1, 11) == old, "manual protected")
		var tmp = ProjectSettings.globalize_path(m.story.path + "3")
		expect(m.save(3), "save three")
		var copy = m.story.read_slot(3, 11)
		expect(DirAccess.make_dir_absolute(tmp + ".bak") == OK, "inject rotation error")
		m.story.coins += 1
		expect(not m.save(3) and copy == m.story.read_slot(3, 11), "rotation preserved")
		DirAccess.remove_absolute(tmp + ".bak")
		expect(m.save(3), "retry rotation")
		var f = FileAccess.open(tmp, FileAccess.WRITE)
		f.store_string("incomplete")
		f.close()
		expect(m.story.read_slot(3, 11) == copy, "backup recovery")
		g.act("return_title")
	print("RECEIPTS ", checks, " FAILED ", errors)
	g.music.silence()
	quit(int(errors > 0))
