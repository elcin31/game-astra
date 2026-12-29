extends Node3D
# Non-quest actors never enter the saved tactical roster or block a doorway.
var residents: Array = []
var clock := 0.
var city := false
var camp := false
var near_fire := false
var zone_id := 0
var work := 0
var maximum := 0
var district := ""
var phase := 0.
var visiting := -1
# One work cycle per craft. The five vendors remain at their original coordinates.
const CRAFT = ["work", "work", "carry", "kneel", "trade"]
const DISPLAY = ["ensis", "galea", "far", "linum", "tunica"]


func populate(w, count: int):
	if zone_id == w.zone.get_instance_id() and maximum == count:
		return
	for u in residents:
		remove_child(u)
		u.queue_free()
	residents = []
	zone_id = w.zone.get_instance_id()
	maximum = count
	district = w.zone.get_meta("district", "")
	visiting = -1
	phase = 0.
	city = w.town or w.zone.get_meta("residents", false)
	near_fire = not (w.greek or w.town or w.harbour or w.siege)
	camp = w.zone.get_meta("camp", false)
	if not city and not near_fire and not camp:
		return
	var points: Array = [
		[3.24, 5.27], [-3.24, 5.27], [3.3, -1.7], [-3.61, -4.7], [-2.8, 12.7], [3.4, 11.8]
	]
	if city:
		points = [
			[-4.7, 1.66],
			[-4.17, 2.52],
			[5.41, -11.9],
			[5.91, -12.66],
			[3.94, 12.74],
			[-3.94, 12.74],
			[-6.96, -8.32],
			[5.73, 3.54]
		]
	if w.zone.has_meta("district"):
		points = [
			[-3.4, -5.8],
			[-4.45, -5.25],
			[3.17, -8.7],
			[4.4, -11.4],
			[5., 7.4],
			[-5.2, -4.7],
			[-5.7, -8.32],
			[5.73, 3.54]
		]
		if w.zone.get_meta("district") == "curia":
			points = [
				[-5.6, -7.7],
				[5.6, -7.7],
				[-5.9, -4.9],
				[5.9, -4.9],
				[-5.6, 2.],
				[5.6, 2.],
				[-5.8, -11.2],
				[5.8, -11.2]
			]
	var shops = w.zone.get_meta("exchange", false)
	if shops:
		points = [
			[5.8, 3.],
			[-5.7, 4.],
			[-5.9, -6.],
			[6.1, -9.6],
			[5.87, -14.5],
			[-5.7, -9.],
			[3.5, 7.],
			[-4.7, -12.]
		]
	for i in range(mini(maxi(5, count) if shops else count, points.size())):
		var u = preload("res://characters/unit.gd").new()
		add_child(u)
		var p = points[i]
		var role: String = ["citizen", "delegate", "baker"][i % 3] if city else "guard"
		if w.zone.get_meta("district", "") == "curia":
			role = "delegate" if i % 3 else "citizen"
		u.setup(role, Vector3(p[0], 0, p[1]), w.cloth, 12 + i)
		u.collision_layer = 0
		u.collision_mask = 0
		u.in_city = true
		u.rotation.y = PI if i % 2 == 0 else .03
		if not city:
			u.outfit.blade.hide()
			u.outfit.guard.hide()
		if (
			city
			and (not shops or i >= 5)
			and i in [2, 6]
			and w.zone.get_meta("district", "") != "curia"
		):
			var cargo = u.outfit.part(u.motion.body, w.land)
			cargo.mesh = w.dressing.models.Fruit
			cargo.position = Vector3(0, -.085, -.37)
			cargo.scale = Vector3.ONE * .79
		residents.append(u)


func attend(m, i: int, u, distance: float):
	var stock: int = m.Market.left(m.story, DISPLAY[i])
	var period := fmod(phase + 2.67 * i, 11. + i * .43)
	var night: bool = m.daylight.hour < 6. or m.daylight.hour > 20.
	var look := Vector3(-signf(u.start.x), 0, .1)
	if distance < 2.85:
		look = m.hero.position - u.position
		u.activity = "listen" if not stock else ("talk" if period < 6. else "trade")
	elif visiting == i and residents.size() > 5:
		look = residents[5].position - u.position
		u.activity = "trade" if stock else "talk"
	elif night:
		u.activity = "rest"
	elif period < 4. or not stock:
		u.activity = CRAFT[i] if period < 4. else "rest"
	elif period < 7.:
		u.activity = "trade"
	else:
		u.look_angle = .49 * sin(phase + i)
		u.activity = "rest"
	u.face(look, .22)


