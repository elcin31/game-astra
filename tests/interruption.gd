extends SceneTree


# Barrier *after* the unmodified slot writer has installed the transfer record
# and before it can return to Annals.depart. The parent test stops this child.
class Barrier:
	extends "res://game/chronicle.gd"

	func save(slot: int, data: Dictionary) -> bool:
		var ok = super.save(slot, data)
		if ok and slot == 0 and data.get("destination") == "harbour":
			var f = FileAccess.open(
				OS.get_environment("ROMA_TEST_HOME") + "/barrier", FileAccess.WRITE
			)
			f.store_string(str(data.coins))
			f.close()
			for i in range(600):
				OS.delay_msec(100)
		return ok


func _initialize():
	if (
		not OS.get_environment("ROMA_TEST_HOME")
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func run():
	var g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	var m = g.mission
	var args = OS.get_cmdline_user_args()
	var mode = args[0]
	if "write" in args or "prepare" in args:
		g.act("chronicles")
		g.act("new_" + mode)
		g.act("scouts")
		g.act("skip")
		var instrumented = Barrier.new()
		instrumented.restore(m.snapshot(), m.roster)
		m.story = instrumented
		m.story.coins = 40
		m.story.cargo.bag["ensis"] = 1
		m.story.cargo.stock["nileensis"] = 0
		m.story.cargo.gear[6] = 1
		m.story.cargo.changed = true
		m.Annals.travel(m, "nile")
		g.act("skip")
		m.story.saga.flags["court"] = 0
		m.story.saga.step = 4
		m.arc.setup(m)
		m.hero.position = m.objective()
		g.act("pause")
		g.act("save")
		g.act("write1")
		if m.story.read_slot(1, 11).coins != 40:
			quit(3)
			return
		if "prepare" in args:
			var checkpoint = m.checkpoint()
			g.music.silence()
			quit(int(not checkpoint))
			return
		g.act("use")
		quit(4)
		return
	g.act("chronicles")
	g.act("resume_" + mode)
	if "before-commit" in args:
		var old = m.story
		if old.saga.place != "nile" or old.saga.step != 4 or old.coins != 40:
			printerr("FAIL uncommitted file replaced the backup")
			quit(5)
			return
		g.act("use")
	var s = m.story
	var saved = s.read_slot(0, 11)
	var manual = s.read_slot(1, 11)
	var ok = (
		s.saga.mode == mode
		and s.saga.place == "harbour"
		and s.saga.step == 0
		and m.hero.subjective
		and m.hero.office == "caesar"
		and s.saga.flags.get("court") == 0
	)
	ok = (
		ok
		and not saved.has("destination")
		and saved.coins == 42
		and s.coins == 42
		and manual.coins == 40
		and manual.saga.place == "nile"
		and manual.saga.step == 4
	)
	ok = (
		ok
		and s.bandages == manual.bandages + 1
		and s.cargo == manual.cargo
		and s.cargo.gear[6] == 1
		and s.cargo.bag.ensis == 1
	)
	print("AFTER STOP ", mode, " ", args[1], " ", s.saga.place, " ", s.coins, " OK ", ok)
	g.music.silence()
	quit(int(not ok))
