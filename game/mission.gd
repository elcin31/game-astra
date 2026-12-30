extends Node3D
const Jobs = preload("res://game/errands.gd")
const Market = preload("res://game/market.gd")
const Soldier = preload("res://characters/unit.gd")
const Campaign = preload("res://game/chronicle.gd")
const Tactics = preload("res://game/tactics.gd")
const SUPPLY = Vector3(-4.6, 0, -24.4)
const SIGNAL = Vector3(3.5, 0, -37)
const ROSTER_SIZE = 11
signal cue(id: String)
signal transition(id: String)
signal message(id: String)
const Service = preload("res://game/service.gd")
const Annals = preload("res://game/annals.gd")
var arc
var yard = preload("res://game/arena.gd").new()
var drill = preload("res://game/drill.gd").new()
var ai = Tactics.new()
var story = Campaign.new()
var roster: Array = []
var friends: Array = []
var enemies: Array = []
var hero
var leader
var world
var daylight = preload("res://world/daylight.gd").new()
var navy
var east = preload("res://game/greece.gd").new()
var fort = preload("res://game/corfinium.gd").new()
var lance = preload("res://game/pilum.gd").new()
var forum = preload("res://game/forum.gd").new()
var prompt := ""
var crowd = preload("res://game/bystanders.gd").new()
var backed := false
var unsaved: Dictionary = {}


func _ready():
	add_child(lance)
	add_child(crowd)


func add_unit(kind, p, i):
	var u = Soldier.new()
	add_child(u)
	u.setup(kind, p, world.cloth, i)
	roster.append(u)
	if i == 0 or i in [1, 2]:
		friends.append(u)
	if u.side < 0:
		enemies.append(u)
	u.sound.connect(
		func(id):
			if u == hero and id == "step" and world.town:
				cue.emit("stone")
			elif u == hero or (hero and hero.position.distance_squared_to(u.position) < 110):
				cue.emit(id)
			if u == hero and not u.outfit.civil and id in ["step", "board"]:
				cue.emit("mail")
	)
	return u


func prepare(land, data: Dictionary = {}):
	crowd.show()
	for u in roster:
		remove_child(u)
		u.queue_free()
	yard.style = -1
	world = land
	ai = Tactics.new()
	story = Campaign.new()
	roster = []
	friends = []
	enemies = []
	lance.reset()
	if navy:
		remove_child(navy)
		navy.queue_free()
		navy = null
	if arc:
		world.remove_child(world.zone)
		world.zone.queue_free()
		world.zone = null
		arc = null
	if data.has("session"):
		story = data.session
	elif data.has("saga"):
		story.saga = data.saga.duplicate(true)
	if story.saga.get("place", ""):
		arc = Annals.new()
		arc.populate(self, data)
		return
	var stage: int = data.get("stage", 0)
	world.change(
		stage in range(5, 9) or stage in range(15, 19),
		stage in range(9, 13),
		stage in range(13, 15),
		stage in range(15, 19),
		2 if stage >= 22 else (1 if stage >= 19 else 0)
	)
	daylight.begin(world, data.get("hour", 11. if world.town else (8. if world.siege else 16.5)))
	if world.greek:
		east.populate(self, stage)
	elif world.siege:
		fort.populate(self)
	elif world.town:
		forum.populate(self)
	else:
		hero = add_unit("lucius", Vector3(0, 0, 7), 0)
		leader = add_unit("tribune", Vector3(1.08, 0, -.8), 7)
		leader.rotation.y = PI
		for i in range(6):
			var x: float = -1.81 if i % 2 else 1.81
			var z: float = [-3.1, -3.1, 11.6, 12., -6., -6.][i]
			add_unit("guard", Vector3(x, 0, z), i + 1)
		for i in range(3):
			add_unit("raider", Vector3([0., -2., 2.][i], 0, -25 - i * .81), 8 + i)
	assert(roster.size() == ROSTER_SIZE)
	if data and not data.has("new_map"):
		story.restore(data, roster)
		ai.command(data.order, data.anchor)
	crowd.populate(world, world.population)
	drill.setup(self)
	Market.apply(self)
	if stage in [13, 14]:
		start_fleet()
	prompt = ""
	backed = false


