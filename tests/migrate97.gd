extends "res://tests/run.gd"


# Keep slot 3 from 0.9.6 intact. Close the process twice. The second launch
# must consume the basket once. The third must restore only the escort.
func run():
	var phase = OS.get_cmdline_user_args()[0]
	var version = ProjectSettings.get_setting("application/config/version")
	if phase not in ["seed", "accept", "resume"] or (phase == "seed") != (version == "0.9.6"):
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
			m.Annals.travel(m, "perusia")
			g.act("skip")
			m.story.coins = 37
			await walk_to(m.objective(), 1.42)
			g.act("use")
			var location: Vector3 = m.objective()
			if side:
				location.x *= -1.
			await walk_to(location, 1.42)
			expect(m.story.saga.step == 1 and m.checkpoint() and m.save(3), "save old basket")
		else:
			g.act("resume_" + mode)
			await physics_frame
			expect(g.hud.page == "play" and m.arc.state.place == "perusia", "main menu")
			m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
			if phase == "accept":
				expect(
					m.prompt == "handoff" and m.hero.motion.carried and m.arc.registry.offering,
					"legacy basket"
				)
				g.act("use")
				g.act("use")
				expect(g.hud.page == "play", "no modal")
			expect(m.arc.task[0] == "escort" and not m.hero.motion.carried, "released")
			expect(m.objective().x == (-4 if side == 0 else 4), "route")
		var old = slot.read_slot(3, 11)
		var fresh = slot.read_slot(0, 11)
		expect(old.saga.step == 1 and old.coins == 39 and not old.saga.has("receipts"), "manual 3")
		expect(fresh.saga.mode == mode and fresh.saga.place == "perusia", "mode")
		var credit = int(phase != "seed")
		expect(fresh.coins == 39 + 2 * credit and old.cargo == fresh.cargo, "once")
		expect(
			(
				fresh.saga.step == 1 + credit
				and fresh.saga.get("receipts", {}).get("perusia", -1) == (side if credit else -1)
			),
			"receipt"
		)
		expect(
			(
				fresh.people == old.people + credit * (1 - side)
				and fresh.saga.trust == old.saga.trust + credit * side
			),
			"effects"
		)
		print(
			"BASKET ",
			phase,
			" ",
			version,
			" ",
			mode,
			" step=",
			fresh.saga.step,
			" coins=",
			fresh.coins,
			" manual=",
			old.saga.step
		)
		g.act("return_title")
		await process_frame
	g.music.silence()
	print("BASKET ", checks, " FAILED ", errors)
	quit(int(errors > 0))
