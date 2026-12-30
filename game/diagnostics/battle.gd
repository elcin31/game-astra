extends Node3D
const Unit = preload("res://characters/unit.gd")
var world = preload("res://world/valley.gd").new()
var ai = preload("res://game/tactics.gd").new()
var cam := Camera3D.new()
@export var count := 20
var units = []
var red = []
var blue = []
var last := 0
var begin := 0
var frames := PackedFloat64Array()
var duration := 60.
var rounds := 0
var pending := false
var started := 0
var rendered := 0
var calls := 0
var memory := 0.
var lap := 0
var load_ms := 0


func _ready():
	started = Time.get_ticks_msec()
	if OS.get_cmdline_user_args():
		duration = clampf(float(OS.get_cmdline_user_args()[-1]), 1., 7200.)
	add_child(world)
	add_child(cam)
	world.sun.shadow_enabled = false
	for patch in world.tufts:
		patch.visible_instance_count = 100
	Engine.max_fps = 30
	cam.fov = 65
	spawn()
	load_ms = Time.get_ticks_msec() - started


func spawn():
	# Sample the same phase every round rather than comparing unrelated frames.
	# Snapshot before new units are built. No stale AI references or deadlines.
	ai.cells.clear()
	ai.casualties.clear()
	ai.next_attack = 0.
	ai.refresh = 0.
	if rounds > 0:
		print(
			"ROUND ",
			JSON.stringify(
				{
					"finished": rounds,
					"elapsed_ms": Time.get_ticks_msec() - started,
					"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
					"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
					"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
					"nodes": get_tree().get_node_count(),
					"buffer_bytes":
					RenderingServer.get_rendering_info(
						RenderingServer.RENDERING_INFO_BUFFER_MEM_USED
					)
				}
			)
		)
	pending = false
	units.clear()
	red.clear()
	blue.clear()
	for i in range(count):
		var u = Unit.new()
		add_child(u)
		var p := Vector3(
			(i % 5 - 2) * 1.24,
			0,
			-29 + (1.6 + i % (count / 2) / 5 * 1.3) * (1 if i < count / 2 else -1)
		)
		u.setup("guard" if i < count / 2 else "raider", p, world.cloth, i % (count / 2) + 1)
		units.append(u)
		if i < count / 2:
			red.append(u)
		else:
			blue.append(u)
	ai.command(2, Vector3.ZERO)
	rounds += 1


func _physics_process(dt):
	if pending:
		return
	ai.clock += dt
	ai.index_units(units)
	var a := 0
	var b := 0
	for i in units:
		if i.hp > 0:
			if i.side == 1:
				a += 1
			else:
				b += 1
		var foes = blue if i.side == 1 else red
		ai.think(i, foes, red[0], true, true)
		i.tick(
			dt,
			ai.local_foes(i, foes) if i.windup > 0 and i.windup <= dt else foes,
			cam.position.distance_to(i.position)
		)
	var t: float = ai.clock * .32
	cam.position = Vector3(sin(t) * 8, 3.8 + 1.6 * sin(2 * t), -29 + cos(t) * 8)
	cam.look_at(Vector3(0, 1, -29))
	if min(a, b) == 0 or ai.clock > 48.0:
		for i in units:
			i.queue_free()
		ai.clock = 0.
		pending = true
		get_tree().process_frame.connect(spawn, CONNECT_ONE_SHOT)


func _process(_dt):
	var now := Time.get_ticks_usec()
	if now < started * 1000 + 2000000:
		return
	if last == 0:
		begin = now
		last = now
		return
	frames.append((now - last) * .001)
	last = now
	rendered = maxi(
		rendered, int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	)
	calls = maxi(calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	memory = maxf(memory, Performance.get_monitor(Performance.MEMORY_STATIC))
	var sec: float = (now - begin) / 1e6
	if sec >= duration or sec >= (lap + 1) * 60:
		lap += 1
		var f := frames.duplicate()
		f.sort()
		var n := f.size()
		var k := ceili(n * .01)
		var worst := 0.
		for i in range(k):
			worst += f[-1 - i]
		print(
			JSON.stringify(
				{
					"scene": scene_file_path,
					"version": ProjectSettings.get_setting("application/config/version"),
					"os": OS.get_name(),
					"exported": not OS.has_feature("editor"),
					"rendered_max": rendered,
					"seconds": sec,
					"frames": n,
					"fps": n / sec,
					"low_1": 1000 * k / worst,
					"p95_ms": f[ceili(.95 * n) - 1],
					"p99_ms": f[ceili(.99 * n) - 1],
					"max_ms": f[-1],
					"max_draws": calls,
					"static_peak_MB": memory / 1e6,
					"nodes": get_tree().get_node_count(),
					"rounds": rounds,
					"setup_ms": load_ms,
					"actors": units.size(),
					"adapter": RenderingServer.get_video_adapter_name(),
					"renderer": RenderingServer.get_current_rendering_method()
				}
			)
		)
		if sec >= duration:
			get_tree().quit()
