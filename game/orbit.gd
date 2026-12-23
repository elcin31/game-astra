extends Camera3D
var yaw := 0.
var pitch := .14
var distance := 3.34
var arm := 3.34
var locked = false
var focus: Node3D


func reset(y: float):
	yaw = y
	pitch = .14
	arm = distance
	locked = false


func turn(v: Vector2):
	yaw -= v.x * .0034
	pitch = clampf(pitch + v.y * .0026, -.27, .91)


func follow(hero, dt: float):
	if locked and is_instance_valid(focus) and focus.hp > 0:
		var vec: Vector3 = focus.position - hero.position
		yaw = lerp_angle(yaw, atan2(-vec.x, -vec.z), 1. - exp(-dt * 9))
	else:
		locked = false
	rotation = Vector3(-pitch, yaw, 0)
	var base: Vector3 = hero.position + Vector3.UP * 1.38
	var offset := basis.z * distance + basis.x * .49
	var query := PhysicsRayQueryParameters3D.create(base, base + offset, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var limit: float = base.distance_to(hit.position) - .24 if hit else offset.length()
	if pitch < 0:
		limit = minf(limit, 1.12 / -sin(pitch))
	arm = maxf(.18, minf(limit, lerpf(arm, limit, 1. - exp(-dt * 7))))
	position = base + offset.normalized() * arm
	hero.picture.visible = arm > .78
