extends Control
signal action(id: String)
signal look(v: Vector2)
var given := ""
const EXTRA = preload("res://ui/enlistment.gd").LINES
const WORDS = preload("res://ui/words.gd").LINES
const SERIF = preload("res://art/DejaVuSerif.ttf")
const EAGLE = preload("res://art/icon.svg")
const GOLD = Color("f2ce90")
const IVORY = Color("fff2db")
const INK = Color("15191c")
const DARK = Color(.04, .047, .061, .9)
var font := ThemeDB.fallback_font
var options
var page := "title"
var panel
var focus_button: Button
var subjective := false
var region := ""
var quest := ""
var prompt := ""
var stats := Vector2(100, 100)
var hints := []
var markers = preload("res://ui/waypoints.gd").new()
var order := ""
var sailing := false
var status := ""
var ammo := -1
var med := 0
var stick := Vector2.ZERO
var sprint := false
var fingers := {}
var held := false
var notice := ""
var ttl := 0.
var hud_on := true
var pad := false


func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func word(key: String) -> String:
	var result: String = (
		EXTRA[key][int(options.english)]
		if key in EXTRA
		else WORDS[key][int(options.english)] if key in WORDS else key
	)
	if given != "" and key in ["intro", "q15", "statement", "fact", "romefact", "eastfact"]:
		result = result.replace("Луций", given).replace("Lucius", given)
		if key == "eastfact":
			result = result.replace("роль Луция", "роль легионера")
	return result


func clear_input():
	stick = Vector2.ZERO
	held = false
	sprint = false
	fingers.clear()


func start(id: String):
	clear_input()
	page = id
	if is_instance_valid(panel):
		remove_child(panel)
		panel.queue_free()
		panel = null
	focus_button = null
	Input.mouse_mode = (
		Input.MOUSE_MODE_CAPTURED
		if page == "play" and not options.touch
		else Input.MOUSE_MODE_VISIBLE
	)
	if page == "goods":
		panel = preload("res://ui/exchange.gd").new()
		add_child(panel)
	elif page != "play":
		panel = VBoxContainer.new()
		add_child(panel)
		panel.add_theme_constant_override("separation", 7)
		panel.custom_minimum_size.x = 406 if page == "title" else 678
		panel.minimum_size_changed.connect(finish, CONNECT_DEFERRED)
		panel.modulate.a = 0
		panel.create_tween().tween_property(panel, "modulate:a", 1., .21)
	queue_redraw()


func finish():
	if not is_inside_tree() or page == "play":
		return
	if not is_instance_valid(panel):
		return
	if page == "goods":
		panel.reflow()
		return
	panel.reset_size()
	panel.position = Vector2(88, size.y * .49) if page == "title" else (size - panel.size) * .5
	if page in ["cinema", "brief", "parley", "market", "council", "scribe", "petition", "decree"]:
		panel.position = Vector2((size.x - panel.size.x) * .5, size.y - panel.size.y - 44)
	var plate = panel.get_node_or_null("Illustration/Regalia")
	if plate:
		var factor = minf(1., minf((size.x - panel.size.x - 108.) / plate.size.x, (size.y - 36.) / plate.size.y))
		plate.visible = factor >= .56
		if plate.visible:
			var width: float = plate.size.x * factor
			panel.position.x += (width + 54.) * .5
			plate.scale = Vector2.ONE * factor
			plate.position = Vector2(-width - 54., (panel.size.y - plate.size.y * factor) * .5)
	if focus_button and not get_viewport().gui_get_focus_owner():
		focus_button.grab_focus()
	queue_redraw()


func label(key: String, pt: int = 22, serif := false, col := IVORY):
	var l := Label.new()
	l.text = word(key)
	l.size.x = panel.custom_minimum_size.x
	l.add_theme_font_size_override("font_size", pt)
	if serif:
		l.add_theme_font_override("font", SERIF)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(l)
	return l


func style(bg: Color, accent: Color):
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_width_left = 3
	s.border_color = accent
	s.content_margin_left = 20
	s.content_margin_right = 20
	return s


