extends SceneTree
var failed := 0
var checks := 0


func check(ok: bool, what: String):
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL: ", what)


func _initialize():
	run.call_deferred()


func run():
	var fleet = preload("res://game/naval.gd").new()
	var camera = preload("res://game/orbit.gd").new()
	root.add_child(fleet)
	root.add_child(camera)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/land.gdshader")
	fleet.setup(mat)
	var old: Vector3 = fleet.lead.position
	fleet.throttle = Vector2.UP
	for j in range(90):
		fleet.steer(1. / 60)
	check(fleet.speed > 7 and fleet.lead.position.z < old.z - 5, "way on")
	fleet.action("brake")
	for j in range(65):
		fleet.steer(1. / 60)
	check(fleet.speed == 0, "braking")
	fleet.throttle = Vector2.DOWN
	for j in range(200):
		fleet.steer(1. / 60)
	check(fleet.speed < 0 and fleet.lead.position.z > old.z, "reverse")
	for j in range(170):
		fleet.steer(1. / 60)
	var contact: float = fleet.lead.position.z
	check(fleet.speed == 0. and contact < 16., "astern limit")
	fleet.throttle = Vector2.UP
	for j in range(138):
		fleet.steer(1. / 60)
	check(fleet.lead.position.z < contact - 8, "release")
	fleet.throttle = Vector2.RIGHT
	for j in range(164):
		fleet.steer(1. / 60)
	check(absf(fleet.heading) > 2.7, "full helm at rest")
	var saved: Dictionary = fleet.snapshot()
	fleet.throttle = Vector2.LEFT
	for j in range(130):
		fleet.steer(1. / 60)
	check(absf(fleet.heading) < 2., "other helm")
	fleet.restore(saved)
	check(fleet.heading == saved.angle and fleet.turn_rate == saved.turn, "resume turn")
	fleet.camera(camera, 1.)
	old = camera.position
	camera.turn(Vector2(160, 20))
	fleet.camera(camera, 1.)
	check(
		camera.position.distance_to(old) > 3 and fleet.heading == saved.angle, "independent camera"
	)
	var control = preload("res://game/controls.gd").new()
	var ui = preload("res://ui/overlay.gd").new()
	root.add_child(ui)
	ui.options = preload("res://game/quality.gd").new()
	ui.options.touch = true
	ui.sailing = true
	ui.start("play")
	control.view = ui
	control.cam = camera
	control.opts = ui.options
	ui.look.connect(camera.turn)
	var pad = ui.controls().move
	for i in [0, 1]:
		var t = InputEventScreenTouch.new()
		t.index = i
		t.pressed = true
		t.position = Vector2(pad.x, pad.y - pad.z * .76) if i == 0 else ui.size * .5
		control.handle(t)
	var drag = InputEventScreenDrag.new()
	drag.index = 1
	drag.relative = Vector2(89, 0)
	var yaw = camera.yaw
	control.handle(drag)
	check(
		camera.yaw != yaw and control.direction().is_equal_approx(Vector3.FORWARD),
		"helm and look independent"
	)
	print("HELM ", checks, " FAILED ", failed)
	quit(int(failed > 0))
