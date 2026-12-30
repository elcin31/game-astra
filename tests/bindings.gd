extends SceneTree
# Seven reusable game bodies. Only immutable mesh and bind data may be shared.
# The same external driver runs on both 0.9.7 and 0.9.8.
const Unit = preload("res://characters/unit.gd")
var errors := 0


func _initialize():
	run.call_deferred()


func expect(condition: bool, label: String):
	if not condition:
		printerr("FAIL: ", label)
		errors += 1


func sample(body):
	var rig = body.skeleton
	var mesh = rig.avatar.mesh
	var skin = rig.avatar.skin
	var data: Array = mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var links: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
	var count: int = rig.get_bone_count()
	expect(count > 0 and skin.get_bind_count() == count, "pose count")
	for i in range(count):
		var bone: int = skin.get_bind_bone(i)
		expect(bone == i, "bind index")
		var rest: Transform3D = rig.get_bone_global_rest(i) * skin.get_bind_pose(i)
		expect(rest.is_equal_approx(Transform3D.IDENTITY), "inverse bind pose")
	expect(pos.size() * 4 == weights.size() and weights.size() == links.size(), "influence size")
	var blended := 0
	var deviation := 0.
	for i in range(pos.size()):
		var total := 0.
		var valid := pos[i].is_finite()
		for j in range(4):
			var k := 4 * i + j
			valid = valid and weights[k] >= 0. and links[k] >= 0 and links[k] < count
			total += weights[k]
		if weights[4 * i + 1] > 0.:
			blended += 1
		deviation = maxf(deviation, absf(total - 1.))
		expect(valid and absf(total - 1.) < .00004, "valid weighted vertex")
	expect(blended > 0, "blended joints")
	return [count, pos.size(), blended, mesh.surface_get_array_index_len(0) / 3, deviation]


func run():
	var version = ProjectSettings.get_setting("application/config/version")
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/cloth.gdshader")
	var bindings = {}
	var poses = {}
	var units = []
	for kind in Unit.MODELS:
		for i in range(4):
			var u = Unit.new()
			root.add_child(u)
			u.setup(kind, Vector3(3. * units.size(), 0., 0.), mat, i + 1)
			units.append(u)
			bindings[u.skeleton.avatar.skin] = true
			poses[u.skeleton] = true
		var active = units[-1].skeleton
		var still = units[-2].skeleton
		expect(still.avatar.mesh == active.avatar.mesh, "shared baked mesh")
		var wrist: int = active.find_bone("HandR")
		expect(wrist >= 0, "right hand")
		if wrist < 0:
			continue
		var old = still.get_bone_pose(wrist)
		active.joints[wrist].rotate_x(.3)
		active.sync()
		expect(still.get_bone_pose(wrist).is_equal_approx(old), "neighbor pose unchanged")
		expect(not active.get_bone_pose(wrist).is_equal_approx(old), "independent wrist")
		print("SKIN ", kind, " ", sample(units[-1]))
	expect(poses.size() == 28 and bindings.size() == (28 if version == "0.9.7" else 7), "counts")
	print(
		"BINDINGS ",
		version,
		" skeletons=",
		poses.size(),
		" skins=",
		bindings.size(),
		" FAILED ",
		errors
	)
	for u in units:
		u.queue_free()
	await process_frame
	await process_frame
	quit(int(errors > 0))