func button(id: String, caption := "", enabled := true):
	var b := Button.new()
	b.text = word(caption if caption != "" else id)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if page == "title" else HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size.y = (
		43 if page == "title" else (46 if page in ["pause", "atlas", "debate"] else 50)
	)
	b.add_theme_font_size_override(
		"font_size",
		(
			19
			if (
				page
				in [
					"cinema", "brief", "parley", "market", "council", "scribe", "petition", "decree"
				]
			)
			else 21
		)
	)
	b.add_theme_stylebox_override(
		"normal", style(Color(.19, .2, .207, .65), Color(.71, .61, .43, .45))
	)
	for state in ["focus", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, style(GOLD, Color.WHITE))
		b.add_theme_color_override("font_" + state + "_color", INK)
	b.add_theme_color_override("font_color", IVORY)
	b.disabled = not enabled
	b.pressed.connect(func(): action.emit(id))
	panel.add_child(b)
	if not focus_button and enabled:
		focus_button = b
	return b


func toast(msg):
	notice = word(msg)
	ttl = 2.1


func _process(dt):
	if ttl > 0:
		ttl -= dt
	if page == "play":
		queue_redraw()


func text_at(s: String, pos: Vector2, pt: int, color := IVORY, face: Font = font, center := false):
	if center:
		pos.x -= face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x * .5
	draw_string_outline(
		face, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, 4, Color(.04, .023, .023, .66)
	)
	draw_string(face, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, color)


func fade(area: Rect2, a: Color, b: Color, vertical := false):
	var p := area.position
	var q := area.end
	draw_polygon(
		[p, Vector2(q.x, p.y), q, Vector2(p.x, q.y)],
		[a, a if vertical else b, b, b if vertical else a]
	)


