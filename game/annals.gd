extends RefCounted
const Relief = preload("res://game/relief.gd")
var river = preload("res://game/cydnus.gd").new()
var registry = preload("res://game/registry.gd").new()
var mandate = preload("res://game/mandate.gd").new()
var work = preload("res://game/fieldwork.gd").new()
const Company = preload("res://game/detachment.gd")
const Book = preload("res://game/books/catalog.gd")
const Council = preload("res://ui/council.gd")
var place: Array
var state: Dictionary
var task: Array
var prop: Node3D
var icon: Node3D
var radius := 2.25
var active := true
var atlas_last := false
var exchange := false


static func depart(m, id: String):
	# Lock in the result and destination before freeing the outgoing world.
	if m.checkpoint(id):
		travel(m, id)


static func travel(m, id: String):
	var s = m.story
	if not s.saga:
		s.saga = s.Archive.begin("line")
	var old = Book.scene(s.saga.place)
	var next = Book.scene(id)
	if not next:
		return
	s.stage = 24
	s.saga.erase("done")
	s.saga.erase("issued")
	s.saga.erase("invoked")
	s.saga.erase("rally")
	s.saga.erase("posts")
	s.saga.erase("soundings")
	s.saga.erase("weights")
	s.saga.erase("field")
	s.saga.erase("mistakes")
	s.saga.erase("signals")
	s.saga.merge({"place": id, "step": 0, "time": 0., "battle": false}, true)
	s.escort = true
	s.pila = mini(5, 2 + int(s.loyalty >= 4) + int(s.saga.trust >= 3))
	s.bandages = mini(5, s.bandages + 1)
	if s.saga.flags.get("spring") == 1 and id == "africa":
		s.bandages = mini(5, s.bandages + 1)
	if s.saga.flags.get("vines") == 1 and id == "philippi":
		s.pila = mini(5, s.pila + 1)
	if s.saga.flags.get("couriers") == 1 and id == "rhine":
		s.pila = mini(5, s.pila + 1)
	if id == "cistern" and s.saga.flags.get("dues") == 0:
		s.bandages = mini(5, s.bandages + 1)
	if id == "brundisium" and s.saga.flags.get("miller") == 0:
		s.saga.fund = mini(999, s.saga.fund + 1)
	if id == "signals" and s.saga.flags.get("bondage") == 0:
		s.saga.fund = mini(999, s.saga.fund + 1)
	s.fleet = {}
	m.prepare(m.world, {"stage": 24, "session": s, "new_map": true})
	if not m.checkpoint():
		return
	if not old or old[0] != next[0]:
		var earlier = s.read_slot(100 + next[0], 11)
		if not earlier or earlier.saga.flags.get("rescue") != s.saga.flags.get("rescue"):
			m.save(100 + next[0])
	m.transition.emit("arrival")


func populate(m, data: Dictionary):
	state = m.story.saga
	place = Book.route(state)
	var zone: String = place[1]
	preload("res://world/theatre.gd").build(m.world, zone)
	m.daylight.begin(m.world, data.get("hour", place[2]))
	m.ai.corridor = false
	var formation = [
		["lucius", 0, 7],
		["guard", -2, 8],
		["guard", 2, 8],
		["delegate", -3, -2],
		["citizen", 4, -6],
		["baker", -6, -12]
	]
	if state.place in ["harbour", "petition", "brundisium", "accounts", "consuls"]:
		formation[3] = ["delegate", -2, 1]
		formation[4] = ["citizen", 2, -3]
		formation[5] = ["baker", -1, -10]
	if state.place == "causeway":
		formation[5] = ["baker", -3, 7]
	var identity = Relief.office(state)
	if identity:
		formation[0][0] = Relief.OFFICES[identity][2]
	if zone in ["thapsus", "munda", "perusia", "philippi", "germania", "boarding"]:
		formation[3][0] = "tribune"
		formation[4][0] = "guard"
	if (
		state.place == "perusia"
		or (state.place == "winter" and "perusia" in state.get("receipts", {}))
	):
		formation[4][0] = "citizen"
	if state.place in ["passage", "beach"]:
		formation[5][0] = "citizen"
	for i in range(6):
		var row = formation[i]
		var u = m.add_unit(row[0], Vector3(row[1], 0, row[2]), i)
		u.in_city = true
		if i >= 3:
			u.rotation.y = PI
			u.collision_layer = 0
			u.collision_mask = 1
	m.hero = m.roster[0]
	m.leader = m.roster[3]
	Relief.assign(m)
	for j in range(3, 6):
		var helper = m.roster[j]
		if not helper.outfit.civil:
			helper.draw_weapon(false)
	for i in range(5):
		var u = m.add_unit("raider", Vector3((i - 2) * 2.12, 0, -14. - (i % 2) * 2.), 6 + i)
		u.in_city = true
		if state.place == "saltus":
			u.position = Vector3([-5., -2., 1., 3., 5.][i], 0, -1.7 + i)
			u.start = u.position
		if i == 4 and zone in ["munda", "philippi"]:
			u.set_archer()
		elif i == 0:
			u.archetype = "shield"
		elif i == 2:
			u.archetype = "veteran"
	if not data.has("new_map"):
		m.story.restore(data, m.roster)
		state = m.story.saga
		m.ai.command(data.order, data.anchor)
		for u in m.roster:
			u.reset_physics_interpolation()
	if state.place in ["tarsus", "surety", "signals"]:
		river.setup(m.world, state)
	mandate.begin(m)
	m.Market.apply(m)
	Company.formation(m)
	exchange = state.place in ["nile", "tarsus", "fall", "marble", "brundisium", "harbour"]
	m.world.zone.set_meta("exchange", exchange)
	m.crowd.populate(m.world, m.world.population)
	for job in m.Jobs.available(m.story):
		var thing = m.Jobs.LOCAL[job][1]
		if thing not in ["far", "linum", "acetum"]:
			work.item(m.world.zone, thing, m.Jobs.ROWS[job][2], m.world)
	setup(m, not data.has("new_map"))


