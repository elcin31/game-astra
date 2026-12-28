extends "res://tests/run.gd"
# Audit the packed models, weight boundaries, camera-space cargo and changed
# objectives. Use only a scratch user:// (enforced by tests/run.gd).
const Catalog = preload("res://game/books/catalog.gd")
const Soldier = preload("res://characters/unit.gd")
const Plate = preload("res://ui/regalia.gd")


func portraits():
	for key in Plate.KEYS:
		var actor = load("res://art/regalia/" + key + ".glb").instantiate()
		expect(actor.get_child_count() == 1, key + " single mesh")
		var mesh = actor.get_child(0).mesh
		var surface = mesh.surface_get_arrays(0)
		var lower: Vector3 = mesh.get_aabb().position
		var upper: Vector3 = mesh.get_aabb().end
		var faces = surface[Mesh.ARRAY_INDEX].size() / 3
		expect(mesh.get_surface_count() == 1 and faces < 12500, key + " budget")
		expect(
			lower.y > -.04 and lower.y < .05 and upper.y < 1.87 and upper.y > 1.6, key + " frame"
		)
		var finite := true
		for point in surface[Mesh.ARRAY_VERTEX]:
			finite = finite and point.is_finite()
		expect(finite and surface[Mesh.ARRAY_COLOR] != null, key + " vertex data")
		print("PLATE ", key, " faces ", faces, " min ", lower, " max ", upper)
		actor.free()


func weights(kind: String):
	var u = Soldier.new()
	root.add_child(u)
	u.setup(kind, Vector3.ZERO, g.world.cloth, 0)
	var rig = u.skeleton
	var mesh = rig.avatar.mesh
	var arrays = mesh.surface_get_arrays(0)
	var ids: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var w: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var count: int = arrays[Mesh.ARRAY_VERTEX].size()
	expect(ids.size() == count * 4 and w.size() == ids.size(), kind + " influences")
	var valid = true
	var ranges = {}
	for i in range(0, ids.size(), 4):
		if absf(w[i] + w[i + 1] - 1.) > .0001 or w[i] < .4999 or w[i + 1] < 0:
			valid = false
		if w[i + 1] > 0.:
			var first = String(rig.get_bone_name(ids[i]))
			var second = String(rig.get_bone_name(ids[i + 1]))
			if (
				first.right(1) != second.right(1)
				or first.left(-1) not in ["Hand", "Shin", "Arm", "Thigh"]
			):
				valid = false
			ranges[first] = ranges.get(first, 0) + 1
	expect(valid and ranges.size() == 8, kind + " elbow/knee pairs only")
	for i in range(rig.get_bone_count()):
		var bind = rig.avatar.skin.get_bind_pose(i)
		expect(
			(rig.get_bone_global_rest(i) * bind).is_equal_approx(Transform3D.IDENTITY),
			kind + " bind " + str(i)
		)
	print("RIG ", kind, " vertices ", count, " weighted rings ", ranges)
	u.free()


func dispatch(mode: String):
	var m = g.mission
	m.story.saga = m.story.Archive.begin(mode)
	m.story.path = m.story.Archive.PATHS[mode]
	m.Annals.travel(m, "will")
	g.act("skip")
	await physics_frame
	var cash = m.story.coins
	var stock = m.story.cargo.duplicate(true)
	await walk_to(m.objective(), 1.42)
	expect(m.prompt == "collect", mode + " collect prompt")
	g.act("use")
	expect(m.arc.task[0] == "drop" and m.story.coins == cash + 2, mode + " lifted")
	g.act("orders")
	var data = m.story.read_slot(0, 11)
	expect(data.saga.get("invoked", false) and data.saga.step == 1, mode + " saved role")
	for j in range(2):
		g.launch(data)
		await physics_frame
		var item = m.hero.get_node_or_null("Dispatch")
		expect(m.hero.subjective and m.arc.mandate.role == "octavian", mode + " restored identity")
		expect(item != null and item.is_visible_in_tree(), mode + " visible chest")
		if not item:
			return
		g.cam.turn(Vector2(185, 118))
		g.cam.follow(m.hero, .16)
		var p = g.cam.to_local(item.global_position)
		expect(p.distance_to(Vector3(.045, -.376, -.495)) < .001, mode + " follows camera")
		expect(m.story.coins == cash + 2 and m.story.cargo == stock, mode + " no item credit")
	await walk_to(m.objective(), 1.43)
	expect(m.prompt == "handoff", mode + " delivery prompt")
	g.act("use")
	await process_frame
	await process_frame
	expect(m.arc.task[0] == "talk" and not m.hero.has_node("Dispatch"), mode + " delivered")
	expect(m.story.coins == cash + 4 and m.story.cargo == stock, mode + " no duplication")
	print("TESTAMENT ", mode, " pickup, invoke, two reloads, delivery")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.launch()
	portraits()
	for kind in Soldier.MODELS:
		weights(kind)
	for mode in ["hist", "alt"]:
		await dispatch(mode)
	var m = g.mission
	m.Annals.travel(m, "basin")
	g.act("skip")
	var sea = m.world.zone.get_node("Shore")
	for i in [0, 1, 2, 3, 0]:
		g.options.fine.reflection = i
		g.options.apply(m.world)
		var faces = sea.mesh.get_faces().size() / 3
		expect(faces == [512, 1352, 3200, 5202][i], "shore tier " + str(i))
		print("SHORE ", i, " triangles ", faces)
	for pair in [
		["triumph", "register"],
		["pact", "bequest"],
		["harpax", "channel"],
		["marble", "mandate"],
		["nola", "widows"],
		["names", "widows"]
	]:
		var data = m.story.Archive.begin("hist")
		data.place = pair[0]
		var before = Catalog.route(data)[8]
		data.flags[pair[1]] = 0
		var first = Catalog.route(data)[8]
		data.flags[pair[1]] = 1
		var second = Catalog.route(data)[8]
		expect(
			first != second and Catalog.scene(pair[0])[8] == before, pair[0] + " two consequences"
		)
		for i in range(before.size()):
			expect(
				first[i][0] == before[i][0] and second[i][0] == before[i][0], pair[0] + " task kind"
			)
		print("ROUTES ", pair)
	g.music.silence()
	print("RELICS ", checks, " FAILED ", errors)
	quit(int(errors > 0))
