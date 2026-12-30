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


var en := false
var route := ""


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.set_process(false)
	var m = g.mission
	en = "alt" in OS.get_cmdline_user_args()
	g.options.english = en
	route = "alt" if en else "hist"
	var args = OS.get_cmdline_user_args()
	var relief = "relief" in args
	var pompey = en and "pompey" in args
	var eastern = en and "east" in args
	var republic = en and "republic" in args
	var rescue = en and "admit" not in args
	var spare = "reserve" not in args
	var watch = (en and "water" not in args) or "watch" in args
	m.story.path = m.story.Archive.PATHS[route]
	var data = m.story.read_slot(97, 11)
	if not data:
		printerr("Requires the Pharsalus checkpoint from tests/run.gd")
		quit(2)
		return
	g.launch(data)
	verify(m.story.saga.mode == route, "campaign path")
	g.act("pompeian" if pompey else "sail_east")
	var prior = ""
	var steps = 0
	var turns = 0
	var pages = []
	var time = 0
	for iteration in range(82000):
		await physics_frame
		var s = m.story
		var a = m.arc
		if not a:
			verify(false, "no arc")
			break
		var key = s.saga.place + " " + str(s.saga.step)
		if prior != key:
			time = 0
			steps += 1
			print(key, " ", a.task[0], " hp ", m.hero.hp, " ", g.hud.page)
			prior = key
			verify(m.crowd.is_visible_in_tree() == (m.navy == null), "crowd boundary " + key)
			var saved = s.read_slot(0, 11)
			verify(saved.get("saga", {}) == s.saga, "checkpoint " + key)
			if not saved:
				break
			verify(s.save(499 + steps, saved), "archive " + key)
			if s.saga.step == 0:
				var prior_save = s.read_one(s.path + "0.bak", 11)
				verify(prior_save.get("destination") == s.saga.place, "transaction " + key)
				if prior_save.has("destination"):
					g.launch(prior_save)
					verify(
						(
							m.story.saga == saved.saga
							and m.story.coins == saved.coins
							and m.story.bandages == saved.bandages
							and m.story.cargo == saved.cargo
						),
						"replay transition " + key
					)
					continue
			if s.saga.step > 0 and s.saga.step % 2:
				g.launch(saved)
				verify(m.story.saga == s.saga, "reload " + key)
				continue
		time += 1
		if time > 2800 or g.hud.page == "lost":
			verify(
				false,
				(
					"blocked "
					+ key
					+ " "
					+ g.hud.page
					+ " "
					+ str(m.hero.position)
					+ " target "
					+ str(m.objective())
				)
			)
			break
		if g.hud.page == "laurels":
			verify(s.saga.get("done", false), "complete")
			break
		if g.hud.page == "cinema":
			if not pages or pages.back() != s.saga.place:
				pages.append(s.saga.place)
			if en:
				g.act("skip")
			else:
				g.director.tick(g, 4.2)
				if g.hud.page == "cinema":
					g.director.tick(g, 3.9)
			continue
		if g.hud.page == "debate":
			turns += 1
			var vote = a.Book.vote(a.task[4])
			var answer = 1 if en or s.saga.fund + vote[2][6] < 0 else 0
			match a.task[4]:
				"ford", "clemency", "audit", "grainpeace":
					answer = int(not relief)
				"fleet_side":
					answer = int(eastern)
				"restore":
					answer = int(republic)
				"rescue":
					answer = int(not rescue)
				"oars":
					answer = int(not spare)
				"reform":
					answer = int(watch)
			if s.saga.fund + vote[2 + answer][6] < 0:
				answer = 1 - answer
			g.act("vote" + str(answer))
			continue
		if g.hud.page == "evidence":
			g.act("record")
			continue
		if g.hud.page != "play":
			verify(false, g.hud.page)
			break
		if m.navy:
			var waiting = m.navy.awaiting_pilots() and m.navy.lead.position.z < -53.
			if waiting:
				g.act("brake")
			if time % 6 == 0:
				g.act("hit")
				if not waiting:
					g.act("roll")
			if time == 300:
				verify(m.save(2), "save convoy")
				var speed = m.navy.speed
				var clock = m.navy.clock
				g.act("load2")
				verify(
					is_equal_approx(m.navy.speed, speed) and m.navy.clock == clock,
					"resume naval battle"
				)
			m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
			if m.navy and waiting and not m.navy.awaiting_pilots():
				var slot = m.story.read_slot(0, 11)
				verify(slot.fleet.pilots == 1., "pilots checkpoint")
				g.launch(slot)
				verify(not m.navy.awaiting_pilots(), "pilots resumed")
				continue
			if m.navy:
				m.navy.camera(g.cam, 1. / 60)
				m.hud(g.hud, g.cam)
			continue
		var h = m.hero
		var goal: Vector3 = m.objective()
		var move = (goal - h.position).limit_length()
		var gap = h.position.distance_to(goal)
		if a.task[0] == "escort":
			var u = m.roster[a.task[1]]
			if u.position.distance_to(h.position) > 4.1:
				move = h.position.direction_to(u.position)
		elif a.task[0] == "order":
			if m.ai.order != a.task[5]:
				g.act("orders")
		elif s.combat():
			if h.hp < 55:
				g.act("heal")
			if a.task[0] != "escape":
				var foe = m.ai.nearest(h, m.enemies, 60.)
				if foe:
					var dist = h.position.distance_to(foe.position)
					if dist > 3.:
						g.act("pilum")
					elif h.cooldown < .1:
						g.act("heavy" if h.stamina > 35 else "hit")
					move = h.position.direction_to(foe.position) if dist > 1.3 else Vector3.ZERO
		elif a.task[0] == "sound":
			if gap < 1.42:
				move = Vector3.ZERO
				if a.mandate.survey.running < 0:
					g.act("use")
		elif a.task[0] == "field":
			if gap < 1.6:
				move = Vector3.ZERO
				if a.work.working <= 0:
					g.act("use")
		elif gap < 1.86:
			g.act("use")
			continue
		m.simulate(1. / 60, move, false, g.cam)
		if g.hud.page == "play":
			g.cam.follow(m.hero, 1. / 60)
			m.hud(g.hud, g.cam)
	verify(g.hud.page == "laurels", "finish")
	var ending = (
		"capitol" if pompey else ("wake" if eastern else ("arrears" if republic else "procession"))
	)
	verify(not pages.is_empty() and pages.back() == ending, "ending " + ending)
	if pompey:
		verify(pages == ["reserve", "wedge", "capitol"], "Pompeian campaign")
	else:
		verify(
			("pharos" in pages) == eastern and ("urns" in pages) == republic, "terminal missions"
		)
		verify(
			("strait" in pages) == en and ("ballot" in pages) == (en and not eastern), "timeline"
		)
		verify(
			(
				"harbour" in pages
				and "winter" in pages
				and "brundisium" in pages
				and "petition" in pages
			),
			"in-person episodes"
		)
		if not eastern and not republic:
			verify("names" in pages and "accounts" in pages, "memorial")
			verify(("watchfire" in pages) == watch and ("aqueduct" in pages) != watch, "works")
			for late in ["beach", "witnesses", "causeway"]:
				verify(late in pages, late)
		verify(m.story.saga.get("career", {}).get("caesar", 0) >= 3, "career")

		for extra in ["cistern", "survey", "signals", "surety", "basin", "harpax"]:
			verify(extra in pages, extra)
		verify(
			("asylum" in pages) == (en and spare and not eastern), "asylum only on alternate route"
		)

		verify(("refuge" in pages) == rescue and ("will" in pages) != rescue, "different route")
		for i in range(2, 8 if eastern else (9 if republic else 11)):
			var start = m.story.read_slot(100 + i, 11)
			verify(start.get("saga", {}).get("mode") == route, "unlocked " + str(i))
	verify(m.save(500 + steps), "end marker")
	g.act("leave")
	g.act("resume_" + route)
	verify(g.hud.page == "laurels", "end in persistent slot")
	print("TOUR ", steps, " tasks ", turns, " councils ", pages, " ", checks, " FAILED ", failed)
	g.music.silence()
	OS.delay_msec(130)
	for i in range(8):
		await process_frame
	quit(int(failed > 0))