func start_fleet():
	# Residents are siblings of the tactical roster and the land zone.
	crowd.hide()
	for u in roster:
		u.hide()
		u.collision_layer = 0
		u.collision_mask = 0
	navy = preload("res://game/naval.gd").new()
	add_child(navy)
	if arc:
		navy.quota = arc.task[5]
		navy.relief = (
			story.saga.flags.get("sails") == 0
			or (story.saga.place == "naulochus" and story.saga.flags.get("berth") == 1)
		)
		navy.reserve = story.saga.get("issued", false) and arc.place[3] == "agrippa"
	if arc and story.saga.place == "naulochus" and story.cargo.jobs.get("freight") == 2:
		navy.reserve = true
	if arc and story.saga.place == "naulochus" and story.cargo.jobs.get("vigilia") == 2:
		navy.rations = 2 if arc.mandate.survey.galley.contract(story) else 1
	navy.low_sea = world.rate >= 1.5
	navy.setup(world.land)
	if arc and story.saga.place == "breakout":
		navy.launch_tender(world.land)
	world.water.append(navy.sea)
	navy.sea.set_shader_parameter("glint", world.glint)
	if story.fleet:
		navy.restore(story.fleet)
	navy.sound.connect(func(id): cue.emit(id))
	navy.event.connect(sea_event)


func sea_event(id: String):
	match id:
		"checkpoint":
			checkpoint()
		"lost":
			transition.emit("lost")
		"escaped":
			if arc:
				arc.advance(self)
				return
			story.stage = Campaign.Stage.ESCAPED
			checkpoint()
			transition.emit("escaped")


func embark():
	if story.stage != Campaign.Stage.VICTORY:
		return
	world.change(false, false, true)
	daylight.begin(world, 14.)
	story.stage = Campaign.Stage.VOYAGE
	lance.reset()
	start_fleet()
	checkpoint()


func snapshot() -> Dictionary:
	if navy:
		story.fleet = navy.snapshot()
	var data: Dictionary = story.capture(roster, ai.order, ai.anchor)
	data.hour = daylight.hour
	if not navy and hero.view_angles.is_finite():
		data.orbit = hero.view_angles
	return data


func save(slot := 0) -> bool:
	if yard.style >= 0 or unsaved:
		return false
	return story.save(slot, snapshot())


func checkpoint(destination := "") -> bool:
	if yard.style >= 0 or unsaved:
		return false
	if Service.reward(story, hero):
		message.emit("newrank")
	var data := snapshot()
	if destination:
		data.destination = destination
		# Posted NPCs are local to the outgoing scene and never spawn in the next.
		if arc and arc.task[0] == "staff":
			data.saga.erase("posts")
	if story.save(0, data):
		return true
	unsaved = data
	transition.emit("write_error")
	return false


func onward():
	if story.stage != Campaign.Stage.END:
		return
	var state = story
	prepare(world, {"stage": Campaign.Stage.COUNCIL, "new_map": true})
	story = state
	Market.apply(self)
	story.stage = Campaign.Stage.COUNCIL
	checkpoint()


func to_rome():
	if story.stage != Campaign.Stage.ESCAPED:
		return
	var state = story
	prepare(world, {"stage": Campaign.Stage.SCRIBE, "new_map": true})
	story = state
	Market.apply(self)
	story.stage = Campaign.Stage.SCRIBE
	story.fleet = {}
	story.escort = false
	checkpoint()


func cross_adriatic():
	if story.stage not in [18, 21]:
		return
	var state = story
	var next: int = 19 if state.stage == 18 else 22
	prepare(world, {"stage": next, "new_map": true})
	story = state
	Market.apply(self)
	story.stage = next
	story.escort = true
	story.pila = 3
	story.bandages += 1
	checkpoint()


