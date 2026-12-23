extends Control
# A separate 3D portrait set above the campaign. Closing the editor never
# repositions a saved character or writes the draft without confirmation.
signal closed(apply: bool, record: Dictionary)
const Service = preload("res://game/service.gd")
const Outfit = Service.Outfit
const KEYS = ["face", "hair", "tint", "beard", "eyes", "skin", "body", "age", "scar", "mark"]
const GOLD = Color("f3cf92")
const PAPER = Color("fff1d9")
const INK = Color("13181c")
var stage := Node3D.new()
var actor = preload("res://characters/unit.gd").new()
var lens := Camera3D.new()
var record: Dictionary
var before: Dictionary
var ui
var equipment := false
var editing := false
var closeup := false
var zoom := 0.
var drag := -1
var column: VBoxContainer
var right: VBoxContainer
var holdings
var selected := 0
var rows: Array = []
var fields := {}
var stats: Label
var status: Label
var heading: Label
var accept: Button
var previous: Button
var turn := .18
var bare := false


func word(key: String) -> String:
	return ui.word(key)


func setup(w, hud, saved: Dictionary = {}):
	ui = hud
	editing = not saved.is_empty()
	equipment = editing
	record = saved.duplicate(true) if editing else Service.fresh()
	before = record.duplicate(true)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(stage)
	stage.position = Vector3(0, 120, 0)
	var courtyard = preload("res://art/atrium.glb").instantiate()
	stage.add_child(courtyard)
	for part in courtyard.get_children():
		part.material_override = w.land
	stage.add_child(actor)
	actor.setup("lucius", Vector3.ZERO, w.cloth, 0)
	actor.collision_layer = 0
	actor.collision_mask = 0
	actor.rotation.y = PI + turn
	stage.add_child(lens)
	lens.current = true
	lens.fov = 39
	lens.near = .04
	for s in [-1, 1]:
		var light := OmniLight3D.new()
		light.omni_range = 4.8
		light.position = Vector3(s * 1.65, 2.1, 1.53 if s == -1 else -.71)
		light.light_energy = 2.14 if s == -1 else 1.77
		light.light_color = Color("ffdfb1" if s == -1 else "ffa450")
		stage.add_child(light)
	column = VBoxContainer.new()
	right = VBoxContainer.new()
	for c in [column, right]:
		add_child(c)
		c.custom_minimum_size.x = 344.
		c.add_theme_constant_override("separation", 7)
	resized.connect(layout)
	previous = make_button(
		self,
		word("zoom"),
		func():
			closeup = not closeup
			update_model()
	)
	previous.custom_minimum_size = Vector2(269, 47)
	layout()
	redraw()


func layout():
	if not column:
		return
	column.position = Vector2(40, 38)
	right.position = Vector2(size.x - 384, 38)
	previous.position = Vector2(size.x * .5 - 134.5, size.y - 75.)
	queue_redraw()


func _draw():
	if not ui:
		return
	var w := size.x
	var h := size.y
	for side in [0, 1]:
		var x := 0. if side == 0 else w - 411.
		draw_rect(Rect2(x, 0, 411, h), Color(.035, .044, .052, .924))
		var a := 410. if side == 0 else w - 411.
		draw_line(Vector2(a, 0), Vector2(a, h), Color(.85, .66, .42, .49))
	draw_string(
		ui.SERIF, Vector2(w * .5 - 37, 48), "XIII", HORIZONTAL_ALIGNMENT_CENTER, 74, 25, GOLD
	)
	var hint = word("inspect")
	draw_string_outline(
		ui.font, Vector2(w * .5 - 204, h - 92), hint, HORIZONTAL_ALIGNMENT_CENTER, 408, 16, 4, INK
	)
	draw_string(
		ui.font, Vector2(w * .5 - 204, h - 92), hint, HORIZONTAL_ALIGNMENT_CENTER, 408, 16, GOLD
	)


func label(parent, text: String, pt := 20, accent := false) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size.x = 336
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", pt)
	l.add_theme_color_override("font_color", GOLD if accent else PAPER)
	if pt >= 26:
		l.add_theme_font_override("font", ui.SERIF)
	parent.add_child(l)
	return l


func make_button(parent, caption: String, fn: Callable) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.text = caption
	b.custom_minimum_size.y = 45
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_stylebox_override(
		"normal", ui.style(Color(.25, .25, .24, .63), Color(.65, .48, .33, .72))
	)
	for key in ["focus", "hover", "pressed"]:
		b.add_theme_stylebox_override(key, ui.style(GOLD, GOLD))
		b.add_theme_color_override("font_" + key + "_color", INK)
	b.pressed.connect(fn)
	return b


func row(host, key: String, id: int):
	var container := HBoxContainer.new()
	host.add_child(container)
	var back := make_button(container, "‹", change.bind(id, -1))
	back.custom_minimum_size.x = 52
	var current := make_button(container, key, change.bind(id, 1))
	current.custom_minimum_size.x = 229
	current.add_theme_font_size_override("font_size", 16)
	var next := make_button(container, "›", change.bind(id, 1))
	next.custom_minimum_size.x = 52
	rows.append([key, id, current])


