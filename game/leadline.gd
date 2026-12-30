extends RefCounted
# Three soundings at the outer edge of the naval training quay.
# Only a reading at bottom is persistent. Reopening an unfinished cast
# leaves the line reeled in and all previous soundings intact.
const MARKS = [Vector3(6.88, 0, 4.4), Vector3(6.88, 0, -3.65), Vector3(6.88, 0, -11.65)]
const DEPTH = [3, 5, 7]
const CUBIT := .444
const SHORT := .54
const SHEAVE := Vector3(1.48, 2.03, -1.22)
var galley = preload("res://game/galley_bread.gd").new()
var lit := false
var rigs: Array[Node3D] = []
var running := -1
var elapsed := 0.
var clock := 0.
var progress := 0.
var vessel: Node3D
var departure := 0.
var freight: Array[MeshInstance3D] = []


func setup(m, a):
	if rigs.is_empty():
		galley.setup(m, a)
		var bank = load("res://art/sounding.glb")
		for i in range(3):
			var rig = bank.instantiate()
			m.world.zone.add_child(rig)
			# Posts are just beyond the playable edge. Older saves can still
			# walk over every position on the former shore.
			rig.position = MARKS[i] + Vector3(.94, 0, 0)
			for mesh in rig.get_children():
				mesh.material_override = m.world.land
			rig.get_node("Reel").position = Vector3(0, .96, 0)
			rig.get_node("Line").position = SHEAVE
			rig.get_node("Gauge").position = Vector3(.54, 2.04, -.71)
			rigs.append(rig)
			pose(i, 0.)
		vessel = m.world.zone.get_node("Trainer")
		for i in range(3):
			var flag = a.work.item(
				m.world.zone, "Crate", MARKS[i] + Vector3(-2.44, 0, .89), m.world
			)
			freight.append(flag)
	for i in range(3):
		rigs[i].get_node("Gauge").visible = i in a.state.get("soundings", [])
		freight[i].visible = a.state.flags.get("channel") == 1
	if a.state.flags.get("channel") == 0 and not lit:
		lit = true
		for i in range(3):
			m.world.fire(MARKS[i] + Vector3(.84, .56, -.97))
			m.world.fires.back().scale = Vector3.ONE * .43
			a.work.item(m.world.zone, "Pail", MARKS[i] + Vector3(.84, .02, -.97), m.world, 1.15)


func pose(i: int, t: float):
	var length: float = lerpf(SHORT, SHEAVE.y + .32 + DEPTH[i] * CUBIT - .29, t)
	var rig = rigs[i]
	rig.get_node("Line").scale.y = length
	rig.get_node("Plummet").position = SHEAVE - Vector3.UP * length
	rig.get_node("Reel").rotation.z = (length - SHORT) / .174


func nearest(m) -> int:
	if running >= 0:
		return running
	var chosen := -1
	var d := INF
	for i in range(3):
		if i in m.story.saga.get("soundings", []):
			continue
		var distance: float = m.hero.position.distance_squared_to(MARKS[i])
		if distance < d:
			d = distance
			chosen = i
	return chosen


func lower(m, a):
	if running >= 0 or m.unsaved or a.task[0] != "sound":
		return
	var i := nearest(m)
	if i < 0 or m.hero.position.distance_to(MARKS[i]) > a.radius:
		return
	running = i
	elapsed = 0.
	progress = 0.
	m.cue.emit("board")


func tick(m, a, dt: float, crew: bool) -> bool:
	clock += dt
	var underway: bool = a.state.flags.has("channel")
	if underway:
		departure = minf(1., departure + dt * .1)
		vessel.position.z = 3. - 11.8 * smoothstep(0., 1., departure)
	vessel.position.y = -.32 + .054 * sin(clock * 1.95)
	vessel.rotation.z = .021 * sin(clock * 1.42)
	if underway:
		vessel.get_node("Oars").position.y = -.1 + .21 * cos(4.2 * clock)
		vessel.get_node("Oars").position.z = .31 * sin(4.2 * clock)
	if running < 0:
		return false
	var i := running
	if m.hero.position.distance_to(MARKS[i]) > a.radius + .25:
		pose(i, 0.)
		running = -1
		return false
	elapsed += dt * (1.55 if crew else 1.)
	var length: float = 1.35 + DEPTH[i] * .18
	progress = clampf(elapsed / length, 0., 1.)
	# Pay out the line, feel for the bed, haul the plummet back.
	pose(i, smoothstep(0., .54, progress) - smoothstep(.7, 1., progress))
	if progress < 1.:
		return false
	running = -1
	if not a.state.has("soundings"):
		a.state.soundings = []
	a.state.soundings.append(i)
	rigs[i].get_node("Gauge").show()
	m.cue.emit("draw")
	m.prompt = ""
	if a.state.soundings.size() == 3:
		a.advance(m)
	else:
		m.checkpoint()
	return true


func goal(en: bool) -> String:
	var phase := 0 if progress < .54 else (1 if progress < .7 else 2)
	var text: String = [
		["Травите линь", "Paying out line"],
		["Касание дна", "Touching bottom"],
		["Подъём лота", "Hauling in"]
	][phase][int(en)]
	return text + "  ·  %d%%" % int(progress * 100.)


func labels(m, a, view, cam):
	var en: bool = view.options.english
	var selected := nearest(m)
	for i in range(3):
		var measured = i in a.state.get("soundings", [])
		var caption := ["I", "II", "III"][i] as String
		if measured or (i == running and progress >= .54):
			caption += "  ·  " + str(DEPTH[i]) + (" cubits" if en else " локт.")
		elif i == selected and running < 0:
			caption += (
				"  ·  %d " % ceili(m.hero.position.distance_to(MARKS[i])) + view.word("meter")
			)
		m.pin(
			view,
			cam,
			rigs[i].position + Vector3.UP * 2.48,
			Color("81c7bb") if measured else view.GOLD,
			caption,
			i == selected
		)
