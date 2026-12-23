extends SceneTree
# Contact windows, regression for simultaneous touches, mechanical equipment
# differences and skin bindings, using the real game nodes and input events.
var errors := 0
var checks := 0
var g


func check(ok: bool, what: String):
	checks += 1
	if not ok:
		printerr("FAIL: ", what)
		errors += 1


func _initialize():
	if (
		not OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func touch(id: String, finger: int, pressed := true):
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.pressed = pressed
	var point: Vector3 = g.hud.controls()[id]
	event.position = Vector2(point.x, point.y)
	g._input(event)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.launch()
	g.set_physics_process(false)
	var m = g.mission
	var h = m.hero
	var foe = m.enemies[0]
	await physics_frame
	foe.position = h.position + Vector3.FORWARD * 1.35
	h.attack(false)
	for i in range(13):
		h.tick(1. / 60, [foe], 0.)
	check(foe.hp == 65 and h.windup > 0, "wind-up no damage")
	h.tick(1. / 60, [foe], 0.)
	check(foe.hp == 40, "impact frame")
	for i in range(13):
		h.tick(1. / 60, [foe], 0.)
	check(foe.hp == 40, "no duplicate")
	h.attack(true)
	check(h.pending == "heavy", "queued")
	for i in range(12):
		h.tick(1. / 60, [foe], 0.)
	check(h.move_id in ["heavy", "vertical"] and h.windup > 0, "consume late input")
	g.launch()
	h = m.hero
	foe = m.enemies[0]
	foe.position = h.position + Vector3.FORWARD * 1.42
	h.defend(true)
	h.hit(foe, 30)
	check(h.hp == 100 and h.riposte > 0 and foe.stun > 0, "parry")
	h.attack(false)
	check(h.move_id == "riposte", "riposte")
	g.launch()
	h = m.hero
	h.defend(true)
	h.attack(false)
	check(h.move_id == "bash", "shield bash")
	g.launch()
	h = m.hero
	foe = m.enemies[0]
	foe.position = h.position + Vector3.BACK
	h.defend(true)
	h.hit(foe, 15)
	check(h.hp == 85, "rear hit bypasses block")
	g.launch()
	h = m.hero
	g.options.touch = true
	for size in [.8, 1., 1.4]:
		g.options.size = size
		for hand in [false, true]:
			g.options.southpaw = hand
			for ammo in [-1, 2]:
				g.hud.ammo = ammo
				var layout: Dictionary = g.hud.controls()
				var safe := true
				for key in layout:
					var v: Vector3 = layout[key]
					var p := Vector2(v.x, v.y)
					safe = safe and Rect2(Vector2.ZERO, g.hud.size).grow(-v.z).has_point(p)
					for other in layout:
						if other == key:
							continue
						var w: Vector3 = layout[other]
						safe = safe and p.distance_to(Vector2(w.x, w.y)) >= 1.03 * (v.z + w.z)
				check(safe, "touch separation %s / %s / %s" % [size, hand, ammo])
	g.hud.ammo = -1
	g.options.size = 1.
	g.options.southpaw = false
	touch("move", 0)
	touch("block", 1)
	var camera := InputEventScreenTouch.new()
	camera.index = 2
	camera.position = Vector2(638, 356)
	camera.pressed = true
	g._input(camera)
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(100, 50)
	drag.index = 2
	g._input(drag)
	drag.index = 0
	drag.position = Vector2(144, 531)
	g._input(drag)
	touch("hit", 3)
	check(
		g.hud.held and g.cam.yaw < 0 and g.hud.stick.y < -.4 and h.cooldown > 0,
		"four simultaneous touches"
	)
	g.hud.clear_input()
	g.options.touch = false
	g.launch()
	h = m.hero
	for i in range(h.skeleton.get_bone_count()):
		var bind = h.skeleton.avatar.skin
		check(bind.get_bind_bone(i) == i and bind.get_bind_pose(i).is_finite(), "bone " + str(i))
	var far = m.roster[2]
	var face = far.outfit.head.mesh
	far.tick(1. / 60, [], 9)
	check(far.outfit.head.mesh != face, "head LOD")
	far.tick(1. / 60, [], 23)
	check(far.distant.visible and not far.picture.visible, "silhouette LOD")
	far.tick(1. / 60, [], 2)
	check(far.outfit.head.mesh == face and far.picture.visible, "LOD return")
	var changes := []
	var outfit = h.outfit
	var v = g.Service.fresh()
	for k in range(outfit.OPTIONS.size()):
		var original = g.Service.stats(v)
		v.gear[k] = (v.gear[k] + 1) % outfit.OPTIONS[k]
		g.Service.fit(h, v)
		check(h.perks != original, "real equipment stat " + str(k))
	for i in range(12):
		v.face[0] = i
		g.Service.fit(h, v)
		changes.append(outfit.head.mesh.get_instance_id())
	check(changes.all(func(id): return changes.count(id) == 1), "twelve face meshes")
	g.act("stow")
	var begin = h.position
	for i in range(60):
		await physics_frame
		h.tick(1. / 60, [], 0)
	check(not outfit.blade.visible and outfit.sheath.visible, "sheath")
	g.act("stow")
	for i in range(60):
		await physics_frame
		h.tick(1. / 60, [], 0)
	check(outfit.blade.visible and not outfit.sheath.visible, "draw")
	h.position = Vector3(0, 0, -9.6)
	h.position.x = 3.25
	g.cam.reset(PI)
	await physics_frame
	g.cam.follow(h, .016)
	check(g.cam.position.z > -10.45 and g.cam.arm < 1., "obstacle sphere")
	h.position = begin
	g.options.reverse = true
	var angle: float = g.cam.pitch
	g.cam.turn(Vector2(0, 20))
	check(g.cam.pitch < angle, "inversion")
	print("MECHANICS CHECKS ", checks, " FAILED ", errors)
	g.music._exit_tree()
	OS.delay_msec(150)
	for i in range(6):
		await process_frame
	quit(mini(errors, 1))
