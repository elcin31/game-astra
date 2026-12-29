extends "res://tests/run.gd"


# Run each phase in its own process. Seed against the 0.9.5 pack; reopen with
# the published successor via the same chronicle buttons as a returning player.
func run():
	var phase = OS.get_cmdline_user_args()[0]
	var version = ProjectSettings.get_setting("application/config/version")
	if (
		(phase == "seed" and version != "0.9.5")
		or phase not in ["seed", "accept", "resume", "wine"]
	):
		quit(2)
		return
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	var m = g.mission
	for mode in ["hist", "alt"]:
		var other: bool = mode == "alt"
		var source = m.Campaign.new()
		source.path = source.Archive.PATHS[mode]
		g.act("chronicles")
		if phase == "seed":
			if FileAccess.file_exists(source.path + "0"):
				quit(3)
				return
			g.act("new_" + mode)
			g.act("scouts")
			g.act("skip")
			m.Annals.travel(m, "will")
			g.act("skip")
			m.story.coins = 37
			await walk_to(m.objective(), 1.42)
			g.act("use")
			expect(m.story.saga.step == 1, "picked up")
			var position: Vector3 = m.objective()
			if other:
				position.x *= -1.
			await walk_to(position, 1.42)
			expect(m.checkpoint() and m.save(3), "0.9.5 manual and auto")
		else:
			g.act("resume_" + mode)
			await physics_frame
			expect(g.hud.page == "play" and m.hero.subjective, "menu to role " + mode)
			m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
			if phase == "accept":
				expect(m.prompt == "handoff" and m.arc.registry.offering, "resumed near desk")
				g.act("use")
				g.act("use")
				expect(g.hud.page == "cinema", "accepted once")
				g.act("skip")
			else:
				expect(m.arc.task[0] == "talk" and m.prompt != "handoff", "next goal")
		var slot = source.read_slot(0, 11)
		var prev = source.read_slot(3, 11)
		var settled := int(phase != "seed")
		if other and phase == "wine":
			var manual = source.read_slot(2, 11)
			expect(
				(
					manual.saga == slot.saga
					and manual.coins == slot.coins
					and manual.cargo == slot.cargo
				),
				"manual 2"
			)
			print("Manual 2 step=", manual.saga.step, " coins=", manual.coins)
		expect(prev.saga.step == 1 and prev.coins == 39 and not prev.saga.has("receipts"), "legacy")
		expect(
			slot.saga.place == "will" and slot.saga.mode == mode and slot.saga.step == 1 + settled,
			"step"
		)
		expect(slot.cargo == prev.cargo and slot.coins == 39 + settled * 2, "no duplicate")
		expect(
			(
				slot.people == prev.people + int(not other) * settled
				and slot.saga.senate == prev.saga.senate + int(other) * settled
			),
			"benefit"
		)
		expect(
			slot.saga.get("receipts", {}).get("will", -1) == (int(other) if settled else -1),
			"chosen desk"
		)
		print(
			"LETTER ",
			phase,
			" ",
			version,
			" ",
			mode,
			" step=",
			slot.saga.step,
			" coins=",
			slot.coins,
			" people=",
			slot.people,
			" senate=",
			slot.saga.senate,
			" manual=",
			prev.saga.step
		)
		g.act("return_title")
		await process_frame
	g.music.silence()
	print("LETTER ", checks, " FAILED ", errors)
	quit(int(errors > 0))
