extends "res://tests/battle.gd"
var mission = preload("res://game/mission.gd").new()


func _ready():
	started = Time.get_ticks_msec()
	if OS.get_cmdline_user_args():
		duration = float(OS.get_cmdline_user_args()[0])
	cam.free()
	cam = preload("res://game/orbit.gd").new()
	add_child(world)
	add_child(cam)
	add_child(mission)
	mission.prepare(world)
	units = mission.roster + mission.crowd.residents
	world.sun.shadow_enabled = false
	for patch in world.tufts:
		patch.visible_instance_count = 100
	Engine.max_fps = 30
	cam.fov = 55
	load_ms = Time.get_ticks_msec() - started


func _physics_process(dt):
	mission.simulate(dt, Vector3.ZERO, false, cam)
	var t = mission.ai.clock
	cam.position = Vector3(sin(t * .4) * 1.6, 1.52, 9.3 + cos(t * .65))
	cam.look_at(Vector3(0, 1.31, -3))
