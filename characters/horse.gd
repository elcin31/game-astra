extends Node3D
var legs: Array[Node3D] = []
var gait := 0.
var mount: Node3D
var body: Node3D
var running := 0.
var fallen := 0.


func setup(rider, mat):
	body = rider.picture
	mount = preload("res://art/horse.glb").instantiate()
	add_child(mount)
	for piece in mount.get_children():
		piece.material_override = mat
		if piece.name != "Mount":
			legs.append(piece)
	body.position.y = .79


func ride(dt: float, distance: float, hp: int):
	gait += TAU * distance / 3.6
	running = lerpf(running, clampf(distance / (dt * 2.7), 0., 1.), 1. - exp(-dt * 12.))
	var lift := .053 * running * (1 + sin(gait * 2))
	mount.position.y = lift
	for i in range(legs.size()):
		legs[i].rotation.x = sin(gait + (PI if i == 1 or i == 2 else 0) + .21 * i) * .58 * running
	if hp > 0:
		body.position.y = .79 + lift
		for s in [-1, 1]:
			var key := "L" if s < 0 else "R"
			var thigh = body.get_node("Body/Thigh" + key)
			thigh.rotation = Vector3(.78, 0, .8 * s)
			thigh.get_child(0).rotation.x = -.97
	else:
		fallen = minf(1, fallen + dt * 1.93)
		mount.rotation.z = fallen * 1.55
		mount.position.y = -.24 * fallen
		body.position.x = .84 * fallen
		body.position.y = .79 * (1. - fallen)
