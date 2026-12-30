extends RefCounted
const Hearth = preload("res://world/hearth.gd")
const Relief = preload("res://game/relief.gd")
const SITES = [Vector3(-5, 0, 2), Vector3(-4, 0, -12), Vector3(5, 0, -5)]
const SIGNS = ["I", "II", "III"]
const SINCE = ["titus", "severus", "nauta", "felix"]
const CARRIED = {
	"fill": "Pail", "wreath": "Wreath", "timber": "Planks", "writ": "Tablets", "linen": "Linen"
}
static var models = {}
var action: String
var working := 0.
var total := 1.
var group: Node3D
var held: Node3D
var focus: Node3D
var patrol: Node3D
var patrol_light: Node3D
var timer := 0.
var last_warning := 0.
var markers: Array = []
var wheel: Node3D
var grapnel


static func valid(a) -> bool:
	for k in ["signals", "mistakes"]:
		if not a.get(k, 0) is int or a.get(k, 0) < 0 or a.get(k, 0) > (2 if k == "signals" else 9):
			return false
	if a.get("signals", 0) > 0 and (a.place != "signals" or a.step != 0):
		return false
	var record = a.get("merit", {})
	if not record is Dictionary:
		return false
	for key in record:
		if key not in SINCE or not record[key] is int or record[key] not in range(100):
			return false
	return true


static func item(root: Node3D, key: String, p: Vector3, w, scale := 1.0) -> MeshInstance3D:
	if not models:
		var library = preload("res://art/implements.glb").instantiate()
		for o in library.get_children():
			models[o.name] = o.mesh
		library.free()
	var mesh = MeshInstance3D.new()
	if key == "Coffer" and not models.has(key):
		var chest = preload("res://art/coffer.glb").instantiate()
		models[key] = chest.get_child(0).mesh
		chest.free()
	if key in ["Panis", "Runner", "Mill", "Tally", "Oven"] and not models.has(key):
		var props = preload("res://art/rations.glb").instantiate()
		for o in props.get_children():
			models[o.name] = o.mesh
		props.free()
	mesh.mesh = models[key]
	mesh.position = p
	mesh.scale = Vector3.ONE * scale
	mesh.material_override = w.land
	root.add_child(mesh)
	return mesh


func flame(p: Vector3):
	var f = preload("res://world/hearth.gd").new()
	group.add_child(f)
	f.position = p
	return f


func target(a) -> int:
	if action == "code":
		return a.get("signals", 0)
	return 2 if a.flags.get("letter") == 1 else 1


func site(m):
	if action in ["code", "seal"]:
		for i in range(3):
			if m.hero.position.distance_to(SITES[i]) < 2.1:
				return i
	return -1


func objective(a) -> Vector3:
	if action in ["code", "seal"]:
		return SITES[target(a.state)]
	return Vector3(a.task[1], 0, a.task[2])


func setup(m, a):
	if a.state.place == "harpax":
		if not grapnel:
			grapnel = preload("res://game/grapnel.gd").new()
		grapnel.setup(m, a)
	if is_instance_valid(group):
		group.queue_free()
	if is_instance_valid(held):
		held.queue_free()
		m.hero.gesture_for("", 0.)
	held = null
	patrol = null
	working = 0.
	markers.clear()
	wheel = null
	action = ""
	var s = a.state
	var steps = a.place[8]
	if not steps.any(func(step): return step[0] == "field"):
		return
	group = Node3D.new()
	m.world.zone.add_child(group)
	var index = s.step
	if a.task[0] == "field":
		action = a.task[5]
		if index > 0 and steps[index - 1][0] == "field":
			var prev = steps[index - 1][5]
			if prev in CARRIED and action in ["douse", "offer", "bridge", "seal", "sneak", "aid"]:
				var thing = CARRIED[prev]
				held = item(
					m.hero.motion.body,
					thing,
					Vector3(0, -.045, -.49),
					m.world,
					.39 if thing == "Planks" else (.46 if thing == "Tablets" else .85)
				)
				m.hero.draw_weapon(false)
		if action in ["seal", "code"]:
			for j in range(3):
				item(group, a.task[6], SITES[j], m.world)
				if action == "code" and j < s.get("signals", 0):
					flame(SITES[j] + Vector3.UP * 1.25)
				markers.append(SITES[j])
	if s.place == "funeral":
		for x in [-.79, .79]:
			item(group, "Crate", Vector3(1 + x, 0, -13.1), m.world)
			if index >= 2:
				flame(Vector3(1 + x, .88, -13.1))
		if index >= 2:
			item(group, "Wreath", Vector3(1, .08, -12), m.world)
	if s.place == "causeway":
		washout(m.world, index)
		for j in range(3):
			item(group, "Planks", Vector3(0, 0, -4.08 + j * 1.47), m.world, .93).visible = (
				index >= 2
			)
		if index < 2:
			for x in [-2.4, 2.4]:
				item(group, "Crate", Vector3(x, 0, -3.3), m.world)
	if action == "sneak":
		patrol = m.roster[4]
		patrol_light = flame(Vector3.ZERO)
		patrol_light.scale = Vector3.ONE * .65
		patrol_light.reparent(patrol, false)
		patrol_light.position = Vector3(-.26, 1.42, -.34)
		patrol_light.reset_physics_interpolation()
	if s.place == "passage" and action != "sneak":
		for child in m.roster[4].get_children():
			if child is Hearth:
				child.queue_free()
	for i in range(steps.size()):
		var t = steps[i]
		if t[0] != "field" or t[5] in ["code", "seal", "bridge"]:
			continue
		var point = Vector3(t[1], 0, t[2])
		var code = t[5]
		if (
			(code == "fill" and s.place == "cistern")
			or (i < index and code in CARRIED and code != "fill")
		):
			continue
		if code == "stake" and i > index:
			continue
		if code == "douse" and i >= index:
			var fire = flame(point + Vector3.UP * .88)
			fire.scale = Vector3.ONE * 1.5
		if code == "aid" and index <= i:
			m.roster[5].position = point
			m.roster[5].reset_physics_interpolation()
		var v = item(group, t[6], point, m.world)
		if code == "linen":
			item(group, "Linen", point + Vector3.UP * .84, m.world)
		if code == "wreath":
			item(group, "Crate", point, m.world)
			v.position.y = .86
		if code == "aid":
			v.hide()
		if code == "dig" and index == 0:
			v.position.y = -1.
		if code == "stake" and i == index:
			v.position.y = -1.07
		if code == "turn":
			item(group, "Crate", point + Vector3(0, 0, -.68), m.world)
			if i == index:
				wheel = v
		if code == "flow" and index > i:
			for j in range(3):
				item(group, "Pail", point + Vector3(1., 0, j * .48 - .5), m.world)
		if index == i:
			focus = v
	if s.place == "passage" and s.step > 1:
		m.roster[4].intent = Vector3.ZERO


