extends SceneTree
# Test fixture only. Launch the PREVIOUS export with -- seed. Copy its test
# files into an isolated native profile. "inspect" only reads user://.
const Storage = preload("res://game/chronicle.gd")


func _initialize():
	if (
		not OS.get_environment("ROMA_TEST_HOME")
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func run():
	var reader = Storage.new()
	reader.path = reader.Archive.PATHS.hist
	var version = ProjectSettings.get_setting("application/config/version")
	if OS.get_cmdline_user_args() == PackedStringArray(["seed"]):
		if version != "0.9.4" or FileAccess.file_exists(reader.path + "0"):
			quit(3)
			return
		var g = preload("res://game/main.tscn").instantiate()
		root.add_child(g)
		await process_frame
		g.set_process(false)
		g.set_physics_process(false)
		g.act("chronicles")
		g.act("new_hist")
		g.act("scouts")
		g.act("skip")
		var m = g.mission
		m.Annals.travel(m, "will")
		g.act("skip")
		m.hero.position = m.objective() + Vector3(0, 0, 1.77)
		m.hero.rotation.y = 0.
		m.story.coins = 37
		if not m.checkpoint() or not m.save(3):
			quit(4)
			return
		g.music.silence()
	var failed = false
	for i in [0, 3]:
		var data = reader.read_slot(i, 11)
		if not data or data.saga.place != "will":
			printerr("FAIL slot ", i)
			quit(5)
			return
		print(
			"EXE ",
			version,
			" slot ",
			i,
			" ",
			data.saga.mode,
			" ",
			data.saga.place,
			" step ",
			data.saga.step,
			" coins ",
			data.coins,
			" treasury ",
			data.saga.fund,
			" invoked ",
			data.saga.get("invoked", false)
		)
		if i == 3 or version == "0.9.4":
			failed = (
				failed
				or data.saga.step != 0
				or data.coins != 37
				or data.saga.fund != 6
				or data.saga.get("invoked", false)
			)
		else:
			failed = (
				failed
				or data.saga.step != 1
				or data.coins != 39
				or data.saga.fund != 8
				or not data.saga.get("invoked", false)
			)
	quit(int(failed))
