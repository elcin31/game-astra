extends RefCounted
# Signed manifest and unfinished weighings are different states. A zero mask
# means all weights are on the table. The debt hearing cannot alter this proof.
const STATION = Vector3(6., .03, -4.)
const PIVOT = Vector3(0, 2.04, 0)
const BERTH = Vector3(16.8, -.32, -4.5)
const VALUES = [1, 2, 4]
const LOAD = 5
var barge: Node3D
var scales: Node3D
var beam: Node3D
var angle := 0.
var rate := 0.
var clock := 0.
var destination := 0.
var rests: Array[Vector3] = []
var weights: Array[Node3D] = []
var pans: Array[Node3D] = []


static func valid(state: Dictionary) -> bool:
	var mask = state.get("weights", 0)
	return (
		mask is int
		and mask in range(8)
		and (not state.has("weights") or (state.place == "tarsus" and state.step == 0))
		and state.get("short_weight", false) is bool
		and not (state.has("weights") and state.get("short_weight", false))
	)


func setup(w, state: Dictionary):
	barge = load("res://art/barge.glb").instantiate()
	barge.name = "RoyalBarge"
	w.zone.add_child(barge)
	barge.position = BERTH
	barge.get_child(0).material_override = w.land
	if state.place != "tarsus":
		return
	scales = load("res://art/libra.glb").instantiate()
	w.zone.add_child(scales)
	scales.position = STATION
	scales.rotation.y = -PI * .5
	for part in scales.get_children():
		part.material_override = w.land
	beam = scales.get_node("Beam")
	beam.position = PIVOT
	for part in ["Purse", "Pan"]:
		pans.append(scales.get_node(part))
	for i in range(3):
		weights.append(scales.get_node("Weight" + str(VALUES[i])))
		rests.append(Vector3((i - 1) * .32, .84, .433))
	var mask = LOAD if state.get("short_weight", false) else state.get("weights", 0)
	set_load(mask)
	angle = destination
	position_parts(mask, 1.)
	# Small tabletop only. The quay itself remains passable on both sides.
	w.box(STATION + Vector3.UP * .41, Vector3(1.22, .82, 2.34))


func set_load(mask: int):
	destination = clampf((LOAD - mask) * .065, -.18, .18)


func settled() -> bool:
	return absf(angle - destination) < .003 and absf(rate) < .02


func position_parts(mask: int, blend: float):
	beam.rotation.z = angle
	for i in range(2):
		pans[i].position = PIVOT + Vector3(cos(angle), sin(angle), 0.) * (.78 if i else -.78)
	for i in range(3):
		var target = rests[i]
		if mask & VALUES[i]:
			target = (
				pans[1].position
				+ [
					Vector3(-.119, -.737, .084),
					Vector3(-.045, -.737, -.1),
					Vector3(.099, -.737, .034)
				][i]
			)
		weights[i].position = weights[i].position.lerp(target, blend)


func tick(dt: float, state: Dictionary):
	if not barge:
		return
	clock += dt
	barge.position.y = BERTH.y + .035 * sin(clock * 1.53)
	barge.rotation.z = .012 * sin(clock * 1.1)
	if not scales:
		return
	# Bounded substeps keep a dropped frame from launching a loaded pan.
	var left = minf(dt, .15)
	while left > .00001:
		var step = minf(left, .012)
		rate += ((destination - angle) * 114. - rate * 10.) * step
		angle += rate * step
		left -= step
	var mask = LOAD if state.get("short_weight", false) else state.get("weights", 0)
	position_parts(mask, 1. - exp(-dt * 22.))


func arrive(t: float):
	barge.position = BERTH + Vector3(1.1, 0, 11.) * pow(1. - t, 1.5)


func dock():
	barge.position = BERTH
	barge.reset_physics_interpolation()


static func vote(state: Dictionary, key: String, base: Array) -> Array:
	if not state.get("short_weight", false):
		return base
	var rows = base.duplicate(true)
	match key:
		"east":
			rows[0] = "Клеопатра. На пристани взяли шестой фунт. Я дам суда. Кто ответит за груз между пристанью и складом?"
			rows[1] = "Cleopatra. The quay took the sixth pound. I will provide ships. Who answers for the cargo on its way to the warehouse?"
			rows[2][0] = "Послать охрану за счёт сбора"
			rows[2][1] = "Fund the escort from the levy"
			rows[2][6] += 1
			rows[3][0] = "Договор о поставке льна"
			rows[3][1] = "Agree a linen shipment"
		"bondage":
			rows[0] = "Печать на весовой записи совпала с печатью сборщика. Вернуть взысканное гребцам или оставить снасти в залоге?"
			rows[1] = "The collector’s seal matches the weight record. Return the levy to the rowers or retain the rigging?"
			rows[2][0] = "Вернуть сбор гребцам"
			rows[2][1] = "Repay the crew from the levy"
			# The disputed levy can be spent exactly once.
			if state.flags.get("east") == 0:
				rows[2][0] = "Возместить сбор из казны"
				rows[2][1] = "Reimburse the crew from treasury"
			else:
				rows[2][6] = 0
	return rows