func depart():
	if story.stage != Campaign.Stage.FINISHED:
		return
	var state = story
	prepare(world, {"stage": Campaign.Stage.VANGUARD, "new_map": true})
	story = state
	Market.apply(self)
	story.stage = Campaign.Stage.VANGUARD
	story.pila = story.grain + 1
	story.escort = true
	checkpoint()


func objective():
	if arc:
		return arc.objective(self)
	if drill.current(self) in [1, 2, 3]:
		return roster[2].position
	if world.greek:
		return east.objective(self)
	if world.siege:
		return fort.objective(self)
	if world.town:
		return forum.objective(self).position
	match story.stage:
		Campaign.Stage.CAMP:
			return leader.position
		Campaign.Stage.BRIDGE:
			return enemies[0].position
		Campaign.Stage.BATTLE:
			var e = ai.nearest(hero, enemies, 100.)
			return e.position if e else hero.position
	return SIGNAL


func market_open() -> bool:
	return world.town or (arc != null and arc.exchange and not story.combat())


func trader(i: int):
	return crowd.residents[i - 4] if arc else roster[i]


func vendor() -> int:
	if not market_open() or hero.position.distance_to(objective()) < 2.6:
		return -1
	var closest := -1
	var best := 2.2
	for i in range(4, 9):
		var dist: float = hero.position.distance_to(trader(i).position)
		if dist < best:
			closest = i - 4
			best = dist
	return closest


func interact():
	if arc:
		if Jobs.nearby(self) != "":
			transition.emit("commission")
			return
		if vendor() >= 0:
			transition.emit("emporium")
			return
		arc.interact(self)
		return
	if yard.style >= 0:
		return
	if Jobs.nearby(self) != "":
		transition.emit("commission")
		return
	if vendor() >= 0:
		transition.emit("emporium")
		return
	if world.dressing.near(hero.position):
		world.dressing.toggle()
		hero.gesture_for("work", .58)
		cue.emit("board")
		return
	if world.greek:
		east.interact(self)
		return
	if world.siege:
		return
	if world.town:
		forum.interact(self)
		return
	if not story.herbs and hero.position.distance_to(SUPPLY) < 2.:
		story.herbs = true
		hero.gesture_for("take", .68)
		story.bandages += 1
		message.emit("found")
		checkpoint()
		return
	if hero.position.distance_to(objective()) > 2.65:
		return
	match story.stage:
		Campaign.Stage.CAMP:
			if not drill.interact(self):
				transition.emit("brief")
		Campaign.Stage.BRIDGE:
			transition.emit("parley")
		Campaign.Stage.ROAD:
			story.complete()
			checkpoint()
			transition.emit("end")


