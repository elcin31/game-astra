extends SceneTree
# Test in a separate XDG_DATA_HOME to protect player saves.
var g
var errors := 0
var checks := 0


func expect(value: bool, what: String):
	checks += 1
	if not value:
		printerr("FAIL: ", what)
		errors += 1


func _initialize():
	if (
		not OS.has_environment("ROMA_TEST_HOME")
		or OS.get_environment("ROMA_TEST_HOME") != OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("ROMA_TEST_HOME") == ""
	):
		printerr("Set ROMA_TEST_HOME=XDG_DATA_HOME to a disposable directory")
		quit(2)
		return
	run.call_deferred()


# Follow streets and skirt static obstacles. Movement and collisions run in physics.
func walk_to(goal: Vector3, tolerance := .42):
	var m = g.mission
	for tick in range(600):
		await physics_frame
		var distance: Vector3 = goal - m.hero.position
		distance.y = 0.
		if distance.length() < tolerance:
			m.simulate(1. / 60, Vector3.ZERO, false, g.cam)
			return
		m.simulate(1. / 60, distance.normalized(), false, g.cam)
	expect(false, "route blocked from " + str(m.hero.position) + " to " + str(goal))
	quit(1)
	await process_frame


func result_checkpoint():
	var m = g.mission
	var screen = g.hud.page
	var state = m.story.read_slot(0, 11)
	expect(
		state and state.stage == m.story.stage and state.coins == m.story.coins, "result " + screen
	)
	if state:
		expect(m.story.save(400 + state.stage, state), "archive " + screen)
	g.act("save")
	expect(g.hud.page == "save", "slot choice " + screen)
	g.act("back")
	expect(g.hud.page == screen, "return " + screen)


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var m = g.mission
	for lang in [true, false]:
		g.options.english = lang
		for view in [
			"pause",
			"journal",
			"brief",
			"parley",
			"guide",
			"settings",
			"end",
			"council",
			"market",
			"finale",
			"harbour",
			"victory",
			"escaped",
			"scribe",
			"petition",
			"decree",
			"settled",
			"withdraw",
			"chapter",
			"save",
			"slots",
			"lost",
			"title"
		]:
			g.page(view)
			await process_frame
			await process_frame
			var rect: Rect2 = g.hud.panel.get_rect()
			expect(
				Rect2(Vector2.ZERO, g.hud.size).encloses(rect), "panel " + view + " " + str(rect)
			)
	for preset in range(5):
		g.options.profile = preset
		g.options.configure(g.world)
		expect(g.options.scale >= .6 and g.options.scale <= 1., "scale")
	g.options.profile = 0
	g.options.configure(g.world)
	# Exercise the same adaptive controller starting on each hardware tier.
	for tier in [0, 1, 2, 3]:
		g.options.profile = 0
		g.options.level = tier
		g.options.scale = g.options.SCALES[tier]
		g.options.bad = 0
		g.options.good = 0
		g.options.frames = 0
		g.options.time = 0.
		g.options.apply(g.world)
		var initial: float = g.options.scale
		for j in range(90):
			g.options.sample(.06, g.world)
		expect(is_equal_approx(g.options.scale, initial), "Auto rejects short pressure")
		for j in range(80):
			g.options.sample(.06, g.world)
		expect(
			(
				g.options.scale < initial
				and g.options.scale >= .6
				and is_equal_approx(root.scaling_3d_scale, g.options.scale)
			),
			"Auto sustained pressure " + str(tier)
		)
	g.options.configure(g.world)
	g.launch()
	var strategic = "hist" in OS.get_cmdline_user_args() or "alt" in OS.get_cmdline_user_args()
	if strategic:
		g.page("title")
		g.act("chronicles")
		g.act("new_alt" if "alt" in OS.get_cmdline_user_args() else "new_hist")
		if g.hud.page == "overwrite":
			g.act("begin_chronicle")
		g.act("scouts")
		expect(g.hud.page == "cinema", "strategic intro")
		g.act("skip")
	var recruit := "service" in OS.get_cmdline_user_args()
	var bonus := 0
	var identity := ""
	if recruit:
		g.edit_soldier()
		g.atelier.change(0, 1)
		g.atelier.change(1, 1)
		g.atelier.finish(true)
		identity = m.story.service.id
		await walk_to(m.leader.position, 1.65)
		g.act("use")
		expect(g.hud.page == "recruit", "take the oath")
		g.act("kit")
		await walk_to(m.roster[2].position, 1.45)
		g.act("use")
		expect(g.hud.page == "training", "enter sparring")
		g.act("spar")
		for i in range(190):
			await physics_frame
			m.simulate(1. / 60, Vector3.ZERO, true, g.cam)
			if m.story.service.drill == 3:
				break
		m.simulate(1. / 60, Vector3.ZERO, false, g.cam)
		g.act("hit")
		for i in range(50):
			await physics_frame
			m.simulate(1. / 60, Vector3.ZERO, false, g.cam)
		expect(m.story.service.drill == 4, "earn training before campaign")
		await walk_to(Vector3(0, 0, -.5))
		await walk_to(Vector3(0, 0, 7))
		bonus = 1
	await physics_frame
	expect(m.story.read_slot(0, 11).stage == 0, "fresh checkpoint")
	g.options.touch = true
	var touch := InputEventScreenTouch.new()
	touch.index = 3
	touch.pressed = true
	touch.position = Vector2(144, g.hud.size.y - 184)
	g.hud.touch(touch)
	expect(g.hud.stick.y < -.5, "touch stick")
	touch.index = 4
	touch.position = Vector2(g.hud.size.x - 227, g.hud.size.y - 86)
	g.hud.touch(touch)
	expect(g.hud.held and g.hud.stick.y < -.5, "touch shield while moving")
	g.hud.clear_input()
	g.options.touch = false
	await walk_to(Vector3(0, 0, 1.1), .08)
	expect(m.hero.position.distance_to(m.leader.position) < 2.65, "in range after training")
	expect(m.hero.position.z < 2, "motion " + str(m.hero.position))
	expect(absf(m.hero.motion.body.rotation.x) < .17, "upright")
	g.act("use")
	expect(g.hud.page == "brief", "centurion interaction")
	g.act("pay")
	if strategic:
		expect(g.hud.page == "cinema", "river shot")
		g.act("skip")
	expect(m.story.coins == 16 + 3 * bonus and m.story.stage == 1, "enlisted")
	for j in range(362):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	print("Crossed at ", m.hero.position)
	expect(m.hero.position.z < -21.9, "bridge")
	g.act("use")
	expect(g.hud.page == "parley", "Sextus")
	expect(g.hud.page == "parley", "valid parley")
	g.act("peace")
	expect(m.story.coins == 4 + 3 * bonus and m.story.stage == 3 and m.story.peace, "settlement")
	await walk_to(m.SUPPLY, 1.2)
	var supply_pickup = m.hero.position
	g.act("use")
	expect(m.story.herbs and m.story.bandages == 2, "collected once")
	g.act("use")
	expect(m.story.bandages == 2, "no duplicate")
	expect(m.save(2), "write manual slot")
	await walk_to(Vector3(-.2, 0, -24))
	await walk_to(m.SIGNAL, 1.5)
	g.act("use")
	expect(m.story.stage == 4 and m.story.coins == 12 + 4 * bonus, "signal reward")
	result_checkpoint()
	g.act("onward")
	if strategic:
		expect(g.hud.page == "cinema", "onward scene")
		g.director.tick(g, 4.)
		g.act("skip")
	await physics_frame
	expect(m.world.town and m.story.stage == 5 and g.hud.page == "play", "city transition")
	expect(m.save(1), "forum manual save")
	await walk_to(Vector3(-3.2, 0, 0))
	await walk_to(Vector3(-3.2, 0, -6.5))
	await walk_to(m.roster[1].position, 1.6)
	g.act("use")
	expect(g.hud.page == "council", "decurion")
	g.act("charter")
	await walk_to(m.roster[2].position, 1.6)
	g.act("use")
	expect(g.hud.page == "market", "baker")
	g.act("trade")
	expect(
		m.story.stage == 7 and m.story.grain == 2 and m.story.coins == 4 + 4 * bonus,
		"Sextus discount"
	)
	await walk_to(Vector3(-3.6, 0, 1))
	await walk_to(Vector3(0, 0, 1.4))
	await walk_to(m.roster[3].position, 1.6)
	g.act("use")
	expect(
		g.hud.page == "finale" and m.story.coins == 8 + 5 * bonus and m.story.bandages == 4,
		"delivery"
	)
	result_checkpoint()
	g.act("depart")
	if strategic:
		expect(g.hud.page == "cinema", "depart scene")
		g.director.tick(g, 4.)
		g.act("skip")
	await physics_frame
	expect(m.world.siege and m.story.stage == 9 and m.story.pila == 3, "deploy")
	g.act("o2")
	for j in range(130):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	expect(m.story.stage == 10, "ambush")
	g.act("pilum")
	expect(m.story.pila == 2, "pilum debit")
	for j in range(50):
		await physics_frame
		m.simulate(1. / 60, Vector3.ZERO, false, g.cam)
	print("Vanguard ", m.hero.position, " guards ", m.enemies.map(func(u): return u.hp))
	expect(not m.lance.active and m.enemies.any(func(u): return u.hp <= 11), "swept pilum")
	expect(m.save(3), "save at Corfinium")
	g.act("load3")
	await physics_frame
	expect(m.story.pila == 2 and m.story.stage == 10, "bridge restore")
	for j in range(2310):
		await physics_frame
		if m.hero.hp == 0 or m.story.stage != 10:
			break
		var target = m.ai.nearest(m.hero, m.enemies, 100.)
		if not target:
			break
		var offset: Vector3 = target.position - m.hero.position
		if offset.length() < 1.82 and m.hero.cooldown <= 0:
			g.act("hit")
		elif offset.length() > 3 and m.hero.cooldown <= 0:
			g.act("pilum")
		if m.hero.hp < 48:
			g.act("heal")
		m.simulate(
			1. / 60, offset.normalized() if offset.length() > 1.4 else Vector3.ZERO, false, g.cam
		)
	print(
		"Breakthrough ",
		m.hero.hp,
		" allies ",
		m.friends.map(func(u): return u.hp),
		" foes ",
		m.enemies.map(func(u): return u.hp)
	)
	expect(m.story.stage == 11, "enemy retreat")
	for j in range(560):
		await physics_frame
		if m.story.stage == 12:
			break
		var direction: Vector3 = m.ai.route(m.hero.position, m.fort.GOAL) - m.hero.position
		m.simulate(1. / 60, direction.normalized(), false, g.cam)
	expect(m.story.stage == 12 and g.hud.page == "victory", "held bridge")
	result_checkpoint()
	g.act("harbour")
	g.act("embark")
	if strategic:
		expect(g.hud.page == "cinema", "embark scene")
		g.director.tick(g, 4.)
		g.act("skip")
	expect(m.world.harbour and m.story.stage == 13 and m.navy.hull == 100, "fleet begins")
	g.act("orders")
	expect(not m.navy.command, "halt escorts")
	g.act("orders")
	for j in range(260):
		await physics_frame
		if j % 142 == 1:
			g.act("hit")
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	expect(m.navy.life[2] == 0, "pontoons broken by ballista")
	expect(m.save(3), "save naval battle")
	g.act("load3")
	await physics_frame
	expect(m.navy.life[2] == 0 and m.navy.hull > 0, "restore fleet")
	var boosted := false
	for j in range(1150):
		await physics_frame
		if g.hud.page == "escaped":
			break
		if not boosted and m.navy.lead.position.z < -56.:
			g.act("roll")
			boosted = true
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	print("Harbour ", m.navy.hull, " ", m.navy.lead.position, " ", m.navy.life)
	expect(m.navy.life[7] == 0, "ram breaks boom")
	expect(g.hud.page == "escaped" and m.story.stage == 14, "escape")
	result_checkpoint()
	g.act("rome")
	if strategic:
		expect(g.hud.page == "cinema", "rome scene")
		g.director.tick(g, 4.)
		g.act("skip")
	await physics_frame
	expect(m.world.rome and m.story.stage == 15 and not m.navy, "return to Rome")
	await walk_to(Vector3(0, 0, -10))
	await walk_to(m.roster[1].position, 1.6)
	g.act("use")
	expect(g.hud.page == "scribe", "statement")
	g.act("listen")
	await walk_to(Vector3(.1, 0, -10))
	await walk_to(Vector3(.1, 0, .8))
	await walk_to(m.roster[2].position, 1.6)
	g.act("use")
	expect(g.hud.page == "petition", "miller")
	g.act("ledger")
	expect(m.save(3), "save petition")
	await walk_to(m.roster[3].position, 1.6)
	g.act("use")
	expect(g.hud.page == "decree", "senate decision")
	g.act("both")
	expect(
		m.story.stage == 18 and m.story.treasury == 0 and m.story.decree == "both", "joint payment"
	)
	g.act("load3")
	expect(m.world.rome and m.story.stage == 17 and m.story.treasury == 12, "restore petition")
	await walk_to(m.roster[3].position, 1.6)
	g.act("use")
	g.act("wages")
	expect(m.story.treasury == 4 and m.story.decree == "wages", "pay legion")
	result_checkpoint()
	g.act("east")
	if strategic:
		expect(g.hud.page == "cinema", "east scene")
		g.director.tick(g, 4.)
		g.act("skip")
	await physics_frame
	expect(m.world.greek == 1 and m.story.stage == 19, "shore landing")
	for j in range(900):
		await physics_frame
		var goal: Vector3 = m.objective()
		g.act("use")
		if m.story.stage == 21:
			break
		if m.hero.hp < 48:
			g.act("heal")
		var d: Vector3 = goal - m.hero.position
		m.simulate(1. / 60, d.normalized(), false, g.cam)
	print("Coast ", m.hero.position, " stage ", m.story.stage, " hp ", m.hero.hp)
	expect(m.story.stage == 21 and m.east.signum.get_parent() == m.hero, "extract standard")
	result_checkpoint()
	g.act("plain")
	if strategic:
		expect(g.hud.page == "cinema", "plain scene")
		g.director.tick(g, 4.)
		g.act("skip")
	await physics_frame
	for i in range(145):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	g.act("use")
	expect(m.story.stage == 23 and m.enemies[0].horse != null, "unlock fourth line")
	for j in range(2100):
		await physics_frame
		if m.hero.hp == 0 or m.story.stage != 23:
			break
		var target = m.ai.nearest(m.hero, m.enemies, 100.)
		if not target:
			break
		var offset: Vector3 = target.position - m.hero.position
		if offset.length() < 1.82 and m.hero.cooldown <= 0:
			g.act("hit")
		elif offset.length() > 3 and m.hero.cooldown <= 0:
			g.act("pilum")
		if m.hero.hp < 48:
			g.act("heal")
		m.simulate(
			1. / 60, offset.normalized() if offset.length() > 1.4 else Vector3.ZERO, false, g.cam
		)
	print(
		"Pharsalus ",
		m.hero.hp,
		" allies ",
		m.friends.map(func(u): return u.hp),
		" foes ",
		m.enemies.map(func(u): return u.hp)
	)
	expect(m.story.stage == 24 and g.hud.page == "chapter", "chapter ending")
	result_checkpoint()
	g.act("continue")
	expect(m.story.stage == 24 and g.hud.page == "chapter", "reload completed chapter")
	expect(m.save(98 if recruit else 97), "chapter boundary for continued play")
	if strategic:
		print("COMMANDER CHECKS ", checks, " FAILED ", errors)
		g.music.silence()
		OS.delay_msec(130)
		for i in range(8):
			await process_frame
		quit(int(errors > 0))
		return
	if recruit:
		expect(
			m.story.service.id == identity and m.story.service.face[0] == 1,
			"same legionary at Pharsalus"
		)
		expect(m.story.service.achievements.size() == 8, "eight recorded milestones")
	g.act("load1")
	await physics_frame
	expect(m.story.stage == 5 and m.hero.position.z == 8. and m.world.town, "restore forum")
	await walk_to(Vector3(-3.2, 0, 0))
	await walk_to(Vector3(-3.2, 0, -6.5))
	await walk_to(m.roster[1].position, 1.6)
	g.act("use")
	g.act("levy")
	await walk_to(m.roster[2].position, 1.6)
	g.act("use")
	g.act("seize")
	expect(m.story.levy and m.story.grain == 2 and m.story.people == 0, "requisition")
	expect(m.save(2), "rotate slot")
	var f := FileAccess.open(m.story.path + "2", FileAccess.WRITE)
	f.store_string("broken")
	f.close()
	expect(m.story.read_slot(2, 11).stage == 3, "fallback after corruption")
	g.act("load2")
	expect(
		m.story.coins == 4 + 3 * bonus and m.hero.position.is_equal_approx(supply_pickup),
		"manual restore"
	)
	g.launch()
	await physics_frame
	await walk_to(Vector3(0, 0, 1.1), .08)
	expect(m.hero.position.distance_to(m.leader.position) < 2.65, "in range of centurion")
	g.act("use")
	g.act("men")
	expect(g.hud.page == "play", "recruit")
	g.act("o3")
	expect(m.story.escort and m.ai.order == 3, "squad")
	for i in range(348):
		await physics_frame
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	print("Escorted ", m.hero.position, " units ", m.friends[1].position, m.friends[2].position)
	expect(
		(
			m.hero.position.z < -22.4
			and m.friends[1].position.z < -14
			and m.friends[2].position.z < -14
		),
		"escort through gate"
	)
	g.act("use")
	expect(g.hud.page == "parley", "valid parley")
	g.act("peace")
	expect(m.story.stage == 1, "cannot overspend")
	g.act("fight")
	expect(m.story.stage == 2, "fight starts")
	var foe = m.enemies[0]
	m.hero.defend(true)
	m.hero.hit(foe, 13)
	expect(foe.stun > .8 and m.hero.hp == 100, "parry")
	m.hero.defend(false)
	m.hero.dodge(Vector3.LEFT)
	m.hero.hit(foe, 13)
	expect(m.hero.hp == 100 and m.hero.stamina < 100, "evade")
	for j in range(2100):
		await physics_frame
		var target = m.ai.nearest(m.hero, m.enemies, 100.)
		if not target or m.hero.hp <= 0:
			break
		var d: Vector3 = target.position - m.hero.position
		if d.length() < 1.87 and m.hero.cooldown <= 0:
			g.act("hit")
		if m.hero.hp < 48:
			g.act("heal")
		m.simulate(1. / 60, d.normalized() if d.length() > 1.4 else Vector3.ZERO, false, g.cam)
	print(
		"After battle: ",
		m.hero.hp,
		" allies ",
		m.friends[1].position,
		" ",
		m.friends[2].position,
		" foes ",
		m.enemies.map(func(u): return u.hp)
	)
	expect(m.story.stage == 3, "actual victory")
	m.hero.position = Vector3(4, 0, -9)
	for i in range(120):
		m.simulate(1. / 60, Vector3.FORWARD, false, g.cam)
	expect(m.hero.position.z > -10.4, "palisade collision")
	g._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	expect(g.paused and g.hud.page == "pause", "focus loss")
	g._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	g.act("play")
	expect(not g.paused and g.hud.page == "play", "resumed")
	g.music.silence()
	OS.delay_msec(150)
	for i in range(12):
		await process_frame
	print("CHECKS ", checks, " FAILED ", errors)
	quit(1 if errors else 0)
