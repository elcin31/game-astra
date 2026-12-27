extends RefCounted
static var models: Dictionary = {}
var batches: Dictionary = {}
var door: MeshInstance3D
var opened := false
var doorpost: StaticBody3D
var lamps: Array[Node3D] = []
const ENTRANCE = Vector3(-5, 0, 6)


func item(key: String, x: float, z: float, heading := 0., scale := 1., height := 0.):
	if not batches.has(key):
		batches[key] = []
	batches[key].append(
		Transform3D(Basis(Vector3.UP, heading).scaled(Vector3.ONE * scale), Vector3(x, height, z))
	)


func build(w, bare := false):
	if not models:
		var setpiece = preload("res://art/dressing.glb").instantiate()
		for item in setpiece.get_children():
			models[item.name] = item.mesh
		setpiece.free()
	if bare:
		return
	if w.town:
		for s in [-1, 1]:
			for z in [-12., -3., 5.]:
				var x := float(s) * 6.7
				item("Lamp", x, z)
				var lamp = preload("res://world/hearth.gd").new()
				lamp.position = Vector3(x, 1.69, z)
				lamp.scale = Vector3.ONE * .46
				w.zone.add_child(lamp)
				lamps.append(lamp)
			if w.rome:
				for z in [-13.3, -1.7, 10.5]:
					item("Stall", 8.84 * s, z, -s * PI / 2)
					w.box(Vector3(s * 8.84, 1, z), Vector3(1., 2., 1.62))
				item("Bench", 3.9 * s, 12.9)
				item("Cart", s * 8.65, 7, 0, .92)
			else:
				item("Cart", s * 8.72, 10.)
				item("Fruit", s * 7.26, 3.98)
				item("Bench", s * 5.31, -13.6)
	elif w.harbour:
		for s in [-1, 1]:
			for i in range(-1, 13):
				var x: float = s * (39.5 + 6 * sin(i * .5))
				item("Cart", x, -8 * i, s * .72, 1.31, 1.73)
				item("Stall", x, -8 * i + 2.7, -s * PI / 2, 1.55, 1.73)
	elif w.greek:
		for s in [-1, 1]:
			for j in range(13):
				item("Brush", s * (8.9 + .68 * sin(j * 2.7)), 9. - j * 4., j, 1.63)
			if w.greek == 2:
				item("Cart", 12 * s, -27.)
				item("Rack", 11 * s, 8.5)
			else:
				item("Cart", s * 7.85, 4.)
				item("Rack", s * 7., -22., PI / 2)
	else:
		for s in [-1, 1]:
			for j in range(14):
				item("Brush", s * (2.5 + j * 1.14), -11.8 + .37 * sin(j * 2.1), j, 1.36)
				item("Brush", s * (2.83 + j * 1.18), -20.2 + .22 * sin(j * 3), -j, 1.19)
			if w.siege:
				item("Cart", s * 4., -7.5, s * .51)
				item("Rack", s * 3.1, -21.6)
			else:
				item("Rack", s * 3.83, -7., -s * PI / 2)
				item("Cart", s * 5.65, 9.43, PI / 2)
				item("Fruit", s * 4.12, -2.16)
				item("Bench", s * 3.25, 5.31)
				w.box(Vector3(s * 3.25, .25, 5.31), Vector3(1.09, .5, .68))
		if not w.siege:
			item("Praetorium", -7, 6, PI / 2)
			for s in [-1, 1]:
				w.box(Vector3(-7, 1, 6 + s * 2.19), Vector3(4., 2., .13))
				w.box(Vector3(-5, 1, 6 + s * 1.58), Vector3(.1, 2., 1.38))
				w.box(Vector3(-7.4, .48, 6 + s * 1.72), Vector3(.78, 1., .85))
			w.box(Vector3(-8.83, 1, 6), Vector3(.62, 2., 4.4))
			w.box(Vector3(-8.3, .44, 6), Vector3(.77, .89, 1.82))
			w.box(Vector3(-7, 2.4, 6), Vector3(4., .14, 4.1))
			door = MeshInstance3D.new()
			door.mesh = models.Door
			door.material_override = w.land
			door.scale.x = 2.28
			door.rotation.y = PI / 2
			door.position = ENTRANCE + Vector3.BACK * .86
			w.zone.add_child(door)
			doorpost = w.box(ENTRANCE + Vector3.UP, Vector3(.19, 2., 1.72))
	commit(w)


func commit(w):
	for key in batches:
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.mesh = models[key]
		mesh.instance_count = batches[key].size()
		for i in range(mesh.instance_count):
			mesh.set_instance_transform(i, batches[key][i])
		var group := MultiMeshInstance3D.new()
		group.multimesh = mesh
		group.material_override = w.land
		if key in ["Brush", "Fruit", "Bench", "Rack"]:
			group.visibility_range_end = 31
		if key in ["Brush", "Fruit", "Lamp"]:
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.zone.add_child(group)


func near(p: Vector3) -> bool:
	return is_instance_valid(door) and p.distance_to(ENTRANCE) < 1.86


func toggle():
	opened = not opened
	doorpost.collision_layer = 0 if opened else 1
	door.create_tween().tween_property(door, "rotation:y", PI if opened else PI / 2, .32)