func _draw():
	if not options or not hud_on:
		return
	var w := size.x
	var h := size.y
	var zero := Color(.03, .04, .05, 0)
	if page == "title":
		fade(Rect2(0, 0, w * .71, h), Color(.025, .028, .043, .99), zero)
		fade(Rect2(0, h * .48, w, h * .52), zero, Color(.013, .015, .02, .71), true)
		var y := h * .49
		draw_texture_rect(EAGLE, Rect2(88, y - 269, 55, 55), false)
		text_at(word("date"), Vector2(163, y - 233), 17, GOLD)
		text_at("ROMA", Vector2(79, y - 107), 116, IVORY, SERIF)
		draw_line(Vector2(90, y - 83), Vector2(494, y - 83), GOLD, 1.4)
		text_at("F A L L   O F   T H E   R E P U B L I C", Vector2(90, y - 49), 19, GOLD, SERIF)
		text_at("I    /    ALEA IACTA EST", Vector2(w - 307, h - 44), 18, GOLD, SERIF)
		return
	if page == "goods":
		draw_rect(Rect2(Vector2.ZERO, size), Color(.031, .025, .02, .72))
		return
	if page != "play":
		if (
			page
			in ["cinema", "brief", "parley", "market", "council", "scribe", "petition", "decree"]
		):
			fade(Rect2(0, h * .26, w, h * .74), zero, Color(.02, .025, .03, 1), true)
			draw_rect(
				Rect2(panel.position - Vector2(24, 18), panel.size + Vector2(48, 36)),
				Color(.05, .06, .07, .87)
			)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color(.025, .035, .045, .86))
		return
	fade(Rect2(0, 0, w, 154), Color(.024, .022, .021, .78), zero, true)
	text_at("III" if sailing else "XIII", Vector2(44, 55), 25, GOLD, SERIF)
	for i in range(2):
		var r := Rect2(111, 36 + i * 17, 189, 9)
		draw_rect(r, Color(.09, .04, .034, .89))
		r.size.x *= stats[i] / 100.
		draw_rect(r, Color("d65346") if i == 0 else Color("e1b779"))
	text_at(
		(
			region
			if region
			else word(
				(
					"dyrr"
					if quest in ["q19", "q20"]
					else (
						"phar"
						if quest in ["q22", "q23"]
						else (
							"capital"
							if quest in ["q15", "q16", "q17", "q18"]
							else (
								"port"
								if sailing
								else (
									"fort"
									if quest in ["q9", "q10", "q11", "q12"]
									else "city" if quest in ["q5", "q6", "q7", "q8"] else "title"
								)
							)
						)
					)
				)
			)
		),
		Vector2(w * .5, 37),
		15,
		GOLD,
		font,
		true
	)
	text_at(word(quest), Vector2(w * .5, 71), 24, IVORY, SERIF, true)
	if order != "":
		text_at(order, Vector2(42, 99), 18)
	var buttons := controls() if options.touch else {}
	markers.begin(self, buttons)
	for marker in hints:
		var projection: Vector2 = marker[0]
		var col: Color = marker[1]
		var p: Vector2 = markers.place(projection, markers.width(font, marker[2]))
		if p.distance_squared_to(projection) > 24. * 24.:
			var dir := p.direction_to(projection)
			draw_line(p, p + dir * 16., DARK, 4.)
			draw_line(p, p + dir * 16., col, 2.)
		draw_colored_polygon(
			[p + Vector2(0, -12), p + Vector2(9, 0), p + Vector2(0, 12), p + Vector2(-9, 0)], DARK
		)
		draw_colored_polygon(
			[p + Vector2(0, -8), p + Vector2(6, 0), p + Vector2(0, 8), p + Vector2(-6, 0)], col
		)
		if marker[2] != "":
			text_at(marker[2], p + Vector2(0, -19), 16, IVORY, font, true)
	if sailing:
		text_at(status, Vector2(w * .5, h - 52), 20, GOLD, font, true)
	if prompt != "":
		draw_rect(Rect2(w * .5 - 151, h - 128, 302, 47), DARK)
		var key := "A    " if pad else "E    "
		text_at(
			("" if options.touch else key) + word(prompt),
			Vector2(w * .5, h - 97),
			21,
			GOLD,
			font,
			true
		)
	if ttl > 0:
		text_at(notice, Vector2(w * .5, h - 161), 21, GOLD, font, true)
	if options.touch:
		for id in buttons:
			icon(id, buttons[id])
	elif ammo >= 0:
		text_at(word("javelin") + "  × " + str(ammo) + "    R / LB", Vector2(42, h - 66), 19, GOLD)
	if sailing and not options.touch:
		text_at(word("navkeys"), Vector2(w * .5, h - 92), 17, IVORY, font, true)
	if not sailing and not pad and not options.touch:
		text_at(word("tip"), Vector2(41, h - 35), 17)
		text_at("H   +  × " + str(med), Vector2(w - 152, h - 35), 18)


func controls() -> Dictionary:
	var layout := areas()
	if options.southpaw:
		for id in layout:
			var area: Vector3 = layout[id]
			area.x = size.x - area.x
			layout[id] = area
	return layout


func areas() -> Dictionary:
	var w := size.x
	var h := size.y
	var s: float = options.size
	var result := {
		"move": Vector3(144 * s, h - 136 * s, 86 * s),
		"pause": Vector3(w - 66, 56, 35),
		"hit": Vector3(w - 99 * s, h - 104 * s, 56 * s),
		"block": Vector3(w - 227 * s, h - 86 * s, 43 * s),
		"roll": Vector3(w - 207 * s, h - 194 * s, 42 * s),
		"heavy": Vector3(w - 80 * s, h - 230 * s, 41 * s),
		"use": Vector3(w - 337 * s, h - 100 * s, 40 * s),
		"orders": Vector3(65 * s, h - 302 * s, 37 * s),
		"heal": Vector3(158 * s, h - 317 * s, 35 * s),
		"lock": Vector3(w - 78 * s, h - 327 * s, 33 * s)
	}

	if not sailing:
		result.sprint = Vector3(250 * s, h - 282 * s, 34 * s)
	if subjective and not sailing:
		var civic = {
			"use": result.hit, "move": result.move, "pause": result.pause, "sprint": result.sprint
		}
		if order:
			civic.orders = result.orders
		return civic
	if quest in ["q15", "q16", "q17"]:
		for id in ["hit", "heavy", "block", "heal", "orders", "lock"]:
			result.erase(id)
		return result
	if sailing:
		result.brake = Vector3(w - 227 * s, h - 86 * s, 43 * s)
		for id in ["block", "heavy", "use", "lock", "heal"]:
			result.erase(id)
		return result
	if quest == "drill0":
		for k in ["heavy", "hit", "block", "heal"]:
			result.erase(k)
	if quest != "drill0":
		result.swap = Vector3(w - 203 * s, h - 304 * s, 32 * s)
	if ammo < 0 and quest not in ["drill0", "drill2", "drill3"]:
		result.stow = Vector3(w - 80 * s, h - 330 * s, 32 * s)
	if ammo >= 0:
		result["pilum"] = Vector3(w - 318 * s, h - 212 * s, 37 * s)
	if order == "":
		result.erase("orders")
	if ammo < 0:
		result.erase("lock")
	return result


