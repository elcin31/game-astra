extends SceneTree
# Fixed camera path indexed by completed frames, not wall time.
# Use a fresh process for each profile and for the no-fire control.
const Stats = preload("res://game/diagnostics.gd")
var level := 0
var near := true


func _initialize():
	if (
		not OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
		or DisplayServer.get_name() == "headless"
	):
		quit(2)
		return
	level = 1 if "low" in OS.get_cmdline_user_args() else 0
	near = not "off" in OS.get_cmdline_user_args()
	run.call_deferred()


func run():
	var start = Time.get_ticks_msec()
	var g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	# The mobile camera path does not use pointer capture on the host.
	g.options.touch = true
	g.options.profile = level
	g.options.configure(g.world)
	g.launch()
	g.hud.hide()
	var w = g.world
	if not near:
		for flame in w.fires:
			flame.hide()
		w.fires.clear()
	var setup = Time.get_ticks_msec() - start
	var cam = g.cam
	var focus = Vector3(3.4, .63, 4.)
	await RenderingServer.frame_post_draw
	var mark = Time.get_ticks_usec()
	for lap in [1, 2]:
		var samples = PackedFloat64Array()
		var draws = 0
		var count = 0
		var peak = 0.
		var rss = 0
		var slowest = 0
		for i in range(96):
			var t = smoothstep(0., 1., clampf(i / 34., 0., 1.))
			var turn = smoothstep(33., 69., i) * PI * 1.76
			var retreat = smoothstep(68., 95., i)
			cam.position = (
				focus
				+ Vector3(-1.9, .68, 1.62).rotated(Vector3.UP, turn)
				+ Vector3(-1.05, .46, 5.6) * (1. - t + retreat)
			)
			cam.look_at(focus)
			g.mission.simulate(1. / 30, Vector3.ZERO, false, cam)
			await RenderingServer.frame_post_draw
			var now = Time.get_ticks_usec()
			var ms = (now - mark) * .001
			samples.append(ms)
			if ms > peak:
				peak = ms
				slowest = i
			draws = maxi(
				draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			)
			count = maxi(
				count, int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
			)
			rss = maxi(rss, int(Performance.get_monitor(Performance.MEMORY_STATIC)))
			mark = now
		var r = Stats.summary(samples)
		r.merge(
			{
				"lap": lap,
				"preset": g.options.PRESETS[level],
				"tier": g.options.level,
				"fire": near,
				"scale": root.scaling_3d_scale,
				"setup_ms": setup,
				"peak_frame": slowest,
				"draws": draws,
				"objects": count,
				"static_MB": rss / 1e6,
				"approach_ms": Stats.summary(samples.slice(0, 34)).max_ms,
				"turn_ms": Stats.summary(samples.slice(34, 70)).max_ms,
				"return_ms": Stats.summary(samples.slice(70, 96)).max_ms,
				"adapter": RenderingServer.get_video_adapter_name(),
				"renderer": RenderingServer.get_current_rendering_method()
			}
		)
		print("FIRE_PATH ", JSON.stringify(r))
		mark = Time.get_ticks_usec()
	g.music.silence()
	OS.delay_msec(140)
	for i in range(6):
		await process_frame
	quit()
