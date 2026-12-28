extends "res://ui/exchange_face.gd"
# One input owner. No button or timer retains a reference to a previous campaign.
var finger := -1
var held := ""
var began := Vector2.ZERO
var dragged := false
var start_row := 0
var ticket := {}
var last_receipt := -1000
var last_signature := ""
var vendor := -1
var archived := ""
var last_axis := 0


func setup(game, shop: int):
	g = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	vendor = shop
	pack = shop == -1
	lang = int(game.options.english)
	reflow()
	refresh()
	set_process(false)


func reflow():
	if not g:
		return
	var safe := Rect2(Vector2.ZERO, g.hud.size)
	if OS.has_feature("mobile"):
		var display := DisplayServer.get_display_safe_area()
		if display.has_area():
			var local: Rect2 = g.hud.get_screen_transform().affine_inverse() * Rect2(display)
			safe = safe.intersection(local)
	fit_to(safe)
	cancel()


func cancel():
	finger = -1
	held = ""
	ticket = {}
	dragged = false
	down = ""
	queue_redraw()


func refresh(wanted := ""):
	var s = g.mission.story
	items.clear()
	contents.clear()
	for id in Market.STOCK:
		var owned: bool = s.cargo.bag.get(id, 0) > 0
		if owned:
			contents.append(id)
		if owned if pack else Market.STOCK[id][0] == vendor:
			items.append(id)
	if not pack and s.service and vendor in [0, 1, Market.JOURNAL]:
		items.append("repair")
	if wanted in items:
		index = items.find(wanted)
	index = clampi(index, 0, maxi(0, items.size() - 1))
	top = clampi(top, maxi(0, index - 2), mini(index, maxi(0, items.size() - 3)))
	chosen = items[index] if items else ""
	store = -1 if pack else vendor
	zones.clear()
	zones.close = Rect2(1164, 28, 68, 61)
	if vendor >= 0:
		zones.pack = Rect2(45, 561, 216, 50)
	if vendor >= 0 and not pack:
		zones.buy = Rect2(46, 109, 230, 58)
		zones.sell = Rect2(284, 109, 230, 58)
	for i in range(top, mini(top + 3, items.size())):
		zones["row" + str(i)] = Rect2(46, 178 + (i - top) * 114, 468, 106)
	if items.size() > 3:
		zones.up = Rect2(46, 511, 100, 46)
		zones.down = Rect2(414, 511, 100, 46)
	for i in range(contents.size()):
		zones["bag" + str(i)] = slot(i)
	if chosen:
		if chosen != "repair":
			zones.use = Rect2(1017, 475, 191, 62) if not pack else Rect2(665, 475, 441, 62)
			if not pack:
				zones.minus = Rect2(567, 475, 61, 62)
				zones.plus = Rect2(688, 475, 61, 62)
		if not pack:
			zones.confirm = (
				Rect2(764, 475, 238, 62) if chosen != "repair" else Rect2(665, 475, 441, 62)
			)
	queue_redraw()


func flash(id: String, bad := false, detail := ""):
	notice = id
	negative = bad
	suffix = detail
	pulse = 1.
	set_process(true)
	queue_redraw()


func _process(dt):
	pulse = maxf(0., pulse - dt * (4.4 if notice.is_empty() else .72))
	if pulse <= 0.:
		notice = ""
		set_process(false)
	queue_redraw()


func select(i: int):
	if not items:
		return
	index = posmod(i, items.size())
	amount = 1
	refresh()
	flash("")


func switch_pack(id := ""):
	if vendor < 0:
		return
	if not pack:
		archived = chosen
	pack = not pack
	top = 0
	index = 0
	amount = 1
	refresh(id if pack else archived)
	flash("")


func current(key := "confirm") -> Dictionary:
	if not chosen:
		return {}
	var op := "use" if key == "use" else mode_for(chosen)
	return Market.quote(g.mission, chosen, op, amount if op in ["buy", "sell"] else 1, store)


func submit(key: String, original: Dictionary, physical: bool):
	if not chosen or not zones.has(key):
		return
	var proposal := current(key)
	if physical and original != proposal:
		flash("stale", true)
		return
	var now := Time.get_ticks_msec()
	var signature: String = chosen + proposal.action
	# Mouse events emulated from touch are also filtered below. The short guard
	# covers a second hardware tap as well as duplicate controller edges.
	if physical and now - last_receipt < 240 and signature == last_signature:
		return
	var issue := Market.settle(g.mission, proposal)
	if issue:
		flash(issue, true)
		return
	last_signature = signature
	last_receipt = now
	if store >= 0:
		g.mission.trader(store + 4).acknowledge()
	g.music.play("mail")
	var info: String = proposal.action
	var detail := ""
	if info in ["buy", "sell"]:
		detail = "   ·   %s × %d" % [title(chosen), amount]
	elif info == "use" and chosen not in Market.FOOD:
		info = "remove" if proposal.worn else "wear"
	amount = 1
	refresh(chosen)
	flash(info, false, detail)