func setup(m, restored := false):
	task = place[8][state.step]
	m.prompt = ""
	if task[0] == "sea":
		state.battle = false
		m.world.zone.hide()
		m.start_fleet()
		if state.place == "naulochus":
			if state.flags.get("channel") == 0:
				m.navy.relief = true
			if state.flags.get("rigging") == 0:
				m.navy.reserve = true
			elif state.flags.get("rigging") == 1:
				m.navy.relief = true
		return
	if is_instance_valid(prop):
		if prop == m.hero.motion.carried:
			m.hero.motion.carry_case(m.hero, null)
		prop.hide()
		prop.queue_free()
	if is_instance_valid(icon):
		icon.queue_free()
	var fight = task[0] in ["fight", "guard", "escape"]
	state.battle = fight
	if not restored:
		state.time = 0.
	var n = 0
	if fight:
		n = task[5]
		if state.place == "beach" and state.flags.get("oars") == 1:
			n -= 1
		if state.place == "asylum" and state.flags.get("refugees") == 0:
			n -= 2
		if state.place == "philippi" and state.flags.get("exile") == 0:
			n -= 1
		if state.place == "rhine" and state.flags.get("widows") == 0:
			n -= 1
		if state.place == "rhine" and state.flags.get("stipend") == 0:
			n -= 1
		if state.place == "mutiny" and state.flags.get("amnesty") == 0:
			n -= 2
		if state.place == "philippi" and state.flags.get("pact") == 0:
			n -= 1
		if state.flags.get("court") == 0 and state.place == "nile":
			n -= 1
		if not restored:
			if not m.hero.outfit.bow:
				m.hero.draw_weapon(true)
			if task[0] != "guard" and m.ai.order == 0:
				m.ai.command(2, m.hero.position)
	for i in range(5):
		var e = m.enemies[i]
		e.visible = i < n
		if not e.visible:
			e.hp = 0
		elif not restored:
			e.hp = e.max_hp
			e.collision_layer = 8
			e.collision_mask = 15
		if e.hp == 0:
			e.collision_layer = 0
			e.collision_mask = 0
	for u in m.roster.slice(3, 6):
		u.visible = not fight
		u.activity = ""
		u.intent = Vector3.ZERO
	work.setup(m, self)
	mandate.setup(m, self)
	registry.setup(m, self)
	if (
		not registry.offering
		and state.place != "tarsus"
		and not (
			state.place == "winter" and task[0] == "take" and "perusia" in state.get("receipts", {})
		)
		and task[0] in ["banner", "cargo", "take", "drop", "guard", "exit", "order"]
	):
		icon = Node3D.new()
		m.world.zone.add_child(icon)
		icon.position = objective(m)
		if task[0] in ["banner", "guard", "exit", "order"]:
			var standard = preload("res://art/standard.glb").instantiate()
			icon.add_child(standard)
			standard.get_child(0).material_override = m.world.land
		elif (
			task[0] == "take"
			and (
				state.place
				in [
					"petition",
					"triumph",
					"surety",
					"marble",
					"accounts",
					"pact",
					"settlement",
					"reserve"
				]
			)
		):
			work.item(icon, "Tablets", Vector3.ZERO, m.world)
		elif task[0] == "cargo" and state.place == "perusia":
			work.item(icon, "Crate", Vector3.ZERO, m.world)
			work.item(icon, "Panis", Vector3.UP * .85, m.world)
		elif task[0] in ["drop", "cargo"] and state.place in ["will", "nola", "truce"]:
			if task[0] == "cargo":
				work.item(icon, "Crate", Vector3.ZERO, m.world)
				work.item(icon, "Coffer", Vector3.UP * .85, m.world)
			else:
				work.item(icon, "Tablets", Vector3.ZERO, m.world)
		else:
			var mesh = Council.Outfit.part(icon, m.world.land)
			mesh.mesh = (
				m.world.dressing.models.Fruit
				if task[0] != "take"
				else m.world.dressing.models.Bench
			)
			mesh.scale = Vector3.ONE * .72
			if task[0] == "take":
				var blade = Council.Outfit.part(icon, m.world.land, "Blade2")
				blade.rotation.z = PI * .5
				blade.position = Vector3(0, .43, 0)
	var prev = place[8][state.step - 1][0] if state.step else ""
	if prev in ["cargo", "banner"]:
		if prev == "cargo":
			if state.place == "perusia":
				prop = work.item(m.hero.motion.body, "Panis", Vector3.ZERO, m.world, .62)
				m.hero.motion.carry_case(m.hero, prop)
				return
			if state.place in ["will", "nola", "truce"]:
				if m.hero.subjective:
					# Remains a mission prop. No stock, slot or inventory mutation.
					prop = work.item(m.hero, "Coffer", Vector3.ZERO, m.world)
					prop.name = "Dispatch"
					prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				else:
					prop = work.item(m.hero.motion.body, "Coffer", Vector3.ZERO, m.world, .62)
					m.hero.motion.carry_case(m.hero, prop)
				m.hero.draw_weapon(false)
				return
			prop = Council.Outfit.part(m.hero.motion.body, m.world.land)
			prop.mesh = m.world.dressing.models.Fruit
			prop.position = Vector3(0, -.06, -.4)
			prop.scale = Vector3.ONE * .67
			m.hero.draw_weapon(false)
		else:
			prop = preload("res://art/standard.glb").instantiate()
			m.hero.add_child(prop)
			prop.position = Vector3(-.26, .59, .22)
			prop.get_child(0).material_override = m.world.land


