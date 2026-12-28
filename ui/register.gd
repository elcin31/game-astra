extends RefCounted
const Book = preload("res://game/books/catalog.gd")
const Council = preload("res://ui/council.gd")
const VITA = {
	"pompey":
	[
		"Гней Помпей Магн трижды был консулом. Разбит Цезарем при Фарсале в 48 году до н. э. и убит у берегов Египта. Его возвращение в Рим по нашей альтернативной ветке вымышлено.",
		"Gnaeus Pompeius Magnus was consul three times. Defeated by Caesar at Pharsalus in 48 BC, he was killed off Egypt. His return to Rome in the alternate campaign is fictional.",
		"Plutarch · Pompey 69–80"
	],
	"caesar":
	[
		"После победы при Фарсале Цезарь вмешался в династическую войну Птолемеев. В Риме он получил бессрочную диктатуру и был убит 15 марта 44 года до н. э.",
		"After Pharsalus Caesar intervened in the Ptolemaic dynastic war. In Rome he became dictator for life. He was murdered on 15 March 44 BC.",
		"Plutarch · Caesar 48–49, 63–66"
	],
	"cleopatra":
	[
		"Клеопатра VII из династии Птолемеев вернула себе престол при поддержке Цезаря. В союзе с Антонием она пыталась сохранить могущество своего царства.",
		"Cleopatra VII regained the Ptolemaic throne with Caesar’s support. She allied with Antony to maintain the power of her kingdom.",
		"Plutarch · Antony 25–27, 76–86"
	],
	"octavian":
	[
		"Внучатый племянник Цезаря стал его приёмным сыном по завещанию. В 43 году до н. э. он добился консульства и образовал триумвират с Антонием и Лепидом.",
		"Caesar’s great-nephew was adopted in his will. In 43 BC he secured the consulship and formed a triumvirate with Antony and Lepidus.",
		"Suetonius · Augustus 8, 26–27"
	],
	"antony":
	[
		"Консул в год убийства Цезаря. После победы триумвиров при Филиппах Антоний ведал восточными провинциями. Погиб в Александрии в 30 году до н. э.",
		"Consul in the year of Caesar’s murder. Antony governed the East after the triumvirs’ victory at Philippi. He died in Alexandria in 30 BC.",
		"Plutarch · Antony 14–25, 76"
	],
	"agrippa":
	[
		"Полководец и ближайший соратник Октавиана. Его морские победы при Навлохе и Акции обеспечили Октавиану контроль над Средиземным морем.",
		"Octavian’s general and close associate. His naval victories at Naulochus and Actium secured control of the Mediterranean for Octavian.",
		"Cassius Dio · 49, 50"
	],
	"augustus":
	[
		"В 27 году до н. э. Октавиан получил почётное имя Август. Его власть держалась на нескольких полномочиях. Магистратуры и Сенат продолжали существовать.",
		"Octavian received the honorific Augustus in 27 BC. His authority rested on a combination of powers. The magistracies and Senate survived.",
		"Res Gestae · 34"
	],
	"tiberius":
	[
		"Усыновлён Августом в 4 году н. э. Командовал на Рейне и в Иллирике. В 14 году унаследовал верховную власть после смерти Августа.",
		"Adopted by Augustus in AD 4. He commanded on the Rhine and in Illyricum and succeeded Augustus in AD 14.",
		"Tacitus · Annales I.3–15"
	],
	"germanicus":
	[
		"Приёмный сын Тиберия. После волнений на Рейне вёл кампании против германских племён. Его триумф состоялся 26 мая 17 года н. э.",
		"Tiberius’ adopted son. After unrest on the Rhine he campaigned against Germanic tribes. His triumph took place on 26 May AD 17.",
		"Tacitus · Annales I.60–62, II.41"
	]
}
var index := 0
var page := 0


func open(g, id: String):
	var ui = g.hud
	var m = g.mission
	var s = m.story
	var en: bool = g.options.english
	var lang := int(en)
	var a = s.saga
	if id in ["records", "older", "newer"]:
		ui.start("records")
		if id == "records":
			page = 0
		elif id == "older":
			page -= 1
		else:
			page += 1
		var choices = []
		for key in a.flags:
			if Book.vote(key):
				choices.append(key)
		choices.reverse()
		page = clampi(page, 0, maxi(0, ceili(choices.size() / 3.) - 1))
		ui.label("The council record" if en else "Решения совета", 26, true, ui.GOLD)
		ui.label(
			(
				(
					"People %d   Senate %d   Army %d   Trust %d   Funds %d"
					if en
					else "Народ %d   Сенат %d   Войско %d   Доверие %d   Казна %d"
				)
				% [s.people, a.senate, s.loyalty, a.trust, a.fund]
			),
			18
		)
		if not choices:
			ui.label("Awaiting the first council." if en else "Совет ещё не заседал.")
		for key in choices.slice(page * 3, page * 3 + 3):
			var vote = Book.vote(key)
			ui.label(vote[lang], 16)
			ui.label(vote[2 + a.flags[key]][lang], 19, true, ui.GOLD)
		if page > 0:
			ui.button("older", "‹   " + ("Previous" if en else "Назад"))
		if choices.size() > page * 3 + 3:
			ui.button("newer", ("Next" if en else "Далее") + "   ›")
		ui.button("vita", "Historical figures" if en else "Исторические лица")
	else:
		ui.start("vita")
		if id == "vita":
			index = VITA.keys().find(m.arc.place[3])
		else:
			index = posmod(index + (1 if id == "vita_next" else -1), VITA.size())
		var key = VITA.keys()[index]
		var row = VITA[key]
		ui.label(
			(
				"History   ·   portraits are interpretations"
				if en
				else "История   ·   портреты условны"
			),
			17,
			false,
			ui.GOLD
		)
		Council.portrait(ui, key)
		ui.label(row[lang], 19)
		ui.label(row[2], 16, false, ui.GOLD)
		ui.button("vita_next", ("Next" if en else "Далее") + "  ›")
		ui.button("vita_prev", "‹  " + ("Previous" if en else "Назад"))
		ui.button("records", "The council record" if en else "Решения совета")
	ui.button("pause", "back")
	ui.finish()
