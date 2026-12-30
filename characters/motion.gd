extends RefCounted
# Signed distance drives the gait. Bake the two-link ankle trajectory once for the cast.
static var library: AnimationLibrary
var rig: Node3D
var blend := AnimationTree.new()
var hips: Node3D
var body: Node3D
var arm: Node3D
var hand: Node3D
var shield: Node3D
var left: Node3D
var head: Node3D
var cape: Node3D
var legs: Array = []
var timer := 0.
var pace := 0.
var fall := 0.
var phase := 0.
var lean := 0.
var last_speed := 0.
var last_yaw := 0.
var turn := 0.
var guard := 0.
var crouch := 0.
var bend := 0.
var effort_weight := 0.
var ready_weight := 0.
var flinch := 0.
var stride := Vector3.FORWARD
var handover := 0.
var plant_yaw := [0., 0.]
var footprint := [Vector3.INF, Vector3.INF]
var thigh_length := 0.
var shin_length := 0.
var thigh_pitch := 0.
var shin_pitch := 0.
var grip: Node3D
var carried: MeshInstance3D
var offhand: Node3D


func carry_case(unit, box: MeshInstance3D):
	carried = box
	if carried:
		offhand = left.get_node("GripL")
		unit.draw_weapon(false)
		unit.outfit.blade.hide()
		unit.outfit.sheath.show()
		unit.outfit.guard.hide()
		align_case()
	else:
		unit.outfit.guard.show()


func align_case():
	# Both pulls are 0.434 m from centre before scaling. The elbows share a
	# small compensating rotation under load while the torso follows the gait.
	var lift := .025 * pace * cos(phase * TAU * 2.)
	arm.rotation = Vector3(.34 + lift, 0, 0)
	shield.rotation = arm.rotation
	hand.rotation = Vector3(-.2 - lift, 0, 0)
	left.rotation = hand.rotation
	grip.quaternion = Quaternion.IDENTITY
	offhand.quaternion = Quaternion.IDENTITY
	carried.position = body.to_local((grip.global_position + offhand.global_position) * .5)
	carried.position.y -= .19 * carried.scale.y


func clip(step: float, plant: float, lift: float) -> Animation:
	var anim := Animation.new()
	anim.length = 1.
	anim.loop_mode = Animation.LOOP_LINEAR
	for suffix in ["L", "R"]:
		var path := "Body"
		for bone in ["Thigh", "Shin", "Foot"]:
			path += "/" + bone + suffix
			var track := anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(track, NodePath(path))
			for j in range(49):
				var t := j / 48.
				var a := fmod(t + (.5 if suffix == "R" else 0.), 1.)
				var flight := clampf((a - plant) / (1. - plant), 0., 1.)
				var f := (
					step * (plant * .5 - a)
					if a < plant
					else step * plant * (smoothstep(0, 1, flight) - .5)
				)
				var h := (
					.755 - minf(1, step) * (.062 + .019 * cos(4 * PI * t)) - lift * sin(PI * flight)
				)
				var knee := acos(clampf(sqrt(f * f + h * h) / .756, 0, 1))
				var angle := atan2(f, h) + knee
				if bone == "Shin":
					angle = -2. * knee
				if bone == "Foot":
					angle = knee - atan2(f, h) - .27 * sin(flight * TAU)
				anim.rotation_track_insert_key(track, t, Quaternion(Vector3.RIGHT, angle))
	return anim


