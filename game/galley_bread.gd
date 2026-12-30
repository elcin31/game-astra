extends RefCounted
# Optional ration run. No separate inventory or extra save files. The bearer
# and serving table are reconstructed from the existing commission checkpoint.
const Family = preload("res://game/rations.gd")
var basket: MeshInstance3D
var serving: MeshInstance3D
var issued := -1
var timer := 0.


static func contract(s) -> bool:
	return s.saga.flags.get("miller") == 0 or s.cargo.jobs.get("bond") == 2


func setup(m, a):
	var zone = m.world.zone
	var job = m.Jobs.ROWS.vigilia
	var first: Vector3 = job[1]
	var last: Vector3 = job[2]
	var oven = a.work.item(zone, "Oven", first + Vector3(-1.11, 0., -1.42), m.world)
	oven.rotation.y = PI * .29
	m.world.fire(oven.to_global(Vector3(0., .826, 1.014)))
	m.world.fires.back().scale = Vector3.ONE * .37
	a.work.item(zone, "Crate", first, m.world)
	# The second crate comes from the local errand fixture in Annals.
	serving = a.work.item(zone, "Panis", first + Vector3.UP * .842, m.world, .82)
	if contract(m.story):
		var baker = m.roster[5]
		baker.outfit.apply(baker, Family.MILLER, baker.outfit.kit)
		for j in range(2):
			a.work.item(zone, "Panis", first + Vector3(-1.08, 0., .24 + j * .67), m.world, .85)
		if a.state.get("receipts", {}).get("perusia") == 1:
			var witness = m.roster[4]
			witness.outfit.apply(witness, Family.PORTER, witness.outfit.kit)
	# Fixed stations keep the patrol clear of the lead lines.
	for i in [4, 5]:
		var u = m.roster[i]
		u.position = (first if i == 5 else last) + Vector3(.38 if i == 5 else -.38, 0., -.97)
		u.rotation.y = PI
		u.reset_physics_interpolation()
	refresh(m)


func refresh(m):
	var stage: int = m.story.cargo.jobs.get("vigilia", 0)
	if stage == issued:
		return
	issued = stage
	serving.visible = stage != 1
	if stage == 1:
		if m.hero.subjective:
			basket = m.arc.work.item(m.hero, "Panis", Vector3.ZERO, m.world)
			basket.name = "Dispatch"
			basket.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			basket = m.arc.work.item(m.hero.motion.body, "Panis", Vector3.ZERO, m.world, .62)
			m.hero.motion.carry_case(m.hero, basket)
	elif stage == 2:
		if is_instance_valid(basket):
			if m.hero.motion.carried == basket:
				m.hero.motion.carry_case(m.hero, null)
			basket.hide()
			basket.queue_free()
		serving.position = m.Jobs.ROWS.vigilia[2] + Vector3.UP * .842


func station(m, index: int, dt: float) -> bool:
	if index not in [4, 5]:
		return false
	var u = m.roster[index]
	var diff: Vector3 = m.hero.position - u.position
	var near := diff.length_squared() < 7.
	if index == 4:
		timer += dt
	u.intent = Vector3.ZERO
	var busy: bool = issued == (0 if index == 5 else 2)
	var work: Vector3 = m.Jobs.ROWS.vigilia[1 if index == 5 else 2] - u.position
	u.face(diff if near else work, dt)
	u.activity = ("address" if near else "work") if busy else ("talk" if near else "listen")
	if busy and fmod(timer, 4.7) < 1.2:
		u.activity = "trade"
	return true
