extends CharacterBody3D
signal sound(cue: String)
const MODELS = {
	"citizen": preload("res://art/citizen.glb"),
	"delegate": preload("res://art/delegate.glb"),
	"baker": preload("res://art/baker.glb"),
	"lucius": preload("res://art/lucius.glb"),
	"tribune": preload("res://art/tribune.glb"),
	"guard": preload("res://art/guard.glb"),
	"raider": preload("res://art/raider.glb")
}
var outfit=preload("res://characters/outfit.gd").new()
var motion = preload("res://characters/motion.gd").new()
var in_city := false
var hp := 100
var max_hp := 100
var stamina := 100.0
var side := 0
var slot := 0
var block := false
var guard_time := 0.0
var stun := 0.0
var evade := 0.0
var cooldown := 0.0
var windup := 0.0
var power := 0
var swing := 0.0
var direction := Vector3.ZERO
var intent := Vector3.ZERO
var target: CharacterBody3D
var brain_at := 0.0
var pace := 0.0
var elapsed := 0.0
var travel := 0.0
var start: Vector3
static var silhouettes: Dictionary = {}
var distant: MeshInstance3D
var picture: Node3D
var parts: Array[Node]
var flash := 0.0
var surface: ShaderMaterial


func setup(kind: String, p: Vector3, mat: ShaderMaterial, index: int):
	slot = index
	position = p
	start = p
	side = -1 if kind == "raider" else 1
	if kind == "raider":
		hp = 65
	if kind == "guard":
		hp = 80
	max_hp = hp
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 2 if slot == 0 else (4 if side == 1 else 8)
	collision_mask = 9 if slot == 0 else (13 if side == 1 else 15)
	var shape := CollisionShape3D.new()
	shape.position.y = .9
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .339
	shape.shape.height = 1.79
	add_child(shape)
	picture = MODELS[kind].instantiate()
	add_child(picture)
	parts = picture.find_children("*", "MeshInstance3D")
	surface = mat.duplicate()
	for item in parts:
		item.material_override = surface
	if kind != "lucius":
		picture.scale = Vector3(1. + .045 * sin(index), .98 + .04 * cos(index), 1)
	if slot > 0:
		if silhouettes.is_empty():
			var source = preload("res://art/distant.glb").instantiate()
			for piece in source.get_children():
				silhouettes[piece.name] = piece.mesh
			source.free()
		distant = MeshInstance3D.new()
		distant.mesh = silhouettes["blue" if side < 0 else ("legion" if kind in ["tribune", "guard"] else "local")]
		distant.material_override = surface
		distant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		distant.visibility_range_end = 55
		add_child(distant)
		distant.hide()
	outfit.setup(self,kind)
	motion.setup(picture)
	shadow()
	motion.timer = index * 1.37
	rotation.y = PI if side == -1 else 0.


func face(vec: Vector3, dt: float):
	if vec.length_squared() > .001:
		rotation.y = lerp_angle(rotation.y, atan2(-vec.x, -vec.z), 1. - exp(-dt * 17.))


func defend(active: bool):
	block = active and hp > 0 and stamina > 2 and stun <= 0 and windup <= 0 and cooldown < .35 and evade <= 0
	if not block:
		guard_time = 0


func attack(heavy: bool) -> bool:
	var cost := 31 if heavy else 16
	if hp <= 0 or cooldown > 0 or stamina < cost or stun > 0 or evade > 0:
		return false
	stamina -= cost
	defend(false)
	windup = .44 if heavy else .21
	if side == -1:
		windup += .23
	cooldown = windup + (.65 if heavy else .38)
	power = 46 if heavy else 25
	if side == -1:
		power = 22 if heavy else 14
	if side == 1 and slot > 0:
		power = 13
	return true


func dodge(dir: Vector3):
	if cooldown > .25 or stamina < 24 or stun > 0 or evade > 0 or hp <= 0:
		return
	stamina -= 24
	direction = dir.normalized() if dir.length() > .1 else basis.z
	evade = .29
	cooldown = .48
	defend(false)


