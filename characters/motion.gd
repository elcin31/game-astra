extends RefCounted
# Locomotion clips are shared by all four articulated GLBs.
static var library: AnimationLibrary
var rig: Node3D
var blend := AnimationTree.new()
var hips: Node3D
var body: Node3D
var arm: Node3D
var hand: Node3D
var shield: Node3D
var cape: Node3D
var timer := 0.0
var pace := 0.0
var fall := 0.0
var phase := 0.0


func clip(amount: float) -> Animation:
	var anim := Animation.new()
	anim.length = 1.0
	anim.loop_mode = Animation.LOOP_LINEAR
	for suffix in ["L", "R"]:
		var angle := 0.0 if suffix == "L" else PI
		for bone in ["Body/Thigh" + suffix, "Body/Thigh" + suffix + "/Shin" + suffix]:
			var track := anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(track, NodePath(bone))
			for j in range(17):
				var t := j / 16.0
				var a := angle + t * TAU
				var rot := amount * (.64 * sin(a) + .21)
				if "Shin" in bone:
					rot = -amount * (.13 + .96 * maxf(0, cos(a)))
				anim.rotation_track_insert_key(track, t, Quaternion(Vector3.RIGHT, rot))
	return anim


func setup(model: Node3D):
	rig = model
	hips=rig.get_node("Body")
	body=hips.get_node("Torso")
	arm = body.get_node("ArmR")
	hand = arm.get_node("HandR")
	shield = body.get_node("ArmL")
	cape = body.get_node_or_null("Cloak")
	if not library:
		library = AnimationLibrary.new()
		library.add_animation("idle", clip(0))
		library.add_animation("stride", clip(1))
	var player := AnimationPlayer.new()
	rig.add_child(player)
	player.add_animation_library("", library)
	var space := AnimationNodeBlendSpace1D.new()
	space.min_space = 0
	space.max_space = 1
	for i in range(2):
		var node := AnimationNodeAnimation.new()
		node.animation = &"idle" if i == 0 else &"stride"
		space.add_blend_point(node, float(i), -1, node.animation)
	blend.tree_root = space
	rig.add_child(blend)
	blend.anim_player = blend.get_path_to(player)
	blend.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	blend.active = true


func animate(unit, dt: float, dist: float):
	timer += dt
	var speed := dist / maxf(dt, .001)
	pace = lerpf(pace, clampf(speed / 3.5, 0, 1), 1 - exp(-14 * dt))
	var advance := dist / maxf(.93, 2.38 * pace)
	phase += TAU * advance
	blend.set("parameters/blend_position", pace)
	blend.advance(advance + .000001)
	var gait := sin(phase) * pace
	hips.position.y = 1.0 + .009 * sin(timer * 3.1) - .047 * pace - .029 * pace * cos(phase * 2)
	body.rotation.y = .07 * gait
	body.rotation.x = -.105 * pace
	var thrust: float = unit.swing
	var guard := 1.0 if unit.block else 0.0
	var factor := 1.0 - exp(-21 * dt)
	arm.rotation.x = lerpf(arm.rotation.x, -.14 - .35 * gait + thrust * .39, factor)
	arm.rotation.z = .21 + thrust * .47
	hand.rotation.x = lerpf(hand.rotation.x, -.19 - .24 * gait - thrust * 1.73, factor)
	shield.rotation.x = lerpf(shield.rotation.x, .16 * gait + .1 + guard * .48, factor)
	shield.rotation.z = guard * .36
	body.rotation.y -= thrust * .58
	body.rotation.x += clampf(unit.stun * .95, 0, .32)
	if unit.evade > 0:
		hips.position.y -= .14
	if cape:
		cape.rotation.x = -.07 - .52 * pace + .045 * sin(timer * 4.8)
	if unit.hp <= 0:
		fall = minf(fall + dt * 1.9, 1)
		body.rotation.x = fall * 1.51
		hips.position.y = lerpf(1, .21, fall)
		hips.position.z = .53 * fall