func icon(id: String, area: Vector3):
	var c := Vector2(area.x, area.y)
	var r := area.z
	var active := id in fingers.values()
	var opacity: float = options.opacity
	draw_circle(c, r, Color(.45, .17, .08, .8) if active else Color(.05, .052, .059, .53 * opacity))
	draw_arc(c, r - 1, 0, TAU, 48, GOLD if active else Color(.96, .88, .72, .69 * opacity), 2, true)
	if id == "move":
		draw_circle(c + stick * r * .62, r * .38, Color(.93, .88, .73, .77 * opacity))
		return
	if sailing and id == "hit":
		draw_circle(c, 17., IVORY, false, 2.4, true)
		draw_circle(c, 5., GOLD)
	elif id == "block":
		draw_polyline(
			[
				c + Vector2(-15, -13),
				c + Vector2(15, -13),
				c + Vector2(13, 5),
				c + Vector2(0, 18),
				c + Vector2(-13, 5),
				c + Vector2(-15, -13)
			],
			IVORY,
			3,
			true
		)
	elif id in ["hit", "heavy"]:
		for s in [1, -1] if id == "heavy" else [1]:
			draw_line(c + Vector2(-16 * s, 16), c + Vector2(17 * s, -17), IVORY, 5, true)
			draw_line(c + Vector2(-18 * s, 1), c + Vector2(-1 * s, 18), GOLD, 4, true)
	else:
		var glyph = {
			"swap": "⇄",
			"sprint": "»»",
			"brake": "■",
			"stow": "↓",
			"pilum": "↑" + str(ammo),
			"pause": "II",
			"roll": "»",
			"orders": "XIII",
			"use": "E",
			"heal": "+" + str(med),
			"lock": "◎"
		}
		text_at(
			glyph[id], c + Vector2(0, 8), 21 if id in ["orders", "heal"] else 28, IVORY, font, true
		)


func touch(event) -> bool:
	if not options.touch or page != "play":
		return false
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			var id := "look"
			var all := controls()
			for k in all:
				var p: Vector3 = all[k]
				if event.position.distance_to(Vector2(p.x, p.y)) <= p.z * 1.03:
					id = k
					break
			if id in fingers.values():
				return true
			fingers[event.index] = id
			if id == "move":
				move_pad(event.position)
			elif id == "sprint":
				sprint = true
			elif id == "block":
				held = true
			elif id != "look":
				action.emit(id)
		else:
			match fingers.get(event.index, ""):
				"move":
					stick = Vector2.ZERO
				"sprint":
					sprint = false
				"block":
					held = false
			fingers.erase(event.index)
		return true
	if event is InputEventScreenDrag:
		match fingers.get(event.index, ""):
			"move":
				move_pad(event.position)
			"look":
				look.emit(event.relative)
		return true
	return false


func move_pad(p: Vector2):
	var area: Vector3 = controls().move
	stick = ((p - Vector2(area.x, area.y)) / (area.z * .7)).limit_length()
