extends Node3D
# Brundisium. Three transports, two rows of floating works and a shared shot pool.
signal event(id: String)
signal sound(id: String)
const SHIP = preload("res://art/navis.glb")
const RAFT = preload("res://art/pontoon.glb")
const EXIT = -123.
const MAX_SPEED = 12.
var vessels: Array[Node3D] = []
var booms: Array[Node3D] = []
var life: Array[int] = []
var volley: Array[float] = []
var pool: Array[Dictionary] = []
var sea := ShaderMaterial.new()
var clock := 0.
var turn_rate := 0.
var braking := false
var brake_sign := 0.
var impact_delay := 0.
var heading := 0.
var speed := 0.
var hull := 100
var rowers := 100.
var reload := 0.
var sprint := 0.
var command := true
var through := false
var throttle := Vector2.ZERO
var stopped := false
var lead: Node3D
var quota := 0
var relief := false
var reserve := false
var rations := 0
var tender: Node3D
var rescue_time := 0.
var low_sea := false


func awaiting_pilots() -> bool:
	return tender != null and rescue_time < 1.


func launch_tender(mat):
	tender = model(RAFT, Vector3(3.2, 0, -59.), mat)
	tender.scale = Vector3.ONE * .46
	var pole = preload("res://art/standard.glb").instantiate()
	tender.add_child(pole)
	pole.scale = Vector3.ONE * 2.7
	pole.get_child(0).material_override = mat


func assist(dt: float):
	if not awaiting_pilots():
		return
	tender.position.y = .12 * sin(clock * 2.)
	tender.rotation.z = .054 * sin(clock * 1.63)
	if lead.position.distance_squared_to(tender.position) < 8. * 8. and absf(speed) < 2.:
		rescue_time = minf(1., rescue_time + dt)
		if rescue_time >= 1.:
			tender.hide()
			sound.emit("board")
			event.emit("checkpoint")
	else:
		rescue_time = 0.


func sunk() -> int:
	return life.count(0)


func deploy():
	for i in range(10):
		if life[i] <= 0:
			continue
		var ship = booms[i]
		var phase = clock * .24 + i * .57
		ship.position.x = (i % 5 - 2) * 13.2 + sin(phase) * 2.7
		ship.position.z = -36 - 46 * int(i >= 5) + sin(phase * 1.1) * 4.2
		ship.rotation.y = PI * .5 + sin(phase) * .18
		ship.get_node("Oars").rotation.y = .075 * sin(clock * 2.7 + i)


func model(asset: PackedScene, p: Vector3, mat: ShaderMaterial) -> Node3D:
	var mesh = asset.instantiate()
	mesh.position = p
	for part in mesh.get_children():
		part.material_override = mat
	add_child(mesh)
	return mesh


func setup(mat: ShaderMaterial):
	model(
		preload("res://art/straits.glb") if quota else preload("res://art/port.glb"),
		Vector3.ZERO,
		mat
	)
	var water := MeshInstance3D.new()
	var surface := PlaneMesh.new()
	surface.size = Vector2(350, 320)
	surface.subdivide_width = 72 if low_sea else 149
	surface.subdivide_depth = 80 if low_sea else 162
	water.mesh = surface
	sea.shader = preload("res://world/sea.gdshader")
	sea.set_shader_parameter("flow", preload("res://art/grain.png"))
	water.material_override = sea
	water.position.z = -69
	add_child(water)
	for p in [Vector3(-2, 0, 9), Vector3(-22, 0, 13), Vector3(18, 0, 14)]:
		vessels.append(model(SHIP, p, mat))
	lead = vessels[0]
	for row in range(2):
		for col in range(5):
			var x: float = (col - 2) * 12
			var z: float = -40 - row * 45
			var boom = model(SHIP if quota else RAFT, Vector3(x, 0, z), mat)
			if quota:
				boom.scale = Vector3.ONE * .76
				boom.rotation.y = PI * .5
			booms.append(boom)
			life.append(70)
			volley.append(1.7 + .61 * col)
	if quota:
		deploy()
	for j in range(16):
		var bolt = model(preload("res://art/pilum.glb"), Vector3.ZERO, mat)
		bolt.scale = Vector3(3.2, 3.2, 1.28)
		bolt.hide()
		pool.append(
			{
				"obj": bolt,
				"elapsed": 0.,
				"duration": 0.,
				"to": Vector3.ZERO,
				"from": Vector3.ZERO,
				"target": -1
			}
		)


func snapshot() -> Dictionary:
	return {
		"clock": clock,
		"pilots": rescue_time,
		"ships": vessels.map(func(v): return v.position),
		"life": life.duplicate(),
		"volley": volley.duplicate(),
		"angle": heading,
		"turn": turn_rate,
		"sprint": sprint,
		"speed": speed,
		"hull": hull,
		"rowers": rowers,
		"command": command,
		"through": through,
		"reload": reload
	}


