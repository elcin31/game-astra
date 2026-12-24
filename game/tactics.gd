extends RefCounted
enum Order { FOLLOW, HOLD, ADVANCE, FLANK, RETREAT, FORM }
var order := Order.FOLLOW
var anchor := Vector3.ZERO
var clock := 0.0
var corridor := true
var next_attack := 0.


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
	u.combat_ready = engaged
	var guarding: bool = u.block and u.guard_time < .34
	if not guarding:
		u.defend(false)
	u.intent = Vector3.ZERO
	var goal: Vector3 = u.start
	var speed := 1.04
	var sign_x := 1 if u.slot % 2 else -1
	var ally: bool = u.side == 1
	var recruited: bool = ally and escort and (u.slot <= 4 or hero.slot != 0)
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
	if recruited and order in [Order.RETREAT, Order.FORM]:
		var pullback = order == Order.RETREAT
		var point: Vector3 = anchor if pullback else hero.position
		goal = (
			point
			+ hero.basis.x * sign_x * (1.71 if pullback else 1.06)
			+ hero.basis.z * (3.52 if pullback else -1.02)
		)
		if u.slot > 2:
			goal += hero.basis.z * 1.6
		u.defend(engaged and u.position.distance_to(goal) < 1.9)
		var heading = route(u.position, goal) - u.position
		u.intent = heading.limit_length(1.) * 4.32
		u.face(heading if heading.length() > 1.1 else -hero.basis.z, .13)
		return
	if engaged and (recruited or not ally):
		var enemy = nearest(u, local_foes(u, foes), 48 if not ally or order >= Order.ADVANCE else 5)
		if enemy and (order != Order.HOLD or not ally or enemy.position.distance_to(anchor) < 4.):
			goal = enemy.position
			speed = 5.28 if u.horse else 2.38
			var gap: float = u.position.distance_to(goal)
			var approach: Vector3 = u.position.direction_to(goal)
			var risk: bool = enemy.windup > 0 and enemy.windup < .17 and gap < 2.
			var role: String = u.archetype
			if u.hp < 17 and role not in ["centurion", "rider"] and sin(clock * 2. + u.slot) > .2:
				u.defend(true)
				u.intent = -approach * 1.32
				u.face(approach, .18)
				return
			if role == "shield" and gap < 3. and (risk or fmod(clock + u.slot, 2.3) < 1.):
				u.defend(true)
				u.intent = approach * (.78 if gap > 1.55 else 0.)
				u.face(approach, .18)
				return
			if not ally and enemy == hero and gap < 3.3 and clock < next_attack and u.windup <= 0:
				u.intent = u.basis.x * sign_x * .76 + approach * (-1.25 if gap < 1.72 else .1)
				u.face(approach, .15)
				return
			if u.nerve > clock or u.stamina < 12:
				u.intent = -approach * 1.67
				u.face(approach, .12)
				return
			if role == "archer" and gap < 13.:
				u.face(approach, .17)
				if gap < 3.6:
					u.intent = -approach * 1.16
				u.shoot(enemy)
				return
			if role in ["centurion", "veteran"] and risk and u.cooldown < .29:
				if role == "veteran" and u.stamina > 45 and sin(clock) > 0:
					u.dodge(u.basis.x * sign_x)
				else:
					u.defend(true)
				return
			if gap < (2.31 if role == "spearman" else 1.73) and u.can_reach(enemy):
				if role == "recruit" and sin(clock * 2. + u.slot) > .57:
					u.defend(true)
				elif u.cooldown <= 0 and u.stamina > 18 and not guarding:
					if u.attack(sin(clock * 4 + u.slot) > .48) and not ally and enemy == hero:
						next_attack = clock + (.65 if u.archetype == "centurion" else .85)
				elif u.cooldown < .33 and u.stamina > 12 and cos(clock * 3 + u.slot) > .13:
					u.defend(true)
				if gap < (1.51 if role == "spearman" else 1.05) or u.stamina < 14:
					u.intent = (u.position - goal).normalized() * 1.34
				u.face(goal - u.position, .12)
				return
			if (
				gap > 3
				and (
					role == "rider"
					or role == "veteran"
					or (not ally and role != "recruit")
					or order == Order.FLANK
				)
			):
				goal.x += sign_x * minf(gap * .52, 3.)
		elif order == Order.HOLD:
			u.defend(true)
	var vec: Vector3 = route(u.position, goal) - u.position
	if vec.length() > .29:
		u.intent = vec.normalized() * minf(speed, vec.length() * 2.)
		u.face(vec, .16)


# Refresh the spatial buckets once per brain interval, only for large encounters.
var cells: Dictionary = {}
var refresh := 0.
var casualties: Dictionary = {}


func index_units(army: Array):
	if clock < refresh and clock > 0.1:
		return
	refresh = clock + .12
	cells.clear()
	var dead := {}
	for u in army:
		if u.hp <= 0:
			dead[u.side] = dead.get(u.side, 0) + 1
			continue
		var cell := Vector2i(floori(u.position.x / 4), floori(u.position.z / 4))
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(u)
	for team in dead:
		if dead[team] > casualties.get(team, 0):
			for u in army:
				if u.side == team and u.archetype == "recruit":
					u.nerve = clock + 1.4
	casualties = dead


func local_foes(u, foes: Array) -> Array:
	if cells.is_empty() or foes.size() < 8:
		return foes
	var origin := Vector2i(floori(u.position.x / 4), floori(u.position.z / 4))
	var nearby := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			for other in cells.get(origin + Vector2i(x, z), []):
				if other.side != u.side and other.hp > 0:
					nearby.append(other)
	return nearby if nearby else foes


func camp(u, hero):
	if clock < u.brain_at:
		return
	u.brain_at = clock + .19 + .019 * u.slot
	u.intent = Vector3.ZERO
	var phase := fmod(clock + u.slot * 3.1, 19.)
	var near: bool = u.position.distance_to(hero.position) < 2.45
	u.activity = ""
	if near:
		u.activity = "salute" if phase < 4 else "talk"
		u.face(hero.position - u.position, .17)
	elif u.slot in [5, 6] and phase < 11:
		u.face(Vector3(-signf(u.start.x), 0, -.2), .15)
		if u.cooldown == 0 and phase < 8:
			u.attack(false)
		else:
			u.defend(phase >= 8.)
	elif u.slot == 3 and phase < 10:
		u.activity = "work"
	elif u.slot == 4 and phase < 12:
		u.activity = "rest"
		u.face(Vector3(.5, 0, -1), .16)
	else:
		var goal: Vector3 = u.start + Vector3(.34 * sin(phase), 0, 2.1 * sin(phase * .56))
		u.intent = (goal - u.position).limit_length(1.13)
		u.face(u.intent, .13)
