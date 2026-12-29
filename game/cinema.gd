extends RefCounted
# Simulation freezes for the take. Camera and extras are the only transient changes.
var elapsed := 0.
var actor
var saved: Transform3D
var start: Vector3
var listener
var listener_rotation: Vector3
var caption: Label
var key: String
var lines: Array
var close: bool
var next: String
var original: Vector3
var hidden := false
var original_fov := 55.
const Hearing = preload("res://game/hearing.gd")
var session


func begin(g, id: String, title: String, text: Array, npc, after := "play", bridge := false):
	if g.mission.unsaved:
		return
	var ui = g.hud
	key = id
	next = after
	elapsed = 0.
	actor = npc
	saved = g.cam.transform
	original_fov = g.cam.fov
	session = null
	if g.mission.arc and id == "recital":
		session = preload("res://game/recital.gd").new()
		session.stage(g)
	elif g.mission.arc and id in Hearing.Book.SCENES:
		session = Hearing.new()
		session.stage(g, id)
	start = actor.position
	listener = null
	if g.mission.arc and not session:
		listener = g.mission.roster[4]
		listener_rotation = listener.rotation
		listener.face(start - listener.position, .5)
	original = actor.rotation
	hidden = not actor.picture.visible
	actor.picture.show()
	actor.outfit.lod(0.)
	if actor.distant:
		actor.distant.hide()
	actor.activity = "talk"
	if id != "recital":
		actor.rotation.y = PI
	close = not bridge
	lines = text
	ui.start("cinema")
	ui.label(title, 18, true, ui.GOLD)
	caption = ui.label(text[0], 22)
	ui.button("skip", "Skip" if g.options.english else "Пропустить")
	if g.mission.arc:
		ui.button(
			"result_save",
			"Save checkpoint to slot" if g.options.english else "Сохранить контрольную точку в слот"
		)
	ui.finish()
	tick(g, 0.)


func tick(g, dt: float):
	if not is_instance_valid(actor) or g.hud.page != "cinema":
		return
	if session:
		if session.play(g, caption, dt):
			finish(g)
		return
	elapsed += dt
	var t = clampf(elapsed / 8., 0, 1)
	if t >= 1.:
		finish(g)
		return
	var travel = 0.
	if is_instance_valid(listener):
		listener.motion.animate(listener, clampf(dt, .001, .05), 0.)
		var offset = 2.1 * (1. - smoothstep(.01, .29, t))
		var goal = start + Vector3.FORWARD * offset
		if t > 0:
			travel = minf(.09, goal.distance_to(actor.position))
		actor.position = goal
		actor.velocity = Vector3.BACK * travel / maxf(.001, dt)
		actor.activity = "talk" if offset < .1 else ""
		actor.rotation.y = PI + smoothstep(.26, .46, t) * .22
	actor.motion.animate(actor, clampf(dt, .001, .05), travel)
	actor.motion.body.get_node("Head").rotation.x = .052 * sin(elapsed * 3.)
	actor.motion.arm.rotation.x = .16 + .18 * sin(elapsed * 2.7)
	var cam = g.cam
	if g.mission.navy:
		var ship = g.mission.navy.lead
		cam.position = ship.position + Vector3(14. - 12 * t, 10.5 - t * 4., 12. + 6 * t)
		cam.look_at(ship.position + Vector3(0, 1.3, -4.))
		cam.fov = 52
		if t > .49:
			caption.text = lines[1]
		return
	var target: Vector3 = actor.position
	var center: Vector3 = target + Vector3.UP * 1.25
	if t < .49:
		cam.position = target + Vector3(-3.8 + t * 4., 3. - t * 1.9, 6.6 - 4. * t)
		cam.fov = 52
		if g.mission.arc:
			match g.mission.arc.place[1]:
				"curia", "nola":
					cam.position = Vector3(1.7 - t * 3., 4.7 - t * 5., 5. - t * 6.4)
				"boarding":
					cam.position = Vector3(3.1 - t * 6., 5. - t * 5., 4.2 - t * 3.)
				"thapsus", "munda", "germania", "philippi", "sabina":
					cam.position = target + Vector3(2.4 - t * 3., 2.3 + t * 2., 5. - t * 4.)
			center.y += .23
		if not close:
			cam.position = Vector3(1.2 - t * 5., 3.8 - t, -5.3 - t * 6.)
			center = Vector3(0, .8, -14)
	else:
		caption.text = lines[1]
		cam.position = target + Vector3(-1. + t * .62, 1.66, 2.52 - t * .8)
		cam.fov = 44
		center.y += .16
	cam.look_at(center)


func finish(g):
	if g.hud.page != "cinema":
		return
	if is_instance_valid(listener):
		listener.rotation = listener_rotation
		listener = null
		actor.position = start
		actor.velocity = Vector3.ZERO
		actor.reset_physics_interpolation()
	actor.rotation = original
	actor.activity = ""
	actor.picture.visible = not hidden
	actor.motion.animate(actor, .016, 0.)
	if session:
		session.restore(g)
		session = null
	g.cam.transform = saved
	g.cam.fov = original_fov
	g.cam.reset_physics_interpolation()
	actor = null
	var a = g.mission.story.saga
	if not key in a.seen:
		a.seen.append(key)
	g.mission.checkpoint()
	g.page(next)
