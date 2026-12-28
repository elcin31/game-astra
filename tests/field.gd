extends SceneTree
var g
var checks := 0
var failed := 0


func _initialize():
	if (
		OS.get_environment("XDG_DATA_HOME") == ""
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func verify(ok: bool, what: String):
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", what)


const Catalog = preload("res://game/books/catalog.gd")


func bounds():
	for i in range(3):
		await process_frame
	var rect = g.hud.panel.get_rect()
	verify(Rect2(Vector2.ZERO, g.hud.size).encloses(rect), g.hud.page + " overflow " + str(rect))
	for b in g.hud.panel.get_children():
		if b is Button:
			verify(b.text != "" and not b.text.begins_with("bout"), "missing string " + b.text)


func validate_books():
	var seen = {}
	for book in Catalog.BOOKS:
		for id in book.MAP:
			var entry = book.MAP[id]
			verify(not seen.has(id), "unique " + id)
			seen[id] = true
			verify(
				entry.size() == 9 and ResourceLoader.exists("res://art/" + entry[1] + ".glb"),
				"map " + id
			)
			verify(
				(
					(id in ["procession", "consuls", "treaty", "wake", "capitol", "arrears"] and not entry[4])
					or not Catalog.scene(entry[4]).is_empty()
				),
				"successor " + id
			)
			for step in entry[8]:
				match step[0]:
					"talk":
						verify(not Catalog.vote(step[4]).is_empty(), "valid debate " + step[4])
					"escort":
						verify(
							step[1] in [3, 4, 5] and abs(step[4]) <= 7 and abs(step[5]) <= 16,
							"escort"
						)
					"sea":
						verify(step[5] >= 1 and step[5] <= 10, "ship quota")
					_:
						verify(
							abs(step[1]) <= 7 and step[2] >= -16 and step[2] <= 8,
							"reachable bounds"
						)
	for alt in [false, true]:
		var id = "nile"
		var numbers = []
		for i in range(100):
			if not id:
				break
			var entry = Catalog.scene(id)
			if entry[0] not in numbers:
				numbers.append(entry[0])
			id = "refuge" if alt and id == "ides" else entry[4]
		verify(not id and numbers == range(2, 11), "connected chronology")


func run():
	validate_books()
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	var m = g.mission
	var h = m.Campaign.new()
	h.path = h.Archive.PATHS.hist
	var battle = h.read_slot(103, 11)
	if not battle:
		printerr("Requires tests/tour.gd -- hist")
		quit(2)
		return
	for en in [false, true]:
		g.options.english = en
		for pixels in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(960, 540)]:
			root.size = pixels
			await process_frame
			g.launch(battle)
			g.act("pause")
			await bounds()
			for page in [
				"records",
				"vita",
				"vita_next",
				"vita_prev",
				"company",
				"atlas",
				"basin",
				"local_map",
				"atlas",
				"atlas_page"
			]:
				g.act(page)
				await bounds()
			g.page("pause")
			g.act("company")
			var wallet = m.story.coins
			var before_ration = m.story.saga.get("morale", 2)
			g.act("issue_ration")
			g.act("issue_ration")
			g.act("issue_spears")
			g.act("issue_ride" if en else "issue_bow")
			verify(
				m.story.coins == wallet - 3 and m.friends[1].archetype == "spearman",
				"issue and prevent duplicate"
			)
			var saved = m.story.read_slot(0, 11)
			g.launch(saved)
			verify(
				m.story.saga.morale == mini(5, before_ration + 1) and m.friends[1].reach > 2.45,
				"morale and formation"
			)
			verify(m.hero.horse != null if en else m.hero.outfit.bow != null, "retained field role")
			for k in range(6):
				g.act("orders")
				verify(m.ai.order == (k + 1) % 6, "cycling orders")
			g.act("o5")
			verify(m.save(1) and m.story.read_slot(1, 11).order == 5, "saved line order")
			g.launch(h.read_slot(102, 11))
			verify(m.market_open(), "foreign market")
			g.page("debate")
			await bounds()
			g.page("play")
			g.act("return_title")
			g.page("yard")
			await bounds()
	g.act("bout6")
	var u = m.enemies[0]
	var hp = u.hp
	g.act("hit")
	for i in range(95):
		await physics_frame
		m.simulate(1. / 60, Vector3.ZERO, false, g.cam)
	verify(u.hp < hp, "arrow hit")
	g.act("bout7")
	verify(m.hero.horse != null, "cavalry")
	for i in range(122):
		await physics_frame
		if i % 16 == 0:
			g.act("hit")
		var vector = m.hero.position.direction_to(m.enemies[0].position)
		m.simulate(1. / 60, vector, false, g.cam)
	verify(m.hero.zone_hits > 0, "mounted strike")
	g.act("return_title")
	g.launch(h.read_slot(102, 11))
	for i in range(210):
		await physics_frame
		if m.vendor() == 0:
			break
		m.simulate(1. / 60, m.hero.position.direction_to(m.trader(4).position), false, g.cam)
	g.act("use")
	verify(g.hud.page == "goods", "walk to Alexandrian smith")
	if g.hud.page == "goods":
		var before = m.story.coins
		g.act("purchase")
		verify(m.story.coins < before and m.story.cargo.bag.get("ensis") == 1, "local purchase")
	print("FIELD ", checks, " FAILED ", failed)
	g.music.silence()
	OS.delay_msec(130)
	for i in range(8):
		await process_frame
	quit(int(failed > 0))