# A customer visits a real stall in daylight, steps aside for the player, and
# returns to the street. Cosmetic only: this must never debit stock or a save.
func customer(m, u, late: bool):
	var night: bool = m.daylight.hour < 6. or m.daylight.hour > 20.
	var elapsed := fmod(phase, 24.)
	var stall := 2
	if not m.Market.left(m.story, "far"):
		stall = 3
	var vendor = m.trader(stall + 4)
	var target: Vector3 = vendor.position
	var shop := not night and elapsed > 2. and elapsed < 16.
	var busy := target.distance_squared_to(m.hero.position) < 8.
	visiting = -1
	var approach := Vector3(-signf(target.x) * 1.13, 0, .26)
	# Enter the lane on the open (east) side of the Roman bakery.
	if not late and m.world.rome and stall == 3:
		approach = Vector3(1.09, 0, -.55)
	var stop: Vector3 = u.start
	if shop:
		stop = target + approach * (2.37 if busy else 1.)
	var gap: Vector3 = stop - u.position
	if gap.length_squared() > .024:
		u.intent = (gap * 1.31).limit_length(1.29)
		u.face(gap, .15)
		u.activity = ""
	elif shop:
		if not busy:
			visiting = stall
		u.face(target - u.position, .17)
		u.activity = "listen" if busy or fmod(elapsed, 4.5) < 2. else "talk"
	else:
		u.face(Vector3.RIGHT if late else residents[0].position - u.position, .15)
		u.activity = "rest" if night or late else "talk"


# Two citizens share the same hearing hours. They stay clear of all five
# traders. The clerk calls in a petitioner, hears the oath, then writes.
func hearing(m, u, i: int, distance: float):
	var morning: bool = m.daylight.hour >= 6. and m.daylight.hour < 19.
	var desk := Vector3(-5.3, 0, -8.7)
	var beat := fmod(phase, 28.)
	var on_duty := morning and (i == 0 or beat < 14.)
	var stop: Vector3 = desk + Vector3(0, 0, .91 if i == 0 else -.95) if on_duty else u.start
	var approach: Vector3 = stop - u.position
	if distance < 1.75:
		u.face(m.hero.position - u.position, .25)
		u.activity = "salute" if m.story.saga.trust >= 3 else "listen"
	elif approach.length_squared() > .034:
		u.intent = (approach * 2.).limit_length(1.42)
		u.face(approach, .28)
		u.activity = ""
	elif not on_duty:
		u.face(Vector3.LEFT if i else Vector3.RIGHT, .19)
		u.activity = "rest"
	else:
		u.face(desk - u.position, .23)
		if i == 0:
			u.activity = "point" if beat < 4. else ("listen" if beat < 10. else "scribe")
		else:
			u.activity = "oath" if beat < 10. else "listen"


# Only on scheduled decisions. Each walking civilian checks the player, one
# partner on the same lane and at most two temporary counters, never the crowd.
static func steer(v: Vector3, offset: Vector3, radius: float) -> Vector3:
	var d2 := offset.length_squared()
	if d2 > 4.0 or v.dot(offset) <= 0. or v.length_squared() < .01:
		return v
	var forward := v.normalized()
	var right := forward.cross(Vector3.UP)
	var cross_track := right.dot(offset)
	if absf(cross_track) >= radius:
		return v
	var turn_side := -1. if cross_track > .001 else 1.
	var weight := (1. - smoothstep(.34, 2., sqrt(d2))) * (1. - absf(cross_track) / radius)
	return (forward + right * turn_side * 2.8 * weight).normalized() * v.length()


func yield_lane(m, u, i: int, p: Vector3):
	if u.intent.length_squared() < .01:
		return
	var v: Vector3 = steer(u.intent, p - u.position, .82)
	var pair: int = [1, 0, 6, 7, -1, -1, 2, 3][i]
	if pair >= 0 and pair < residents.size():
		v = steer(v, residents[pair].position - u.position, .72)
	if m.arc:
		for point in m.arc.registry.points:
			v = steer(v, point - u.position, 1.16)
	if not v.is_equal_approx(u.intent):
		u.intent = v
		u.face(v, .16)