func title(en: bool) -> String:
	return place[5][int(en)]


func goal(m, en: bool) -> String:
	if registry.offering:
		return registry.goal(m, en)
	if task[0] == "field":
		return work.goal(self, en)
	var i = 2 if task[0] in ["talk", "escort"] else 3
	var text: String = task[i + int(en)]
	if task[0] == "sound":
		if mandate.survey.running >= 0:
			return mandate.survey.goal(en)
		return text + "  ·  %d/3" % state.get("soundings", []).size()
	if task[0] == "staff":
		return text + "  ·  %d/2" % state.get("posts", []).size()
	if task[0] == "sea":
		if m.navy.awaiting_pilots():
			return (
				("Hold by the raft below 2 m/s" if en else "Держитесь у плота медленнее 2 м/с")
				+ "  ·  %d%%" % int(m.navy.rescue_time * 100.)
			)
		return text + "  ·  %d/%d" % [mini(task[5], m.navy.sunk()), task[5]]
	if task[0] == "guard":
		text += "  ·  %d" % ceili(task[6] - state.time)
	if task[0] == "order":
		text += "  ·  %d" % (1 + m.ai.order)
	return text


func objective(m) -> Vector3:
	if registry.offering:
		return registry.points[registry.nearest(m)]
	match task[0]:
		"sound":
			return mandate.survey.MARKS[mandate.survey.nearest(m)]
		"staff":
			return mandate.staff[mandate.closest(m, self)].position
		"field":
			return work.objective(self)
		"fight":
			var u = m.ai.nearest(m.hero, m.enemies, 70)
			return u.position if u else m.hero.position
		"talk":
			return m.roster[task[1]].position
		"escort":
			return Vector3(task[4], 0, task[5])
	return Vector3(task[1], 0, task[2])


func interact(m):
	if registry.offering:
		registry.deliver(m, self)
		return
	if task[0] == "field":
		work.interact(m, self)
		return
	if m.hero.position.distance_to(objective(m)) > radius:
		return
	match task[0]:
		"staff":
			mandate.send(m, self, mandate.closest(m, self))
		"sound":
			mandate.survey.lower(m, self)
		"talk":
			m.transition.emit("debate")
		"take":
			m.hero.gesture_for("take", .68)
			m.transition.emit("evidence")
		"cargo", "drop", "exit", "banner":
			m.hero.gesture_for("work", .58)
			m.cue.emit("board")
			advance(m)


