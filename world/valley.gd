extends Node3D
const GRAIN = preload("res://art/grain.png")
var cloth := ShaderMaterial.new()
var sun := DirectionalLight3D.new()
var tufts: Array[MultiMesh] = []
var fires: Array[GPUParticles3D] = []
var zone: Node3D
var greek := 0
var rome := false
var harbour := false
var siege := false
var town := false
var land := ShaderMaterial.new()
var base_sun: Vector3
var light_energy: float
var ambient_energy: float
var daylight_haze: Color
var env := Environment.new()


func _ready():
	var sky := Sky.new()
	var atmosphere := ShaderMaterial.new()
	atmosphere.shader = preload("res://world/sunset.gdshader")
	atmosphere.set_shader_parameter("clouds", GRAIN)
	sky.sky_material = atmosphere
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c3d0f9")
	env.ambient_light_energy = 0.38
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_sky_affect = .18
	env.fog_density = 0.010
	env.fog_light_color = Color("ebc8b0")
	env.fog_light_energy = .83
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var weather := WorldEnvironment.new()
	weather.environment = env
	add_child(weather)
	add_child(sun)
	sun.position = Vector3(14, 12, -24)
	sun.look_at(Vector3.ZERO)
	sun.light_color = Color("ffdbac")
	sun.light_energy = 0.82
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = .055
	land.shader = preload("res://world/land.gdshader")
	land.set_shader_parameter("grain", GRAIN)
	cloth = land.duplicate()
	cloth.set_shader_parameter("actor", true)
	change(false)


func change(city: bool, fort := false, at_sea := false, capital := false, theatre := 0):
	_load_zone(city, fort, at_sea, capital, theatre)
	base_sun = sun.position
	light_energy = sun.light_energy
	ambient_energy = env.ambient_light_energy
	daylight_haze = env.fog_light_color


func _load_zone(city: bool, fort: bool, at_sea: bool, capital: bool, theatre: int):
	if zone and town == city and siege == fort and harbour == at_sea and rome == capital and greek == theatre:
		for child in zone.get_children():
			if child is OmniLight3D:
				child.free()
		sun.position = base_sun
		sun.light_energy = light_energy
		env.ambient_light_energy = ambient_energy
		env.fog_light_color = daylight_haze
		return
	greek = theatre
	rome = capital
	harbour = at_sea
	siege = fort
	town = city
	if zone:
		remove_child(zone)
		zone.queue_free()
	tufts.clear()
	fires.clear()
	zone = Node3D.new()
	add_child(zone)
	if at_sea:
		sun.position = Vector3(-14, 18, 4)
		sun.look_at(Vector3.ZERO)
		sun.light_energy = .75
		env.ambient_light_energy = .42
		env.fog_density = .009
		env.fog_light_color = Color("f2d2ab")
		return
	if greek:
		load_greece()
		return
	var scene: PackedScene = load(
		"res://art/rome.glb" if rome else "res://art/forum.glb" if town else "res://art/valley.glb"
	)
	var map = scene.instantiate()
	env.fog_density = .007 if town else (.018 if fort else .010)
	env.fog_light_color = Color("c5c8cd") if fort else Color("ebc8b0")
	sun.light_energy = .51 if town else (.7 if fort else .82)
	env.ambient_light_energy = .32 if town else .38
	sun.position = Vector3(12, 21, 5) if town else Vector3(14, 12, -24)
	sun.look_at(Vector3.ZERO)
	if fort:
		sun.position = Vector3(-18, 10, 6)
		sun.look_at(Vector3.ZERO)
		var wall = preload("res://art/corfinium.glb").instantiate()
		for item in wall.get_children():
			item.material_override = land
		zone.add_child(wall)
		for piece in ["Pons", "Castrum", "Vexilla", "Hearth", "Ariminum"]:
			map.get_node(piece).free()
	zone.add_child(map)
	for item in map.get_children():
		item.material_override = land
		if item.name in ["Apennines", "Gravel", "Earth"]:
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item.name == "Gravel":
			item.visibility_range_end = 33
	if rome:
		for side in [-1, 1]:
			box(Vector3(10.43 * side, 2, -1), Vector3(1, 4, 50))
		box(Vector3(4.8, 1.3, -5.46), Vector3(6.6, 2.6, 5.1))
		for p in [Vector3(-6, 2, 6), Vector3(-5.4, 2, -6.6), Vector3(6, 2, 7.2)]:
			box(p, Vector3(2.4, 4, 2.4))
		box(Vector3(0, 2, -17.4), Vector3(24, 4, 1))
		box(Vector3(0, 2, 16.3), Vector3(24, 4, 1))
		return
	if town:
		for side in [-1, 1]:
			box(Vector3(10.43 * side, 2, -2), Vector3(1, 4, 36))
			for j in range(3):
				box(Vector3(side * 8.81, 1, -j * 8 + 5.19), Vector3(2.46, 2, 4.35))
		box(Vector3(0, 1.1, -3), Vector3(4.1, 2.2, 4.1))
		box(Vector3(0, 2, -17.5), Vector3(24, 4, 1))
		box(Vector3(0, 2, 13.2), Vector3(24, 4, 1))
		return
	var grass = land.duplicate()
	grass.set_shader_parameter("grass", true)
	map.get_node("Tuft").hide()
	var rng := RandomNumberGenerator.new()
	rng.seed = 49
	for s in [-1, 1]:
		for j in range(6):
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = map.get_node("Tuft").mesh
			batch.instance_count = 300
			for i in range(300):
				var z := rng.randf_range(-10, 0) - 10 * j + 18
				if abs(z + 16) < 4:
					z = -12.0 if z > -16 else -20.0
				var x: float = rng.randf_range(1.95, 12) * s
				var scale_v := rng.randf_range(.43, 1.57)
				batch.set_instance_transform(
					i,
					Transform3D(
						Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * scale_v), Vector3(x, -.025, z)
					)
				)
			var bunch := MultiMeshInstance3D.new()
			bunch.multimesh = batch
			tufts.append(batch)
			bunch.material_override = grass
			bunch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bunch.visibility_range_end = 31
			zone.add_child(bunch)
	var river := MeshInstance3D.new()
	var surface := PlaneMesh.new()
	surface.size = Vector2(110, 9)
	surface.subdivide_width = 100
	surface.subdivide_depth = 16
	river.mesh = surface
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/river.gdshader")
	mat.set_shader_parameter("flow", GRAIN)
	river.material_override = mat
	river.position = Vector3(0, -.224, -16)
	zone.add_child(river)
	# Obstacles and camera blockers use the same static collision layer.
	for s in [-1, 1]:
		if fort:
			box(Vector3(10 * s, .48, -16), Vector3(16.95, 1.12, 8.35))
			box(Vector3(8 * s, 1, 1), Vector3(9.4, 2, 25))
			box(Vector3(11.9 * s, 1, -22), Vector3(1, 2, 31))
			box(Vector3(7 * s, 1, -30), Vector3(10, 2, 2))
			continue
		for z in [13, 6, -1, -7]:
			box(Vector3(6.52 * s, 1, z), Vector3(4.7, 2.1, 4.24))
		box(Vector3(10 * s, 1, -10.45), Vector3(15, 2, .36))
		box(Vector3(10 * s, .48, -16), Vector3(16.95, 1.12, 8.35))
		box(Vector3(12.4 * s, 1, -10), Vector3(1, 2, 60))
		for z in [4, -6, -26]:
			fire(Vector3(s * 3.4, .28, z))
			box(Vector3(s * 3.4, .19, z), Vector3(1, .43, 1))
		for z in [9, 3, -4, -10, -37]:
			box(Vector3(s * (2.49 if z == -10 else 3.5), 1.6, z), Vector3(.17, 3.2, .17))
	for z in [13, -33] if fort else [16, -41]:
		box(Vector3(0, .35, z), Vector3(26, .7, .5))