func act(id: String, dir: Vector3, cam):
	if navy:
		navy.action(id)
		return
	if hero.motion.carried and id in ["stow", "swap", "heavy", "hit", "pilum", "roll"]:
		return
	if hero.office:
		if id == "use":
			interact()
		elif id == "orders":
			arc.mandate.power(self, arc)
		return
	if hero.outfit.bow:
		if id in ["pilum", "hit", "heavy"]:
			var foe = ai.nearest(hero, enemies, 17.) if story.combat() else null
			if foe and hero.hp > 0 and hero.evade <= 0:
				hero.face(foe.position - hero.position, .28)
				hero.shoot(foe)
			return
		if id in ["swap", "stow"]:
			return
	if hero.horse and id == "roll":
		return
	match id:
		"listen", "ledger", "wages", "breadline", "both", "charter", "levy", "trade", "portion", "seize":
			if world.town:
				forum.choose(self, id)
		"kit", "past", "spar":
			drill.accept(self, id)
		"use":
			interact()
		"men", "pay":
			if hero.position.distance_to(leader.position) > 2.65:
				return
			story.enlist(id == "men")
			checkpoint()
			transition.emit("play")
		"peace", "fight":
			if hero.position.distance_to(enemies[0].position) > 2.65:
				return
			if story.bargain(id == "peace"):
				checkpoint()
				transition.emit("play")
		"stow":
			if not story.combat() and drill.current(self) not in [0, 2, 3] and hero.cooldown <= 0:
				hero.draw_weapon(not hero.draw)
		"swap":
			if hero.outfit.civil or drill.current(self) == 0 or hero.cooldown > 0 or lance.active:
				return
			var kit: Array = hero.outfit.kit.duplicate()
			for i in range(3):
				kit[6] = (kit[6] + 1) % 3
				if yard.style >= 0 or Market.allowed(story, 6, kit[6]):
					break
			if story.service:
				story.service.gear = kit
				Market.apply(self)
			else:
				if yard.style >= 0:
					hero.outfit.apply(hero, hero.outfit.shape, kit)
				else:
					story.cargo.gear[6] = kit[6]
					story.cargo.changed = true
					Market.apply(self)
			hero.draw_weapon(true)
			hero.draw_time = .44
			cue.emit("draw")
		"pilum":
			if (
				story.combat()
				and story.pila > 0
				and lance.aim(hero, ai.nearest(hero, enemies, 19.5))
			):
				story.pila -= 1
		"hit", "heavy":
			if world.rome or drill.current(self) == 0:
				return
			var lateral := dir.dot(hero.basis.x)
			var strike := ("left" if lateral < 0 else "right") if absf(lateral) > .58 else ""
			if hero.attack(id == "heavy", strike):
				var e = (
					roster[2]
					if drill.active(self)
					else (ai.nearest(hero, enemies, 2.4) if story.combat() else null)
				)
				hero.face(
					(
						e.position - hero.position
						if e
						else (
							dir
							if dir.length() > .1 and not cam.locked
							else Vector3.FORWARD.rotated(Vector3.UP, cam.yaw)
						)
					),
					.4
				)
		"roll":
			hero.dodge(dir)
		"heal":
			if story.bandages > 0 and hero.hp < 100 and hero.hp > 0:
				hero.hp = mini(hero.hp + 46, 100)
				story.bandages -= 1
				cue.emit("step")
		"lock":
			if story.combat():
				cam.locked = not cam.locked
				cam.focus = ai.nearest(hero, enemies, 12)
		"o0", "o1", "o2", "o3", "o4", "o5", "orders":
			if story.escort:
				for member in friends:
					if member != hero and not story.combat():
						member.gesture_for("salute", .72)
				ai.command(
					(ai.order + 1) % 6 if id == "orders" else int(id.right(1)), hero.position
				)


