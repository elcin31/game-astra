extends RefCounted
# Reading of a copy after the heir's return, not the original opening at
# Antony's house. Only the fictional witnesses take the floor.
const COMMON = [
	[
		"Писец. Вот копия, сверенная с подлинником в доме Антония. Смотрите, шнур цел.",
		"Clerk. This copy was checked against the original at Antony’s house. The cord is intact."
	],
	[
		"Писец. «Каждому гражданину — триста сестерциев». И ворота в сады за Тибром отныне открыты всем.",
		"Clerk. “Three hundred sesterces to every citizen.” And the gates of the gardens across the Tiber shall stand open to all."
	]
]
const ANSWERS = [
	[
		[
			"Гончар. У меня было два сына. Старший пал в Африке. Младший жив. Чьё имя ты запишешь?",
			"Potter. I had two sons. The elder fell in Africa. The younger lives. Whose name will you write?"
		],
		[
			"Писец трибуна. Дай мне табличку с именем младшего. Я внесу его в список при тебе.",
			"Tribune’s clerk. Give me the tablet bearing the younger boy’s name. I shall enter it while you watch."
		]
	],
	[
		[
			"Гончар. У вас на столе имена моих сыновей. Теперь вы возьмёте с них и проценты?",
			"Potter. My sons’ names are on your table. Will you charge them interest too?"
		],
		[
			"Счётчик. Должником станет наследник. Пусть его поручители подойдут к столу.",
			"Accountant. The debt will be the heir’s. Let his guarantors come to the table."
		]
	]
]
const BEAT := 4.7
var elapsed := 0.
var previous := -1
var chosen := -1
var reader
var visitor
var home: Transform3D
var desk: Node3D
var tablet: Node3D
var cover: Node3D
var rest: Transform3D
var origin := Vector3.ZERO
var audience := []


func stage(g):
	var m = g.mission
	var registry = m.arc.registry
	chosen = registry.assigned
	desk = registry.desks[chosen]
	origin = desk.global_position
	tablet = desk.get_node("Deed")
	rest = tablet.transform
	cover = desk.get_node("Cover")
	reader = m.roster[3 + 2 * chosen]
	visitor = m.roster[4]
	home = visitor.transform
	visitor.position = origin + Vector3(1.13, 0, .68)
	visitor.rotation.y = .87
	for u in [reader, visitor]:
		audience.append([u.activity, u.picture.visible, u.distant.visible, u.look_angle])
		u.picture.show()
		u.distant.hide()
		u.outfit.lod(0.)
		u.reset_physics_interpolation()


func play(g, caption: Label, dt: float) -> bool:
	elapsed += dt
	var beat := floori(elapsed / BEAT)
	if beat >= 4:
		return true
	var cut := beat != previous
	if cut:
		previous = beat
		var text: Array = COMMON[beat] if beat < 2 else ANSWERS[chosen][beat - 2]
		caption.text = text[int(g.options.english)]
		g.hud.finish()
		g.music.play("board" if beat == 0 else "mail")
	var t := smoothstep(0., 1., fmod(elapsed, BEAT) / BEAT)
	cover.rotation.x = -1.62 * smoothstep(.72, 2.54, elapsed)
	# Tilt the document inside the box. Never parent it to the player inventory.
	var lift := smoothstep(2.44, 4., elapsed) * (1. - smoothstep(8.1, 9.3, elapsed))
	tablet.transform = rest
	tablet.position += Vector3(0, .122, .018) * lift
	tablet.rotation.x = .33 * lift
	reader.activity = ["work", "address", "listen", "scribe"][beat]
	visitor.activity = ["listen", "listen", "oath", "point"][beat]
	reader.look_angle = -.12 if beat in [0, 3] else .15
	visitor.look_angle = .08 * sin(elapsed * 1.7)
	for u in [reader, visitor]:
		u.motion.animate(u, clampf(dt, .001, .06), 0.)
	var camera = g.cam
	var gaze: Vector3
	match beat:
		0:
			camera.position = origin + Vector3(.44 - t * .86, 1.71 + t * .29, .97 + t * .16)
			gaze = origin + Vector3(0, 1.06 + .13 * t, -.04)
			camera.fov = 43. + t * 7.
		1:
			camera.position = origin + Vector3(-.86 + .92 * t, 1.32 + .54 * t, 1.89 + .31 * t)
			gaze = origin + Vector3(.06, 1.61, -.58)
			camera.fov = 34. + 8. * t
		2:
			camera.position = origin + Vector3(-1.12 + .6 * t, 1.53 + .25 * t, -1.23)
			gaze = visitor.position + Vector3(-.09, 1.53, 0.)
			camera.fov = 36. - t * 5.
		_:
			camera.position = origin + Vector3(-1.81 - t * .64, 2.22 + .92 * t, 2.26 + .73 * t)
			gaze = origin + Vector3(.41, 1.48 - .12 * t, 0)
			camera.fov = 42. + 4. * t
	camera.look_at(gaze)
	if cut:
		camera.reset_physics_interpolation()
	return false


func restore(_g):
	tablet.transform = rest
	cover.rotation.x = -1.62
	visitor.transform = home
	var cast = [reader, visitor]
	for i in range(2):
		var u = cast[i]
		var row = audience[i]
		u.activity = row[0]
		u.picture.visible = row[1]
		u.distant.visible = row[2]
		u.look_angle = row[3]
		u.motion.animate(u, .016, 0.)
		u.reset_physics_interpolation()
