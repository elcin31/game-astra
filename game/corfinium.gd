extends RefCounted
# Small vanguard action near the bridge, Caesar, Civil War I.16.
const GOAL := Vector3(0, 0, -24.4)
const FORMATION = [
	Vector2(0, 5), Vector2(2.42, 5.86), Vector2(-2.42, 5.86), Vector2(2.42, 8.8), Vector2(-2.42, 8.8)
]
const POST = [
	Vector2(-1., -9.6),
	Vector2(1., -9.6),
	Vector2(-.64, -13),
	Vector2(.64, -13),
	Vector2(.72, -19.5),
	Vector2(-.72, -19.5)
]


func populate(m):
	for i in range(5):
		var p: Vector2 = FORMATION[i]
		var u = m.add_unit("lucius" if not i else "guard", Vector3(p.x, 0, p.y), i)
		if i > 2:
			m.friends.append(u)
	m.hero = m.roster[0]
	m.leader = m.roster[1]
	for i in range(6):
		var p: Vector2 = POST[i]
		m.add_unit("raider", Vector3(p.x, 0, p.y), i + 5)


func objective(m) -> Vector3:
	if m.story.stage == 9:
		return Vector3(0, 0, -5.7)
	if m.story.stage == 10:
		var nearest = m.ai.nearest(m.hero, m.enemies, 100.)
		if nearest:
			return nearest.position
	return GOAL


func tick(m, dt: float, cam):
	var h = m.hero
	if m.story.stage == 9 and h.position.z <= -4:
		m.story.stage = 10
		m.checkpoint()
	var fight: bool = m.story.stage == 10
	var alive := 0
	for u in m.roster:
		var allies: bool = u.side == 1
		var opponents: Array = m.enemies if allies else m.friends
		if u != h and u.hp > 0:
			if not allies and m.story.stage >= 11:
				u.collision_layer = 0
				u.collision_mask = 1
				u.defend(false)
				var d: Vector3 = m.ai.route(u.position, Vector3(0, 0, -34)) - u.position
				u.intent = d.normalized() * 4.16
				u.face(u.intent, dt)
				if u.position.z < -30:
					u.hide()
					u.intent = Vector3.ZERO
			elif allies or fight:
				m.ai.think(u, opponents, h, fight, true)
		if not allies and u.hp > 0:
			alive += 1
		u.tick(dt, opponents if fight else [], h.position.distance_to(u.position))
	if h.hp <= 0:
		if h.motion.fall >= 1.:
			m.transition.emit("lost")
		return
	if fight and alive <= 2:
		cam.locked = false
		m.story.stage = 11
		m.story.loyalty += 1
		m.message.emit("rout")
		m.checkpoint()
	if m.story.stage == 11 and h.position.distance_to(GOAL) < 2.57:
		m.story.stage = 12
		m.story.coins += 10
		m.checkpoint()
		m.transition.emit("victory")
