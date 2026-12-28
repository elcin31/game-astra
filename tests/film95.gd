extends "res://tests/run.gd"
# Cinematic takes and objective play against the running game. Set up a fresh
# campaign at each cut. Keep the camera, animation and HUD in the engine.
var frames := OS.get_environment("ROMA_FRAMES")
var quick := "quick" in OS.get_cmdline_user_args()


func still(key: String):
	await process_frame
	await RenderingServer.frame_post_draw
	var filename = frames + "/" + key + ".jpg"
	expect(root.get_texture().get_image().save_jpg(filename, .96) == OK, "frame " + key)
	print("TAKE ", key, " ", g.hud.page)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	g.options.english = false
	g.options.touch = true
	g.launch()
	var m = g.mission
	for id in ["triumph", "will", "basin"]:
		m.story.saga = m.story.Archive.begin("hist")
		m.story.path = m.story.Archive.PATHS.hist
		m.story.saga.flags["register"] = 0
		m.Annals.travel(m, id)
		expect(g.hud.page == "cinema", id)
		for j in range(1, 150 if id == "will" else 71):
			g.director.tick(g, 1. / 15.)
			if j in [19, 58, 117]:
				await still(id + str(j))
			elif not quick or j % 32 == 0:
				await process_frame
		g.act("skip")
		for stage in range(2 if id == "will" else 1):
			for i in range(305):
				await physics_frame
				var diff: Vector3 = m.objective() - m.hero.position
				var arrive = diff.length() < 1.52
				g.cam.yaw = lerp_angle(g.cam.yaw, atan2(-diff.x, -diff.z), .057)
				g.cam.pitch = lerpf(g.cam.pitch, .34 if arrive else .19, .035)
				m.simulate(1. / 60., Vector3.ZERO if arrive else diff.normalized(), false, g.cam)
				g.cam.follow(m.hero, 1. / 60.)
				m.hud(g.hud, g.cam)
				if arrive:
					break
				if i == 90:
					await still(id + "-road" + str(stage))
			await still(id + "-goal" + str(stage))
			g.act("use")
			if id == "basin":
				for i in range(110):
					await physics_frame
					m.simulate(1. / 60., Vector3.ZERO, false, g.cam)
					m.hud(g.hud, g.cam)
				expect(m.arc.task[0] == "sound", "windlass")
				await still("channel")
			if id == "triumph":
				expect(g.hud.page == "debate", "hear Caesar")
				for f in range(10):
					await process_frame
				await still("proposal")
			for i in range(2 if quick else 30):
				await process_frame
	g.music.silence()
	print("FILM ", checks, " FAILED ", errors)
	quit(int(errors > 0))
