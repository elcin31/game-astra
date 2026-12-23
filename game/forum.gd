extends RefCounted
const ACTORS = [
	["lucius", 0., 8.],
	["delegate", .1, -14.5],
	["baker", -6.4, -3.],
	["tribune", 6.4, 4.],
	["citizen", 4.4, -5.],
	["guard", -3.7, -8.],
	["citizen", 3.1, 3.],
	["baker", -4.3, 4.4],
	["citizen", 5.2, 1.],
	["delegate", -5.1, -9.6],
	["guard", 5.4, -10.2]
]
const ROMANS = [
	["citizen", 0., 12.],
	["delegate", -4., -14.4],
	["baker", 6.37, 1.],
	["delegate", -6., .12],
	["citizen", 3.3, 9.],
	["citizen", -2., -3.],
	["citizen", -4.1, 10.],
	["baker", -8.3, 4.],
	["citizen", .5, -8.],
	["delegate", 8.6, -5.4],
	["citizen", 3.15, -11.2]
]


func populate(mission):
	for i in range(ACTORS.size()):
		var spec = ROMANS[i] if mission.world.rome else ACTORS[i]
		var u = mission.add_unit(spec[0], Vector3(spec[1], 0, spec[2]), i)
		u.in_city = true
		u.rotation.y = PI if i > 0 else 0.
	mission.hero = mission.roster[0]
	mission.leader = mission.roster[1]


func objective(m):
	return m.roster[clampi(m.story.stage - (14 if m.world.rome else 4), 1, 3)]


func simulate(m, dt: float):
	var clock: float = m.ai.clock
	var hero = m.hero
	for i in range(1, m.roster.size()):
		var u = m.roster[i]
		if i < 4:
			u.face(hero.position - u.position, dt)
		elif i < 9:
			u.activity = (
				"talk"
				if u.position.distance_to(hero.position) < 2.6
				else "work" if sin(clock + i) > .2 else "trade"
			)
			u.face(hero.position - u.position, dt)
		elif clock > u.brain_at:
			u.brain_at = clock + .18 + i * .003
			var target: Vector3 = (
				u.start + Vector3(.32 * cos(clock * .26 + i), 0, 3.91 * sin(clock * .33 + i * 1.93))
			)
			var delta: Vector3 = target - u.position
			u.intent = delta.normalized() * 1.23 if delta.length() > .24 else Vector3.ZERO
			if u.intent == Vector3.ZERO:
				u.face(hero.position - u.position, .13)
			else:
				u.face(delta, .13)
		u.tick(dt, [], hero.position.distance_to(u.position))
	hero.tick(dt, [], 0.)
	m.prompt = ""
	if hero.position.distance_to(objective(m).position) < 2.6:
		m.prompt = "deliver" if m.story.stage == 7 else "talk"


func interact(m):
	if m.hero.position.distance_to(objective(m).position) > 2.6:
		return
	match m.story.stage:
		5:
			m.transition.emit("council")
		6:
			m.transition.emit("market")
		7:
			choose(m, "deliver")
		15:
			m.transition.emit("scribe")
		16:
			m.transition.emit("petition")
		17:
			m.transition.emit("decree")


func choose(m, id: String):
	if m.hero.position.distance_to(objective(m).position) > 2.6:
		return
	if m.story.city_action(id):
		m.checkpoint()
		m.transition.emit(
			"settled" if m.story.stage == 18 else "finale" if m.story.stage == 8 else "play"
		)
