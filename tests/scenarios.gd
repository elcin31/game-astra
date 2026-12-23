extends "res://tests/battle.gd"
# Reuse the campaign's meshes, actors and physics, substituting a camera route for input.
@export_enum("forum", "night", "forest", "sailing", "travel") var route: String = "forum"
var time := 0.
var day = preload("res://world/daylight.gd").new()
var flotilla
var materials: Array[MultiMeshInstance3D] = []
var loops := 0


func _ready():
	started = Time.get_ticks_msec()
	if OS.get_cmdline_user_args():
		duration = float(OS.get_cmdline_user_args()[0])
	add_child(world)
	add_child(cam)
	world.sun.shadow_enabled = false
	Engine.max_fps = 30
	cam.fov = 65
	match route:
		"forum", "night":
			world.change(true, false, false, true)
			day.begin(world, 12. if route == "forum" else 23.)
			for i in range(28):
				var u = Unit.new()
				add_child(u)
				u.setup(
					["baker", "delegate", "citizen"][i % 3],
					Vector3(
						[-8.1, -3.3, -1.7, .1, 1.3, 8.52, -2.36][i % 7], 0, -12. + (i / 7) * 6.8 + i % 4 * .59
					),
					world.cloth,
					i + 1
				)
				u.in_city = true
				units.append(u)
		"forest":
			forest()
		"travel":
			for patch in world.tufts:
				patch.visible_instance_count = 100
		"sailing":
			world.change(false, false, true)
			start_sailing()
	load_ms = Time.get_ticks_msec() - started


func start_sailing():
	flotilla = preload("res://game/naval.gd").new()
	add_child(flotilla)
	flotilla.setup(world.land)
	flotilla.throttle = Vector2(0, -1)
	flotilla.camera(cam, 1.)
	loops += 1


func forest():
	world.change(false, false, true)
	var forest_asset := preload("res://art/forest.glb").instantiate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var ground := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(160, 160)
	ground.mesh = floor_mesh
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("4b462e")
	ground.material_override = floor_material
	world.zone.add_child(ground)
	world.env.fog_density = .039
	world.env.fog_light_color = Color("9ba69e")
	for x in range(-2, 2):
		for z in range(-3, 3):
			for species in ["Spruce", "Oak", "Fern"]:
				var batch := MultiMesh.new()
				batch.transform_format = MultiMesh.TRANSFORM_3D
				batch.mesh = forest_asset.get_node(species).mesh
				batch.instance_count = 90 if species == "Fern" else 15
				for i in range(batch.instance_count):
					var p := Vector3(18 * x + rng.randf_range(.1, 17.9), 0., 18 * z + rng.randf_range(.1, 17.9))
					if absf(p.x) < 2.33:
						p.x += 4.68 * signf(p.x)
					batch.set_instance_transform(
						i,
						Transform3D(
							Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(.57, 1.33)),
							p
						)
					)
				var patch := MultiMeshInstance3D.new()
				patch.multimesh = batch
				patch.material_override = world.land
				patch.visibility_range_end = 48 if species != "Fern" else 25
				world.zone.add_child(patch)
				materials.append(patch)
	forest_asset.free()


func _physics_process(dt):
	time += dt
	match route:
		"forum", "night":
			cam.position = Vector3(sin(time * .25) * 3, 2.4, cos(time * .27) * 11)
			cam.look_at(Vector3(-3, 3.8, -19))
			day.tick(dt, world, cam.position)
			for u in units:
				if time >= u.brain_at:
					u.brain_at = time + .2
					var to: Vector3 = (
						u.start
						+ Vector3(.34 * sin(u.slot + time), 0, 3.22 * sin(time * .56 + u.slot))
						- u.position
					)
					u.intent = to.limit_length(.97)
					u.face(to, .17)
				u.tick(dt, [], cam.position.distance_to(u.position))
		"travel", "forest":
			cam.position = Vector3(
				.8 * sin(time * 2.7),
				2.18,
				-10 + sin(time * 1.12) * 22 if route == "travel" else sin(time * .24) * 34
			)
			cam.look_at(cam.position + Vector3(.26 * cos(time), -.014, -1))
		"sailing":
			flotilla.action("hit")
			if flotilla.lead.position.z < -56:
				flotilla.action("roll")
			flotilla.tick(dt)
			flotilla.camera(cam, dt)
			if flotilla.stopped:
				flotilla.queue_free()
				start_sailing()