func tick(dt: float, m):
	clock += dt
	phase += dt
	if residents.is_empty():
		return
	for i in range(residents.size()):
		var u = residents[i]
		if m.arc and (m.story.combat() or m.navy):
			u.hide()
			continue
		var p: Vector3 = m.hero.position
		var distance := p.distance_to(u.position)
		if distance > 38:
			u.hide()
			continue
		u.show()
		if u.brain_at <= clock:
			u.brain_at = clock + (.17 if distance < 11 else .59) + i * .017
			u.intent = Vector3.ZERO
			u.look_angle = 0.
			if m.arc and m.arc.exchange and i < 5:
				attend(m, i, u, distance)
			elif (m.arc and m.arc.exchange and i == 5) or (not m.arc and m.world.town and i == 1):
				customer(m, u, m.arc != null)
			elif district in ["curia", "nola", "rostra"] and i in [0, 1] and m.arc:
				hearing(m, u, i, distance)
			elif district in ["brundisium", "cydnus", "alexandria"] and i in [3, 7]:
				var loading: bool = (
					fmod(phase + 7. * i, 19.) < 11.
					and m.daylight.hour < 20.
					and m.daylight.hour > 5.
				)
				var target: Vector3 = (
					Vector3(4.1 if i == 3 else 5.3, 0, -14.73) if loading else u.start
				)
				u.intent = (target - u.position).limit_length(1.53)
				var arrived: bool = u.intent.length() < .18
				u.face(Vector3.FORWARD if arrived else u.intent, .2)
				u.activity = ("work" if loading else "rest") if arrived else ""
			elif district and i in [2, 6] and city and district != "curia":
				# Porters cross the street, unload, then return to the store.
				var leg = fmod(phase + float(i), 27.)
				var road = u.start.lerp(
					Vector3(-u.start.x, 0, -1.7 if i == 2 else -13.),
					clampf(minf(leg, 25. - leg) / 10., 0., 1.)
				)
				var delta: Vector3 = road - u.position
				u.intent = delta.limit_length(1.37)
				u.face(delta, .24)
				u.activity = "work" if delta.length() < .13 else "carry"
			elif district and i in [0, 1] and city and district != "curia" and distance < 2.8:
				u.activity = "salute" if m.hero.subjective and m.story.saga.trust >= 3 else "talk"
				u.face(p - u.position, .22)
			elif camp:
				var lane = u.start + Vector3(0, 0, 2.65 * sin(clock * .47 + i))
				u.intent = (lane - u.position).limit_length(1.13) if i % 2 == 0 else Vector3.ZERO
				u.activity = "salute" if distance < 2.8 else ("work" if i % 2 else "")
				u.face(
					(
						p - u.position
						if distance < 2.8
						else (u.intent if i % 2 == 0 else Vector3.RIGHT)
					),
					.2
				)
			elif m.arc and m.arc.place[1] == "curia":
				u.activity = "talk" if distance < 3. or sin(clock * .97 + i) > .5 else "rest"
				u.face(p - u.position if distance < 3. else m.leader.position - u.position, .14)
			elif m.arc and m.story.saga.place == "procession":
				u.activity = "salute" if sin(clock + i) > .1 else "talk"
				u.face(p - u.position, .2)
			elif near_fire and m.story.combat():
				u.activity = "salute" if i % 2 else "work"
				u.face(Vector3.FORWARD, .22)
			elif (near_fire and i < 2) or (m.world.rome and i in [4, 5]):
				u.activity = "sit"
				u.rotation.y = 0
				u.look_angle = .68 * sin(clock * 1.32 + i)
			elif distance < 1.83:
				u.activity = "talk" if city else "salute"
				u.face(p - u.position, .13)
			elif i in [0, 1] and city:
				u.activity = "talk" if sin(clock * 1.3 + i * PI) > 0 else "rest"
				u.face(residents[1 - i].position - u.position, .14)
			elif i in [2, 6] and city:
				u.activity = "carry"
				var d: Vector3 = (
					u.start + Vector3(.4 * sin(clock), 0, sin(clock * .32 + i) * 2.8) - u.position
				)
				u.intent = d.limit_length(1.13)
				u.face(d, .14)
			elif i % 2 == 1:
				u.activity = "trade" if city else "work"
			else:
				u.activity = "rest"
				u.intent = (
					(u.start + Vector3(0, 0, sin(clock * .6 + i) * 1.61) - u.position)
					. limit_length(.93)
				)
				u.face(u.intent, .13)
			if city:
				yield_lane(m, u, i, p)
		u.animation_rate = m.world.rate
		if distance > 13. and m.world.rate >= 1.2:
			# Ambient actors have no combat colliders. Integrate their slow lane
			# directly while keeping the animation distance for the next update.
			u.position += u.intent * dt
			u.travel += u.intent.length() * dt
			u.elapsed += dt
			if u.elapsed < .15:
				continue
			var motion = u.intent
			u.intent = Vector3.ZERO
			u.tick(0., [], distance)
			u.intent = motion
		else:
			u.tick(dt, [], distance)
