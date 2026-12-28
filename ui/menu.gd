extends RefCounted
const RESULTS = ["end", "finale", "victory", "escaped", "settled", "withdraw", "chapter", "laurels"]
var parent := "title"
var ui
var opts
var data
var count: int
var probe


func text(id) -> String:
	return ui.word(id)


func heading(key):
	ui.label(key, 34, true, ui.GOLD)


func show(id: String, view, config, story, num: int):
	ui = view
	opts = config
	data = story
	count = num
	if (
		ui.page
		in [
			"title",
			"pause",
			"lost",
			"end",
			"finale",
			"victory",
			"escaped",
			"settled",
			"withdraw",
			"chapter",
			"laurels"
		]
	):
		parent = ui.page
	ui.given = story.service.get("name", "")
	ui.start(id)
	match id:
		"write_error":
			heading("failed")
			(
				ui
				. label(
					(
						"Progress paused. Free up space and retry, or discard the last changes."
						if opts.english
						else "Игра приостановлена. Освободите место и повторите запись или отмените последние изменения."
					)
				)
			)
			ui.button("retry_save", "Retry save" if opts.english else "Повторить запись")
			if data.read_slot(0, count):
				ui.button(
					"rollback",
					"Load previous checkpoint" if opts.english else "Вернуться к прошлой точке"
				)
		"title":
			var current = data.read_slot(0, count)
			if current:
				ui.button(
					"continue",
					(
						ui.word("continue")
						+ "   ·   "
						+ current.get("service", {}).get("name", "Lucius")
					)
				)
			ui.button("chronicles", "HISTORICA   /   ALTERNATIVA")
			ui.button("start")
			ui.button("yard")
			ui.button("slots")
			ui.button("settings")
			ui.button("guide")
		"yard":
			heading("yard")
			for i in range(8):
				ui.button("bout" + str(i))
			ui.button("return_title")
		"yard_pause", "yard_end":
			heading("yard")
			if id == "yard_pause":
				ui.button("play", "continue")
			ui.button("rematch")
			ui.button("yard")
			ui.button("return_title")
		"paths":
			heading("paths")
			ui.button("canon")
			ui.label("canoninfo", 19)
			ui.button("create")
			ui.label("createinfo", 19)
			ui.button("back")
		"recruit":
			heading("captain")
			ui.label("oath", 21)
			ui.button("kit")
			ui.button("past", "past" + (str(data.service.trade) if data.service.trade else ""))
		"training":
			heading("partner")
			ui.label("training", 21)
			ui.button("spar")
		"pause":
			heading("pause")
			ui.button("play", "continue")
			if (
				data.service
				and data.service.drill > 0
				and not data.saga.get("field", "")
				and data.stage != 13
				and data.stage not in [15, 16, 17]
			):
				ui.button("armoury")
			if data.saga.get("place", ""):
				ui.button(
					"records", "Council and biographies" if opts.english else "Совет и биографии"
				)
				ui.button("company", "Detachment" if opts.english else "Отряд")
				ui.button("atlas", "Chronicle and atlas" if opts.english else "Хроника и атлас")
			for key in (
				["tasks", "inventory", "save", "slots", "settings", "guide", "leave"]
				if data.saga.get("place", "")
				else [
					"journal", "tasks", "inventory", "save", "slots", "settings", "guide", "leave"
				]
			):
				ui.button(key)
		"confirm":
			ui.label(id)
			ui.button("fresh", "new")
			ui.button("back")
		"settings":
			heading(id)
			ui.button("language")
			ui.button("quality", text("quality") + "   ·   " + opts.PRESETS[opts.profile])
			ui.button("advanced")
			ui.button("adjust")
			ui.button("audio", text("audio") + "   ·   " + str(roundi(opts.volume * 100)) + "%")
			ui.button("monitor")
			ui.button("back")
		"adjust":
			heading(id)
			ui.button("camera", text("camera") + "   ·   " + str(opts.sensitivity))
			ui.button("buttons", text("buttons") + "   ·   " + str(roundi(opts.size * 100)) + "%")
			ui.button("opacity", text("opacity") + "  ·  " + str(roundi(opts.opacity * 100)) + "%")
			for key in ["touch", "southpaw", "reverse", "shake"]:
				ui.button(key, text(key) + "  ·  " + text("yes" if opts.get(key) else "no"))
			ui.button("settings", "back")
		"advanced", "custom2":
			heading(id)
			for key in (
				["pixels", "textures", "shadows", "leaves", "distance", "fps"]
				if id == "advanced"
				else ["locals", "particles", "poses", "reflection", "fx"]
			):
				var i: int = opts.fine[key]
				var value: String = text("preset") if i < 0 else opts.PRESETS[i + 1]
				if i >= 0 and key == "pixels":
					value = str(roundi(opts.SCALES[i] * 100)) + " %"
				if i >= 0 and key == "fps":
					value = "30" if i == 0 else "60"
				ui.button(key, text(key) + "  ·  " + value)
			if id == "advanced":
				ui.button("custom2")
			ui.button("defaults")
			ui.button("settings" if id == "advanced" else "advanced", "back")
		"monitor":
			heading(id)
			ui.label("probeinfo", 18)
			ui.button("overlay", text("overlay") + "  ·  " + text("yes" if opts.overlay else "no"))
			ui.button("probe")
			if probe and probe.recent != "":
				var report = JSON.parse_string(probe.recent)
				if report is Dictionary and report.has("runs"):
					for k in report.runs:
						var sample = report.runs[k]
						ui.label(
							(
								"%s    %.1f FPS    P95 %.1f ms    P99 %.1f ms"
								% [k, sample.fps, sample.p95_ms, sample.p99_ms]
							),
							16
						)
				ui.button("result")
			ui.button("settings", "back")
		"guide":
			heading(id)
			ui.label("navhelp" if data.stage == 13 else "help", 18)
			if data.stage != 13:
				ui.label("extras", 16)
			ui.button("back")
		"journal":
			heading(id)
			ui.label(
				(
					"q" + str(data.stage)
					if data.stage or not data.service
					else "drill" + str(data.service.drill)
				)
			)
			if data.service:
				var svc = data.service
				ui.label(
					(
						svc.name
						+ " "
						+ svc.family
						+ "  ·  "
						+ preload("res://game/service.gd").DUTIES[svc.rank]
						+ "  ·  "
						+ text("exp")
						+ " "
						+ str(svc.xp)
						+ "  ·  "
						+ text("trustoff")
						+ " "
						+ str(svc.trust)
					),
					18,
					true,
					ui.GOLD
				)
				ui.label("duties", 16)
				if svc.wear > 0 and data.stage in [5, 6, 7, 15, 16, 17]:
					ui.button("repair", "repair")
			if data.stage < 5:
				ui.label("found" if data.herbs else "optional", 18, false, ui.GOLD)
			else:
				ui.label(text("grain") + "  " + str(data.grain), 18, false, ui.GOLD)
			ui.label(
				"%s  %d     •     %s  %d" % [text("coins"), data.coins, text("aid"), data.bandages],
				18
			)
			ui.label(
				(
					"%s  %d     •     %s  %d"
					% [text("loyalty"), data.loyalty, text("people"), data.people]
				),
				18
			)
			ui.label("history", 23, true, ui.GOLD)
			ui.label(
				(
					"eastfact"
					if data.stage >= 19
					else (
						"romefact"
						if data.stage >= 15
						else (
							"portfact"
							if data.stage >= 13
							else (
								"fortfact"
								if data.stage >= 9
								else "cityfact" if data.stage >= 5 else "fact"
							)
						)
					)
				),
				18
			)
			ui.button("back")
		"slots", "save":
			heading(id)
			for i in range(0 if id == "slots" else 1, 4):
				var s: Dictionary = data.read_slot(i, count)
				var title := text("checkpoint") if i == 0 else text("slot") + " " + str(i)
				ui.button(
					("load" if id == "slots" else "write") + str(i),
					(
						title
						+ "    •    "
						+ (
							(
								(
									s.get("service", {}).get("name", "")
									+ "   "
									+ (
										(
											preload("res://game/books/catalog.gd")
											. scene(s.saga.place)[5][int(opts.english)]
										)
										if s.get("saga", {}).get("place", "")
										else text("q" + str(s.stage))
									)
								)
								. left(48)
							)
							if s
							else text("empty")
						)
					),
					id == "save" or not s.is_empty()
				)
			ui.button("back")
		"brief":
			ui.label("captain", 24, true, ui.GOLD)
			ui.label("intro", 20)
			ui.button("men")
			ui.button("pay")
		"parley":
			ui.label("deserter", 24, true, ui.GOLD)
			ui.label("stand", 20)
			ui.button("peace", "peace" if data.coins >= 12 else "poor", data.coins >= 12)
			ui.button("fight")
		"lost":
			heading("sunk" if data.stage == 13 else id)
			if data.read_slot(0, count):
				ui.button("continue", "retry")
			ui.button("fresh", "new")
			ui.button("leave")
		"end":
			heading("march")
			ui.label("win")
			ui.label("truce" if data.peace else "blood", 20)
			ui.button("onward")
			ui.button("journal")
			ui.button("leave")
		"council":
			ui.label("decurion", 24, true, ui.GOLD)
			ui.label("appeal", 20)
			ui.button("charter")
			ui.button("levy")
		"market":
			ui.label("merchant", 24, true, ui.GOLD)
			ui.label("offer" if data.peace else "price", 20)
			var cost := 8 if data.peace else 12
			ui.button("trade", text("trade") + "   ·   " + str(cost), data.coins >= cost)
			ui.button("portion")
			if data.levy:
				ui.button("seize")
		"finale":
			heading("bread")
			ui.label("plenty" if data.grain == 2 else "less")
			ui.label(
				(
					"%s  %d    •    %s  %d    •    %s  %d"
					% [
						text("coins"),
						data.coins,
						text("people"),
						data.people,
						text("loyalty"),
						data.loyalty
					]
				),
				19
			)
			ui.button("depart")
			ui.button("journal")
			ui.button("leave")
		"victory":
			heading("forttitle")
			ui.label("victorytext")
			ui.button("harbour")
			ui.button("journal")
			ui.button("leave")
		"harbour":
			heading("porttitle")
			ui.label("navhelp", 20)
			ui.button("embark")
			ui.button("back")
		"escaped":
			heading("porttitle")
			ui.label("freedom")
			ui.button("rome")
			ui.button("journal")
			ui.button("leave")
		"scribe":
			ui.label("clerk", 24, true, ui.GOLD)
			ui.label("statement", 20)
			ui.button("listen")
		"petition":
			ui.label("miller", 24, true, ui.GOLD)
			ui.label("request", 20)
			ui.button("ledger")
		"decree":
			ui.label("clerk", 24, true, ui.GOLD)
			ui.label("funds", 20)
			ui.button("wages")
			ui.button("breadline")
			ui.button(
				"both",
				"both" if data.people >= 3 and data.coins >= 4 else "trust",
				data.people >= 3 and data.coins >= 4
			)
		"settled":
			heading("records")
			ui.label("result" + data.decree)
			ui.label(
				(
					"%s  %d    •    %s  %d    •    %s  %d"
					% [
						text("civic"),
						data.treasury,
						text("people"),
						data.people,
						text("loyalty"),
						data.loyalty
					]
				),
				19
			)
			ui.button("east")
			ui.button("journal")
			ui.button("leave")
		"withdraw":
			heading("failure")
			ui.label("escapeeast")
			ui.button("plain")
			if data.saga.get("mode") == "alt":
				ui.button(
					"pompeian",
					"Fight for Pompey at Pharsalus" if opts.english else "Фарсал на стороне Помпея"
				)
			ui.button("journal")
			ui.button("leave")
		"chapter":
			heading("pharsalustitle")
			ui.label("routed")
			ui.button(
				"sail_east", "II   /   Alexandria" if opts.english else "II   /   Александрия"
			)
			if data.saga.get("mode") == "alt":
				ui.button(
					"pompeian",
					"Replay for Pompey" if opts.english else "Переиграть на стороне Помпея"
				)
			ui.button("journal")
			ui.button("fresh", "new")
			ui.button("leave")
	if id in RESULTS:
		ui.button("save")
	ui.finish()


func option(key: String, world):
	if key in opts.fine:
		var cycle: Array = (
			[-1, 0, 2] if key == "fps" else ([-1, 0, 1, 2] if key == "pixels" else [-1, 0, 1, 2, 3])
		)
		opts.fine[key] = cycle[(cycle.find(opts.fine[key]) + 1) % cycle.size()]
		opts.configure(world)
	match key:
		"defaults":
			for k in opts.fine:
				opts.fine[k] = -1
			opts.configure(world)
		"opacity":
			opts.opacity = .4 if opts.opacity > .98 else snappedf(opts.opacity + .2, .1)
		"shake", "southpaw", "reverse", "overlay":
			opts.set(key, not opts.get(key))
		"language":
			opts.english = not opts.english
		"quality":
			opts.profile = (opts.profile + 1) % 5
			opts.configure(world)
		"camera":
			opts.sensitivity = .5 if opts.sensitivity >= 2 else opts.sensitivity + .25
		"buttons":
			opts.size = .8 if opts.size >= 1.39 else snappedf(opts.size + .1, .1)
		"audio":
			opts.volume = 0. if opts.volume >= .99 else minf(1, opts.volume + .2)
		"touch":
			opts.touch = not opts.touch
	opts.store()
