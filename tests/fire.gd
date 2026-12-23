extends "res://tests/battle.gd"
# Flame, optional smoke and a controlled point light. Only shadow enables a shadow map.
@export_enum(
	"off",
	"one",
	"six",
	"smoke",
	"smoke_only",
	"light",
	"shadow",
	"light_only",
	"low",
	"legacy_one",
	"legacy_six"
)
var mode := "one"


func _ready():
	started = Time.get_ticks_msec()
	var args = OS.get_cmdline_user_args()
	if args:
		duration = float(args[0])
	if args.size() > 1:
		mode = args[1]
	add_child(world)
	add_child(cam)
	world.sun.shadow_enabled = false
	for patch in world.tufts:
		patch.visible_instance_count = 100
	Engine.max_fps = 30
	cam.fov = 55
	cam.position = Vector3(1.5, 1.11, 5.62)
	cam.look_at(Vector3(3.4, .59, 4))
	for fire in world.fires:
		if (
			mode == "off"
			or (mode not in ["six", "legacy_six"] and fire.position != Vector3(3.4, .28, 4))
		):
			fire.free()
		elif mode.begins_with("legacy_"):
			legacy_hearth(fire.position)
			fire.free()
		elif fire.has_method("detail"):
			fire.detail(0 if mode == "low" else 2)
			fire.flame.visible = mode not in ["smoke_only", "light_only"]
			fire.smoke.visible = mode in ["smoke", "smoke_only"]
	if mode in ["light", "shadow", "light_only"]:
		var lamp = OmniLight3D.new()
		world.zone.add_child(lamp)
		lamp.position = Vector3(3.4, .8, 4)
		lamp.shadow_enabled = mode == "shadow"
		lamp.omni_range = 7.6
	load_ms = Time.get_ticks_msec() - started


func _physics_process(_dt):
	pass


# v0.1.0 valley.gd fire() with the same parent as the 0.2.0 fire.
# The production exporter excludes this scene and all test scripts.
func legacy_hearth(p: Vector3):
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
	world.zone.add_child(fx)
