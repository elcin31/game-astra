extends "res://tests/run.gd"
var preview := "preview" in OS.get_cmdline_user_args()
var film := "film" in OS.get_cmdline_user_args()
var output := OS.get_environment("ROMA_FRAMES")
const dt := 1. / 60.


func frame(move := Vector3.ZERO, facing = null, pitch := .19):
	await physics_frame
	var m = g.mission
	m.simulate(dt, move, false, g.cam)
	if facing != null:
		var rel: Vector3 = facing - m.hero.position
		g.cam.yaw = lerp_angle(g.cam.yaw, atan2(-rel.x, -rel.z), .089)
	g.cam.pitch = lerpf(g.cam.pitch, pitch, .081)
	g.cam.follow(m.hero, dt)
	m.hud(g.hud, g.cam)


func photo(name: String):
	if not preview and not film:
		return
	g.cam.reset_physics_interpolation()
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_jpg(output + "/" + name + ".jpg", .96) == OK, name)


func walk(to: Vector3):
	for k in range(600):
		var diff: Vector3 = to - g.mission.hero.position
		if diff.length() < 1.29:
			for i in range(8):
				await frame(Vector3.ZERO, to)
			return
		await frame(diff.normalized(), to)
	expect(false, "route to " + str(to))


func trip(mode: String, option: int):
	g.options.english = option == 1
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin(mode)
	m.story.saga.fund = 8
	m.story.path = m.story.Archive.PATHS[mode]
	m.Annals.travel(m, "basin")
	expect(g.hud.page == "cinema", "arrival")
	if film:
		for t in range(330):
			if g.hud.page != "cinema":
				break
			g.director.tick(g, 1. / 15.)
			if t == 116:
				await photo("council")
			else:
				await process_frame
	else:
		g.act("skip")
	for i in range(12):
		await frame()
	expect(m.hero.subjective and m.arc.mandate.role == "agrippa", "first-person Agrippa")
	expect(m.world.zone.get_meta("district") == "portus", "dedicated harbour")
	await photo("slips")
	await walk(m.objective())
	g.act("use")
	for t in range(90):
		await frame()
		if m.story.saga.step == 1:
			break
	expect(m.arc.task[0] == "sound", "winch")
	if not film and not preview:
		g.act("orders")
		expect(m.arc.state.invoked, "extra hands")
	for k in range(3):
		var line = m.arc.mandate.survey
		var i = [0, 1, 2][k] if option == 0 else [2, 0, 1][k]
		var point: Vector3 = line.MARKS[i]
		await walk(point)
		var rig = line.rigs[i]
		for t in range(23):
			await frame(Vector3.ZERO, rig.position, .14)
		if k == 0:
			await photo("davit")
		expect(m.prompt == "measure" and m.objective() == point, "in reach")
		if k == 0 and not film and not preview:
			g.act("use")
			for t in range(47):
				await frame(Vector3.LEFT)
			expect(line.running == -1 and not m.arc.state.get("soundings", []), "withdraw")
			await walk(point)
			g.act("use")
			for t in range(19):
				await frame()
			expect(m.save(2), "manual mid-cast")
			g.launch(m.story.read_slot(2, 11))
			await frame()
			line = m.arc.mandate.survey
			rig = line.rigs[i]
			expect(line.running == -1 and not m.arc.state.get("soundings", []), "no partial credit")
		g.act("use")
		var peak := 0.
		for tick in range(200):
			await frame(Vector3.ZERO, rig.position + Vector3.RIGHT * .5, .21)
			if tick == 15:
				g.act("use")
			peak = maxf(peak, -rig.get_node("Plummet").position.y + .29 - .32)
			if tick == 26 and k == 0:
				await photo("lead")
			if line.running < 0:
				break
		expect(absf(peak - line.DEPTH[i] * line.CUBIT) < .001, "depth " + str(peak))
		var slot = m.story.read_slot(0, 11)
		expect(slot.saga.soundings.size() == k + 1 and slot.saga.soundings[k] == i, "order")
		print("LEAD ", mode, " ", i, " depth=", peak, " saved=", slot.saga.soundings)
		if k == 0:
			await photo("reading")
			if preview:
				return
		if not film:
			g.launch(slot)
			await frame()
			expect(m.arc.mandate.survey.rigs[i].get_node("Gauge").visible, "restored colour")
	expect(m.arc.task[0] == "talk", "report")
	await walk(m.objective())
	g.act("use")
	expect(g.hud.page == "debate", "channel")
	if film:
		for i in range(39):
			await process_frame
	g.act("vote" + str(option))
	expect(m.arc.task[0] == "exit" and m.arc.state.flags.channel == option, "route")
	var training = m.arc.mandate.survey
	for t in range(240):
		await frame(Vector3.ZERO, training.vessel.position, .095)
		if t == 163:
			await photo("training")
	expect(training.vessel.position.z < 0., "launch")
	expect(training.freight[0].visible == (option == 1), "cargo")
	if film:
		return
	await walk(m.objective())
	g.act("use")
	expect(
		m.arc.state.place == "harpax" and m.arc.task[6] == ("Crate" if option else "Planks"),
		"shipyard result"
	)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.options.profile = 1
	g.options.configure(g.world)
	await trip("hist", 0)
	if not film and not preview:
		await trip("alt", 1)
	g.music.silence()
	OS.delay_msec(190)
	print("PILOTS ", checks, " FAILED ", errors)
	quit(int(errors > 0))
