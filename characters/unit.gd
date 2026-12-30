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
var outfit = preload("res://characters/outfit.gd").new()
# Camera, civic authority and appearance are independent. Changing a view
# must never grant a special order or enable a weapon in a civic scene.
var office := ""
var subjective := false
var view_angles := Vector3.INF
var activity := ""
var gesture := 0.
var combat_ready := false
var look_angle := 0.
var impact_side := 0.
var recoil := 0.
var riposte := 0.
var move_id := ""
var action_time := 0.
var action_duration := 0.
var contact := 0.
enum Phase { FREE, PREPARE, CONTACT, RECOVER, GUARD, STAGGER, STEP, DOWN }
var chain_left := 0.
var dodge_queue := 0.
var next_step := Vector3.ZERO
var reach := 2.05
var drive := 0.
var combo := 0
var zone_hits := 0


func phase() -> Phase:
	if hp <= 0:
		return Phase.DOWN
	if stun > 0:
		return Phase.STAGGER
	if evade > 0:
		return Phase.STEP
	if block:
		return Phase.GUARD
	if windup > 0:
		return Phase.PREPARE
	if action_time > 0 and action_duration - action_time < contact + .085:
		return Phase.CONTACT
	return Phase.RECOVER if cooldown > 0 else Phase.FREE


var pending := ""
var buffer := 0.
var perks: Array = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var practice := false
var practised := false
var nerve := 0.
var archetype := "regular"
var draw := true
var draw_time := 0.
var knock := Vector3.ZERO
var archer_target
var bolt: MeshInstance3D
var shot_age := 0.
var shot_dir := Vector3.ZERO
var hit_feedback := 0.
var animation_rate := 1.
var skeleton = preload("res://characters/rig.gd").new()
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
		distant.mesh = silhouettes[
			"blue" if side < 0 else ("legion" if kind in ["tribune", "guard"] else "local")
		]
		distant.material_override = surface
		distant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		distant.visibility_range_end = 55
		add_child(distant)
		distant.hide()
	skeleton.assemble(picture, parts, surface, kind)
	outfit.setup(self, kind)
	if kind in ["guard", "raider"]:
		archetype = ["regular", "veteran", "regular", "recruit", "centurion", "shield", "spearman"][
			index % 7
		]
		if archetype == "spearman":
			reach = 2.52
			outfit.kit[6] = 2
			outfit.blade.mesh = outfit.pieces.Hasta
	if index > 0:
		brain_at = .011 * (index % 9)

	motion.setup(picture)
	shadow()
	motion.timer = index * 1.37
	rotation.y = PI if side == -1 else 0.


func face(vec: Vector3, dt: float):
	if vec.length_squared() > .001:
		rotation.y = lerp_angle(rotation.y, atan2(-vec.x, -vec.z), 1. - exp(-dt * 17.))


func defend(active: bool):
	block = (
		active
		and hp > 0
		and stamina > 2
		and stun <= 0
		and windup <= 0
		and cooldown < .35
		and evade <= 0
	)
	if not block:
		guard_time = 0


func gesture_for(id: String, seconds: float):
	activity = id
	gesture = seconds


# A receipt is a visual overlay. The forum can keep its own talk/work state.
func acknowledge():
	motion.handover = 1.


func draw_weapon(active: bool):
	if outfit.civil or draw == active:
		return
	draw = active
	draw_time = .44
	sound.emit("draw")


func set_archer():
	archetype = "archer"
	outfit.bow = outfit.part(outfit.guard.get_parent(), surface, "Bow")
	outfit.guard.hide()
	outfit.blade.hide()
	bolt = outfit.part(self, surface, "Hasta")
	bolt.scale = Vector3(.34, .34, .36)
	bolt.top_level = true
	bolt.hide()


func shoot(foe):
	if cooldown > 0 or stun > 0 or shot_age > 0 or stamina < 18:
		return
	if hp <= 0:
		return
	archer_target = foe
	action("bow", .69, .99)
	windup = contact
	cooldown = action_duration
	stamina -= 18


func arrow(dt: float, foes: Array):
	var next := bolt.global_position + shot_dir * dt
	for u in foes:
		if u.hp > 0 and u.position.distance_squared_to(next - Vector3.UP) < .32:
			u.hit(self, 32 if slot == 0 else 9, true)
			if slot == 0:
				zone_hits += 1
			shot_age = 0.
			bolt.hide()
			return
	var query := PhysicsRayQueryParameters3D.create(bolt.global_position, next, 1)
	shot_age -= dt
	if not get_world_3d().direct_space_state.intersect_ray(query).is_empty():
		shot_age = 0.
	bolt.global_position = next
	bolt.visible = shot_age > 0