func setup(model: Node3D):
	rig = model
	hips = rig.get_node("Body")
	body = hips.get_node("Torso")
	arm = body.get_node("ArmR")
	hand = arm.get_node("HandR")
	shield = body.get_node("ArmL")
	left = shield.get_node("HandL")
	head = body.get_node("Head")
	grip = hand.get_node_or_null("GripR")
	cape = body.get_node_or_null("Cloak")
	for suffix in ["L", "R"]:
		var upper = hips.get_node("Thigh" + suffix)
		legs.append([upper, upper.get_child(0), upper.get_child(0).get_child(0)])
	# Rest offsets include the sculpted forward bend at the knee.
	var upper_offset: Vector3 = legs[0][1].position
	var lower_offset: Vector3 = legs[0][2].position
	thigh_length = upper_offset.length()
	shin_length = lower_offset.length()
	thigh_pitch = atan2(-upper_offset.z, -upper_offset.y)
	shin_pitch = atan2(-lower_offset.z, -lower_offset.y)
	if not library:
		library = AnimationLibrary.new()
		library.add_animation("idle", clip(0, .6, 0))
		library.add_animation("walk", clip(1.19, .56, .11))
		library.add_animation("run", clip(2.18, .34, .29))
	var player := AnimationPlayer.new()
	rig.add_child(player)
	player.add_animation_library("", library)
	var space := AnimationNodeBlendSpace1D.new()
	# Keep inactive gait clips aligned to the same contact phase during acceleration.
	space.sync = true
	space.min_space = 0
	space.max_space = 2
	for i in range(3):
		var node := AnimationNodeAnimation.new()
		node.animation = [&"idle", &"walk", &"run"][i]
		space.add_blend_point(node, float(i), -1, node.animation)
	blend.tree_root = space
	rig.add_child(blend)
	blend.anim_player = blend.get_path_to(player)
	blend.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	blend.active = true
	# The initial seek consumes the first advance. Prime it before measuring travel.
	blend.advance(0.)


func gait(unit, dt: float, dist: float):
	var speed := dist / maxf(dt, .001)
	var accel := clampf((speed - last_speed) * .08 / dt, -1, 1)
	last_speed = speed
	var ang := wrapf(unit.rotation.y - last_yaw, -PI, PI)
	if timer <= dt:
		ang = 0
	last_yaw = unit.rotation.y
	turn = lerpf(turn, clampf(ang / dt, -4, 4) * .25, 1 - exp(-10 * dt))
	lean = lerpf(lean, accel, 1 - exp(-7 * dt))
	var effort := clampf(speed / 1.53, 0., 1.) + smoothstep(1.53, 4.32, speed)
	pace = lerpf(pace, maxf(effort, absf(turn) * .48), 1 - exp(-18 * dt))
	var advance := (
		(dist + absf(ang) * .14) / maxf(.67, 1.19 * minf(1, pace) + .99 * maxf(0, pace - 1))
	)
	advance += .0000001
	phase = fmod(phase + TAU * advance, TAU)
	blend.set("parameters/blend_position", pace)
	blend.advance(advance)
	if speed > .06:
		stride = stride.lerp(unit.basis.inverse() * unit.velocity.normalized(), 1 - exp(-16 * dt))
	var amount := minf(1, pace)
	var wave := cos(phase) * amount
	effort_weight = lerpf(effort_weight, float(unit.activity == "kneel"), 1. - exp(-10. * dt))
	crouch = lerpf(crouch, float(unit.activity == "sit") + .66 * effort_weight, 1 - exp(-9 * dt))
	hips.position = Vector3(
		-.024 * wave,
		1. - amount * (.062 + .019 * cos(phase * 2)) - .358 * crouch - .045 * guard,
		.025 * crouch
	)
	hips.rotation = Vector3(0, -.076 * wave, .023 * sin(phase) * amount)
	for i in range(2):
		var chain = legs[i]
		var leg: Node3D = chain[0]
		var knee: Node3D = chain[1]
		var foot: Node3D = chain[2]
		var flex := leg.rotation.x + knee.rotation.x * .5
		leg.rotation.x = lerpf(leg.rotation.x + flex * (-stride.z - 1.), 1.56, crouch)
		leg.rotation.z = flex * stride.x + (.065 + guard * .14) * (-1 if i == 0 else 1)
		knee.rotation.x = lerpf(knee.rotation.x, -1.56, crouch)
		foot.rotation.z = -leg.rotation.z
		foot.rotation.x -= flex * (-stride.z - 1.) * (1 - crouch)
		if guard > .01:
			leg.rotation.x += guard * (.47 if i == 0 else .13)
			knee.rotation.x -= guard * .61
			foot.rotation.x += guard * (.14 if i == 0 else .48)
		if unit.horse:
			leg.rotation = Vector3(.78, 0, -.8 if i == 0 else .8)
			knee.rotation.x = -.97
			foot.rotation.x = .19


