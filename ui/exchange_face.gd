extends Control
const M = preload("res://ui/merchandise.gd")
const Market = preload("res://game/market.gd")
const SERIF = preload("res://art/DejaVuSerif.ttf")
const GRAIN = preload("res://art/grain.png")
const BASE := Vector2(1280, 720)
const IVORY := Color("fff3d4")
const INK := Color("35241c")
const SEPIA := Color("705139")
const BRASS := Color("d3a762")
const LIGHT := Color("f5d490")
const WINE := Color("882e28")
const GREEN := Color("214942")
const EBONY := Color("211a17")
var lang := 0
var g
var store := -1
var items := []
var contents := []
var zones := {}
var chosen := ""
var index := 0
var top := 0
var selling := false
var amount := 1
var pack := false
var down := ""
var hover := ""
var pulse := 0.
var notice := ""
var negative := false
var suffix := ""


func fit_to(safe: Rect2):
	size = BASE
	scale = Vector2.ONE * minf(safe.size.x / BASE.x, safe.size.y / BASE.y)
	position = safe.get_center() - BASE * scale * .5


func title(id: String) -> String:
	return M.LABELS[id][lang]


func mode_for(id: String) -> String:
	if id == "repair":
		return id
	if pack:
		return "use"
	return "sell" if selling else "buy"


func limit() -> int:
	var s = g.mission.story
	if selling:
		return clampi(s.cargo.bag.get(chosen, 0), 1, Market.LIMIT)
	return clampi(
		mini(Market.left(s, chosen), Market.LIMIT - s.cargo.bag.get(chosen, 0)), 1, Market.LIMIT
	)


func slot(i: int) -> Rect2:
	return Rect2(48 + i * 79, 614, 72, 72)


# One canvas, no scene or material per item. Hold loaded textures only while open.
var icons := {}
var overflow := false


func say(words: String, box: Rect2, pt: int, color: Color, serif := false, left := false):
	var font: Font = SERIF if serif else ThemeDB.fallback_font
	while pt > 15 and font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x > box.size.x:
		pt -= 1
	overflow = (
		overflow or font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x > box.size.x
	)
	var at := (
		box.position
		+ Vector2(0, roundf((box.size.y - font.get_height(pt)) * .5) + font.get_ascent(pt))
	)
	draw_string(
		font,
		at,
		words,
		HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER,
		box.size.x,
		pt,
		color
	)


func slab(r: Rect2, bg: Color, rim: Color, grain := false):
	draw_rect(Rect2(r.position + Vector2(0, 3), r.size), Color(0, 0, 0, .32))
	draw_rect(r, bg)
	if grain:
		draw_texture_rect(GRAIN, r, false, Color(1, 1, 1, .14))
	draw_rect(r, rim, false, 1.3)
	draw_rect(r.grow(-3), Color(rim, .36), false, 1.)


func gem(p: Vector2, c: Color, radius := 5.):
	var a := Vector2.RIGHT * radius
	var b := Vector2.DOWN * radius
	draw_colored_polygon(PackedVector2Array([p - a, p - b, p + a, p + b]), c)


func picture(id: String, r: Rect2):
	if not icons.has(id):
		icons[id] = load("res://art/wares/" + id + ".svg")
	draw_texture_rect(icons[id], r, false)


func tile(id: String, r: Rect2, n: int, lit := false):
	slab(r, Color("f8e3b4") if lit else Color("dbc296"), LIGHT if lit else SEPIA)
	draw_rect(r.grow(-5), Color("b29368"), false, 1.)
	picture(id, r.grow(-6))
	if n >= 0:
		var big := r.size.x > 100
		var sz := Vector2(63, 35) if big else Vector2(36, 24)
		if n >= 100:
			sz.x += 12
		var plaque := Rect2(r.end - sz + Vector2(2, 2), sz)
		draw_rect(plaque, EBONY)
		draw_rect(plaque, BRASS, false, 1.)
		say(str(n), plaque, 24 if big else 17, IVORY)


func arrow(p: Vector2, c: Color, span: float):
	var a := Vector2.RIGHT * span
	var b := Vector2.DOWN * span * .44
	draw_line(p - a, p + a, c, span * .14, true)
	draw_colored_polygon(
		PackedVector2Array([p + a, p + .23 * a - b, p + .41 * a, p + .23 * a + b]), c
	)
	gem(p - a, c, span * .21)


func button(key: String, caption: String, active := false, disabled := false):
	var r: Rect2 = zones[key]
	var fill := WINE if active else Color("3c3028")
	if disabled:
		fill = Color("645b50")
	elif down == key:
		fill = GREEN
	elif hover == key:
		fill = fill.lightened(.1)
	slab(r, fill, Color("82786a") if disabled else (LIGHT if active else BRASS))
	say(caption, r.grow(-6), 23, Color("c4b8aa") if disabled else IVORY)