static func valid(state: Variant) -> bool:
	if not state is Dictionary or not state.get("ships") is Array or state.ships.size() != 3:
		return false
	for p in state.ships:
		if not p is Vector3 or not p.is_finite():
			return false
	for key in ["life", "volley"]:
		if not state.get(key) is Array or state[key].size() != 10:
			return false
		for n in state[key]:
			if key == "life" and (not n is int or n < 0 or n > 70):
				return false
			if key == "volley" and (not n is float or not is_finite(n)):
				return false
	for optional in ["turn", "sprint", "clock", "pilots"]:
		if state.has(optional) and (not state[optional] is float or not is_finite(state[optional])):
			return false
	for key in ["angle", "speed", "rowers", "reload"]:
		if not state.get(key) is float or not is_finite(state[key]):
			return false
	return (
		state.get("command") is bool
		and state.get("pilots", 0.) >= 0.
		and state.get("pilots", 0.) <= 1.
		and state.get("through") is bool
		and state.get("hull") is int
		and state.hull in range(1, 101)
	)


func restore(state: Dictionary):
	for i in range(3):
		vessels[i].position = state.ships[i]
	life.assign(state.life)
	volley.assign(state.volley)
	clock = state.get("clock", 0.)
	rescue_time = state.get("pilots", 0.)
	if tender:
		tender.visible = awaiting_pilots()
	if quota:
		deploy()
	for i in range(10):
		booms[i].visible = life[i] > 0
	for key in ["speed", "hull", "rowers", "command", "through", "reload"]:
		set(key, state[key])
	turn_rate = clampf(state.get("turn", 0.), -1.6, 1.6)
	sprint = clampf(state.get("sprint", 0.), 0., 3.12)
	heading = state.angle
	lead.rotation.y = heading


func target_for(vessel: Node3D) -> int:
	var index := -1
	var radius := 58.
	for i in range(10):
		if life[i] <= 0:
			continue
		var vec := booms[i].position - vessel.position
		var d := vec.length()
		if -vessel.basis.z.dot(vec) < d * .53 or d > radius:
			continue
		radius = d
		index = i
	return index


func shoot(a: Vector3, b: Vector3, index: int):
	for bolt in pool:
		if bolt.obj.visible:
			continue
		bolt.from = a
		bolt.to = b
		bolt.duration = clampf(a.distance_to(b) / 33., .47, 1.55)
		bolt.elapsed = 0.
		bolt.obj.position = a
		bolt.obj.show()
		bolt.target = index
		sound.emit("sword")
		return


func action(id: String):
	match id:
		"brake", "stow":
			braking = true
			brake_sign = signf(throttle.y)
			sprint = 0
		"hit", "heavy", "use":
			var i := target_for(lead)
			if reload <= 0 and i >= 0:
				shoot(lead.position + Vector3.UP * 4.85, booms[i].position + Vector3.UP * 3.1, i)
				reload = 2.2
		"roll":
			if rowers >= 35 and sprint <= 0:
				sprint = 3.12
				rowers -= 35
		"orders", "o0", "o1", "o2", "o3":
			command = not command


func damage(i: int, amount: int):
	life[i] = maxi(0, life[i] - amount)
	sound.emit("hit")


# Five overlapping discs approximate a 15 m hull. Test changing heading
# separately from translation so the coxswain can always reverse out.
func obstruction(center: Vector3, angle: float) -> int:
	var f = Vector3.FORWARD.rotated(Vector3.UP, angle)
	for j in range(-2, 3):
		var p: Vector3 = center + f * (float(j) * 2.96)
		var r: float = [2.19, 2.1, 1.59][abs(j)]
		if absf(p.x) + r > 30.8 or p.z + r > 23. or (quota > 0 and p.z < EXIT - 9.):
			return -2
		for i in range(1, 3):
			var other := vessels[i].position - p
			if absf(other.x) < 2.06 + r and absf(other.z) < 6.92 + r:
				return -3
		for i in range(booms.size()):
			if life[i] <= 0:
				continue
			var offset := booms[i].position - p
			var d := Vector2(maxf(0, absf(offset.x) - 5.96), maxf(0, absf(offset.z) - 3.12))
			if d.length_squared() < r * r:
				return i
	return -1


