extends "res://tests/run.gd"
const Market = preload("res://game/market.gd")
var film := false
var frames := ""


func send_touch(p: Vector2, pressed: bool, finger := 0):
	var e = InputEventScreenTouch.new()
	e.position = p
	e.index = finger
	e.pressed = pressed
	root.push_input(e, true)


func point(id: String) -> Vector2:
	var panel = g.hud.panel
	return panel.get_global_transform_with_canvas() * panel.zones[id].get_center()


func tap(id: String):
	var p = point(id)
	send_touch(p, true)
	send_touch(p, false)


func key(k: Key):
	var e = InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)


func joy(k: JoyButton):
	var e = InputEventJoypadButton.new()
	e.button_index = k
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)


func hold(n: int, photo := ""):
	if not film:
		return
	for i in range(n):
		await process_frame
	if photo and frames:
		await RenderingServer.frame_post_draw
		expect(
			root.get_texture().get_image().save_jpg(frames + "/" + photo + ".jpg", .96) == OK,
			"shot " + photo
		)


func open_shop(v: int):
	var m = g.mission
	m.hero.position = m.trader(v + 4).position + Vector3.BACK
	g.page("play")
	key(KEY_E)
	expect(g.hud.page == "goods" and g.hud.panel.store == v, "enter with E " + str(v))


func play_movie():
	var m = g.mission
	var c = g.cam
	var s = m.story
	g.options.touch = true
	g.page("play")
	for i in range(120):
		await physics_frame
		var goal = m.trader(6).position
		var diff = goal - m.hero.position
		var move = diff.normalized() if diff.length() > 1.62 else Vector3.ZERO
		c.yaw = lerp_angle(c.yaw, atan2(-diff.x, -diff.z), .082)
		m.simulate(1. / 60., move, false, c)
		c.follow(m.hero, 1. / 60.)
		m.hud(g.hud, c)
	expect(m.vendor() == 2, "approach")
	await hold(7, "street")
	key(KEY_E)
	await hold(15, "stall")
	tap("plus")
	await hold(11)
	tap("plus")
	await hold(13, "offer")
	var price = Market.price(s, "far")
	var coins = s.coins
	tap("confirm")
	expect(s.coins == coins - 3 * price, "buy three")
	await hold(16, "bought")
	tap("row1")
	await hold(12)
	tap("confirm")
	await hold(14)
	tap("sell")
	tap("row0")
	await hold(16, "sell")
	tap("confirm")
	expect(s.cargo.bag.far == 2, "sell one")
	await hold(17)
	tap("pack")
	await hold(12, "pack")
	tap("close")
	tap("close")
	await hold(10)


func exercise():
	var m = g.mission
	var s = m.story
	var kit = s.cargo.bag
	for id in Market.STOCK:
		kit[id] = 1
	for en in [false, true]:
		g.options.english = en
		for px in [Vector2i(1280, 720), Vector2i(960, 540), Vector2i(1600, 720)]:
			root.size = px
			await process_frame
			for i in range(5):
				open_shop(i)
				var p = g.hud.panel
				for mode in ["buy", "sell"]:
					tap(mode)
					for j in range(p.items.size()):
						p.select(j)
						await process_frame
						expect(not p.overflow, "text " + p.chosen)
						expect(p.zones.has("row" + str(j)), "scroll " + p.chosen)
						for r in p.zones.values():
							expect(
								Rect2(Vector2.ZERO, g.hud.size).encloses(
									p.get_global_transform_with_canvas() * r
								),
								"safe " + p.chosen
							)
				expect(p.contents.size() == 15, "full pack")
				tap("close")
			print("CATALOG ", px, " EN ", en)
	kit.clear()
	s.coins = 0
	open_shop(2)
	var w = g.hud.panel
	tap("confirm")
	expect(w.notice == "poor" and s.coins == 0 and not kit, "poor")
	s.coins = 75
	var orig = s.coins
	var price = Market.price(s, "far")
	var real = s.path
	s.path = "user://missing-io-test/shop_"
	tap("confirm")
	expect(w.notice == "write" and s.coins == orig and s.cargo.bag.is_empty(), "trade rollback")
	s.path = real
	var pt = point("confirm")
	send_touch(pt, true)
	key(KEY_DOWN)
	send_touch(pt, false)
	expect(s.coins == orig and w.chosen == "sal", "stale selection")
	key(KEY_UP)
	tap("plus")
	for i in range(10):
		tap("confirm")
	expect(s.coins == orig - 2 * price and s.cargo.bag.far == 2, "repeat")
	joy(JOY_BUTTON_RIGHT_SHOULDER)
	joy(JOY_BUTTON_A)
	expect(s.cargo.bag.far == 1 and s.coins == orig - 2 * price + 1, "pad sale")
	send_touch(pt, true)
	g.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	g.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
	send_touch(pt, false)
	expect(s.cargo.bag.far == 1, "pause cancels")
	send_touch(pt, true)
	key(KEY_ESCAPE)
	send_touch(pt, false)
	expect(g.hud.page == "play" and s.cargo.bag.far == 1, "close cancels")
	open_shop(1)
	w = g.hud.panel
	var p = point("row2")
	send_touch(p, true)
	var drag = InputEventScreenDrag.new()
	drag.position = p - Vector2(0, 227)
	root.push_input(drag, true)
	send_touch(drag.position, false)
	expect(w.top == 2, "swipe")
	tap("row4")
	expect(w.chosen == "repair", "select kit")
	orig = s.coins
	tap("confirm")
	expect(s.coins == orig - 2 and not s.service.wear, "repair")
	tap("confirm")
	expect(s.coins == orig - 2 and w.current().error == "intact", "no second repair")
	tap("close")
	open_shop(0)
	w = g.hud.panel
	var mouse = InputEventMouseButton.new()
	mouse.position = point("confirm")
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	root.push_input(mouse, true)
	mouse.pressed = false
	root.push_input(mouse, true)
	expect(w.current().error == "sold" and s.cargo.bag.ensis == 1, "mouse stock")
	tap("use")
	tap("sell")
	orig = s.coins
	tap("confirm")
	expect(s.coins == orig and w.current().error == "equipped", "worn")
	tap("close")
	g.act("continue")
	s = m.story
	expect(
		s.service.gear[6] == 1 and s.coins == orig and not s.service.wear and s.cargo.bag.far == 1,
		"trade resume"
	)
	m.story.stage = 14
	g.act("rome")
	g.act("skip")
	s = m.story
	open_shop(2)
	expect(
		g.hud.panel.current().unit == price + 1 and g.hud.panel.current().stock == 6,
		"Rome independent stock and price"
	)
	tap("confirm")
	expect(s.cargo.bag.far == 2 and s.coins == orig - price - 1, "Rome buy")
	tap("close")
	g.act("continue")
	expect(m.story.stage == 15 and m.story.cargo.bag.far == 2, "Rome reload")


func run():
	film = "film" in OS.get_cmdline_user_args()
	frames = OS.get_environment("ROMA_FRAMES")
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.options.english = false
	g.launch()
	var m = g.mission
	m.story.stage = 4
	m.story.coins = 24
	m.story.service = m.Service.fresh()
	m.story.service.drill = 4
	m.story.service.wear = 42
	g.act("onward")
	if film:
		await play_movie()
	else:
		await exercise()
	g.music.silence()
	print("EXCHANGE ", checks, " FAILED ", errors)
	quit(int(errors > 0))
