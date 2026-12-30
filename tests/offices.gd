extends "res://tests/harbour_menu.gd"
# Read the genuine checkpoints from tour.gd. A separate expectation table
# catches incorrect office transfers even if the UI and save logic agree.
const OFFICES = {
	"caesar": ["harbour", "truce", "triumph", "petition"],
	"octavian":
	[
		"will",
		"pact",
		"winter",
		"brundisium",
		"donations",
		"fall",
		"ballot",
		"consuls",
		"settlement"
	],
	"augustus": ["marble", "accounts"],
	"antony": ["tarsus", "surety"],
	"agrippa": ["basin", "harpax"],
	"pompey": ["capitol"],
}
const Point = preload("res://ui/checkpoint.gd")
const Scenes = preload("res://game/books/catalog.gd")


func expected(scene: String) -> String:
	for who in OFFICES:
		if scene in OFFICES[who]:
			return who
	return ""


func audit(mode: String):
	var m = g.mission
	var storage = m.Campaign.new()
	storage.path = storage.Archive.PATHS[mode]
	var original = storage.read_slot(0, 11)
	var ids = []
	var points = 0
	var seen = {}
	var last = ""
	for j in range(500, 1000):
		var data = storage.read_slot(j, 11)
		if not data or data.saga.get("done", false):
			break
		points += 1
		var place = data.saga.place
		var who = expected(place)
		var entry = Scenes.scene(place)
		for lang in [0, 1]:
			g.options.english = bool(lang)
			var line = Point.describe(data, g.hud)
			expect(line[1] == entry[5][lang], "label " + place)
			var steps = str(data.saga.step + 1) + "/" + str(entry[8].size())
			expect(line[2].begins_with(steps), "step " + place)
			if who:
				expect(line[0] == storage.Archive.ROLES[who][lang], "identity " + place)
		if last and last != place:
			var handoff = storage.read_slot(j - 1, 11)
			handoff.destination = place
			var label = Point.describe(handoff, g.hud)
			expect(label[1] == entry[5][1] and label[2].begins_with("1/"), "transfer " + place)
			if who:
				expect(label[0] == storage.Archive.ROLES[who][1], "incoming " + who)
		last = place
		if not who or seen.has(place):
			continue
		seen[place] = true
		ids.append(place)
		var n = ids.size()
		g.options.english = mode == "alt"
		root.size = [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 720)][n % 3]
		expect(storage.save(0, data), "promote " + place)
		await click("HISTORICA   /   ALTERNATIVA")
		for btn in g.hud.panel.get_children():
			if btn is Button:
				expect(g.hud.get_global_rect().encloses(btn.get_global_rect()), "bounds " + place)
				expect(btn.size.x >= btn.get_minimum_size().x, "text " + place)
		await click(
			(
				("HISTORICA   ·   Продолжить" if mode == "hist" else "ALTERNATIVA   ·   Continue")
				+ "   ·   "
				+ storage.Archive.ROLES[who][int(mode == "alt")]
			)
		)
		expect(
			g.hud.page == "play" and m.hero.office == who and m.hero.subjective, "office " + place
		)
		expect(
			(
				m.story.saga == data.saga
				and m.story.cargo == data.cargo
				and m.story.coins == data.coins
			),
			"restore " + place
		)
		expect(m.hero.position.distance_to(data.army[0][0]) < .01, "spawn " + place)
		expect("hit" not in g.hud.controls(), "no field sword " + place)
		print("OFFICE ", mode, " ", place, " ", who)
		g.act("return_title")
	expect(points > 0 and original and not ids.is_empty(), "tour archives")
	if original:
		expect(storage.save(0, original), "restore ending")
	print("AUDIT ", mode, " ", points, " points ", ids.size(), " offices")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	g.set_physics_process(false)
	for mode in OS.get_cmdline_user_args():
		await audit(mode)
	g.music.silence()
	OS.delay_msec(190)
	print("OFFICES ", checks, " FAILED ", errors)
	quit(int(errors > 0))