func offer(i: int):
	var id: String = items[i]
	var key := "row" + str(i)
	var sel := chosen == id
	var r: Rect2 = zones[key]
	var bg := Color("362922")
	if sel:
		bg = WINE.lerp(Color("b94c38"), pulse * .44)
	elif key == hover:
		bg = bg.lightened(.12)
	slab(r, bg, LIGHT if sel else SEPIA, true)
	var y := r.position.y
	var op := mode_for(id)
	var q := Market.quote(g.mission, id, op, 1, store)
	var x := 62.
	if not pack:
		tile(
			id if op == "sell" else "coin",
			Rect2(x, y + 14, 78, 78),
			1 if op == "sell" else q.unit,
			sel
		)
		arrow(Vector2(x + 106, y + 53), LIGHT, 16.)
		x += 132
	tile(
		"repair" if id == "repair" else ("coin" if op == "sell" else id),
		Rect2(x, y + 14, 78, 78),
		q.owned if pack else (q.unit if op == "sell" else 1),
		sel
	)
	x += 101
	say(title(id), Rect2(x, y + 14, 495 - x, 41), 22, IVORY, true, true)
	var line: String = (
		("Износ  %d%%" if not lang else "Wear  %d%%") % q.wear
		if id == "repair"
		else (
			("В сумке  %d" if not lang else "Owned  %d") % q.owned
			if op != "buy"
			else ("Запас  %d" if not lang else "Stock  %d") % q.stock
		)
	)
	if q.error and not pack:
		line = M.ERRORS[q.error][lang]
		if not lang:
			line = (
				{
					"equipped": "Сначала снимите",
					"rank": "Мало поддержки",
					"low": "Мало в лавке",
					"few": "Мало в сумке",
					"poor": "Мало средств"
				}
				. get(q.error, line)
			)
	elif q.worn and q.owned and id not in Market.FOOD:
		line += "   ·   " + M.NOTICE.wear[lang]
	say(line, Rect2(x, y + 56, 495 - x, 35), 18, LIGHT, false, true)
	if sel:
		draw_rect(Rect2(46, y, 5, 106), LIGHT)


func detail(q: Dictionary):
	var repair := chosen == "repair"
	var sell: bool = q.action == "sell"
	var s = g.mission.story
	say(title(chosen), Rect2(560, 119, 650, 47), 33, INK, true)
	say(M.LABELS[chosen][2 + lang], Rect2(550, 165, 670, 32), 20, SEPIA)
	draw_line(Vector2(598, 207), Vector2(1176, 207), Color("ac8855"), 1.)
	gem(Vector2(887, 207), SEPIA)
	var side := 140. + (pulse * 6 if not notice else 0.)
	if not pack:
		for j in range(2):
			var x := 743 + 287 * j
			var money: bool = (j == 0) != sell
			var id: String = "coin" if money else ("edge" if repair else chosen)
			say(
				[["ОТДАЁШЬ", "YOU GIVE"], ["ПОЛУЧАЕШЬ", "YOU GET"]][j][lang],
				Rect2(x - 120, 211, 240, 33),
				17,
				WINE
			)
			tile(
				id,
				Rect2(x - side / 2, 317 - side / 2, side, side),
				q.total if money else (1 if repair else amount),
				true
			)
		arrow(Vector2(887, 316), WINE, 39.)
		var note: String
		if repair:
			note = ("Износ   %d%%   →   0%%" if not lang else "Wear   %d%%   →   0%%") % q.wear
		else:
			note = (
				(
					"Цена за шт.   %d    ·    Запас   %d    ·    В сумке   %d"
					if not lang
					else "Unit price   %d    ·    Stock   %d    ·    Owned   %d"
				)
				% [q.unit, q.stock, q.owned]
			)
		say(note, Rect2(564, 394, 643, 35), 20, INK)
		button(
			"confirm",
			{
				"repair": ["Починить", "Repair"],
				"buy": ["Купить", "Buy"],
				"sell": ["Продать", "Sell"]
			}[q.action][lang],
			true,
			not q.error.is_empty()
		)
		if not repair:
			button("minus", "−", false, amount <= 1)
			say(str(amount), Rect2(628, 475, 60, 62), 26, INK, true)
			button("plus", "+", false, amount >= limit())
	else:
		tile(chosen, Rect2(797, 224, 178, 178), q.owned, true)
	var hint: String = ""
	if not repair:
		var use := Market.quote(g.mission, chosen, "use", 1, store)
		var food: bool = chosen in Market.FOOD
		var action: String = (
			["Применить", "Use"]
			if food
			else (["Снять", "Remove"] if use.worn else ["Надеть", "Equip"])
		)[lang]
		button("use", action, pack, not use.error.is_empty())
		if not food:
			var row: Array = Market.STOCK[chosen]
			var table: Array = Market.Service.GEAR_STATS[row[1]]
			var a: String = g.hud.word(Market.Service.STATS[table[Market.gear(s)[row[1]]]])
			var b: String = g.hud.word(Market.Service.STATS[table[row[2]]])
			hint = M.NOTICE.wear[lang] + "   ·   " + b if q.worn else a + "   →   " + b
		else:
			hint = (
				{
					"far": ["Силы", "Stamina", int(g.mission.hero.stamina)],
					"sal": ["Пилумы", "Pila", s.pila],
					"linum": ["Перевязки", "Dressings", s.bandages],
					"acetum": ["Здоровье", "Health", g.mission.hero.hp]
				}[chosen][lang]
				+ "   "
				+ str(
					[int(g.mission.hero.stamina), s.pila, s.bandages, g.mission.hero.hp][
						Market.FOOD.find(chosen)
					]
				)
			)
	if q.error:
		hint = M.ERRORS[q.error][lang]
	if hint:
		say(hint, Rect2(554, 430, 664, 33), 20, WINE if q.error else GREEN)


