extends "res://tests/civic_input.gd"


# Cold-start a real save from the previous release. Click through visible menu
# controls in viewport space. Gameplay uses the same finger inputs as civic_input.
func settle():
	for i in range(5):
		await process_frame


func click(label: String):
	await settle()
	var b = null
	if g.hud.panel:
		for node in g.hud.panel.get_children():
			if node is Button and not node.disabled and node.text.contains(label):
				b = node
				break
	if not b:
		printerr("FAIL: missing ", label, " on ", g.hud.page)
		quit(1)
		await process_frame
		return
	var box: Rect2 = b.get_global_rect()
	expect(g.hud.get_global_rect().encloses(box), "visible " + label)
	var at := box.get_center()
	print("CLICK ", g.hud.page, " ", b.text, " ", at)
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	root.push_input(motion, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await settle()


func run():
	var phase = OS.get_cmdline_user_args()[0]
	var state = ["take", "serve", "check"].find(phase)
	if state < 0:
		quit(2)
		return
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	var m = g.mission
	for side in [0, 1]:
		var mode = ["hist", "alt"][side]
		root.size = [Vector2i(960, 540), Vector2i(1600, 720)][side]
		g.options.southpaw = side == 1
		g.options.english = side == 1
		await click("HISTORICA   /   ALTERNATIVA")
		await click(["HISTORICA   ·   Продолжить", "ALTERNATIVA   ·   Continue"][side])
		expect(g.hud.page == "play" and m.arc.mandate.role == "agrippa", "resume role")
		expect(m.story.saga.mode == mode and m.story.saga.step == 1, "same quest")
		expect(m.story.saga.soundings == ([0] if not side else [1, 2]), "old measurements")
		expect(m.story.cargo.jobs.get("vigilia", 0) == state, "restored bread")
		expect(m.hero.has_node("Dispatch") == (state == 1), "cargo visibility")
		expect(m.story.coins == (46 if state == 2 else 39), "restored pay")
		if state == 0:
			tap("pause")
			await click(["Поручения и карта", "Commissions and map"][side])
			await click(["Хлеб ночной смене", "Bread for the night watch"][side])
		if state != 2:
			expect(m.story.cargo.tracking == "vigilia", "tracking")
			var position: Vector3 = m.Jobs.location(m.story, "vigilia")
			expect(await approach(position), "walk to destination")
			await settle()
			tap("use")
			await settle()
			tap("use")
			await settle()
			expect(m.story.cargo.jobs.get("vigilia", 0) == state + 1, "one stage")
		var slot = m.story.read_slot(0, 11)
		expect(slot.coins == (39 if not state else 46), "saved pay")
		expect(m.story.read_slot(3, 11).coins == 39, "manual slot")
		print(
			"COLD ",
			mode,
			" ",
			phase,
			" coins=",
			slot.coins,
			" step=",
			slot.saga.step,
			" job=",
			slot.cargo.jobs.get("vigilia", 0)
		)
		if side == 0:
			tap("pause")
			await click("Главное меню")
	g.music.silence()
	OS.delay_msec(190)
	print("HARBOUR_MENU ", checks, " FAILED ", errors)
	quit(int(errors > 0))
