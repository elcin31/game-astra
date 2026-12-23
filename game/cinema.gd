extends RefCounted
# Simulation freezes for the take. Camera and extras are the only transient changes.
var elapsed := 0.
var actor
var saved: Transform3D
var caption: Label
var key: String
var lines: Array
var close: bool
var next: String
var original: Vector3
var hidden := false


func begin(g, id: String, title: String, text: Array, npc, after := "play", bridge := false):
	var ui = g.hud
	key = id
	next = after
	elapsed = 0.
	actor = npc
	saved = g.cam.transform
	original = actor.rotation
	hidden = not actor.picture.visible
	actor.picture.show()
	actor.outfit.lod(0.)
	if actor.distant:
		actor.distant.hide()
	actor.activity = "talk"
	actor.rotation.y = PI
	close = not bridge
	lines = text
	ui.start("cinema")
	ui.label(title, 18, true, ui.GOLD)
	caption = ui.label(text[0], 22)
	ui.button("skip", "Skip" if g.options.english else "Пропустить")
	ui.finish()
	tick(g, 0.)


func tick(g, dt: float):
	elapsed += dt
	var t = clampf(elapsed / 8., 0, 1)
	if t >= 1.:
		finish(g)
		return
	actor.motion.animate(actor, clampf(dt, .001, .05), 0)
	actor.motion.body.get_node("Head").rotation.x = .052 * sin(elapsed * 3.)
	actor.motion.arm.rotation.x = .16 + .18 * sin(elapsed * 2.7)
	var cam = g.cam
	var target: Vector3 = actor.position
	var center: Vector3 = target + Vector3.UP * 1.25
	if t < .49:
		cam.position = target + Vector3(-3.8 + t * 4., 3. - t * 1.9, 6.6 - 4. * t)
		cam.fov = 52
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
	actor.rotation = original
	actor.activity = ""
	actor.picture.visible = not hidden
	actor.motion.animate(actor, .016, 0.)
	g.cam.transform = saved
	actor = null
	var a = g.mission.story.saga
	if not key in a.seen:
		a.seen.append(key)
	g.mission.checkpoint()
	g.page(next)
