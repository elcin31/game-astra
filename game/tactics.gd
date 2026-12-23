extends RefCounted
enum Order { FOLLOW, HOLD, ADVANCE, FLANK }
var order := Order.FOLLOW
var anchor := Vector3.ZERO
var clock := 0.0
var corridor := true


func command(n: int, p: Vector3):
	order = n
	anchor = p


func nearest(unit, others: Array, radius: float):
	var candidate = null
	var best := radius * radius
	for other in others:
		if other.hp <= 0:
			continue
		var d: float = unit.position.distance_squared_to(other.position)
		if d < best:
			candidate = other
			best = d
	return candidate


# Route through the two narrow gates. Unit collision handles local separation.
func route(p: Vector3, goal: Vector3) -> Vector3:
	if not corridor:
		return goal
	var z: float = -p.z
	var end: float = -goal.z
	if (z < 20.5 and end > 10. or end < 20.5 and z > 10.) and absf(z - end) > .5:
		if z < 10. and absf(p.x) > 1.5:
			return Vector3(0, 0, -8.7)
		if z > 20.5 and absf(p.x) > 1.5:
			return Vector3(0, 0, -22.3)
		if z >= 9. and z <= 21.:
			return Vector3(clampf(goal.x, -.87, .87), 0, -22. if end > z else -8.)
	return goal


func think(u, foes: Array, hero, engaged: bool, escort: bool):
	if u.hp <= 0:
		return
	var far: float = hero.position.distance_to(u.position)
	if clock < u.brain_at:
		return
	u.brain_at = clock + (.08 if far < 10 else (.2 if far < 24 else .59)) + u.slot % 5 * .006
	u.defend(false)
	u.intent = Vector3.ZERO
	var goal: Vector3 = u.start
	var speed := 1.04
	var sign_x := 1 if u.slot % 2 else -1
	var ally: bool = u.side == 1
	var recruited: bool = ally and escort and u.slot <= 4
	if recruited:
		goal = (
			(anchor if order == Order.HOLD else hero.position)
			+ Vector3((2.42 if hero.slot == 0 else 1.25) * sign_x, 0, .94 if u.slot <= 2 else 3.83)
		)
		speed = 4.05
	elif ally:
		goal.z += sin(clock * .36 + u.slot * 1.29) * 2.34
	elif not engaged:
		goal.x += .66 * sin(clock * .46 + u.slot * 1.39)
	if engaged and (recruited or not ally):
		var enemy = nearest(u, foes, 48 if not ally or order >= Order.ADVANCE else 5)
		if enemy and (order != Order.HOLD or not ally or enemy.position.distance_to(anchor) < 4.):
			goal = enemy.position
			speed = 5.28 if u.horse else 2.38
			var gap: float = u.position.distance_to(goal)
			if gap < 1.73 and u.can_reach(enemy):
				if u.cooldown <= .0 and u.stamina > 18:
					u.attack(sin(clock * 4 + u.slot) > .48)
				elif u.cooldown < .33 and u.stamina > 12 and cos(clock * 3 + u.slot) > .13:
					u.defend(true)
				if gap < 1.05 or u.stamina < 14:
					u.intent = (u.position - goal).normalized() * 1.34
				u.face(goal - u.position, .12)
				return
			if gap > 3 and (not ally or order == Order.FLANK):
				goal.x += sign_x * minf(gap * .52, 3.)
		elif order == Order.HOLD:
			u.defend(true)
	var vec: Vector3 = route(u.position, goal) - u.position
	if vec.length() > .29:
		u.intent = vec.normalized() * minf(speed, vec.length() * 2.)
		u.face(vec, .16)
