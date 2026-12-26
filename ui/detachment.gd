extends RefCounted
const Orders = preload("res://game/command.gd")
const Company = preload("res://game/detachment.gd")


static func show(g):
	var m = g.mission
	var a = m.story.saga
	var ui = g.hud
	var en = g.options.english
	ui.start("company")
	ui.label("The detachment" if en else "Походный отряд", 27, true, ui.GOLD)
	ui.label(
		(
			(
				"Morale  %d/5     Losses  %d     Denarii  %d"
				if en
				else "Дух  %d/5     Потери  %d     Денарии  %d"
			)
			% [a.get("morale", 2), a.get("losses", 0), m.story.coins]
		),
		19
	)
	ui.label(
		(
			("Gaius  %d/80     Titus  %d/80" if en else "Гай  %d/80     Тит  %d/80")
			% [m.friends[1].hp, m.friends[2].hp]
		),
		19
	)
	(
		ui
		. label(
			(
				"Losses cost one unit of campaign funds per replacement. High morale improves damage. Rations speed recovery."
				if en
				else "За каждую замену казна тратит одну долю походных средств. Боевой дух усиливает удары, паёк ускоряет восстановление."
			),
			17
		)
	)
	var leader = m.arc.place[3]
	if a.mode != "line" and leader in Orders.ORDERS and (leader != "agrippa" or m.navy):
		ui.label(speaker(m, leader, en), 19, true, ui.GOLD)
		ui.button(
			"issue_commander",
			("✓  " if a.get("issued", false) else "") + Orders.ORDERS[leader][int(en)],
			Orders.eligible(m)
		)
	if Company.can_choose(m):
		ui.button(
			"issue_spears",
			ui.word("company_swords" if a.get("spears", false) else "company_spears")
		)
		ui.button(
			"issue_ration",
			"Issue rations   ·   3" if en else "Выдать паёк   ·   3",
			m.story.coins >= 3 and not a.get("ration", 0)
		)
		if not a.get("field", ""):
			ui.label(
				(
					"Personal issue for this operation. Choose once."
					if en
					else "Личное снаряжение на одну операцию. Один выбор."
				),
				17,
				false,
				ui.GOLD
			)
			ui.button("issue_bow", "Take a bow" if en else "Взять лук")
			if a.place in Company.RIDING:
				ui.button("issue_ride", "Mount a horse" if en else "Оседлать коня")
	else:
		ui.label(
			(
				"Prepare at the start of a field operation."
				if en
				else "Снаряжайте отряд в начале полевой операции."
			),
			18
		)
	if a.get("field") == "ride":
		ui.label(
			(
				"Cavalry  ·  Charge on the move. No rolling."
				if en
				else "Всадник  ·  Атакуйте на скаку. Перекаты недоступны."
			),
			17
		)
	if a.get("field") == "bow":
		ui.label(
			(
				"Bow  ·  Attack to shoot the nearest foe. No shield."
				if en
				else "Лук  ·  Атака стреляет по ближайшему врагу. Щит недоступен."
			),
			17
		)
	ui.button("pause", "back")
	ui.finish()


static func speaker(m, leader: String, en: bool) -> String:
	var s = m.story
	return (
		s.Archive.ROLES[leader][int(en)]
		+ (
			(
				"   ·   People %d   Trust %d   Funds %d"
				if en
				else "   ·   Народ %d   Доверие %d   Казна %d"
			)
			% [s.people, s.saga.trust, s.saga.fund]
		)
	)
