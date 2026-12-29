extends RefCounted
# Perusia, 40 BC. The basket, tallies and mill belong to the scene.
# Only the existing receipt and the escort's normal save transform persist.
const MILLER = [10, 4, 5, 3, 0, 2, 1, 4, 0, 0]
const PORTER = [7, 2, 2, 1, 1, 3, 3, 1, 0, 0]
const STALLS = [Vector3(4, 0, -11), Vector3(-4, 0, -11)]
var wheel: MeshInstance3D
var basket: MeshInstance3D
var elapsed := 0.
var weight := 0.
const PEG = Vector3(.266, 1.103, 0.)


static func route(steps: Array, entry: Dictionary):
	var site = entry.place
	var choice = entry.get("receipts", {}).get("perusia", -1)
	if choice < 0:
		return
	if site == "perusia":
		if choice == 0:
			steps[2] = [
				"escort",
				4,
				"Выведите носильщика к западному караулу",
				"Lead the porter to the west watch",
				-4,
				7
			]
		else:
			steps[2] = [
				"escort",
				4,
				"Проведите носильщика к восточной печи",
				"Escort the porter to the east oven",
				4,
				6
			]
	elif site == "winter":
		if choice == 0:
			steps[0] = [
				"take",
				4,
				-11,
				"Сверьте список у раздачи",
				"Check the roll at the bread line",
				"У ворот расписался солдат. Носильщик помнит шрам на плече. Мельника здесь не было.",
				"A soldier signed at the gate. The porter remembers his scarred shoulder. The miller was never here."
			]
			steps[1] = [
				"escort",
				5,
				"Подведите мельника к носильщику",
				"Bring the miller to the porter",
				-4,
				7
			]
		else:
			steps[0] = [
				"take",
				-4,
				-11,
				"Сверьте зарубки у жернова",
				"Match the tally by the millstone",
				"Половинки бирки сошлись. Пока брат сдавал оружие, мельник выдавал муку. На дереве отпечаток увечной кисти.",
				"The two halves fit. While his brother gave up his arms the miller was issuing flour. His damaged hand left a print."
			]
			steps[1] = [
				"escort",
				5,
				"Отведите мельника к печи для опознания",
				"Bring the miller to the oven to be identified",
				4,
				6
			]


func setup(m, a, ledger):
	var siege = a.state.place == "perusia"
	var side: int = a.state.get("receipts", {}).get("perusia", -1)
	if not siege and side < 0:
		return
	if not ledger.points.is_empty():
		basket.visible = siege and side >= 0
		if basket.visible:
			basket.position = STALLS[side] + Vector3.UP * .45
		return
	ledger.points.assign(STALLS)
	var zone = m.world.zone
	var miller = m.roster[5]
	miller.outfit.apply(miller, MILLER, miller.outfit.kit)
	var porter = m.roster[4]
	porter.outfit.apply(porter, PORTER, porter.outfit.kit)
	var oven = a.work.item(zone, "Oven", Vector3(6.23, 0, 5.75), m.world)
	oven.rotation.y = -PI * .5
	solid(oven, Vector3(1.7, 1.73, 1.61))
	m.world.fire(oven.to_global(Vector3(0., .826, 1.014)))
	m.world.fires.back().scale = Vector3.ONE * .44
	var mill := STALLS[1] + Vector3(-1.26, 0, -.31)
	a.work.item(zone, "Mill", mill, m.world)
	wheel = a.work.item(zone, "Runner", mill, m.world)
	for i in range(2):
		var spot: Vector3 = STALLS[i]
		var bench = MeshInstance3D.new()
		zone.add_child(bench)
		bench.mesh = m.world.dressing.models.Bench
		bench.material_override = m.world.land
		bench.position = spot
		solid(bench, Vector3(1.11, .45, .72))
		if siege:
			var recipient = m.roster[3 + i * 2]
			recipient.position = spot + (Vector3(0, 0, -.83) if i == 0 else Vector3(-.77, 0, -.62))
			recipient.rotation.y = PI
			recipient.velocity = Vector3.ZERO
			recipient.reset_physics_interpolation()
	solid(wheel.get_parent(), Vector3(.65, 1., .71), mill)
	var tally := STALLS[0] + Vector3(-.41, .462, 0.)
	a.work.item(zone, "Tally", tally, m.world)
	basket = a.work.item(zone, "Panis", STALLS[maxi(side, 0)] + Vector3.UP * .45, m.world, .76)
	basket.visible = siege and side >= 0
	if not siege:
		# The porter waits at the same place the player escorted him to.
		porter.position = (
			Vector3(a.place[8][1][4], 0, a.place[8][1][5])
			+ Vector3(1.18 if side == 0 else -1.18, 0, 0)
		)
		porter.reset_physics_interpolation()
		a.work.item(zone, "Tally", STALLS[side] + Vector3(.28, .457, 0), m.world)
		a.work.item(zone, "Tablets", STALLS[side] + Vector3(-.11, .46, 0), m.world, .58)


static func solid(parent: Node3D, size: Vector3, pos := Vector3.ZERO):
	var block := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	block.add_child(shape)
	parent.add_child(block)
	block.position = pos + Vector3.UP * size.y * .5


func serve(m, index: int, dt: float) -> bool:
	# While the basket is out, the witness keeps to the aisle. He follows
	# on foot even if the player changes sides halfway across the yard.
	if index == 4 and m.arc.registry.offering:
		var porter = m.roster[4]
		var point: Vector3 = STALLS[m.arc.registry.nearest(m)]
		point.x *= .48
		point.z += 1.65
		var diff: Vector3 = point - porter.position
		porter.intent = (diff * 3.).limit_length(3.35)
		porter.face(diff if diff.length() > .12 else m.hero.position - porter.position, dt)
		porter.activity = "" if diff.length() > .12 else "listen"
		return true
	if index not in [3, 5]:
		return false
	var unit = m.roster[index]
	var near: bool = unit.position.distance_squared_to(m.hero.position) < 9.
	if index == 5:
		elapsed += dt
	var milling := index == 5 and not near and fmod(elapsed, 7.) < 5.
	unit.intent = Vector3.ZERO
	if milling:
		wheel.rotation.y = .82 + .44 * sin(elapsed * 3.3)
		unit.face(wheel.position - unit.position, dt)
		unit.activity = "mill"
	else:
		unit.face(m.hero.position - unit.position if near else Vector3.BACK, dt)
		unit.activity = "address" if near else ("listen" if index == 5 else "scribe")
	if index == 5:
		weight = move_toward(weight, float(milling), dt * 4.)
	return true


func contact(unit):
	if weight > 0. and unit.elapsed == 0. and unit.picture.visible:
		unit.motion.reach_prop(unit, wheel.to_global(PEG), weight)


static func handover(m, a, side: int):
	if side == 0:
		m.story.people = mini(999, m.story.people + 1)
	else:
		a.state.trust = mini(999, a.state.trust + 1)
	# Resolve the next objective before saving it. The porter keeps his
	# real transform, including on a mid-escort reload.
	a.place = a.Book.route(a.state)
