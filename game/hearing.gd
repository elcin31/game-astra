extends RefCounted
# The actors are drawn from the mission. Store all temporary stage changes locally.
const Book = preload("res://game/books/hearings.gd")
const SPAN = 4.7
var cast = []
var snapshot = []
var lines = []
var elapsed := 0.
var previous := -1
var dais := false
var intimate := false
var pier := false
var cydnus := false
var exhibition: Node3D
var corner := Vector3.ZERO
var extras_time := 0.
var audience := []
var action: Array = []
# An object at the centre of a dispute determines blocking and the opening shot.
const BUSINESS = {
	"perusia": ["Panis", "point", "oath", "work", "address"],
	"capitol": ["Tablets", "oath", "address", "point", "oath"],
	"will": ["Coffer", "point", "address", "scribe", "oath"],
	"surety": ["Tablets", "scribe", "point", "address", "point"],
	"brundisium": ["Planks", "point", "address", "point", "oath"],
	"basin": ["Groma", "point", "oath", "address", "point"],
	"harpax": ["Windlass", "work", "point", "address", "oath"],
	"marble": ["Pail", "address", "point", "oath", "scribe"],
	"nola": ["Tablets", "scribe", "address", "oath", "point"],
}


func stage(g, id: String):
	dais = id in ["procession", "petition"]
	intimate = id in ["accounts", "winter"]
	pier = id in ["harbour", "names"]
	lines = Book.SCENES[id]
	action = BUSINESS.get(id, [])
	cydnus = id == "tarsus"
	var a = g.mission.arc.state
	if cydnus and a.mode == "alt" and a.flags.get("rescue") == 0:
		lines = lines.duplicate(true)
		lines[0] = [
			"Глашатай. Царица на Кидне! Её посол спрашивает, кто в Риме поручится за договор с Цезарем.",
			"Herald. The queen is on the Cydnus! Her envoy asks who in Rome will guarantee the pact with Caesar."
		]
	if id == "surety" and a.get("short_weight", false):
		lines = lines.duplicate(true)
		lines[0] = [
			"Писец. Не зря вы взвесили мешок. Сборщик взял фунт и вписал долг капитану. Здесь его печать.",
			"Clerk. You were right to weigh it. The collector took a pound and charged it to the captain. See his seal?"
		]
	var side = g.mission.arc.state.get("receipts", {}).get("perusia", -1)
	if id == "basin" and g.mission.arc.mandate.survey.galley.contract(g.mission.story):
		lines = lines.duplicate(true)
		lines[2] = (
			[
				"Мельник. У меня до сих пор половина той бирки. Теперь сын носит по ней хлеб гребцам. Отнесёте корзину к стапелю?",
				"Miller. I still have half that tally. My son uses it to issue bread to the crews. Will you take a basket to the slipway?"
			]
			if side == 1
			else [
				"Мельник. Муку я смолол в Перузии. Ночная смена ещё на воде. Отнесёте корзину к дальнему стапелю?",
				"Miller. I ground this flour at Perusia. The night watch is still afloat. Will you take a basket to the far slipway?"
			]
		)
	if id == "winter" and side >= 0:
		lines = lines.duplicate(true)
		lines[1] = (
			[
				"Носильщик. Я стоял у ворот. У того, кто взял хлеб за двоих, шрам на плече. Велите ему снять плащ.",
				"Porter. I was at the gate. The man who took two shares had a scar across his shoulder. Have him take off his cloak."
			]
			if side == 0
			else [
				"Носильщик. Я нёс муку к печи. У меня половина бирки, у мельника вторая. Сложите их вместе.",
				"Porter. I brought flour to the oven. I have half the tally. The miller has the other half. Put them together."
			]
		)
	if action:
		var w = g.mission.world
		corner = Vector3(.14, 0, -4.96)
		exhibition = g.mission.arc.work.item(w.zone, action[0], corner, w, .98)
		if id in ["will", "perusia"]:
			g.mission.arc.work.item(exhibition, "Crate", Vector3.DOWN * .84, w)
			exhibition.position.y = .824
			g.mission.arc.icon.hide()
		exhibition.rotation.y = -.34
	for index in [3, 4, 5]:
		var u = g.mission.roster[index]
		cast.append(u)
		snapshot.append(
			[
				u.transform,
				u.velocity,
				u.activity,
				u.picture.visible,
				u.distant.visible,
				u.look_angle
			]
		)
		u.picture.show()
		u.distant.hide()
		u.outfit.lod(0.)
		u.activity = "rest"
	for u in g.mission.crowd.residents:
		audience.append([u.rotation, u.activity])
		u.face(Vector3(0, 0, -5) - u.position, 1.)