func tick(m, dt: float, cam):
	var hero = m.hero
	if river.barge:
		river.tick(dt, state)
	var p = objective(m)
	var d = hero.position.distance_to(p)
	var crew = mandate.role == "agrippa" and state.get("invoked", false)
	if state.place == "basin" and mandate.survey.tick(m, self, dt, crew):
		return
	if work.tick(m, self, dt * (2. if crew else 1.)):
		return
	var alive = 0
	for i in range(m.roster.size()):
		var u = m.roster[i]
		if not u.visible:
			continue
		var opposing = m.friends if u.side < 0 else m.enemies
		if i in [3, 4, 5]:
			if (
				(state.place == "basin" and mandate.survey.galley.station(m, i, dt))
				or registry.serve(m, i, dt)
				or mandate.guide(self, i - 3, dt)
			):
				pass
			elif work.patrol == u:
				u.activity = "work"
			elif state.place == "beach" and i == 5 and state.step <= 1:
				u.activity = "sit"
			elif task[0] == "escort" and task[1] == i:
				var seal = mandate.role == "antony" and state.get("invoked", false)
				var speed = 3.45 if seal else 2.45
				if u.position.distance_to(hero.position) > (10. if seal else 6.):
					speed = 0.
				u.intent = (
					(p - u.position).normalized() * minf(speed, 3. * p.distance_to(u.position))
				)
				u.face(u.intent, dt)
			else:
				u.face(hero.position - u.position, dt)
				u.activity = "talk" if u.position.distance_to(hero.position) < 3. else "rest"
		elif state.place == "basin" and i in [1, 2]:
			# Stay behind the surveyor on the paved side of the quay.
			var post: Vector3 = hero.position + Vector3(-2. if i == 1 else 2., 0, 2.1)
			post.x = clampf(post.x, -5.7, 2.7)
			if i == 1:
				post.x = minf(post.x, .8)
			else:
				post.x = maxf(post.x, -3.8)
			post.z = minf(post.z, 8.5)
			u.intent = ((post - u.position) * 2.1).limit_length(3.43)
			u.face(u.intent if u.intent.length() > .23 else hero.position - u.position, dt)
		elif u != hero and u.hp > 0:
			m.ai.think(u, opposing, hero, state.battle, true)
			if u.side < 0:
				alive += 1
		u.tick(dt, opposing if state.battle else [], hero.position.distance_to(u.position))
		if i == 5 and state.place == "perusia":
			registry.bakery.contact(u)
	if hero.hp <= 0:
		if hero.motion.fall >= 1.:
			m.transition.emit("lost")
		return
	m.prompt = ""
	match task[0]:
		"sound":
			if mandate.survey.running < 0 and d <= radius:
				m.prompt = "measure"
			return
		"field":
			if d <= radius or work.site(m) >= 0:
				m.prompt = "field_action" if work.working <= 0. else ""
			return
		"guard":
			if d < 5.:
				state.time += dt
			if alive and state.time < task[6]:
				return
		"fight":
			if alive:
				return
		"order":
			if d > radius or m.ai.order != task[5]:
				return
		"escort":
			if d > radius or m.roster[task[1]].position.distance_to(p) > 1.4:
				return
		"escape":
			if d > radius:
				return
		_:
			if d <= radius:
				m.prompt = (
					{
						"staff": "talk",
						"talk": "talk",
						"cargo": "collect",
						"banner": "collect",
						"drop": "handoff",
						"take": "examine",
						"exit": "continue_route"
					}
					. get(task[0], "field_action")
				)
			return
	cam.locked = false
	advance(m)


func advance(m):
	if not active:
		return
	if state.step + 1 == place[8].size():
		mandate.complete(state)
	m.story.coins = mini(999, m.story.coins + 2)
	if state.place == "marble" and task[0] == "take":
		state.fund += 2
	if state.battle:
		Company.leave(m)
		m.story.loyalty += 1
	if state.step + 1 < place[8].size():
		state.step += 1
		setup(m)
		m.checkpoint()
		m.transition.emit("play")
	elif place[4]:
		var office = Relief.office(state)
		if office:
			if not state.has("merit"):
				state.merit = {}
			state.merit[office] = mini(99, state.merit.get(office, 0) + 1)
		place = Book.route(state)
		active = false
		depart(
			m, "refuge" if state.place == "ides" and state.flags.get("rescue") == 0 else place[4]
		)
	else:
		active = false
		state.done = true
		m.checkpoint()
		m.transition.emit("laurels")


func proposal() -> Array:
	var key = task[4]
	return river.vote(state, key, Book.vote(key))


func choose(m, answer: int):
	if not active or m.unsaved or answer not in [0, 1] or task[0] != "talk":
		return
	var key = task[4]
	var entry = proposal()[2 + answer]
	if state.fund + entry[6] < 0:
		return
	state.flags[key] = answer
	m.story.people = maxi(0, m.story.people + entry[2])
	state.senate = maxi(0, state.senate + entry[3])
	m.story.loyalty = maxi(0, m.story.loyalty + entry[4])
	state.trust = maxi(0, state.trust + entry[5])
	state.fund += entry[6]
	advance(m)
