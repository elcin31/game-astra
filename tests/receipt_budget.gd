extends SceneTree
# Feed the same manual save from docs/results096 into each exported Android asset pack.
# Sample the standing player at the counter or the start of basin. Only the camera yaws.
const Stats = preload("res://game/diagnostics.gd")


func _initialize():
	if (
		OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
		or OS.get_environment("ROMA_TEST_HOME").is_empty()
		or DisplayServer.get_name() == "headless"
	):
		quit(2)
		return
	run.call_deferred()


func run():
	var g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.options.profile = 1
	g.options.touch = true
	g.options.configure(g.world)
	var m = g.mission
	var storage = m.Campaign.new()
	storage.path = storage.Archive.PATHS.hist
	var checkpoint = storage.read_slot(3, 11)
	if not checkpoint or checkpoint.saga.step != 1 or checkpoint.saga.place != "will":
		quit(3)
		return
	g.launch(checkpoint)
	var port := "PORT" in OS.get_cmdline_user_args()
	if port:
		m.Annals.travel(m, "basin")
		g.act("skip")
		if m.story.saga.place != "basin" or m.arc.mandate.role != "agrippa" or g.hud.page != "play":
			quit(5)
			return
	var views := "VIEW" in OS.get_cmdline_user_args()
	var samples = PackedFloat64Array()
	var peak = 0
	var peak_objects = 0
	var peak_triangles = 0
	var data: Dictionary
	var mark := Time.get_ticks_usec()
	for i in range(-6, 1 if views else 60):
		g.cam.yaw = .72 * sin(maxi(i, 0) * TAU / 60.)
		g.cam.pitch = .17
		m.simulate(1. / 30., Vector3.ZERO, false, g.cam)
		g.cam.follow(m.hero, 1. / 30.)
		m.hud(g.hud, g.cam)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if i >= 0:
			samples.append((now - mark) * .001)
			data = g.diagnostic.readings(g.world, m, g.options)
			peak = maxi(peak, data.draws)
			peak_objects = maxi(peak_objects, data.objects)
			peak_triangles = maxi(
				peak_triangles,
				int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			)
		mark = now
	if views:
		var location := OS.get_environment("ROMA_DESK")
		var version = ProjectSettings.get_setting("application/config/version")
		var frame = root.get_texture().get_image()
		if frame.save_jpg(location + "/desk-" + version + ".jpg", .96) != OK:
			quit(4)
			return
		print(
			"VIEW ",
			JSON.stringify({"version": version, "size": str(frame.get_size()), "angle": g.cam.yaw})
		)
		g.music.silence()
		OS.delay_msec(160)
		quit(0)
		return
	var out = Stats.summary(samples)
	out.merge(
		{
			"adapter": RenderingServer.get_video_adapter_name(),
			"renderer": RenderingServer.get_current_rendering_method(),
			"version": ProjectSettings.get_setting("application/config/version"),
			"max_draws": peak,
			"max_objects": peak_objects,
			"max_primitives": peak_triangles,
			"last": data
		}
	)
	if port:
		out["start_point"] = str(m.hero.position)
		out["episode"] = m.story.saga.place
	print("PORT " if port else "DESK ", JSON.stringify(out))
	# Optional evidence after the sample window. Never time the readback or JPEG.
	var output := OS.get_environment("ROMA_DESK")
	if not output.is_empty():
		var version = ProjectSettings.get_setting("application/config/version")
		g.cam.yaw = .0
		g.cam.follow(m.hero, .6)
		g.cam.reset_physics_interpolation()
		m.hud(g.hud, g.cam)
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		var prefix := "/port-" if port else "/turn-"
		if frame.save_jpg(output + prefix + version + ".jpg", .96) != OK:
			quit(4)
			return
	g.music.silence()
	OS.delay_msec(160)
	quit(int(not m.hero.subjective or peak == 0 or data.profile != "Low"))