func command(key: String, original := {}, physical := false):
	if not is_inside_tree() or g.hud.panel != self or g.hud.page != "goods":
		return
	cancel()
	match key:
		"close", "back":
			if pack and vendor >= 0:
				switch_pack()
			else:
				g.page(
					"journal" if vendor == Market.JOURNAL else ("pause" if vendor < 0 else "play")
				)
		"buy", "sell":
			if not zones.has(key):
				return
			selling = key == "sell"
			amount = 1
			refresh()
			flash("")
		"pack":
			switch_pack()
		"minus", "plus":
			if not zones.has(key):
				return
			amount = clampi(amount + (1 if key == "plus" else -1), 1, limit())
			flash("")
		"up", "down":
			scroll_rows(top + (-1 if key == "up" else 1))
		"nextgood", "prevgood":
			select(index + (1 if key == "nextgood" else -1))
		"purchase", "resell":
			if not pack and chosen != "repair":
				selling = key == "resell"
				submit("confirm", {}, false)
		"confirm", "use", "usegood":
			submit("confirm" if key == "confirm" else "use", original, physical)
		_:
			if key.begins_with("row"):
				select(int(key.substr(3)))
			elif key.begins_with("bag"):
				var id: String = contents[int(key.substr(3))]
				if id in items:
					select(items.find(id))
				else:
					switch_pack(id)


func scroll_rows(line: int):
	top = clampi(line, 0, maxi(0, items.size() - 3))
	index = clampi(index, top, top + 2)
	amount = 1
	refresh()
	flash("")


func at(point: Vector2) -> String:
	for key in zones:
		if zones[key].has_point(point):
			return key
	return ""


func pointer(p: Vector2, device: int, state: int):
	var key := at(p)
	if state == 1 and finger == -1 and key:
		finger = device
		began = p
		held = key
		down = key
		ticket = current(key) if key in ["confirm", "use"] else {}
		start_row = top
	elif state == 0 and finger == device:
		var selection := held
		var active := key == held and not dragged and held != ""
		var original := ticket
		cancel()
		if active:
			command(selection, original, true)
	elif state == 2:
		if finger == device:
			var dy := began.y - p.y
			if held.begins_with("row") and (absf(dy) > 12. or dragged):
				dragged = true
				scroll_rows(start_row + roundi(dy / 100.))
			down = key if key == held and not dragged else ""
		if device == -2 and hover != key:
			hover = key
			queue_redraw()
			return
		if finger != device:
			return
	else:
		return
	queue_redraw()


func handle(e: InputEvent):
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouse:
		var p := get_global_transform_with_canvas().affine_inverse() * Vector2(e.position)
		if e is InputEventScreenTouch:
			if e.canceled:
				if finger == e.index:
					cancel()
			else:
				pointer(p, e.index, int(e.pressed))
		elif e is InputEventScreenDrag:
			pointer(p, e.index, 2)
		elif e is InputEventMouseMotion:
			pointer(p, -2, 2)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			pointer(p, -2, int(e.pressed))
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			command("nextgood" if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else "prevgood")
		return
	var key := ""
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode if e.physical_keycode else e.keycode:
			KEY_ESCAPE, KEY_BACKSPACE:
				key = "back"
			KEY_UP, KEY_W:
				key = "prevgood"
			KEY_DOWN, KEY_S:
				key = "nextgood"
			KEY_TAB:
				key = "buy" if selling else "sell"
			KEY_LEFT, KEY_MINUS, KEY_KP_SUBTRACT:
				key = "minus"
			KEY_RIGHT, KEY_PLUS, KEY_EQUAL, KEY_KP_ADD:
				key = "plus"
			KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
				key = "use" if pack else "confirm"
			KEY_E:
				key = "use"
			KEY_I:
				key = "pack"
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_B, JOY_BUTTON_START:
				key = "back"
			JOY_BUTTON_DPAD_UP:
				key = "prevgood"
			JOY_BUTTON_DPAD_DOWN:
				key = "nextgood"
			JOY_BUTTON_DPAD_LEFT:
				key = "minus"
			JOY_BUTTON_DPAD_RIGHT:
				key = "plus"
			JOY_BUTTON_LEFT_SHOULDER:
				key = "buy"
			JOY_BUTTON_RIGHT_SHOULDER:
				key = "sell"
			JOY_BUTTON_A:
				key = "use" if pack else "confirm"
			JOY_BUTTON_X:
				key = "use"
			JOY_BUTTON_Y:
				key = "pack"
	elif e is InputEventJoypadMotion and e.axis == JOY_AXIS_LEFT_Y:
		if absf(e.axis_value) < .35:
			last_axis = 0
		elif absf(e.axis_value) > .72 and not last_axis:
			last_axis = signi(int(e.axis_value * 10))
			key = "nextgood" if last_axis > 0 else "prevgood"
	if key:
		command(key, current(key) if key in ["use", "confirm"] else {}, true)
