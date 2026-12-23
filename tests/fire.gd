extends "res://tests/battle.gd"
# Flame, optional smoke and a controlled point light. Only shadow enables a shadow map.
@export_enum("off", "one", "six", "smoke", "smoke_only", "light", "shadow", "light_only", "low")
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
		if mode == "off" or (mode != "six" and fire.position != Vector3(3.4, .28, 4)):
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