func _draw():
	if not g:
		return
	var s = g.mission.story
	var trade := store >= 0
	var heading: String = (
		Market.VENDORS[store] if trade else (["Сумка", "Pack"][lang] if pack else title("repair"))
	)
	var sub: String = M.VENDORS[store][lang] if trade else ["Снаряжение", "Equipment"][lang]
	slab(Rect2(25, 15, 1230, 690), Color("211d1a"), BRASS, true)
	draw_rect(Rect2(36, 26, 1208, 665), Color("1e1916a0"))
	draw_line(Vector2(46, 97), Vector2(1230, 97), SEPIA, 2.)
	# Suspended scales, a small cast-bronze shop sign.
	var c := Vector2(88, 58)
	draw_line(c + Vector2.UP * 25, c + Vector2.DOWN * 23, BRASS, 4., true)
	gem(c + Vector2.UP * 24, LIGHT, 6.)
	draw_line(c + Vector2(-30, -12), c + Vector2(30, -12), LIGHT, 3., true)
	draw_line(c + Vector2(-15, 23), c + Vector2(15, 23), LIGHT, 4., true)
	for k in [-1, 1]:
		var pan := c + Vector2(26 * k, 9)
		for j in [-1, 1]:
			draw_line(pan + Vector2.UP * 21, pan + Vector2.RIGHT * 12 * j, BRASS, 1.5, true)
		draw_arc(pan, 12, 0, PI, 16, LIGHT, 3., true)
	say(heading, Rect2(151, 21, 610, 47), 34, IVORY, true, true)
	say(sub.to_upper(), Rect2(153, 64, 610, 26), 17, BRASS, false, true)
	picture("coin", Rect2(868, 31, 53, 53))
	say(str(s.coins), Rect2(935, 27, 84, 59), 34, IVORY, true, true)
	say(["денариев", "denarii"][lang], Rect2(1011, 33, 138, 48), 21, BRASS, false, true)
	button("close", "×")
	if zones.has("buy"):
		button("buy", ["Покупка", "Buy"][lang], not selling)
		button("sell", ["Продажа", "Sell"][lang], selling)
	else:
		say(sub, Rect2(46, 109, 468, 58), 23, LIGHT, true)
	for i in range(top, mini(top + 3, items.size())):
		offer(i)
	if zones.has("up"):
		button("up", "↑", false, top == 0)
		button("down", "↓", false, top + 3 >= items.size())
		say(
			"%d – %d  /  %d" % [top + 1, top + 3, items.size()], Rect2(155, 510, 250, 47), 19, BRASS
		)
	var r := Rect2(540, 109, 692, 447)
	slab(r, Color("efdbb2"), BRASS, true)
	draw_rect(r.grow(-8), Color("ab8954"), false, 1.)
	for corner in [
		r.position, r.end, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y)
	]:
		gem(corner.move_toward(r.get_center(), 14.), SEPIA, 6.)
	if chosen:
		detail(
			Market.quote(
				g.mission,
				chosen,
				mode_for(chosen),
				amount if mode_for(chosen) in ["buy", "sell"] else 1,
				store
			)
		)
	else:
		say(["В сумке пока нет товаров", "Your pack is empty"][lang], r, 28, SEPIA, true)
	if zones.has("pack"):
		button("pack", (["К торговцу", "Merchant"] if pack else ["Сумка", "Pack"])[lang], pack)
	else:
		say(["Сумка", "Pack"][lang], Rect2(45, 561, 216, 50), 23, LIGHT, true)
	var guide: String = (
		["Выберите предмет в лавке или в сумке", "Select an item from the stall or your pack"][lang]
		if trade
		else ["Выберите предмет", "Select an item"][lang]
	)
	if notice:
		guide = (M.ERRORS if negative else M.NOTICE)[notice][lang] + suffix
	var dx := sin(pulse * 33) * pulse * 6 if negative else 0.
	say(
		guide,
		Rect2(280 + dx, 561, 930, 49),
		20,
		Color("ffa589") if negative else (LIGHT if notice else Color("cbb599")),
		false,
		true
	)
	for i in range(Market.STOCK.size()):
		var cell := slot(i)
		if i < contents.size():
			var id: String = contents[i]
			tile(id, cell, s.cargo.bag[id], id == chosen)
			if Market.worn(s, id):
				gem(cell.position + Vector2(8, 8), GREEN, 10.)
				gem(cell.position + Vector2(8, 8), LIGHT, 4.)
		else:
			draw_rect(cell, Color("191511"))
			draw_rect(cell, SEPIA, false, 1.)
			gem(cell.get_center(), Color("47382a"), 4.)
