extends "res://tests/run.gd"
# Ordinary first-person frames of the bread commission, followed by two views
# from a fixed observation camera. The actors, rigs and ship are never repositioned.
const DT := 1. / 60.


func shot(id: String):
	g.cam.reset_physics_interpolation()
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	expect(frame.save_jpg(OS.get_environment("ROMA_FRAMES") + "/" + id + ".jpg", .96) == OK, id)
	print("PICTURE ", id, " ", frame.get_size(), " ", g.cam.position)


func look_to(target: Vector3):
	var m = g.mission
	var offset: Vector3 = target - m.hero.position
	g.cam.yaw = atan2(-offset.x, -offset.z)
	g.cam.pitch = .18
	g.cam.follow(m.hero, .6)
	m.hud(g.hud, g.cam)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 1
	g.options.configure(g.world)
	g.launch()
	var m = g.mission
	m.story.path = m.story.Archive.PATHS.hist
	m.story.saga = m.story.Archive.begin("hist")
	m.story.saga.flags["miller"] = 0
	m.Annals.travel(m, "basin")
	g.act("skip")
	await physics_frame
	g.act("pause")
	g.act("tasks")
	g.act("track_vigilia")
	var oven = m.Jobs.location(m.story, "vigilia")
	await walk_to(oven, 1.46)
	look_to(oven)
	await shot("oven")
	g.act("use")
	var table = m.Jobs.location(m.story, "vigilia")
	await walk_to(oven.lerp(table, .57), .6)
	look_to(table)
	await shot("watch")
	await walk_to(table, 1.43)
	g.act("use")
	expect(m.story.cargo.jobs.vigilia == 2, "delivery")
	m.Annals.travel(m, "harpax")
	g.act("skip")
	await physics_frame
	for i in range(2):
		await walk_to(m.objective(), 1.42)
		g.act("use")
		for t in range(350):
			await physics_frame
			m.simulate(DT, Vector3.ZERO, false, g.cam)
			if i == 1 and t in [40, 246]:
				g.hud.hide()
				g.cam.fov = 49.
				g.cam.position = Vector3(7.7, 5.6, .84)
				g.cam.look_at(Vector3(10., 1., -8.))
				var target = m.arc.work.grapnel.hulk.position
				print("HULK ", t, " ", target)
				await shot("flight" if t == 40 else "alongside")
			if m.arc.state.step != i:
				break
		expect(m.arc.state.step == i + 1, "deck exercise")
	g.music.silence()
	OS.delay_msec(190)
	print("DOCK ", checks, " FAILED ", errors)
	quit(int(errors > 0))
