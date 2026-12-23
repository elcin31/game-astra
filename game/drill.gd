extends RefCounted
const Service = preload("res://game/service.gd")
var swing_at := 0.


func current(m) -> int:
	return m.story.service.drill if m.story.service and m.story.stage == 0 else -1


func active(m) -> bool:
	return current(m) in [2, 3]


func setup(m):
	if not m.story.service:
		return
	Service.fit(m.hero, m.story.service)
	if current(m) in [1, 2, 3]:
		var mate = m.roster[2]
		mate.intent = Vector3.ZERO
		mate.defend(false)
		mate.face(m.hero.position - mate.position, 1.)
		swing_at = m.ai.clock + 1.1
		mate.practice = true
		m.hero.practice = true


func interact(m) -> bool:
	match current(m):
		0:
			m.transition.emit("recruit")
		1:
			m.transition.emit("training")
		2, 3:
			return true
		_:
			return false
	return true


func accept(m, id: String):
	var v = m.story.service
	if current(m) == 0 and id in ["kit", "past"]:
		v.drill = 1
		if id == "past":
			match v.trade:
				0, 3:
					m.story.coins += 2
				1, 4:
					m.story.bandages += 1
				2, 5:
					v.trust += 1
		else:
			v.trust += 1
		m.cue.emit("draw")
	elif current(m) == 1 and id == "spar":
		v.drill = 2
	else:
		return
	setup(m)
	m.checkpoint()
	m.transition.emit("play")


func partner(m, dt: float):
	var mate = m.roster[2]
	var h = m.hero
	var step := current(m)
	mate.intent = Vector3.ZERO
	mate.face(h.position - mate.position, dt)
	var gap: float = h.position.distance_to(mate.position)
	if step == 1:
		mate.activity = "salute" if gap < 2.66 else "rest"
		return
	mate.activity = ""
	h.combat_ready = true
	if gap < 2.1:
		h.face(mate.position - h.position, dt * 1.6)
		if step == 2 and m.ai.clock >= swing_at and gap < 1.96 and mate.cooldown <= 0:
			mate.attack(false, "thrust")
			swing_at = m.ai.clock + 1.66
	if step == 2 and h.practised:
		h.practised = false
		mate.practised = false
		m.story.service.drill = 3
		m.checkpoint()
	if step == 3 and mate.practised:
		h.practice = false
		mate.practice = false
		m.story.service.drill = 4
		m.story.service.xp += 10
		m.story.service.trust += 1
		m.story.coins += 2
		mate.gesture_for("salute", 1.3)
		m.checkpoint()
		m.message.emit("trained")
