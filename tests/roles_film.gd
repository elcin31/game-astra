extends "res://tests/harbour_menu.gd"

# Archive of the existing first-person and service paths only. See hero_acceptance.sh for the independent release criterion.

# Two earlier starts in a disposable profile only. From the first title screen
# through the last interaction all movement and saving use game controls.
func fixtures():
	g.launch()
	var m = g.mission
	for mode in ["line", "hist"]:
		m.story.saga = m.story.Archive.begin(mode)
		m.story.path = m.story.Archive.PATHS[mode]
		m.Annals.travel(m, "harbour")
		g.act("skip")
		await settle()
		expect(m.checkpoint(), "initial " + mode)
		expect(m.story.read_slot(0, 11).saga.place == "harbour", "seed " + mode)


func still(id: String, frames: int):
	for i in range(frames):
		await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		expect(
			img.save_jpg(OS.get_environment("ROMA_FRAMES") + "/" + id + ".jpg", .95) == OK,
			"image " + id
		)


func record():
	var m = g.mission
	await click("HISTORICA   /   ALTERNATIVA")
	await still("chronicles", 12)
	await click("HISTORICA   ·   Продолжить")
	expect(
		m.hero.office == "caesar" and m.hero.subjective and not m.hero.picture.visible,
		"existing subjective office"
	)
	await still("start", 16)
	tap("orders")
	await still("rally", 60)
	tap("use")
	expect(m.story.saga.get("posts", []).size() == 1, "only one steward")
	await still("assignment", 22)
	tap("pause")
	await click("Сохранить")
	await click("Слот 1")
	var after = m.story.read_slot(1, 11)
	expect(after.saga.posts == m.story.saga.posts and after.saga.invoked, "committed first post")
	await still("saved", 20)
	tap("pause")
	await click("Главное меню")
	await click("HISTORICA   /   ALTERNATIVA")
	await click("HISTORICA   ·   Загрузить")
	await still("slots", 17)
	await click("Слот 1")
	expect(m.story.saga == after.saga and m.hero.office == "caesar", "same role and appointment")
	await still("loaded", 16)
	tap("use")
	expect(m.story.saga.step == 1 and m.story.coins == after.coins + 2, "second appointment")
	await still("second", 22)
	tap("pause")
	await click("Главное меню")
	await click("Продолжить")
	expect(
		(
			m.story.saga.mode == "line"
			and m.story.saga.place == "harbour"
			and not m.hero.subjective
			and m.hero.picture.visible
		),
		"line body"
	)
	await still("lucius", 16)
	var dest: Vector3 = m.objective()
	var start: Vector3 = m.hero.position
	var camera: float = g.cam.yaw
	var move: Vector3 = g.hud.controls().move
	var base = Vector2(move.x, move.y)
	var pan = g.hud.size * .5
	contact(0, base, true)
	contact(1, pan, true)
	for j in range(136):
		var offset = dest - m.hero.position
		if offset.length() <= 1.24:
			break
		var shift = Vector2(4., 0) if j < 17 else Vector2.ZERO
		if shift.x:
			pan += shift
			drag(1, pan, shift)
		var heading = offset.normalized().rotated(Vector3.UP, -g.cam.yaw)
		drag(
			0, base + Vector2(heading.x, heading.z) * move.z * (.5 if j < 14 else .89), Vector2.ZERO
		)
		await process_frame
		if j == 15:
			await still("stride", 0)
	contact(1, pan, false)
	contact(0, base, false)
	print(
		"SERVICE travel ",
		m.hero.position.distance_to(start),
		" gap ",
		m.hero.position.distance_to(dest)
	)
	expect(m.hero.position.distance_to(start) > 2. and camera != g.cam.yaw, "walk and turn")
	await still("target", 10)
	tap("use")
	expect(m.story.saga.get("posts", []).size() == 1, "same task on foot")
	await still("service", 24)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	g.options.english = false
	if OS.get_cmdline_user_args()[0] == "seed":
		await fixtures()
	else:
		await record()
	g.music.silence()
	OS.delay_msec(190)
	print("ROLES_FILM ", checks, " FAILED ", errors)
	quit(int(errors > 0))
