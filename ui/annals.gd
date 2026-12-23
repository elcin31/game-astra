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
			var vote = Book.vote(a.task[4])
			Council.portrait(ui, a.place[3])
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
			ui.label("The end of the chronicle" if en else "Конец хроники", 29, true)
			ui.label(
				(
					("Decisions recorded" if en else "Решений принято")
					+ "   ·   "
					+ str(state.flags.size())
				)
			)
			ui.button("leave")
		"atlas":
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
			for i in range(2, 11):
				var saved = st.read_slot(100 + i, 11)
				if saved:
					var episode = Book.scene(saved.saga.place)
					ui.button("replay" + str(i), episode[5][lang])
			ui.button("pause", "back")
	ui.finish()
