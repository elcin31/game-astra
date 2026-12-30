extends SceneTree
# Skin a vertex on the CPU using the actual Godot bind and pose transforms.
# Compare the sleeve rim's travel relative to the fixed shoulder, not the
# actor's full forward translation. Include empty hands and civilian sleeves.
const Unit = preload("res://characters/unit.gd")
var errors := 0


func _initialize():
	run.call_deferred()


func sample(u, version):
	var rig = u.skeleton
	var arr = rig.avatar.mesh.surface_get_arrays(0)
	var vertices = arr[Mesh.ARRAY_VERTEX]
	var bones = arr[Mesh.ARRAY_BONES]
	var weights = arr[Mesh.ARRAY_WEIGHTS]
	var skin = rig.avatar.skin
	var indexes = []
	var elbow = []
	var attachment = 0
	var weighted = 0
	for i in range(vertices.size()):
		var bone = bones[4 * i]
		var name = String(rig.get_bone_name(bone)).left(-1)
		var point = skin.get_bind_pose(bone) * vertices[i]
		var mixed = weights[i * 4 + 1] > .0001
		if name == "Arm" and point.y > -.041:
			indexes.append(i)
			if mixed and bones[4 * i + 1] == rig.get_bone_parent(bone):
				weighted += 1
		elif name in ["Hand", "Shin"] and mixed:
			elbow.append(i)
		elif name in ["Foot", "Grip"]:
			attachment += 1
			if mixed:
				errors += 1
	var peak = 0.
	var poses = 0
	for gesture in ["rest", "salute", "address", "work", "take"]:
		u.activity = gesture
		for j in range(30):
			u.motion.animate(u, 1. / 30., 0.)
			if j % 3 != 0:
				continue
			poses += 1
			var palette = []
			for b in range(rig.get_bone_count()):
				palette.append(rig.get_bone_global_pose(b) * skin.get_bind_pose(b))
			for idx in indexes:
				var b = bones[4 * idx]
				var v = vertices[idx]
				var deformed = (
					(palette[b] * v) * weights[4 * idx]
					+ (palette[bones[4 * idx + 1]] * v) * weights[4 * idx + 1]
				)
				var travel = deformed.distance_to(palette[rig.get_bone_parent(b)] * v)
				peak = maxf(peak, travel)
				if not is_finite(travel):
					errors += 1
	if indexes.is_empty() or attachment == 0 or elbow.is_empty() or peak < .001:
		errors += 1
	if version != "0.9.8" and (weighted != indexes.size() or peak > .064):
		errors += 1
	print(
		"SLEEVE ",
		JSON.stringify(
			{
				"body": u.outfit.role,
				"version": version,
				"cap": indexes.size(),
				"blended": weighted,
				"rigid": attachment,
				"other_mixed": elbow.size(),
				"poses": poses,
				"max_cm": peak * 100.
			}
		)
	)


func run():
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/cloth.gdshader")
	for kind in Unit.MODELS:
		var actor = Unit.new()
		root.add_child(actor)
		actor.setup(kind, Vector3.ZERO, mat, 0)
		sample(actor, ProjectSettings.get_setting("application/config/version"))
		actor.free()
	print("SLEEVES FAILED ", errors)
	quit(int(errors > 0))
