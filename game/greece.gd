extends RefCounted
const STANDARD = Vector3(3, 0, -23)
const EXIT = Vector3(0, 0, -38.5)
const LINE = Vector3(1., 0, -5.7)
var signum
var final := false


func populate(m, stage: int):
	final = stage >= 22
	m.ai.corridor = false
	var offsets := [0, 2, -2, 4, -4]
	for i in range(5):
		var u = m.add_unit(
			"lucius" if not i else "guard", Vector3(offsets[i], 0, 6. if not i else 7.7), i
		)
		u.in_city = true
		if i > 2:
			m.friends.append(u)
	m.hero = m.roster[0]
	m.leader = m.roster[1]
	for i in range(6):
		var p := Vector3(-3.5 + i * 1.55, 0, -11. - 4 * i)
		if final:
			p = Vector3((i - 2.5) * 3.47, 0, -25. - (i % 2) * 2.)
		var u = m.add_unit("raider", p, i + 5)
		u.in_city = true
		if final:
			u.mount_horse(m.world.land)
		elif i == 5:
			u.position.x = 7.65
			u.start = u.position
			u.set_archer()
	if not final:
		signum = preload("res://art/standard.glb").instantiate()
		m.world.zone.add_child(signum)
		signum.get_child(0).material_override = m.world.land
		signum.position = STANDARD
		if stage >= 20:
			carry(m)
	else:
		signum = null


func carry(m):
	signum.reparent(m.hero, false)
	signum.position = Vector3(-.26, .59, .22)
	signum.rotation.x = .114


func objective(m) -> Vector3:
	match m.story.stage:
		19:
			return STANDARD
		20, 21:
			return EXIT
		22:
			return LINE
	var unit = m.ai.nearest(m.hero, m.enemies, 100.)
	return unit.position if unit else LINE


func interact(m):
	match m.story.stage:
		19:
			if m.hero.position.distance_to(STANDARD) > 2.7:
				return
			carry(m)
			m.story.stage = 20
			m.checkpoint()
			m.message.emit("standard")
		22:
			if m.hero.position.distance_to(LINE) > 2.7:
				return
			m.story.stage = 23
			m.ai.command(2, m.hero.position)
			m.checkpoint()
			m.message.emit("reserve")


func tick(m, dt: float, cam):
	var h = m.hero
	var enemies := 0
	var fight: bool = m.story.combat()
	for u in m.roster:
		var opponents: Array = m.enemies if u.side == 1 else m.friends
		if u != h and (fight or u.side == 1) and u.hp > 0:
			m.ai.think(u, opponents, h, fight, true)
		if u.side < 0 and u.hp > 0:
			enemies += 1
		u.tick(dt, opponents if fight else [], h.position.distance_to(u.position))
	if h.hp <= 0:
		if h.motion.fall >= 1.:
			m.transition.emit("lost")
		return
	m.prompt = ""
	if m.story.stage == 19 and h.position.distance_to(STANDARD) < 2.7:
		m.prompt = "lift"
	if m.story.stage == 22 and h.position.distance_to(LINE) < 2.7:
		m.prompt = "signal"
	if m.story.stage == 20 and h.position.distance_to(EXIT) < 3.:
		m.story.stage = 21
		m.story.loyalty += 1
		m.checkpoint()
		m.transition.emit("withdraw")
	if m.story.stage == 23 and enemies <= 2:
		cam.locked = false
		m.story.stage = 24
		m.story.loyalty += 1
		m.story.coins += 18
		m.checkpoint()
		m.transition.emit("chapter")
