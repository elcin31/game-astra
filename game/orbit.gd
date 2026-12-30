extends Camera3D
var options
var yaw := 0.
var pitch := .14
var distance := 3.34
var arm := 3.34
var locked := false
var focus: Node3D
var aim := Vector2(0, .14)
var spring := SphereShape3D.new()
var query := PhysicsShapeQueryParameters3D.new()
var tracking := false
var combat := 0.


func _ready():
	spring.radius = .19
	query.shape = spring
	query.collision_mask = 1
	query.margin = .03


func reset(y: float):
	yaw = y
	pitch = .14
	arm = distance
	locked = false
	tracking = false
	aim = Vector2(yaw, pitch)
	combat = 0.


func resume(hero, data: Dictionary):
	reset(hero.rotation.y)
	if data.has("orbit"):
		var orbit: Vector3 = data.orbit
		yaw = orbit.x
		pitch = orbit.y
		distance = orbit.z
		arm = distance
		aim = Vector2(yaw, pitch)


func turn(v: Vector2):
	yaw -= v.x * .0034
	var multiplier: float = -1. if options and options.reverse else 1.
	pitch = clampf(pitch + v.y * .0026 * multiplier, -.27, .91)


func follow(hero, dt: float):
	if (
		locked
		and is_instance_valid(focus)
		and focus.hp > 0
		and hero.position.distance_squared_to(focus.position) < 196.
	):
		var vec: Vector3 = focus.position - hero.position
		yaw = lerp_angle(yaw, atan2(-vec.x, -vec.z), 1. - exp(-dt * 12.))
	else:
		locked = false
	if not tracking:
		aim = Vector2(yaw, pitch)
	combat = lerpf(combat, float(locked or hero.combat_ready), 1 - exp(-5 * dt))
	var weight := 1. - exp(-dt * 23.)
	aim.x = lerp_angle(aim.x, yaw, weight)
	aim.y = lerpf(aim.y, pitch, weight)
	rotation = Vector3(-aim.y - combat * .069, aim.x, 0)
	# Keep player intent, not the live transform (wall compression, shake,
	# dialogue shots and ship cameras must never become spawn positions).
	hero.view_angles = Vector3(wrapf(yaw, -PI, PI), pitch, distance)
	if hero.subjective:
		position = hero.position + Vector3.UP * 1.61
		fov = 67.
		var packet = hero.get_node_or_null("Dispatch")
		if is_instance_valid(packet):
			packet.global_transform = (
				global_transform
				* Transform3D(
					(Basis(Vector3.UP, -.13) * Basis(Vector3.RIGHT, .23)).scaled(Vector3.ONE * .34),
					Vector3(.045, -.376, -.495)
				)
			)
		if not tracking:
			reset_physics_interpolation()
		tracking = true
		return
	fov = 55. + combat * 4.
	var base: Vector3 = (
		hero.position + Vector3.UP * (1.38 + combat * .24 + (.7 if hero.horse else 0.))
	)
	if options and options.shake and hero.hit_feedback > 0:
		base += basis.x * .032 * sin(hero.hit_feedback * 111.) * hero.hit_feedback / .14
	var offset := basis.z * (distance + combat * .49) + basis.x * (.49 - .21 * combat)
	query.transform = Transform3D(Basis.IDENTITY, base)
	query.motion = offset
	var fractions := get_world_3d().direct_space_state.cast_motion(query)
	var limit := offset.length() * fractions[0]
	if aim.y < 0:
		limit = minf(limit, 1.12 / -sin(aim.y))
	arm = maxf(.12, minf(limit, lerpf(arm, limit, 1. - exp(-dt * 7))))
	position = base + offset.normalized() * arm
	hero.picture.visible = arm > .78
	if not tracking:
		reset_physics_interpolation()
	tracking = true