func play(g, caption: Label, dt: float) -> bool:
	elapsed += dt
	var beat = floori(elapsed / SPAN)
	if beat >= lines.size():
		return true
	var t = smoothstep(0., 1., fmod(elapsed, SPAN) / SPAN)
	var k = mini(beat, 2) if beat < 3 else 0
	var lead = cast[k]
	var cut = previous != beat
	if cut:
		previous = beat
		caption.text = lines[beat][int(g.options.english)]
		g.hud.finish()
		g.music.play("mail" if beat == 0 else "stone")
	var points = [Vector3(-1.3, 0, -6), Vector3(1.48, 0, -3.68), Vector3(-2.51, 0, -2.36)]
	if dais:
		points = [Vector3(1.28, 0, -7), Vector3(-1.85, 0, -4), Vector3(2.6, 0, -2.8)]
	if intimate:
		points = [Vector3(-.25, 0, -4), Vector3(-2.31, 0, -2.36), Vector3(1.38, 0, -1.75)]
	elif pier:
		points = [Vector3(1.8, 0, -5), Vector3(-.83, 0, -4.34), Vector3(2.58, 0, -2.36)]
	if action:
		points = [Vector3(-.72, 0, -5.7), Vector3(1.48, 0, -3.72), Vector3(-2.51, 0, -2.96)]
	var pace = smoothstep(.04, 2.1, elapsed)
	points[0].z -= 2.34 * (1. - pace)
	for i in range(3):
		var u = cast[i]
		var step: Vector3 = points[i] - u.position if dt > 0 else Vector3.ZERO
		u.position = points[i]
		var focus = points[0 if i > 0 else (2 if beat == 2 else 1)]
		var facing: Vector3 = focus - u.position
		u.face(Vector3.BACK if i == 0 and pace < .8 else facing, .6 if elapsed == 0 else dt * .34)
		var walk = i == 0 and pace < 1.
		u.velocity = step / maxf(.001, dt) if walk else Vector3.ZERO
		u.look_angle = .12 * sin(elapsed * 1.6 + i)
		u.activity = "" if walk else (("trade" if intimate else "address") if i == k else "listen")
		if action and not walk:
			if i == k:
				u.activity = action[beat + 1]
			if u.activity in ["scribe", "point", "work"]:
				u.face(corner - u.position, dt)
		if intimate and not walk and i == 0:
			u.face(Vector3.BACK, dt * 1.5)
		if pier and i == 2 and beat == 0:
			u.activity = "work"
		u.motion.animate(u, clampf(dt, .001, .05), minf(step.length(), .11) if walk else 0.)
		if cut:
			u.reset_physics_interpolation()
	extras_time += dt
	if cut or extras_time >= .083 * g.mission.world.rate:
		for u in g.mission.crowd.residents:
			if u.picture.is_visible_in_tree():
				u.activity = "salute" if dais and beat == 3 else "listen"
				u.motion.animate(u, clampf(extras_time, .001, .18), 0.)
		extras_time = 0.
	var cam = g.cam
	var gaze: Vector3 = lead.position + Vector3.UP * 1.25
	match beat:
		0:
			cam.position = Vector3(3.55 - 3.1 * t, 3.8 - 1.6 * t, 3.57 - t * 2.7)
			gaze = Vector3(0., 1., -4.9).lerp(gaze, t)
			cam.fov = 52. - 6. * t
		1, 2:
			var toward: Vector3 = lead.position.direction_to(points[0])
			var shoulder = toward.cross(Vector3.UP)
			var side = 1. if beat == 1 else -1.
			cam.position = (
				lead.position
				+ toward * (2.45 - t * .51)
				+ shoulder * side * (.91 - .33 * t)
				+ Vector3.UP * 1.54
			)
			gaze.y = 1.38
			cam.fov = 39.
		3:
			cam.position = (
				lead.position
				+ lead.position.direction_to(points[1]) * 2.4
				+ Vector3(-.25, 1.3, .51)
				+ Vector3(-1.3, .64, 1.8) * t
			)
			gaze.y = 1.36
			cam.fov = 40. + 4. * t
	if intimate and beat in [0, 3]:
		# The official looks directly at the seated listener across the table.
		var gap = 2.7 - t * .85 if beat == 0 else 1.65 + t * 1.15
		cam.position = lead.position + Vector3(-.64 + .81 * t, 1.52 + .13 * t, gap)
		gaze.y = 1.38
		cam.fov = 38. + 4. * t
	elif pier and beat == 0:
		cam.position = Vector3(-3.2 + t * 3., 2.55 - t * .85, 2. - t * 3.)
		gaze.y = 1.21
		cam.fov = 54. - 11. * t
	elif pier and beat == 3:
		cam.position = Vector3(3.9 + 1.6 * t, 1.62 + t * 2.7, -6.8 - t)
		gaze = gaze.lerp(Vector3(1., .75, -3.3), t)
		cam.fov = 48. + 7. * t
	if action and beat == 0:
		# Begin at the evidence. Rack up to the arriving witness.
		cam.position = corner + Vector3(.57 + t * 1.24, 1.43 + .74 * t, 1.45 + t * .91)
		gaze = (corner + Vector3.UP * .68).lerp(gaze, smoothstep(.02, .87, t))
		cam.fov = 49. + 6. * sin(PI * t)
	elif action and beat == 3:
		cam.position = Vector3(1.21 - t * 2.16, 1.53 + 2.1 * t, -3.23 + t * 4.12)
		gaze = gaze.lerp(corner + Vector3.UP * .86, t)
		cam.fov = 37. + 18. * t
	if cydnus:
		var river = g.mission.arc.river
		river.arrive(smoothstep(0., SPAN * 2., elapsed))
		if beat == 0:
			cam.position = Vector3(5.85 - t * 1.23, 3.74 - t * .91, 8.76 - t * 4.2)
			gaze = river.barge.position + Vector3.UP * 1.82
			cam.fov = 52. + 5. * t
		elif beat == 3:
			cam.position = Vector3(2.6 + t * 1.12, 2.1 - .39 * t, -2.36 - t * 1.09)
			gaze = Vector3(6., .94 + t * .32, -4.)
			cam.fov = 47. - 6. * t
	cam.look_at(gaze)
	if cut:
		cam.reset_physics_interpolation()
	return false


func restore(g):
	if cydnus:
		g.mission.arc.river.dock()
	for i in range(cast.size()):
		var u = cast[i]
		var old = snapshot[i]
		u.transform = old[0]
		u.velocity = old[1]
		u.activity = old[2]
		u.picture.visible = old[3]
		u.distant.visible = old[4]
		u.look_angle = old[5]
		u.motion.animate(u, .016, 0.)
		u.reset_physics_interpolation()
	if is_instance_valid(exhibition):
		if (
			g.mission.arc.state.place in ["will", "perusia"]
			and is_instance_valid(g.mission.arc.icon)
		):
			g.mission.arc.icon.show()
		exhibition.hide()
		exhibition.queue_free()
	for i in range(g.mission.crowd.residents.size()):
		var u = g.mission.crowd.residents[i]
		if i < audience.size():
			u.rotation = audience[i][0]
			u.activity = audience[i][1]
		u.brain_at = 0.
