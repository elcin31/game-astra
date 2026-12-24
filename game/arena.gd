extends RefCounted
# The yard uses the world and the actual combatants but never any save slots.
var style := -1
var timer := 0.
var total := 0.
var roles := ["regular", "shield", "spearman", "veteran", "archer", "centurion"]
var hits := 0


func enter(m, n: int):
	style = n
	timer = 1.65
	total = 0
	m.story.stage = 2
	m.story.pila = 5
	m.hero.position = Vector3(0, 0, -23)
	m.hero.rotation.y = 0
	if n == 6:
		m.hero.set_archer()
	if n == 7:
		m.hero.mount_horse(m.world.land)
	m.hero.reset_physics_interpolation()
	for i in range(3):
		var u = m.enemies[i]
		var role: String = (
			roles[n] if n < 5 else (["centurion", "shield", "spearman"][i] if n == 5 else "regular")
		)
		u.archetype = role
		if role == "spearman":
			u.outfit.kit[6] = 2
			u.outfit.blade.mesh = u.outfit.pieces.Hasta
			u.reach = 2.52
		elif role == "archer":
			u.set_archer()
		u.position = Vector3((i - 1) * 2.5 if n == 5 else 0., 0, -34 if n in [4, 6, 7] else -27)
		if i > 0 and n != 5:
			u.hp = 0
			u.hide()
			u.collision_layer = 0
			u.collision_mask = 0
		u.reset_physics_interpolation()


func tick(m, dt):
	total += dt
	timer -= dt
	var alive := 0
	var h = m.hero
	for u in m.enemies:
		if not u.visible:
			continue
		if u.hp > 0:
			alive += 1
			if style == 0:
				u.face(h.position - u.position, dt)
				u.intent = (
					(h.position - u.position).limit_length(1.)
					if h.position.distance_to(u.position) > 1.65
					else Vector3.ZERO
				)
				if timer <= 0 and u.can_reach(h):
					timer = 1.8
					u.attack(false, "thrust")
			else:
				m.ai.think(u, [h], h, true, false)
		u.tick(dt, [h], h.position.distance_to(u.position))
	h.tick(dt, m.enemies, 0.)
	if alive == 0 or h.hp <= 0:
		hits = h.zone_hits
		m.transition.emit("yard_end")