# Two-link stance solve in hip space. Only the player uses this on regular
# strides. On takeoff blend back into the authored swing over a short arc.
func plant_feet(unit):
	if (
		pace < .36
		or absf(turn) > .94
		or absf(lean) > .44
		or unit.horse
		or crouch > .01
		or guard > .02
		or unit.evade > 0.
		or unit.action_time > 0.
		or unit.activity == "take"
		or absf(rig.position.y) > .089
	):
		footprint[0] = Vector3.INF
		footprint[1] = Vector3.INF
		return
	var support := lerpf(.56, .34, maxf(0., pace - 1.))
	# Compress the pelvis at running contact so the knee has room to flex
	# before the centre of mass passes the planted foot.
	var contact_time := fmod(phase / TAU, .5)
	var transfer := minf(contact_time, .5 - contact_time)
	var sink := 1. - smoothstep(.0, .12, minf(transfer, absf(contact_time - support)))
	hips.position.y -= .035 * sink * smoothstep(1.48, 1.98, pace)
	for i in range(2):
		var t := fmod(phase / TAU + i * .5, 1.)
		if t > support + .08:
			footprint[i] = Vector3.INF
			continue
		var leg: Node3D = legs[i][0]
		var knee: Node3D = legs[i][1]
		var foot: Node3D = legs[i][2]
		var offset := foot.global_position
		var anchor: Vector3 = footprint[i]
		if not anchor.is_finite() or offset.distance_squared_to(anchor) > .08:
			anchor = offset
			footprint[i] = anchor
			# Put the foot partway into a curve at touchdown. Hold the
			# orientation of the sole, not just its ankle, during support.
			plant_yaw[i] = unit.rotation.y + turn * lerpf(.55, .28, maxf(0., pace - 1.))
		# Only horizontal contact is locked. The bridge has a raised deck
		# and the visual root already supplies its continuous elevation.
		anchor.y = rig.global_position.y + .085 * rig.scale.y
		var local := hips.to_local(anchor) - leg.position
		var distance := clampf(local.length(), .3, thigh_length + shin_length - .0003)
		var lateral := atan2(local.x, -local.y)
		var pitch := atan2(-local.z, Vector2(local.x, local.y).length())
		var opening := acos(
			clampf(
				(
					(thigh_length * thigh_length + distance * distance - shin_length * shin_length)
					/ (2. * thigh_length * distance)
				),
				-1.,
				1.
			)
		)
		var fold := acos(
			clampf(
				(
					(distance * distance - thigh_length * thigh_length - shin_length * shin_length)
					/ (2. * thigh_length * shin_length)
				),
				-1.,
				1.
			)
		)
		var thigh := (
			Basis(Vector3.BACK, lateral) * Basis(Vector3.RIGHT, pitch + opening - thigh_pitch)
		)
		var calf := Basis(Vector3.RIGHT, -fold + thigh_pitch - shin_pitch)
		var yaw_error = wrapf(plant_yaw[i] - unit.rotation.y, -PI, PI)
		var heading := Basis(Vector3.UP, clampf(yaw_error, -.54, .54))
		var sole := (hips.basis * thigh * calf).transposed() * heading
		# Use the foot contact on curved walks too. A sharp combat pivot
		# releases it progressively rather than snapping to the raw clip.
		var weight := (1. - smoothstep(support, support + .08, t)) * smoothstep(.36, .66, pace)
		weight *= 1. - smoothstep(.68, .94, absf(turn))
		leg.basis = leg.basis.slerp(thigh, weight)
		knee.basis = knee.basis.slerp(calf, weight)
		foot.basis = foot.basis.slerp(sole, weight)