func goal(a, en: bool) -> String:
	var text = a.task[3 + int(en)]
	if working > 0:
		return text + "  ·  %d%%" % int(100. * (1. - working / total))
	if action == "seal":
		text += "  ·  " + SIGNS[target(a.state)]
	if action == "code":
		text += "  ·  %d/3" % target(a.state)
	return text


func labels(m, view, cam):
	for j in range(markers.size()):
		if action == "code" and j < target(m.story.saga):
			continue
		m.pin(view, cam, markers[j] + Vector3.UP * 1.72, view.GOLD, SIGNS[j], true)


func interact(m, a):
	if working > 0:
		return
	var s = a.state
	if markers:
		var choice = site(m)
		if choice < 0:
			return
		if choice != target(s):
			s.mistakes = mini(9, s.get("mistakes", 0) + 1)
			if action == "code":
				s.signals = 0
				setup(m, a)
			m.cue.emit("clang")
			m.message.emit("wrong_mark")
			m.checkpoint()
			return
	elif m.hero.position.distance_to(objective(a)) > 2.25:
		return
	total = 4.65 if grapnel and action == "turn" else Relief.duration(s)
	working = total
	m.hero.face(objective(a) - m.hero.position, .32)
	m.hero.gesture_for("wind" if action == "turn" else "kneel", total)
	m.cue.emit("board")


func tick(m, a, dt: float):
	timer += dt
	var h = m.hero
	var s = a.state
	if is_instance_valid(patrol):
		var dir = Vector3(5.5 * sin(timer * 1.2), 0, -5.) - patrol.position
		patrol.intent = dir.limit_length(2.4)
		patrol.face(dir, dt)
		if h.position.distance_to(patrol.position) < 2.6 and timer > last_warning:
			last_warning = timer + 4.
			s.mistakes = mini(9, s.get("mistakes", 0) + 1)
			m.message.emit("watch_alarm")
			m.cue.emit("clang")
	if held and working <= 0:
		h.activity = "carry"
	if working <= 0:
		return false
	if h.position.distance_to(objective(a)) > 2.5 or h.evade > 0 or h.stun > 0:
		working = 0.
		h.gesture_for("", 0.)
		if wheel and grapnel:
			grapnel.pose(m, 0.)
			wheel.rotation.z = 0.
			wheel.position = objective(a)
		return false
	working = maxf(0., working - dt)
	if wheel:
		var pivot = Vector3.UP * .73
		if grapnel:
			grapnel.pose(m, 1. - working / total)
		wheel.rotation.z = TAU * (1 - working / total)
		wheel.position = objective(a) + pivot - wheel.basis * pivot
	if action in ["stake", "dig"]:
		focus.position.y = -working / total
	if working > 0:
		return false
	h.gesture_for("", 0.)
	if action == "code" and target(s) < 2:
		s.signals = s.get("signals", 0) + 1
		m.cue.emit("draw")
		setup(m, a)
		m.checkpoint()
		return true
	s.erase("signals")
	if action == "sneak" and s.get("mistakes", 0) > 0:
		m.story.coins = maxi(0, m.story.coins - 2)
	if action == "code" and s.get("mistakes", 0) == 0:
		s.trust += 1
	if action == "aid":
		m.story.bandages = mini(5, m.story.bandages + 1)
	m.cue.emit("draw")
	a.advance(m)
	return true


func washout(world, index: int):
	var at = Vector3(0, .044, -2.61)
	var water = MeshInstance3D.new()
	water.position = at
	var plane = PlaneMesh.new()
	plane.size = Vector2(18.9, 3.98)
	plane.subdivide_width = 18
	plane.subdivide_depth = 6
	water.mesh = plane
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/sea.gdshader")
	mat.set_shader_parameter("amplitude", .11)
	mat.set_shader_parameter("glint", .07)
	mat.set_shader_parameter("flow", preload("res://art/grain.png"))
	water.material_override = mat
	group.add_child(water)
	item(group, "Silt", at - Vector3.UP * .048, world)
	if index < 2:
		var bank = StaticBody3D.new()
		var barrier = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = Vector3(19, 1.15, 3.56)
		barrier.shape = box
		bank.add_child(barrier)
		bank.position = at
		group.add_child(bank)
