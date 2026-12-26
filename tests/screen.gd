extends "res://tests/run.gd"
# Exercise the new panels in landscape. The game uses a 1280x720 logical canvas.
const Scenes = preload("res://game/books/hearings.gd").SCENES
const Jobs = preload("res://game/errands.gd")


func bounds(kind: String):
	for i in range(3):
		await process_frame
	var ui = g.hud
	expect(ui.page == kind, kind + " page")
	var area = Rect2(Vector2.ZERO, ui.size)
	expect(
		area.encloses(ui.panel.get_rect()),
		kind + " overflow " + str(ui.panel.get_rect()) + " screen " + str(ui.size)
	)
	for child in ui.panel.get_children():
		if child is Button or child is Label:
			expect(
				child.text != "" and area.encloses(child.get_global_rect()), kind + " " + child.text
			)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.options.touch = true
	g.launch()
	var m = g.mission
	m.story.saga = m.story.Archive.begin("hist")
	m.story.path = m.story.Archive.PATHS.hist
	for en in [false, true]:
		g.options.english = en
		for px in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(960, 540)]:
			root.size = px
			await process_frame
			for id in Scenes:
				m.Annals.travel(m, id)
				for k in range(4):
					await bounds("cinema")
					expect(g.director.caption.text == Scenes[id][k][int(en)], "subtitle " + id)
					g.director.tick(g, 4.701)
				expect(g.hud.page == "play", "release")
				g.act("pause")
				await bounds("pause")
				g.act("company")
				await bounds("company")
			for key in Jobs.LOCAL:
				m.Annals.travel(m, Jobs.LOCAL[key][0])
				g.act("skip")
				g.act("pause")
				g.act("tasks")
				await bounds("tasks")
				g.act("map")
				await bounds("map")
			print("LAYOUT ", "EN" if en else "RU", " ", px, " logical ", g.hud.size)
	g.music.silence()
	print("SCREEN ", checks, " FAILED ", errors)
	quit(int(errors > 0))