func hit(by, damage: int):
	if hp <= 0 or evade > 0:
		return
	var toward: Vector3 = (by.position - position).normalized()
	if block and toward.dot(-basis.z) > .1:
		sound.emit("clang")
		if guard_time < .24:
			by.stun = .95
			by.windup = 0
			by.swing = 0
			return
		stamina = maxf(0, stamina - damage * 1.3)
		if stamina > 0:
			return
		stun = .71
	sound.emit("hit")
	hp = maxi(0, hp - damage)
	stun = maxf(stun, .36 if damage > 30 else .21)
	windup = 0
	swing = 0
	flash = .18
	defend(false)
	if hp == 0:
		collision_layer = 0
		collision_mask = 0


func can_reach(other) -> bool:
	var offset: Vector3 = other.position - position
	if offset.length_squared() > 4.2 or -basis.z.dot(offset.normalized()) < .38:
		return false
	var ray := PhysicsRayQueryParameters3D.create(position + Vector3.UP, other.position + Vector3.UP, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func tick(dt: float, opponents: Array, dist: float):
	if hp <= 0 and motion.fall >= 1:
		return
	if distant and not horse:
		var far: bool = hp > 0 and dist > (17. if distant.visible else 20.)
		if far != distant.visible:
			distant.visible = far
			picture.visible = not far
	cooldown = maxf(0, cooldown - dt)
	stun = maxf(0, stun - dt)
	evade = maxf(0, evade - dt)
	if flash > 0:
		flash -= dt
		surface.set_shader_parameter("hurt", maxf(0, flash * 5))
	if block:
		guard_time += dt
	elif cooldown < .16:
		stamina = minf(100, stamina + dt * 21)
	swing = move_toward(swing, 0, dt * 3)
	if windup > 0:
		windup -= dt
		swing = -.59
		if windup <= 0:
			swing = 1.
			sound.emit("sword")
			var nearest = null
			var best := 10.
			for other in opponents:
				if other.hp <= 0:
					continue
				var d := position.distance_squared_to(other.position)
				if d < best and can_reach(other):
					nearest = other
					best = d
			if nearest:
				nearest.hit(self, power)
	var old := position
	velocity = intent * (.42 if block or windup > 0 else 1.)
	if evade > 0:
		velocity = direction * 6.6
	if stun > 0 or hp <= 0:
		velocity = Vector3.ZERO
	if velocity.length_squared() > .001:
		move_and_slide()
	position.y = 0
	picture.position.y = (
		.79 if horse else 0. if in_city else clampf(minf(-position.z - 11., position.z + 21.) * .18, 0, .088)
	)
	elapsed += dt
	travel += position.distance_to(old)
	pace += position.distance_to(old)
	if slot == 0 and pace > .94:
		pace = 0
		sound.emit("board" if picture.position.y > 0 else "step")
	if distant and distant.visible:
		distant.position.y = picture.position.y + .017 * absf(sin(pace * 3.1))
		elapsed = 0.
		travel = 0.
		return
	if horse:
		horse.ride(dt, position.distance_to(old), hp)
	if elapsed >= (.18 if dist > 26 else (.066 if dist > 12 else 0.)):
		motion.animate(self, elapsed, travel)
		elapsed = 0
		travel = 0


static var shadow_mesh: PlaneMesh


func shadow():
	if not shadow_mesh:
		shadow_mesh = PlaneMesh.new()
		shadow_mesh.size = Vector2(1.34, 1.18)
		var material := ShaderMaterial.new()
		material.shader = preload("res://world/contact.gdshader")
		shadow_mesh.material = material
	var patch := MeshInstance3D.new()
	patch.mesh = shadow_mesh
	patch.position.y = .014
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	patch.visibility_range_end = 22
	picture.add_child(patch)


var horse


func mount_horse(mat):
	horse = preload("res://characters/horse.gd").new()
	add_child(horse)
	horse.setup(self, mat)
	get_child(0).shape.radius = .684
	in_city = true
	distant.hide()
