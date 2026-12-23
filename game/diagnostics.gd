extends Label
# Sample wall time, not the clamped physics delta. Never invent GPU/thermal data.
const MODES = ["off", "near", "six", "night"]
const REPORT = "user://roma-benchmark.json"
var active := false
var sequence := 0
var report: Dictionary = {}
var frames := PackedFloat64Array()
var start := 0
var last := 0
var refresh := 0
var peak_draws := 0
var peak_memory := 0.
var metrics: Dictionary = {}
var stop: Button
var world
var mission
var camera
var options
var finished := false
var seconds := 10.
var setup_ms := 0
var paused_at := 0
var recent := ""
signal complete


func _ready():
	position = Vector2(22, 130)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(.017, .027, .039, .82)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	add_theme_stylebox_override("normal", style)
	add_theme_font_size_override("font_size", 16)
	add_theme_color_override("font_color", Color("f7d8a4"))
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	if FileAccess.file_exists(REPORT):
		recent = FileAccess.get_file_as_string(REPORT)


func readings(w, m, opts) -> Dictionary:
	var viewport = w.get_viewport()
	var pixels := Vector2(get_window().size)
	var lights := int(w.sun.is_visible_in_tree())
	for lamp in m.daylight.lanterns:
		if lamp.is_visible_in_tree():
			lights += 1
	var actors: int = m.crowd.residents.filter(func(x): return x.is_visible_in_tree()).size()
	for unit in m.roster:
		if unit.slot != 0 and unit.hp > 0 and unit.is_visible_in_tree():
			actors += 1
	var particles := 0
	for emitter in w.get_tree().get_nodes_in_group("particles"):
		if emitter.emitting and emitter.is_visible_in_tree():
			particles += 1
	var scale: float = viewport.scaling_3d_scale
	return {
		"actors": actors,
		"lights": lights,
		"particles": particles,
		"profile": opts.PRESETS[opts.profile],
		"level": opts.PRESETS[opts.level + 1],
		"pixels": str(Vector2i((pixels * scale).round())),
		"window": str(get_window().size),
		"scale": scale,
		"draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"objects": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"memory_mb": OS.get_static_memory_usage() / 1e6
	}


func update(w, m, opts):
	var now := Time.get_ticks_usec()
	if not active and not opts.overlay:
		hide()
		last = 0
		return
	if last == 0:
		last = now
		return
	var ms: float = (now - last) / 1000.
	last = now
	if active:
		var elapsed: float = (now - start) / 1e6
		if elapsed >= 1.:
			frames.append(ms)
			peak_draws = maxi(
				peak_draws,
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			)
			peak_memory = maxf(peak_memory, OS.get_static_memory_usage() / 1e6)
			if elapsed >= 1. + seconds and frames.size() > 1:
				var entry := summary(frames)
				entry.merge(readings(w, m, opts))
				entry.merge({"peak_draws": peak_draws, "peak_memory_mb": peak_memory})
				report.runs[MODES[sequence]] = entry
				sequence += 1
				if sequence >= MODES.size():
					recent = JSON.stringify(report, "  ")
					var file = FileAccess.open(REPORT, FileAccess.WRITE)
					if file:
						file.store_string(recent)
						file.close()
					finished = true
					complete.emit()
					return
				begin_phase()
	if now < refresh:
		return
	refresh = now + 350000
	metrics = readings(w, m, opts)
	var mem := "%.1f MB" % metrics.memory_mb if metrics.memory_mb > 0 else "—"
	text = (
		"%s / %s   %s\n%d FPS   %.1f ms   %s\nNPC %d    Obj %d    Draw %d\nLights %d    Particles %d"
		% [
			metrics.profile,
			metrics.level,
			metrics.pixels,
			Engine.get_frames_per_second(),
			ms,
			mem,
			metrics.actors,
			metrics.objects,
			metrics.draws,
			metrics.lights,
			metrics.particles
		]
	)
	if active:
		text += (
			"\n%d / 4    %s    %.1f s"
			% [sequence + 1, MODES[sequence], maxf(0, seconds + 1 - (now - start) / 1e6)]
		)
	reset_size()
	show()


static func summary(samples: PackedFloat64Array) -> Dictionary:
	var f := samples.duplicate()
	f.sort()
	var n := f.size()
	var k := ceili(n * .01)
	var worst := 0.
	var total := 0.
	for i in range(n):
		total += f[i]
		if i >= n - k:
			worst += f[i]
	return {
		"frames": n,
		"fps": n * 1000. / total,
		"low_1": 1000. * k / worst,
		"p95_ms": f[ceili(.95 * n) - 1],
		"p99_ms": f[ceili(.99 * n) - 1],
		"max_ms": f[-1]
	}


func begin_phase():
	frames.clear()
	peak_draws = 0
	peak_memory = 0
	start = Time.get_ticks_usec()
	last = start
	for fx in world.fires:
		fx.visible = sequence >= 2 or (sequence == 1 and fx.position == Vector3(3.4, .28, 4))
	mission.daylight.begin_for_probe(world, 23. if sequence == 3 else 16.5, camera.position)


func enter(game):
	active = true
	finished = false
	sequence = 0
	var then = Time.get_ticks_msec()
	world = preload("res://world/valley.gd").new()
	mission = preload("res://game/mission.gd").new()
	camera = preload("res://game/orbit.gd").new()
	options = game.options
	game.remove_child(game.mission)
	game.remove_child(game.world)
	game.add_child(world)
	game.add_child(mission)
	game.add_child(camera)
	mission.prepare(world)
	options.apply(world)
	camera.current = true
	camera.fov = 55
	camera.position = Vector3(1.5, 1.11, 5.62)
	camera.look_at(Vector3(3.4, .59, 4))
	stop = Button.new()
	stop.text = game.hud.word("back")
	stop.custom_minimum_size = Vector2(182, 57)
	stop.position = Vector2(game.hud.size.x - 211, 24)
	stop.pressed.connect(func(): complete.emit())
	get_parent().add_child(stop)
	stop.grab_focus()
	setup_ms = Time.get_ticks_msec() - then
	report = {
		"version": ProjectSettings.get_setting("application/config/version"),
		"os": OS.get_name(),
		"cpu": OS.get_processor_name(),
		"threads": OS.get_processor_count(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"renderer": RenderingServer.get_current_rendering_method(),
		"setup_ms": setup_ms,
		"runs": {}
	}
	begin_phase()


func leave(game):
	active = false
	for node in [stop, camera, mission, world]:
		node.get_parent().remove_child(node)
		node.queue_free()
	camera = null
	mission = null
	world = null
	stop = null
	game.add_child(game.world)
	game.add_child(game.mission)
	game.cam.current = true
	hide()
	last = 0


func suspend(on: bool):
	if on:
		paused_at = Time.get_ticks_usec()
	elif paused_at:
		start += Time.get_ticks_usec() - paused_at
		paused_at = 0
		last = 0
