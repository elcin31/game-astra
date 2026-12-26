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


func stage(g, id: String):
	dais = id == "procession"
	lines = Book.SCENES[id]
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
	var pace = smoothstep(.04, 2.1, elapsed)
	points[0].z -= 2.34 * (1. - pace)
	for i in range(3):
		var u = cast[i]
		var step: Vector3 = points[i] - u.position
		u.position = points[i]
		var focus = points[0 if i > 0 else (2 if beat == 2 else 1)]
		var facing: Vector3 = focus - u.position
		u.face(Vector3.BACK if i == 0 and pace < .8 else facing, .6 if elapsed == 0 else dt * .34)
		var walk = i == 0 and pace < 1.
		u.velocity = step / maxf(.001, dt) if walk else Vector3.ZERO
		u.look_angle = .12 * sin(elapsed * 1.6 + i)
		u.activity = "" if walk else ("address" if i == k else "listen")
		u.motion.animate(u, clampf(dt, .001, .05), minf(step.length(), .11) if walk else 0.)
		if cut:
			u.reset_physics_interpolation()
	for u in g.mission.crowd.residents:
		u.activity = "salute" if dais and beat == 3 else "listen"
		u.motion.animate(u, clampf(dt, .001, .05), 0.)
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
	cam.look_at(gaze)
	if cut:
		cam.reset_physics_interpolation()
	return false


func restore(g):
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
	for u in g.mission.crowd.residents:
		u.activity = ""
		u.brain_at = 0.