func action(id: String, point: float, recovery: float):
	move_id = id
	contact = point
	action_duration = point + recovery
	action_time = action_duration


func attack(heavy: bool, variant := "") -> bool:
	if hp <= 0 or stun > 0 or evade > 0 or dodge_queue > 0:
		return false
	if cooldown > 0:
		if slot == 0 and cooldown <= .24 and pending == "":
			pending = "heavy" if heavy else "hit"
			buffer = .25
		return false
	var counter := riposte > 0
	var bash := block and not heavy and not counter
	var weapon: int = outfit.kit[6]
	var stride: float = intent.length()
	var charge: bool = (
		slot == 0
		and not practice
		and stride > 3.8
		and intent.dot(-basis.z) > 2.4
		and chain_left <= 0
		and not heavy
	)
	var cost: int = ([16, 13, 20][weapon] if not heavy else [31, 27, 36][weapon]) - int(perks[1])
	if bash:
		cost = 18 + (2 if outfit.kit[8] == 0 else -2)
	elif charge:
		cost += 5
	if stamina < cost:
		return false
	if not draw:
		draw_weapon(true)
	stamina -= cost
	defend(false)
	combo = (combo + 1) % 3 if chain_left > 0 else 0
	var id: String = variant if variant != "" else ["right", "left", "quick"][combo]
	if weapon == 2 or archetype == "spearman":
		id = "thrust"
	if charge:
		id = "charge"
	if heavy:
		id = "heavy" if combo % 2 else "vertical"
	if bash:
		id = "bash"
	if counter:
		id = "riposte" if riposte > .47 else "thrust"
	var lead := .44 if heavy else (.16 if id in ["quick", "riposte", "bash"] else .23)
	var recovery := .65 if heavy else .38
	if side == -1:
		lead += .17 if archetype == "veteran" else .23
	if slot == 0:
		if not bash:
			lead *= [1., .84, 1.23][weapon]
			recovery *= [1., .86, 1.16][weapon]
		if id == "charge":
			lead = .21
			recovery = .5
		if combo == 2:
			recovery += .19
	reach = [2.05, 1.84, 2.52][weapon] if not bash else 1.63
	drive = 0.
	if slot == 0 and not practice and not outfit.civil:
		drive = 1.9 if id == "charge" else (1.25 if heavy else .8)
	action(id, lead, recovery)
	windup = contact
	cooldown = action_duration
	chain_left = cooldown + .48 if combo != 2 and not heavy and not bash else 0.
	power = (46 if heavy else (14 if bash else 25)) + perks[0] + perks[3] + (7 if counter else 0)
	if slot == 0:
		power += [0, -3, 4][weapon] if not bash else [5, 2, 0][outfit.kit[8]]
		if id == "charge":
			power += 8
	elif side == -1:
		power = 22 if heavy else 14
	else:
		power = 13
	riposte = 0
	return true


func dodge(dir: Vector3):
	if stamina < 24 - perks[2] or stun > 0 or evade > 0 or hp <= 0:
		return
	if cooldown > .33 or windup > 0:
		# One short intent wins over a queued strike, never over an active hit.
		if slot == 0 and cooldown <= .51:
			next_step = dir
			dodge_queue = .2
			pending = ""
		return
	stamina -= 24 - perks[2]
	action_time = 0
	pending = ""
	dodge_queue = 0
	chain_left = 0
	direction = dir.normalized() if dir.length() > .1 else basis.z
	evade = .32
	cooldown = .53
	defend(false)