func redraw():
	for c in [column, right]:
		for child in c.get_children():
			c.remove_child(child)
			child.queue_free()
	rows.clear()
	fields.clear()
	label(column, word("armoury" if equipment else "portrait"), 29, true)
	var keys = Service.SLOTS if equipment else KEYS
	for i in range(keys.size()):
		row(column, keys[i], i)
	if not editing:
		make_button(column, word("portrait" if equipment else "armoury"), tab)
	make_button(column, word("back"), finish.bind(false))
	heading = label(right, word("profile") if equipment else word("create"), 25, true)
	if not equipment:
		for key in ["name", "family"]:
			var edit := LineEdit.new()
			edit.placeholder_text = word(key)
			edit.text = record[key]
			edit.max_length = 16
			edit.custom_minimum_size.y = 43
			edit.add_theme_font_size_override("font_size", 22)
			edit.text_changed.connect(rename_character.bind(key))
			right.add_child(edit)
			fields[key] = edit
		row(right, "origin", 10)
		row(right, "tradejob", 11)
		label(right, word("citizenship"), 16)
	else:
		label(
			right, record.name + " " + record.family + "   ·   " + Service.DUTIES[record.rank], 19
		)
		label(right, word("worn") + "    " + str(100 - record.wear) + " %", 18, true)
	stats = label(right, "", 17, true)
	status = label(right, "", 16)
	accept = make_button(right, word("ready" if editing else "join"), finish.bind(true))
	if not editing and equipment:
		accept.text = word("portrait")
	update_model()
	column.reset_size()
	right.reset_size()
	if ui.pad:
		rows[0][2].grab_focus()


func rename_character(value: String, key: String):
	record[key] = value.strip_edges()
	accept.disabled = record.name == "" or record.family == ""


func finish(ok: bool):
	if ok and equipment and not editing:
		tab()
		return
	closed.emit(ok, record)


func tab():
	equipment = not equipment
	closeup = false
	bare = false
	selected = 0
	redraw()


func change(id: int, step: int):
	if id == 10:
		record.origin = posmod(record.origin + step, 5)
	elif id == 11:
		record.trade = posmod(record.trade + step, 6)
	elif equipment:
		selected = id
		for k in range(Outfit.OPTIONS[id]):
			record.gear[id] = posmod(record.gear[id] + step, Outfit.OPTIONS[id])
			if (
				not holdings
				or preload("res://game/market.gd").allowed(holdings, id, record.gear[id])
			):
				break
		closeup = id == 0
		bare = false
	else:
		record.face[id] = posmod(record.face[id] + step, Outfit.TRAITS[id])
		record.age = Service.AGES[record.face[7]]
		closeup = id != 6
		bare = true
	update_model()


func update_model():
	var gear: Array = record.gear.duplicate()
	if not equipment and (closeup or bare):
		gear[0] = 0
	actor.outfit.apply(actor, record.face, gear, record.wear)
	actor.outfit.guard.visible = not closeup
	actor.outfit.blade.visible = not closeup
	var en: bool = ui.options.english
	for entry in rows:
		var j: int = entry[1]
		var value: String
		if j == 10:
			value = word("origins").split("|")[record.origin]
		elif j == 11:
			value = word("trades").split("|")[record.trade]
		elif equipment:
			value = word("item" + str(j)).split("|")[record.gear[j]]
		elif j == 7:
			value = str(record.age)
		elif j in [1, 3, 8, 9] and record.face[j] == 0:
			value = word("no")
		else:
			value = "%02d" % int(record.face[j] + 1)
		entry[2].text = value if j >= 10 else word(entry[0]) + "   ·   " + value
	var attributes := Service.stats(record)
	var base := Service.stats(before)
	var info := ""
	for i in range(attributes.size()):
		var d: int = attributes[i] - base[i]
		var mark := "  (%+d)" % d if d and equipment else ""
		info += word(Service.STATS[i]) + "   " + str(attributes[i]) + mark + "\n"
	stats.text = info.strip_edges()
	status.text = word("desc" + str(selected)) if equipment else ""
	accept.disabled = record.name == "" or record.family == ""
	if equipment and editing:
		status.text += (
			"\n"
			+ word("exp")
			+ "  "
			+ str(record.xp)
			+ "    "
			+ word("trustoff")
			+ "  "
			+ str(record.trust)
		)


func _gui_input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			drag = e.index
		elif e.index == drag:
			drag = -1
	elif e is InputEventScreenDrag and e.index == drag:
		turn += e.relative.x * .012
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and drag == -1:
		turn += e.relative.x * .012
	elif (
		e is InputEventMouseButton
		and e.pressed
		and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
	):
		closeup = e.button_index == MOUSE_BUTTON_WHEEL_UP
		update_model()


func _process(dt):
	if not ui:
		return
	var axis := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	if absf(axis) > .24:
		turn += axis * dt * 2.
	actor.rotation.y = lerp_angle(actor.rotation.y, PI + turn, 1 - exp(-14 * dt))
	actor.motion.animate(actor, dt, 0)
	zoom = lerpf(zoom, float(closeup), 1 - exp(-10 * dt))
	var height: float = actor.picture.scale.y
	lens.position = Vector3(0, lerpf(1.33, 1.66 * height, zoom), lerpf(3.84, .85, zoom))
	lens.look_at(stage.global_position + Vector3.UP * lerpf(.88, 1.615 * height, zoom))
