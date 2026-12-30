extends RefCounted

static var bays := {}


static func water_mesh(tier: int) -> PlaneMesh:
	# Shoreline only. Ships and interactive waves on the high seas keep
	# their own navigation and geometry budgets.
	if not bays.has(tier):
		var plane := PlaneMesh.new()
		plane.size = Vector2(186, 174)
		plane.subdivide_width = [15, 25, 39, 50][tier]
		plane.subdivide_depth = plane.subdivide_width
		bays[tier] = plane
	return bays[tier]


static func build(w, zone: String):
	w.change(false, false, true, false, 0, true)
	var setpiece = load("res://art/" + zone + ".glb").instantiate()
	w.zone.add_child(setpiece)
	for item in setpiece.get_children():
		item.material_override = w.land
	w.box(Vector3(0, -.52, -4), Vector3(17, 1, 32))
	for s in [-1, 1]:
		w.box(Vector3(s * 7.82, 1., -4), Vector3(.32, 4, 32))
		w.box(Vector3(0, 1., -4 + s * 14.12), Vector3(17, 4, .32))
	if zone in ["alexandria", "philippi", "boarding", "cydnus", "brundisium", "portus"]:
		var water = MeshInstance3D.new()
		water.name = "Shore"
		water.mesh = water_mesh(w.shore_detail)
		water.position = Vector3(0, -1.97 if zone == "boarding" else -.32, 0)
		var sea = ShaderMaterial.new()
		sea.shader = preload("res://world/sea.gdshader")
		sea.set_shader_parameter("flow", preload("res://art/grain.png"))
		sea.set_shader_parameter("glint", w.glint)
		w.water.append(sea)
		water.material_override = sea
		w.zone.add_child(water)
		for z in (
			[]
			if zone == "philippi"
			else ([3] if zone == "portus" else ([] if zone == "cydnus" else [3, -18]))
		):
			var ship = preload("res://art/navis.glb").instantiate()
			ship.position = Vector3(21, water.position.y, z)
			if zone == "portus":
				ship.name = "Trainer"
				ship.position.x = 24.7
			w.zone.add_child(ship)
			for part in ship.get_children():
				part.material_override = w.land
	if zone in ["alexandria", "cydnus", "brundisium", "portus"]:
		w.light_energy = .53
		w.ambient_energy = .32
	elif zone in ["rostra", "nola", "augusta"]:
		w.light_energy = .56
		w.ambient_energy = .35
	w.sun.light_energy = w.light_energy
	w.env.ambient_light_energy = w.ambient_energy
	if zone == "perusia":
		for z in [-9, 3]:
			w.fire(Vector3(-7., 0, z))
	if zone == "curia":
		w.sun.light_energy = .48
		w.light_energy = .48
		w.env.ambient_light_energy = .32
		w.ambient_energy = .32
		w.sun.position = Vector3(5, 25, 9)
		w.sun.look_at(Vector3.ZERO)
		w.base_sun = w.sun.position
		w.env.fog_density = .004
		for x in [-6.7, 6.7]:
			w.fire(Vector3(x, 0, -15))
	if zone == "germania":
		woodland(w)
	if (
		zone
		in [
			"curia",
			"augusta",
			"nola",
			"alexandria",
			"cydnus",
			"brundisium",
			"portus",
			"rostra",
			"sabina"
		]
	):
		w.zone.set_meta("residents", true)
	w.zone.set_meta("camp", zone in ["thapsus", "munda", "perusia", "philippi", "boarding"])
	w.zone.set_meta("district", zone)
	var d = w.dressing
	d.batches.clear()
	if zone in ["cydnus", "brundisium", "alexandria", "augusta", "rostra"]:
		for side in [-1, 1]:
			for z in [-11.4, 1.8]:
				d.item("Stall", 7.44 * side, z, -side * PI / 2, .83)
				d.item("Fruit", 6.91 * side, z + 1.66, side * .4, .92)
				w.box(Vector3(side * 7.52, .62, z), Vector3(.88, 1.24, 2.1))
		d.item("Cart", -7.2, 7.7, .1, .79)
	elif zone in ["curia", "nola"]:
		for side in [-1, 1]:
			for z in range(-13, 10, 5):
				d.item("Bench", 6.95 * side, z, PI * .5, .92)
			d.item("Lamp", 6.8 * side, -15)
	elif w.zone.get_meta("camp"):
		for side in [-1, 1]:
			for z in [6., -9., -15.]:
				d.item("Rack", 7.3 * side, z, PI * .5)
				d.item("Fruit", 7.22 * side, z - 1.6)
			if zone != "boarding":
				d.item("Cart", 7.43 * side, -3, PI * .5, .83)
	# Physical destinations for the civic queue / warehouse round. Reuse
	# the district batch; no independent collision bodies or ticking props.
	if zone in ["curia", "nola", "rostra"]:
		preload("res://game/fieldwork.gd").item(w.zone, "Tablets", Vector3(-5.3, 0, -8.7), w)
		d.item("Lamp", -6.25, -8.67, .42, .78)
		d.item("Bench", 4.82, -12.64, .02, .87)
	elif zone in ["brundisium", "cydnus", "alexandria"]:
		for x in [4.1, 5.3]:
			preload("res://game/fieldwork.gd").item(w.zone, "Crate", Vector3(x, 0, -15.86), w)
		preload("res://game/fieldwork.gd").item(
			w.zone, "Linen" if zone == "cydnus" else "Planks", Vector3(4.75, .87, -15.86), w, .87
		)
	if d.batches:
		d.commit(w)


static func woodland(w):
	var bank = preload("res://art/forest.glb").instantiate()
	var rng = RandomNumberGenerator.new()
	rng.seed = 9
	w.env.fog_density = .032
	w.env.fog_light_color = Color("84988e")
	w.daylight_haze = w.env.fog_light_color
	w.sun.light_energy = .45
	w.light_energy = .45
	for side in [-1, 1]:
		for species in ["Spruce", "Oak", "Fern"]:
			var mm = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = bank.get_node(species).mesh
			var low = species == "Fern"
			mm.instance_count = 280 if low else 52
			for i in range(mm.instance_count):
				var x = side * rng.randf_range(3.9 if low else 8.3, 12. if low else 34.)
				var z = rng.randf_range(-32., 23.)
				if absf(z + 4) > 15:
					x *= rng.randf()
				var b = Basis(Vector3.UP, rng.randf() * TAU).scaled(
					Vector3.ONE * rng.randf_range(.62, 1.42)
				)
				mm.set_instance_transform(i, Transform3D(b, Vector3(x, 0, z)))
			var patch = MultiMeshInstance3D.new()
			patch.multimesh = mm
			patch.material_override = w.land
			if low:
				patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			w.zone.add_child(patch)
	bank.free()
