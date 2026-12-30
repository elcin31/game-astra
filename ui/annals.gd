extends RefCounted
const Book = preload("res://game/books/catalog.gd")
const Council = preload("res://ui/council.gd")


static func show(g, id: String):
	var m = g.mission
	var a = m.arc
	var ui = g.hud
	var en: bool = g.options.english
	var lang := int(en)
	var st = m.story
	var state = st.saga
	if id == "reading":
		var title = "The public bequest" if en else "Воля Цезаря"
		g.director.begin(g, "recital", title, ["", ""], m.roster[4])
		return
	if id == "arrival":
		g.options.apply(g.world)
		g.cam.reset(0.)
		g.page("play")
		g.director.begin(
			g, state.place, a.title(en), [a.place[6][lang], a.place[7][lang]], m.leader
		)
		return
	ui.start(id)
	ui.label(a.title(en), 22, true, ui.GOLD)
	match id:
		"evidence":
			ui.label(a.task[5 + lang])
			ui.button("record", "Note the evidence" if en else "Записать улику")
		"debate":
			var vote = a.proposal()
			Council.portrait(ui, "cleopatra" if state.place == "tarsus" else a.place[3])
			ui.label(vote[lang], 20)
			ui.label(
				(
					(
						"People · Senate · Army · Trust · Funds"
						if en
						else "Народ · Сенат · Войско · Доверие · Казна"
					)
					+ (
						"    %d / %d / %d / %d / %d"
						% [st.people, state.senate, st.loyalty, state.trust, state.fund]
					)
				),
				17,
				false,
				ui.GOLD
			)
			for i in [0, 1]:
				var row = vote[i + 2]
				ui.button(
					"vote" + str(i),
					row[lang] + "   ·   %+d / %+d / %+d / %+d / %+d" % row.slice(2),
					state.fund + row[6] >= 0
				)
		"laurels":
			var last = {"wake": "treaty", "arrears": "consuls"}.get(state.place, state.place)
			if last in Book.Mandates.ENDINGS:
				var ending = Book.Mandates.ENDINGS[last]
				ui.label(ending[0][lang], 29, true)
				ui.label(ending[1][lang])
				if last == "capitol":
					if state.flags.get("clemency") == 0:
						ui.label(
							(
								"Families kept the land. The Senate must borrow."
								if en
								else "Землю оставили семьям. Сенат берёт заём."
							)
						)
					else:
						ui.label(
							(
								"The auction funded the army. The tenants fled."
								if en
								else "Армии заплатили с торгов. Арендаторы бежали."
							)
						)
			else:
				ui.label("The eagle returns" if en else "Возвращение орла", 29, true)
				(
					ui
					. label(
						(
							"From the Rubicon to the triumph of Germanicus. The Republic has given way to the Principate. Your record of service ends here."
							if en
							else "От Рубикона до триумфа Германика. Республика уступила место принципату. Здесь заканчивается ваша летопись службы."
						)
					)
				)
			ui.label(
				(
					(
						"Legions   %d     People   %d     Senate   %d"
						if en
						else "Легионы   %d     Народ   %d     Сенат   %d"
					)
					% [st.loyalty, st.people, state.senate]
				),
				20,
				true,
				ui.GOLD
			)
			ui.label(
				(
					("Decisions recorded" if en else "Решений принято")
					+ "   ·   "
					+ str(state.flags.size())
				)
			)
			ui.button("save")
			ui.button("leave")
		"basin", "local_map":
			var map = (
				preload("res://ui/basin.gd").new()
				if id == "basin"
				else preload("res://ui/map.gd").new()
			)
			map.m = m
			map.custom_minimum_size = Vector2(650, 300)
			ui.panel.add_child(map)
			if id == "basin":
				ui.label(
					(
						"Dashed line · route      Red · current location"
						if en
						else "Пунктир · путь похода      Красный · текущее место"
					),
					17
				)
			else:
				ui.label(
					(
						"White · you     Gold · goal     Blue · trader"
						if en
						else "Белый · вы      Золото · цель      Синий · торговец"
					),
					17
				)
			if not m.navy:
				ui.button(
					"local_map" if id == "basin" else "basin",
					(
						("Local map" if en else "Местность")
						if id == "basin"
						else ("Campaign" if en else "Весь поход")
					)
				)
			ui.button("atlas", "back")
		"atlas":
			ui.button("basin", "Campaign map" if en else "Карта похода")
			ui.label(a.goal(m, en), 23)
			ui.label(a.place[6][lang], 19)
			(
				ui
				. label(
					(
						"Return to a chapter. This will replace your automatic save."
						if en
						else "Повтор главы заменит автосохранение. Сначала можно сохранить поход вручную."
					),
					18,
					false,
					ui.GOLD
				)
			)
			var many = not st.read_slot(107, 11).is_empty()
			if many:
				ui.button("atlas_page", "II  –  VI" if a.atlas_last else "VII  –  X")
			for i in range(7, 11) if a.atlas_last else range(2, 7):
				var saved = st.read_slot(100 + i, 11)
				if saved:
					var episode = Book.scene(saved.saga.place)
					ui.button("replay" + str(i), episode[5][lang])
			ui.button("pause", "back")
	ui.finish()
