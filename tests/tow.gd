extends "res://tests/run.gd"
var film: bool = "film" in OS.get_cmdline_user_args()


func shot(label: String):
	if film:
		await RenderingServer.frame_post_draw
		expect(
			(
				root.get_texture().get_image().save_jpg(
					OS.get_environment("ROMA_FRAMES") + "/" + label + ".jpg", .96
				)
				== OK
			),
			label
		)


func trial(mode: String):
	g.launch()
	var m = g.mission
	m.story.path = m.story.Archive.PATHS[mode]
	m.story.saga = m.story.Archive.begin(mode)
	m.story.saga.flags["channel"] = int(mode == "alt")
	m.Annals.travel(m, "harpax")
	g.act("skip")
	await physics_frame
	for i in range(2):
		await walk_to(m.objective(), 1.42)
		g.act("use")
		var caught := false
		for k in range(350):
			await physics_frame
			var a = m.arc
			var rig = a.work.grapnel
			var target: Vector3 = Vector3(10., 1., -9.) if i else m.objective()
			var diff: Vector3 = target - m.hero.position
			g.cam.yaw = lerp_angle(g.cam.yaw, atan2(-diff.x, -diff.z), .14)
			g.cam.pitch = .13 if i == 1 else .27
			m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
			g.cam.follow(m.hero, 1. / 60.)
			m.hud(g.hud, g.cam)
			if i == 1:
				var gap = rig.rope.to_global(Vector3.RIGHT).distance_to(
					rig.hook.to_global(Vector3(-1.15, 0., 0.))
				)
				expect(gap < .001, "ring connection")
				if k == 45:
					await shot("throw")
				if k == 147:
					await shot("tow")
				caught = caught or rig.struck
			if a.state.step != i:
				break
		expect(m.arc.state.step == i + 1, "step")
		if i == 1:
			expect(caught, "strike")
	var before = m.arc.work.grapnel.hulk.position
	g.launch(m.story.read_slot(0, 11))
	await physics_frame
	expect(
		m.arc.work.grapnel.hulk.position.is_equal_approx(before) and before.x < 14., "restored tow"
	)
	print("TARGET ", mode, " ", before)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	g.options.touch = true
	await trial("hist")
	if not film:
		await trial("alt")
	g.music.silence()
	OS.delay_msec(190)
	print("TOW ", checks, " FAILED ", errors)
	quit(int(errors > 0))