func simulate(dt: float, dir: Vector3, guarding: bool, cam):
	daylight.tick(dt, world, navy.lead.position if navy else hero.position)
	if navy:
		navy.throttle = Vector2(dir.x, dir.z)
		navy.tick(dt)
		return
	ai.clock += dt
	if crowd.maximum != world.population:
		crowd.populate(world, world.population)
	crowd.tick(dt, self)
	for npc in roster:
		npc.animation_rate = world.rate
	var fight: bool = story.combat()
	if fight:
		ai.index_units(roster)
	hero.combat_ready = fight
	if dir.length() > 1.01:
		if hero.stamina < 7:
			dir = dir.limit_length()
		else:
			hero.stamina -= dt * (36 - hero.perks[1])
	if arc and arc.work.held:
		dir = dir.limit_length(.71)
	hero.intent = hero.intent.move_toward(
		dir * (6.2 if hero.horse else 4.32), dt * (33. if dir.length() > .1 else 28.)
	)
	hero.defend(
		(
			guarding
			and not hero.motion.carried
			and not hero.office
			and not world.rome
			and not hero.outfit.bow
		)
	)
	if hero.cooldown <= .17 and hero.evade <= 0:
		if hero.subjective:
			hero.rotation.y = cam.yaw
		elif cam.locked or hero.block:
			hero.face(Vector3.FORWARD.rotated(Vector3.UP, cam.yaw), dt)
		else:
			hero.face(dir, dt)
	lance.tick(dt)
	if arc:
		arc.tick(self, dt, cam)
		return
	if yard.style >= 0:
		yard.tick(self, dt)
		return
	if world.greek:
		east.tick(self, dt, cam)
		return
	if world.siege:
		fort.tick(self, dt, cam)
		return
	if world.town:
		forum.simulate(self, dt)
		return
	var group: Array = friends if story.escort else [hero]
	var pupil := drill.current(self) in [1, 2, 3]
	if pupil:
		drill.partner(self, dt)
	for u in roster:
		if u == leader:
			leader.face(hero.position - u.position, dt)
		elif u != hero and not (pupil and u == roster[2]):
			if u.side > 0 and u.slot > 2 and not fight:
				ai.camp(u, hero)
			elif story.peace and u.side == -1:
				var away := Vector3(8.4, 0, -34. + u.slot * .52)
				u.intent = (
					u.position.direction_to(away) * 2.1
					if u.position.distance_to(away) > .32
					else Vector3.ZERO
				)
				u.face(u.intent, dt)
			else:
				ai.think(
					u, group if u.side < 0 else enemies, hero, fight, story.escort and u.slot <= 2
				)
		u.tick(
			dt,
			(
				(group if u.side < 0 else enemies)
				if fight
				else (
					[roster[2] if u == hero else hero]
					if drill.active(self) and u in [hero, roster[2]]
					else []
				)
			),
			hero.position.distance_to(u.position)
		)
	if hero.hp <= 0:
		if hero.motion.fall >= 1.:
			transition.emit("lost")
		return
	if fight and not ai.nearest(hero, enemies, 120):
		story.stage = Campaign.Stage.ROAD
		story.loyalty += 1
		cam.locked = false
		checkpoint()
	if story.stage == Campaign.Stage.BRIDGE and hero.position.z < -20.75 and not backed:
		backed = true
		checkpoint()
	prompt = ""
	if hero.position.distance_to(objective()) < 2.65 and not fight:
		prompt = "light" if story.stage == Campaign.Stage.ROAD else "talk"
	if not story.herbs and hero.position.distance_to(SUPPLY) < 2.:
		prompt = "take"
	if drill.active(self):
		prompt = ""
	if world.dressing.near(hero.position):
		prompt = "door"


func pin(view, cam, point: Vector3, tint: Color, caption: String, edge: bool):
	var px: Vector2 = cam.unproject_position(point)
	if cam.is_position_behind(point):
		if not edge:
			return
		px = Vector2(26 if px.x > view.size.x * .5 else view.size.x - 26, view.size.y * .5)
	view.hints.append([px.clamp(Vector2(24, 128), view.size - Vector2(24, 68)), tint, caption])