func box(p: Vector3, size_v: Vector3):
	var obstacle := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size_v
	obstacle.position = p
	obstacle.add_child(shape)
	zone.add_child(obstacle)


func fire(p: Vector3):
	var fx := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 21
	pm.initial_velocity_min = .7
	pm.initial_velocity_max = 1.6
	pm.gravity = Vector3(.3, .4, 0)
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = .14
	var curve := CurveTexture.new()
	curve.curve = Curve.new()
	curve.curve.add_point(Vector2(0, 1))
	curve.curve.add_point(Vector2(1, 0))
	pm.scale_curve = curve
	var mesh := SphereMesh.new()
	mesh.radial_segments = 5
	mesh.rings = 2
	mesh.radius = .1
	mesh.height = .39
	var flame := StandardMaterial3D.new()
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame.albedo_color = Color(2, .52, .06)
	mesh.material = flame
	fx.draw_pass_1 = mesh
	fx.position = p
	fx.process_material = pm
	fx.amount = 30
	fx.lifetime = .66
	fx.preprocess = .7
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zone.add_child(fx)
	fires.append(fx)


func load_greece():
	var coast := greek == 1
	var field: Node3D = load("res://art/dyrrhachium.glb" if coast else "res://art/pharsalus.glb").instantiate()
	zone.add_child(field)
	for item in field.get_children():
		item.material_override = land
	sun.position = Vector3(-14, 14, 9)
	sun.light_energy = .78
	sun.look_at(Vector3.ZERO)
	env.fog_light_color = Color("dfd2b1") if coast else Color("efd1a0")
	env.fog_density = .021 if coast else .013
	env.ambient_light_energy = .41
	if coast:
		var water := MeshInstance3D.new()
		water.mesh = PlaneMesh.new()
		water.mesh.size = Vector2(120, 176)
		water.position = Vector3(-76, -.19, -18)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://world/sea.gdshader")
		mat.set_shader_parameter("flow", load("res://art/grain.png"))
		water.material_override = mat
		zone.add_child(water)
		box(Vector3(10, 1, -17), Vector3(.62, 2, 68))
		box(Vector3(-6, 1, -24), Vector3(.71, 2, 22))
		box(Vector3(-16, .5, -10), Vector3(1, 1, 80))
		for z in [7, -6, -36, -43]:
			for x in [-12, 5]:
				box(Vector3(x, 1, z), Vector3(4.4, 2, 4.35))
	else:
		for x in [-15, 15]:
			box(Vector3(x, .58, -15), Vector3(.7, 1.18, 62))
	for z in [12, -42]:
		box(Vector3(0, .5, z), Vector3(48, 1, .4))