func steer(dt: float):
	sprint = maxf(0., sprint - dt)
	impact_delay = maxf(0., impact_delay - dt)
	reload -= dt
	if throttle.y > .15:
		sprint = 0.
	if absf(throttle.y) < .1 or signf(throttle.y) != brake_sign:
		braking = false
	var helm := -throttle.x * lerpf(1.34, .74, absf(speed) / MAX_SPEED)
	turn_rate = move_toward(turn_rate, helm, dt * 4.85)
	var next := wrapf(heading + turn_rate * dt, -PI, PI)
	if obstruction(lead.position, next) == -1:
		heading = next
	else:
		turn_rate = 0.
	var pace := MAX_SPEED if sprint > 0 else (-throttle.y * (7.8 if throttle.y < 0 else 4.65))
	speed = move_toward(
		speed,
		0. if braking else pace,
		dt * (10. if braking else (7.2 if absf(pace) < .1 or speed * pace < 0 else 5.2))
	)
	if sprint <= 0:
		rowers = minf(100, rowers + dt * ((9 if relief else 5) + (4 if reserve else 0) + rations))
	lead.rotation.y = heading
	var destination := lead.position + Vector3.FORWARD.rotated(Vector3.UP, heading) * speed * dt
	var contact := obstruction(destination, heading)
	if contact == -1:
		lead.position = destination
	elif contact >= 0 and speed >= 8.6:
		damage(contact, 70)
		speed *= .81
	else:
		if absf(speed) > 3 and impact_delay <= 0:
			impact_delay = .85
			hull -= 4
			if contact >= 0:
				damage(contact, 15)
			sound.emit("hit")
		speed = 0.
		sprint = 0.
	sea.set_shader_parameter("stern", Vector3(lead.position.x, speed, lead.position.z))


func clear_for_escort(next: Vector3) -> bool:
	for j in range(-2, 3):
		var point := lead.position + Vector3.FORWARD.rotated(Vector3.UP, heading) * j * 2.96
		if absf(point.x - next.x) < 4.4 and absf(point.z - next.z) < 9.2:
			return false
	return true


func tick(dt: float):
	if stopped:
		return
	clock += dt
	if quota:
		deploy()
	steer(dt)
	for i in range(vessels.size()):
		var ship := vessels[i]
		var rate := speed if i == 0 else (6.24 if command else 0.)
		ship.position.y = .127 * sin(2 * clock + i)
		ship.rotation.z = .041 * sin(clock * 1.4 + i)
		ship.rotation.x = .021 * sin(clock * 2.7 + i)
		ship.get_node("Oars").rotation.y = .11 * sin(clock * 3.66) * rate / 8.
		if i == 0:
			continue
		var tgt := target_for(ship)
		if command and ship.position.z > EXIT:
			if tgt < 0 or ship.position.distance_to(booms[tgt].position) > 12:
				if clear_for_escort(ship.position + Vector3.FORWARD * rate * dt):
					ship.position.z -= rate * dt
			if tgt >= 0 and fmod(clock + i, 3. if quota and not relief else 4.) < dt:
				shoot(ship.position + Vector3.UP * 4.85, booms[tgt].position + Vector3.UP * 3., tgt)
	for i in range(booms.size()):
		var obj := booms[i]
		if life[i] <= 0:
			if obj.visible:
				obj.position.y -= 2.2 * dt
				obj.rotation.x += dt * .32
				if obj.position.y < -6:
					obj.hide()
			continue
		obj.position.y = .11 * sin(1.72 * clock + i)
		if obj.position.distance_to(lead.position) > 37.:
			continue
		volley[i] -= dt
		if volley[i] <= 0:
			var predicted := (
				lead.position + Vector3.FORWARD.rotated(Vector3.UP, heading) * speed * .81
			)
			shoot(obj.position + Vector3.UP * 5.2, predicted + Vector3.UP * 1.65, -1)
			volley[i] = 4.6
	for bolt in pool:
		if not bolt.obj.visible:
			continue
		bolt.elapsed += dt
		var t := minf(1, bolt.elapsed / bolt.duration)
		var point: Vector3 = bolt.from.lerp(bolt.to, t) + Vector3.UP * 18 * t * (1 - t)
		if bolt.obj.position.distance_squared_to(point) > .0001:
			bolt.obj.look_at(point)
		bolt.obj.position = point
		if t >= 1:
			bolt.obj.hide()
			if bolt.target >= 0:
				damage(bolt.target, 39)
			elif point.distance_to(lead.position) < 5.4:
				hull -= 6
				sound.emit("hit")
	if hull <= 0:
		stopped = true
		event.emit("lost")
	elif lead.position.z < EXIT and sunk() >= quota and not awaiting_pilots():
		stopped = true
		event.emit("escaped")
	elif awaiting_pilots():
		assist(dt)
	elif not through and lead.position.z < -54:
		through = true
		event.emit("checkpoint")


func camera(cam, dt: float):
	var yaw: float = heading
	var pitch := .14
	if "yaw" in cam:
		yaw += cam.yaw
		pitch = clampf(cam.pitch, -.2, .7)
	var destination := (
		lead.position + Vector3(0, 9. + pitch * 11., 18.8 - pitch * 6.).rotated(Vector3.UP, yaw)
	)
	destination.x = clampf(destination.x, -29., 29.)
	destination.z = minf(destination.z, 22.)
	if dt >= .9:
		cam.position = destination
	else:
		cam.position = cam.position.lerp(destination, 1. - exp(-dt * 7.))
	var sight := lead.position + Vector3.UP * 1.67 + Vector3.FORWARD.rotated(Vector3.UP, yaw) * 3.5
	if cam.position.distance_squared_to(sight) > .02:
		cam.look_at(sight)