func hit(by, damage: int, projectile := false):
	if hp <= 0 or evade > .095:
		return
	var toward: Vector3 = (by.position - position).normalized()
	if practice:
		if slot != 0 or (block and toward.dot(-basis.z) > .1):
			practised = true
			recoil = .31
			sound.emit("clang")
		else:
			sound.emit("hit")
			stun = .17
		return
	impact_side = toward.dot(basis.x)
	hit_feedback = .14
	if block and toward.dot(-basis.z) > .1 - .018 * perks[4]:
		recoil = .31
		sound.emit("clang")
		if guard_time < .24 + perks[4] * .009 and not projectile:
			riposte = .83
			sound.emit("parry")
			by.action_time = 0
			by.stun = .95
			by.windup = 0
			by.swing = 0
			return
		stamina = maxf(0, stamina - damage * (1.3 - .06 * perks[4]))
		if stamina > 0:
			riposte = .36
			if damage >= 30:
				knock = -toward * 2.7
			return
		stun = .71
	sound.emit("hit")
	knock = -toward * (2.62 if damage >= 30 or by.move_id == "bash" else .72)
	action_time = 0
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
	if (offset.length_squared() > reach * reach) or -basis.z.dot(offset.normalized()) < .38:
		return false
	var ray := PhysicsRayQueryParameters3D.create(
		position + Vector3.UP, other.position + Vector3.UP, 1
	)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func tick(dt: float, opponents: Array, dist: float):
	if shot_age > 0:
		arrow(dt, opponents)
	if hp <= 0 and motion.fall >= 1:
		return
	if slot > 0:
		# On Low the head is already below ~24 px at six metres at 720p.
		# Use the existing two-threshold switch. Keep the hero and shots full size.
		outfit.lod(dist * maxf(1., animation_rate))
	if distant and not horse:
		var far: bool = hp > 0 and dist > (13. if distant.visible else 15.)
		if far != distant.visible:
			distant.visible = far
			picture.visible = not far
	cooldown = maxf(0, cooldown - dt)
	riposte = maxf(0, riposte - dt)
	action_time = maxf(0, action_time - dt)
	recoil = maxf(0, recoil - dt)
	hit_feedback = maxf(0, hit_feedback - dt)
	if draw_time > 0:
		draw_time = maxf(0, draw_time - dt)
		if draw_time < .26:
			outfit.blade.visible = draw
			outfit.sheath.visible = not draw
	if gesture > 0:
		gesture -= dt
		if gesture <= 0:
			activity = ""
	chain_left = maxf(0., chain_left - dt)
	if dodge_queue > 0:
		dodge_queue -= dt
		if cooldown <= .33 and windup <= 0:
			dodge(next_step)
	if pending != "":
		buffer -= dt
		if buffer <= 0:
			pending = ""
		elif cooldown <= 0:
			var heavy := pending == "heavy"
			pending = ""
			attack(heavy)
	stun = maxf(0, stun - dt)
	evade = maxf(0, evade - dt)
	if flash > 0:
		flash -= dt
		surface.set_shader_parameter("hurt", maxf(0, flash * 5))
	if block:
		guard_time += dt
	elif cooldown < .16:
		stamina = minf(100, stamina + dt * (21 + perks[1] + perks[6]))
	swing = move_toward(swing, 0, dt * 3)
	if windup > 0:
		windup -= dt
		swing = -.59
		if windup <= 0 and move_id == "bow" and is_instance_valid(archer_target):
			shot_age = 1.2
			bolt.global_position = position + Vector3.UP * 1.35
			shot_dir = bolt.global_position.direction_to(archer_target.position + Vector3.UP) * 15.
			bolt.show()
			bolt.look_at(bolt.global_position + shot_dir)
			bolt.rotate_object_local(Vector3.RIGHT, -PI / 2)
			sound.emit("sword")
		elif windup <= 0:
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
				var before: int = nearest.hp
				nearest.hit(self, power)
				if nearest.hp < before:
					zone_hits += 1
				hit_feedback = .085
				if move_id == "bash":
					nearest.stun = maxf(.44, nearest.stun)
	var old := position
	velocity = intent * (.61 if block else (1. if slot == 0 or windup <= 0 else .42))
	if slot == 0 and action_time > 0 and drive > 0 and windup > 0 and intent.dot(-basis.z) >= -.1:
		velocity -= basis.z * drive * sin(PI * (1. - windup / contact))
	if slot == 0 and hp > 0:
		collision_mask = 13 if evade > 0 else 9
	if evade > 0:
		velocity = direction * (2. + sin(PI * evade / .32) * (6.1 + perks[2] * .21))
	if stun > 0 or hp <= 0:
		velocity = Vector3.ZERO
	velocity += knock
	knock = knock.move_toward(Vector3.ZERO, dt * 11.)
	if velocity.length_squared() > .001:
		move_and_slide()
	position.y = 0
	picture.position.y = (
		.79
		if horse
		else 0. if in_city else clampf(minf(-position.z - 11., position.z + 21.) * .18, 0, .088)
	)
	elapsed += dt
	var moved := position.distance_to(old)
	travel += moved
	pace += moved
	if pace > 1000:
		pace = fmod(pace, TAU)
	if slot == 0 and pace > .94:
		pace = 0
		sound.emit("board" if picture.position.y > 0 else "step")
	if subjective:
		elapsed = 0.
		travel = 0.
		return
	if distant and distant.visible:
		distant.position.y = picture.position.y + .017 * absf(sin(pace * 3.1))
		elapsed = 0.
		travel = 0.
		return
	if horse:
		horse.ride(dt, moved, hp)
	if (
		elapsed
		>= (
			(.135 if dist > 15 else (.066 if dist > 9 else (.033 if dist > 4 else 0.)))
			* animation_rate
		)
	):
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
	archetype = "rider"
	get_child(0).shape.radius = .684
	in_city = true
	if distant:
		distant.hide()
