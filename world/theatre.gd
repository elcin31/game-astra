extends RefCounted


static func build(w, zone: String):
	w.change(false, false, true)
	# Separate from the Adriatic harbour. Replace its distant cart batches.
	for part in w.zone.get_children():
		part.free()
	var setpiece = load("res://art/" + zone + ".glb").instantiate()
	w.zone.add_child(setpiece)
	for item in setpiece.get_children():
		item.material_override = w.land
	w.box(Vector3(0, -.52, -4), Vector3(17, 1, 32))
	for s in [-1, 1]:
		w.box(Vector3(s * 7.82, 1., -4), Vector3(.32, 4, 32))
		w.box(Vector3(0, 1., -4 + s * 14.12), Vector3(17, 4, .32))
	if zone in ["alexandria", "philippi", "boarding"]:
		var water = MeshInstance3D.new()
		water.mesh = PlaneMesh.new()
		water.mesh.size = Vector2(186, 174)
		water.mesh.subdivide_width = 50
		water.mesh.subdivide_depth = 50
		water.position = Vector3(0, -1.97 if zone == "boarding" else -.32, 0)
		var sea = ShaderMaterial.new()
		sea.shader = preload("res://world/sea.gdshader")
		sea.set_shader_parameter("flow", preload("res://art/grain.png"))
		w.water.append(sea)
		water.material_override = sea
		w.zone.add_child(water)
		for z in [] if zone == "philippi" else [3, -18]:
			var ship = preload("res://art/navis.glb").instantiate()
			ship.position = Vector3(21, water.position.y, z)
			w.zone.add_child(ship)
			for part in ship.get_children():
				part.material_override = w.land
	if zone == "perusia":
		for z in [-9, 3]:
			w.fire(Vector3(-7., 0, z))
	if zone == "curia":
		w.sun.position = Vector3(5, 25, 9)
		w.sun.look_at(Vector3.ZERO)
		w.base_sun = w.sun.position
		w.env.fog_density = .004
		for x in [-6.7, 6.7]:
			w.fire(Vector3(x, 0, -15))
