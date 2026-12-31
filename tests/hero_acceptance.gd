extends "res://tests/harbour_menu.gd"
# Read-only observations of the live player. Do not assign a role, scene, pose,
# camera mode, or transform. The baseline and the historical slot come from
# release 0.9.8. A successful input check never cancels a presentation failure.
var failures: Array[String] = []
var service_mesh: Mesh
var service_scene: String


func check(ok: bool, label: String):
	if not ok:
		failures.append(label)


func body(stage: String):
	var m = g.mission
	var h = m.hero
	var rig = h.skeleton
	var art: String = h.picture.scene_file_path
	var offset: float = g.cam.position.distance_to(h.position + Vector3.UP * 1.61)
	check(m.story.saga.mode == "hist" and m.story.saga.place == "harbour", stage + ":mission")
	check(h.office == "caesar", stage + ":office")
	check(not h.subjective, stage + ":third_person")
	check(h.picture.visible and rig.avatar.is_visible_in_tree(), stage + ":visible")
	check(offset > .78, stage + ":camera_distance")
	check(rig.avatar.mesh != service_mesh and art != service_scene, stage + ":distinct_body")
	check(
		(
			rig.avatar.skin != null
			and rig.avatar.skin.get_bind_count() == rig.get_bone_count()
			and rig.get_bone_count() > 0
		),
		stage + ":skin"
	)
	print(
		"BODY ",
		stage,
		" ",
		JSON.stringify(
			{
				"role": h.office,
				"subjective": h.subjective,
				"visible": h.picture.visible,
				"asset": art,
				"same_mesh_as_lucius": rig.avatar.mesh == service_mesh,
				"distance_m": offset,
				"bones": rig.get_bone_count()
			}
		)
	)


func observe(stage: String, strength: float, ticks: int, yaw_delta := 0.):
	var h = g.mission.hero
	var base: Vector3 = g.hud.controls().move
	var start: Vector3 = h.position
	var yaw: float = g.cam.yaw
	var facing: float = h.rotation.y
	var stick := Vector2(base.x, base.y)
	var center: Vector2 = g.hud.size * .5
	var motion = 0.
	var poses = []
	for i in range(h.skeleton.get_bone_count()):
		poses.append(h.skeleton.get_bone_pose(i))
	if strength:
		contact(0, stick, true)
		drag(0, stick + Vector2.UP * base.z * strength, Vector2.ZERO)
	if yaw_delta:
		contact(1, center, true)
		drag(1, center + Vector2(yaw_delta, 0), Vector2(yaw_delta, 0))
	for t in range(ticks):
		await physics_frame
		for i in range(poses.size()):
			var pose: Transform3D = h.skeleton.get_bone_pose(i)
			motion = maxf(
				motion,
				(
					(pose.basis.x - poses[i].basis.x).length()
					+ (pose.basis.y - poses[i].basis.y).length()
				)
			)
	if strength:
		contact(0, stick, false)
	if yaw_delta:
		contact(1, center, false)
	var metres: float = h.position.distance_to(start)
	if strength:
		check(metres > .2, stage + ":movement")
	if yaw_delta:
		check(absf(angle_difference(yaw, g.cam.yaw)) > .05, stage + ":yaw")
		check(absf(angle_difference(facing, h.rotation.y)) > .05, stage + ":facing")
	check(motion > .001, stage + ":joint_changes")
	body(stage)
	print(
		"INPUT ",
		stage,
		" metres=",
		metres,
		" camera_delta=",
		angle_difference(yaw, g.cam.yaw),
		" joint_delta=",
		motion
	)
	return metres * 60. / ticks


func run():
	var phase = OS.get_cmdline_user_args()[0]
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	root.size = Vector2i(1280, 720)
	g.options.touch = true
	g.options.english = false
	var m = g.mission
	service_mesh = m.hero.skeleton.avatar.mesh
	service_scene = m.hero.picture.scene_file_path
	check(service_scene == "res://art/lucius.glb", "service_reference")
	await click("HISTORICA   /   ALTERNATIVA")
	await click("HISTORICA   ·   Загрузить")
	await click("Слот 1" if phase == "enter" else "Слот 2")
	await settle()
	body(phase)
	if phase == "enter":
		await observe("idle", 0., 32)
		var walk: float = await observe("walk", .35, 30)
		var run_speed: float = await observe("run", .98, 24, 80.)
		check(walk > .6 and walk < 2.1 and run_speed > walk * 1.6, "two_speeds")
		await observe("turn", 0., 22, -80.)
		tap("orders")
		for tick in range(300):
			await physics_frame
		tap("use")
		await settle()
		check(m.story.saga.get("posts", []).size() == 1, "interact")
		tap("pause")
		await click("Сохранить")
		await click("Слот 2")
		var slot = m.story.read_slot(2, 11)
		check(slot.saga == m.story.saga and slot.saga.get("invoked", false), "committed")
		var reference = FileAccess.open("user://acceptance.txt", FileAccess.WRITE)
		reference.store_string(m.hero.picture.scene_file_path)
		reference.close()
		g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	else:
		var record = m.story.read_slot(2, 11)
		check(
			(
				m.hero.picture.scene_file_path
				== FileAccess.get_file_as_string("user://acceptance.txt")
			),
			"same_scene"
		)
		check(
			(
				m.story.saga == record.saga
				and record.saga.get("posts", []).size() == 1
				and record.saga.get("invoked", false)
			),
			"resume_progress"
		)
		check(m.hero.position.distance_to(record.army[0][0]) < .01, "resume_position")
		check(m.story.coins == record.coins and m.story.cargo == record.cargo, "resume_inventory")
		tap("use")
		await settle()
		check(m.story.saga.step == 1 and m.story.coins == record.coins + 2, "second_steward")
		body("after_interaction")
	g.music.silence()
	OS.delay_msec(190)
	print(
		"ACCEPTANCE ", phase, " discrepancies=", JSON.stringify(failures), " input_errors=", errors
	)
	quit(2 if errors else (1 if failures else 0))
