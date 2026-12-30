extends "res://tests/run.gd"

# Run old and new builds in separate processes. Check both saved position and
# station identities even though the harbour and the rig coordinates changed.
const OLD = [Vector3(-4, 0, 1), Vector3(4, 0, -6), Vector3(-3, 0, -13)]


func step(m):
	await physics_frame
	m.simulate(1. / 60., Vector3.ZERO, false, g.cam)


func run():
	var phase = OS.get_cmdline_user_args()[0]
	var version = ProjectSettings.get_setting("application/config/version")
	if phase not in ["seed", "accept", "resume"] or (phase == "seed") != (version == "0.9.7"):
		quit(2)
		return
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	var m = g.mission
	for mode in ["hist", "alt"]:
		var side = int(mode == "alt")
		var slot = m.Campaign.new()
		slot.path = slot.Archive.PATHS[mode]
		g.act("chronicles")
		if phase == "seed":
			if FileAccess.file_exists(slot.path + "0"):
				quit(3)
				return
			g.act("new_" + mode)
			g.act("scouts")
			g.act("skip")
			m.Annals.travel(m, "basin")
			g.act("skip")
			m.story.coins = 37
			await walk_to(m.objective(), 1.42)
			g.act("use")
			for i in range(90):
				await step(m)
				if m.arc.task[0] == "sound":
					break
			for i in [1, 2] if side else [0]:
				await walk_to(OLD[i], 1.42)
				g.act("use")
			expect(m.story.saga.step == 1 and m.checkpoint() and m.save(3), "old harbour")
		else:
			var before = slot.read_slot(0, 11)
			g.act("resume_" + mode)
			await physics_frame
			expect(g.hud.page == "play" and m.arc.state.place == "basin", "main menu")
			expect(m.arc.mandate.role == "agrippa" and m.hero.subjective, "role")
			expect(m.hero.position.is_equal_approx(before.army[0][0]), "saved position")
			expect(m.arc.state.soundings == before.saga.soundings, "same readings")
			if phase == "accept":
				for k in range(2 - side):
					await walk_to(m.objective(), 1.42)
					g.act("use")
					g.act("use")
					for i in range(190):
						await step(m)
						if m.arc.mandate.survey.running < 0:
							break
					expect(m.arc.state.soundings.size() == k + 2 + side, "one new reading")
		var old = slot.read_slot(3, 11)
		var fresh = slot.read_slot(0, 11)
		expect(old.saga.step == 1 and old.coins == 39, "manual 3")
		expect(old.saga.soundings == ([1, 2] if side else [0]), "legacy ids")
		expect(fresh.saga.mode == mode and fresh.saga.place == "basin", "mode")
		var credit = int(phase != "seed")
		expect(fresh.coins == 39 + 2 * credit and old.cargo == fresh.cargo, "once")
		expect(fresh.saga.step == 1 + credit, "one transition")
		if credit:
			var sorted = fresh.saga.soundings.duplicate()
			sorted.sort()
			expect(sorted == [0, 1, 2], "no duplicates or omissions")
		print(
			"SOUNDING ",
			phase,
			" ",
			version,
			" ",
			mode,
			" step=",
			fresh.saga.step,
			" coins=",
			fresh.coins,
			" saved=",
			fresh.saga.soundings,
			" old=",
			old.saga.soundings
		)
		g.act("return_title")
		await process_frame
	g.music.silence()
	print("SOUNDING ", checks, " FAILED ", errors)
	quit(int(errors > 0))