func hud(view, cam):
	view.quest = (
		"drill" + str(story.service.drill)
		if story.service and story.stage == 0
		else "q" + str(story.stage)
	)
	if yard.style >= 0:
		view.quest = "task" + str(yard.style)
	view.region = arc.title(view.options.english) if arc else ""
	if arc:
		view.quest = arc.goal(self, view.options.english)
		var duty = arc.Relief.office(story.saga)
		if duty:
			view.region += "   ·   " + arc.Relief.OFFICES[duty][int(view.options.english)]
	view.subjective = not hero.office.is_empty() or hero.motion.carried != null
	view.sailing = navy != null
	if navy:
		view.stats = Vector2(navy.hull, navy.rowers)
		view.order = view.word("fleetgo" if navy.command else "fleetstop")
		view.prompt = ""
		view.ammo = -1
		view.med = 0
		view.hints = []
		if navy.awaiting_pilots():
			pin(
				view,
				cam,
				navy.tender.position + Vector3.UP * 4.,
				view.GOLD,
				"%d m" % roundi(navy.lead.position.distance_to(navy.tender.position)),
				true
			)
		var aim: int = navy.target_for(navy.lead)
		if aim >= 0:
			pin(
				view,
				cam,
				navy.booms[aim].position + Vector3.UP * 7.,
				Color.CORAL,
				str(navy.life[aim]),
				true
			)
		view.status = (
			(
				"%03d°    %+.1f m/s    •    %d m   •   "
				% [
					posmod(roundi(-rad_to_deg(navy.heading)), 360),
					navy.speed,
					ceili(navy.lead.position.z - navy.EXIT)
				]
			)
			+ view.word("ballista")
			+ ("  %.1f" % navy.reload if navy.reload > 0 else "  ✓")
		)
		return
	view.stats = Vector2(hero.hp, hero.stamina)
	view.ammo = story.pila if story.combat() and not hero.outfit.bow else -1
	view.med = story.bandages
	view.order = ""
	if story.escort and not world.town:
		var alive := 0
		for u in friends:
			if u != hero and u.hp > 0:
				alive += 1
		view.order = (
			view.word("ally") + "  " + str(alive) + "   /   " + view.word("o" + str(ai.order))
		)
	view.prompt = prompt
	if vendor() >= 0:
		view.prompt = "emporium"
	if Jobs.nearby(self) != "":
		view.prompt = "commission"
	view.hints = []
	if market_open():
		for i in range(4, 9):
			if hero.position.distance_to(trader(i).position) < 8.:
				pin(
					view,
					cam,
					trader(i).position + Vector3.UP * 2.08,
					Color("84cbe4"),
					Market.VENDORS[i - 4],
					false
				)
	var p: Vector3 = objective()
	if arc:
		arc.work.labels(self, view, cam)
		arc.mandate.labels(self, arc, view, cam)
		if not story.cargo.tracking in Jobs.available(story):
			for key in Jobs.available(story):
				if story.cargo.jobs.get(key, 0) < 2:
					pin(
						view,
						cam,
						Jobs.location(story, key) + Vector3.UP * 2.15,
						Color("a9dc9b"),
						"◇",
						false
					)
	if story.cargo.tracking in Jobs.available(story):
		var target = Jobs.location(story, story.cargo.tracking)
		pin(
			view,
			cam,
			target + Vector3.UP * 1.65,
			Color("a9dc9b"),
			str(roundi(hero.position.distance_to(target))) + " m",
			true
		)
	var d := roundi(hero.position.distance_to(p))
	if arc and arc.task[0] in ["guard", "escape"]:
		pin(view, cam, p + Vector3.UP * 2.7, view.GOLD, str(d) + " m", true)
	if story.combat():
		for e in enemies:
			if (
				e.hp > 0
				and (
					e.position.distance_to(hero.position) < 12.
					or (not world.greek and e.position == p)
				)
			):
				pin(
					view,
					cam,
					e.position + Vector3.UP * (2.91 if e.horse else 2.08),
					Color.CRIMSON if e.windup > 0 else Color.CORAL,
					("!  " if e.windup > 0 else "") + str(e.hp),
					true
				)
	else:
		if arc and arc.registry.offering:
			arc.registry.mark(self, view, cam)
			return
		if arc and arc.task[0] in ["staff", "sound"]:
			return
		pin(
			view,
			cam,
			p + Vector3.UP * (1.55 if hero.subjective else 2.37),
			view.GOLD,
			("%d " % d) + view.word("meter") if d > 2 else "",
			true
		)
	if story.stage in [19, 20]:
		pin(view, cam, p + Vector3.UP * 2.51, view.GOLD, ("%d " % d) + view.word("meter"), true)
	if (
		not world.greek
		and not world.town
		and not world.siege
		and not story.herbs
		and hero.position.distance_to(SUPPLY) < 9.
	):
		pin(view, cam, SUPPLY + Vector3.UP * 1.14, Color.LIGHT_GREEN, "+", false)