func animate(unit, dt: float, dist: float):
	timer += dt
	var k := 1. - exp(-19 * dt)
	guard = lerpf(guard, float(unit.block), k)
	if unit.hp <= 0:
		fall = minf(fall + dt * 1.94, 1)
		var a := smoothstep(0, 1, fall)
		var side := 1 if unit.slot % 2 else -1
		hips.rotation = Vector3(a * (1.55 if unit.slot % 3 else -1.5), 0, a * .17 * side)
		hips.position = Vector3(side * .07 * a, lerpf(1, .17, a), .46 * a * signf(hips.rotation.x))
		body.rotation = body.rotation.lerp(Vector3.ZERO, k)
		unit.skeleton.sync()
		return
	gait(unit, dt, dist)
	if unit.slot == 0:
		plant_feet(unit)
	var wave := cos(phase) * pace * .52
	var breathing := sin(timer * 2.85)
	ready_weight = lerpf(
		ready_weight, float(unit.combat_ready or unit.cooldown > 0), 1. - exp(-11. * dt)
	)
	var battle := ready_weight
	flinch = lerpf(flinch, unit.stun, 1. - exp(-23. * dt))
	var slope := smoothstep(0, .095, rig.position.y) if not unit.horse else 0.
	body.position.y = .055 + .005 * breathing
	body.rotation = Vector3(
		-pace * .059 - lean * .105 - .065 * battle + flinch * .45 - slope * .021,
		.205 * wave + .06 * sin(timer * .85) - guard * .22,
		.114 * turn + .032 * wave
	)
	var glance := clampf(unit.look_angle, -.79, .79)
	head.rotation = head.rotation.lerp(
		Vector3(
			.026 * breathing - body.rotation.x * .49,
			glance - .44 * body.rotation.y + .125 * sin(timer * 1.57),
			-.46 * body.rotation.z
		),
		k
	)
	var swing_angle := wave * .54
	var a := Vector3(-.12 - swing_angle + .13 * battle, 0, .135 + .035 * breathing)
	var e := Vector3(-.36 + .14 * breathing + .33 * battle, 0, 0)
	var b := Vector3(.07 + swing_angle * .63, 0, -.12)
	var l := Vector3(-.13, 0, 0)
	if unit.outfit.civil:
		a.x = -swing_angle
		b.x = swing_angle
		e.x = .21 + .08 * breathing
		l.x = .15
	body.rotation.x -= .37 * effort_weight
	head.rotation.x += k * .12 * effort_weight
	match unit.activity:
		"scribe":
			# Forearm cradles a wax tablet. The stylus advances then returns
			# for a new line. The head follows the tip at a slower cadence.
			var line = fmod(timer * .72, 1.)
			var stroke = smoothstep(.02, .87, line) - smoothstep(.87, 1., line)
			a = Vector3(.55 + .07 * sin(timer * 16.), .44 - .41 * stroke, .14)
			e = Vector3(.72 + .08 * sin(timer * 9.), .27, -.38)
			b = Vector3(.48, -.21, -.13)
			l = Vector3(1., -.26, .21)
			body.rotation.x -= .12
			head.rotation.x -= .28 * k
			head.rotation.y += (.12 - .24 * stroke) * k
		"oath":
			a = Vector3(1.09 + .04 * breathing, -.25, .48)
			e = Vector3(1.26, -.17, -.22)
			l.x = .55
			head.rotation.x += .076 * k
		"point":
			var indicate := .5 - .5 * cos(timer * 2.32)
			a = Vector3(1.14 + .3 * indicate, -.22, .26)
			e.x = .17 - .11 * indicate
			b.x = .36
			l.x = .28
			body.rotation.y -= .26 * indicate
			head.rotation.y -= .19 * k
		"address":
			var phrase = .5 - .5 * cos(timer * 3.1)
			a = Vector3(.32 + .45 * phrase, .12 - .46 * phrase, .25 + .29 * phrase)
			e = Vector3(.64 + .32 * sin(timer * 4.), .12, -.14)
			b.x = .21 + .18 * phrase
			l.x = .64 - .22 * phrase
			body.rotation.y += .14 * sin(timer * 1.7)
			head.rotation.x += k * .07 * sin(timer * 3.3)
		"listen":
			e.x = .89
			a.x = .24
			head.rotation.x += k * .07 * sin(timer * 3.) * maxf(0., cos(timer * .91))
		"kneel":
			a.x = .83 + .25 * sin(timer * 6.)
			e.x = .25
			b.x = .81
		"wind":
			a.x = .66 + .28 * cos(timer * 6.)
			e.x = .38 + .38 * sin(timer * 6.)
			b.x = .65 - .28 * cos(timer * 6.)
			l.x = .32 - .35 * sin(timer * 6.)
			body.rotation.y += .18 * sin(timer * 6.)
		"mill":
			body.rotation.x -= .37
			head.rotation.x -= k * .19
			b.x = .55
			l.x = .31
		"work":
			var stroke = .5 - .5 * cos(timer * 4.6)
			a = Vector3(.34 + .68 * stroke, .08, .17)
			e.x = .89 - .63 * stroke
			b.x = .66
			l.x = .67
			body.rotation.x -= .21 + .18 * stroke
			head.rotation.x -= k * .27
		"trade":
			var offer = smoothstep(-.4, .7, sin(timer * 2.35))
			a = Vector3(.14 + .8 * offer, .26, .24)
			e.x = 1.1 - .85 * offer
			b.x = .44
			l.x = .79
			head.rotation.y += k * .16 * (1. - offer)
		"talk":
			a.x = .22 + .29 * sin(timer * 3.1)
			e.x = (.92 if unit.outfit.civil else -.19) + .21 * breathing
			body.rotation.y += .14 * sin(timer * 2)
		"carry":
			a.x = .56
			b.x = .56
			e.x = .9
			l.x = .9
		"salute":
			a = Vector3(.48, .86, .27)
			e = Vector3(.27, .44, .0)
		"take":
			body.rotation.x -= .87
			a.x = 1.18
			hips.position.y -= .14
		"sit", "rest":
			a.x = .18
			body.rotation.x -= .17
	if handover > 0.:
		var elapsed := 1. - handover
		var reach := smoothstep(.03, .4, elapsed) * (1. - smoothstep(.58, .93, elapsed))
		var nod := smoothstep(.4, .62, elapsed) * (1. - smoothstep(.62, .94, elapsed))
		head.rotation.x -= k * nod * .24
		body.rotation.x -= reach * .14
		body.rotation.y += reach * .22
		if unit.outfit.civil:
			a = a.lerp(Vector3(1.05, .13, .12), reach)
			e = e.lerp(Vector3(.5, .04, 0), reach)
			b = b.lerp(Vector3(.27, -.23, -.09), reach)
			l = l.lerp(Vector3(1.04, -.12, .09), reach)
		else:
			# Armed armourers dip their head rather than thrusting a blade.
			head.rotation.x -= k * reach * .13
		handover = maxf(0., handover - dt)
	if unit.draw_time > 0:
		a.y = sin(unit.draw_time * PI / .44) * .98
		e.x = -.89
	var brace: float = guard + unit.recoil * .73
	b = b.lerp(Vector3(.72, .04, -.04), guard)
	l = l.lerp(Vector3(-.59, -.54, -.27), guard)
	b.x -= unit.recoil * .88
	body.rotation.z += unit.impact_side * flinch * .5
	hips.position.z += unit.recoil * .12
	if unit.evade > 0:
		hips.position.y -= .13 * sin(PI * unit.evade / .32)
		var pressure := sin(PI * unit.evade / .32)
		body.rotation.z -= unit.basis.x.dot(unit.direction) * .26 * pressure
		body.rotation.x += unit.basis.z.dot(unit.direction) * .21 * pressure
		b.x += .54 * pressure
		a.z += .48 * pressure
	var align := 0.
	var wind := 0.
	if unit.action_time > 0:
		var t: float = unit.action_duration - unit.action_time
		var point: float = unit.contact
		var load := smoothstep(0, point * .62, t) * (1 - smoothstep(point * .62, point, t))
		var follow := (
			smoothstep(point * .56, point, t)
			* (1 - smoothstep(point + .08, unit.action_duration, t))
		)
		var side := 1. if unit.move_id != "left" else -1.
		var strength := 1. if unit.move_id in ["heavy", "vertical"] else .67
		var blade_attack: bool = unit.move_id not in ["bow", "bash", "throw"]
		if blade_attack:
			align = follow
			wind = load
		var check_step = sin(PI * clampf(t / unit.action_duration, 0., 1.)) * (1. - minf(1., pace))
		hips.position.x += side * .055 * check_step
		hips.rotation.y -= side * .115 * follow * strength
		body.rotation.z -= side * .073 * follow
		head.rotation.y += k * side * .18 * follow
		legs[0][1].rotation.x -= .115 * check_step
		legs[0][2].rotation.x += .115 * check_step
		if blade_attack:
			# Advance the weapon shoulder. The lead foot remains under the body.
			body.rotation.y += (-side * load * .55 + follow * .56) * strength
			body.rotation.z -= load * .08
		else:
			body.rotation.y += side * (load * .57 - follow * .78) * strength
		body.rotation.x += strength * (load * .22 - follow * .41)
		hips.position.z += strength * (.08 * load - .154 * follow)
		hips.position.y -= .053 * (load + follow)
		legs[0][0].rotation.x += .22 * follow * (1. - minf(pace, 1.))
		legs[1][0].rotation.x -= .2 * follow * (1. - minf(pace, 1.))
		match unit.move_id:
			"bow":
				b.x = 1.25
				l.x = -1.05
				a.z = load * 1.45
				e.x = .82 * load
			"charge":
				body.rotation.x -= .24 * follow
				body.rotation.y += .14 * follow
				a.x += .36 * load + 2.12 * follow
				a.z += .42 * load
				e.x -= 1.22 * follow
				b.x += .36
			"bash":
				b.x += .17 * load + .93 * follow
				l.x -= .72 * follow
				l.y -= .72 * follow
				body.rotation.y += follow * .98
			"throw", "heavy", "vertical":
				a.x += 1.67 * load + 1.64 * follow
				e.x += 1.03 * load - 1.11 * follow
				a.z += .56 * load
			"thrust", "riposte", "quick":
				a.x += -.31 * load + 1.95 * follow
				e.x += .35 * load - 1.08 * follow
				body.rotation.y += .14 * follow
			_:
				a.x += .29 * load + 1.47 * follow
				a.z += .86 * load + .22 * follow
				a.y += side * (-.82 * load + .31 * follow)
				e.x -= .73 * follow
				e.z += side * (.79 * load - .47 * follow)
	# Recover into the current gait. Preserve enough responsiveness to reach
	# the contact pose on quick attacks even on a 30 Hz display.
	k = lerpf(k, 1. - exp(-45. * dt), align)
	arm.rotation = arm.rotation.lerp(a, k)
	hand.rotation = hand.rotation.lerp(e, k)
	shield.rotation = shield.rotation.lerp(b, k)
	left.rotation = left.rotation.lerp(l, k)
	if carried:
		align_case()
	elif grip:
		# The hand carries the weapon. Never rotate the steel through the fingers.
		var pole: bool = unit.outfit.kit[6] == 2
		var rest := Quaternion(Vector3.RIGHT, -.94 if pole else -.74 * wind)
		if align > 0. or pole:
			var local := rig.to_local(grip.global_position)
			var aim := Vector3(.055, .98, -2.16 if pole else -1.6)
			if pole and align < 1.:
				aim = Vector3(.49, 1.64, -2.2).lerp(aim, align)
			var direction := hand.global_basis.inverse() * rig.global_basis * (aim - local)
			var strike := Quaternion(Vector3.UP, direction.normalized())
			rest = rest.slerp(strike, 1. if pole else align)
		grip.quaternion = grip.quaternion.slerp(rest, lerpf(k, 1., align))
	if cape:
		cape.rotation.x = -.12 - .25 * pace + .045 * sin(timer * 4.8) - brace * .04
	unit.skeleton.sync()


# Palm centre in the unarmed baker/delegate meshes (sculpt.py). Solve in
# torso space so body proportions, root yaw and nonuniform scale stay valid.
const PALM = Vector3(0., -.249, -.039)


func reach_prop(unit, point: Vector3, weight: float):
	if grip or weight <= 0.:
		return
	var delta := body.to_local(point) - arm.position
	var upper := hand.position.length()
	var lower := PALM.length()
	var span := clampf(delta.length(), absf(upper - lower) + .001, upper + lower - .001)
	var axis := delta.normalized()
	var along := (span * span + upper * upper - lower * lower) / (2. * span)
	var outward := Vector3(signf(arm.position.x), -1., .52).slide(axis).normalized()
	var elbow := axis * along + outward * sqrt(maxf(0., upper * upper - along * along))
	var shoulder := Quaternion(hand.position.normalized(), elbow.normalized())
	var wrist := Quaternion(
		PALM.normalized(), shoulder.inverse() * (axis * span - elbow).normalized()
	)
	arm.quaternion = arm.quaternion.slerp(shoulder, weight)
	hand.quaternion = hand.quaternion.slerp(wrist, weight)
	unit.skeleton.sync()
