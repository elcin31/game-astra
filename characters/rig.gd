extends Skeleton3D
# Combine the fixed armour and limbs of each reusable body. Work in a common
# rest space so the seams of adjoining limbs can share influences.
static var skins: Dictionary = {}
static var bindings: Dictionary = {}
var joints: Array[Node3D] = []
var avatar := MeshInstance3D.new()


func assemble(model: Node3D, parts: Array[Node], material: Material, kind: String):
	var joint_for: Dictionary = {}
	var source: Array = []
	var rest: Array[Transform3D] = []
	for part in parts:
		if part.name == "Cloak":
			continue
		var idx := joints.size()
		add_bone(part.name)
		if joint_for.has(part.get_parent()):
			set_bone_parent(idx, joint_for[part.get_parent()])
		var parent := get_bone_parent(idx)
		rest.append(part.transform if parent < 0 else rest[parent] * part.transform)
		joint_for[part] = idx
		joints.append(part)
		set_bone_rest(idx, part.transform)
		source.append(part.mesh)
		part.mesh = null
	if not skins.has(kind):
		skins[kind] = bake(source, rest)
	model.add_child(self)
	avatar.mesh = skins[kind]
	avatar.material_override = material
	avatar.custom_aabb = AABB(Vector3(-1.35, -.3, -1.45), Vector3(2.7, 2.7, 2.9))
	# The bind poses belong to the immutable baked mesh. Poses at runtime
	# remain local to each Skeleton3D, even when two soldiers share a skin.
	if not bindings.has(kind):
		var skin := Skin.new()
		for i in range(joints.size()):
			skin.add_bind(i, rest[i].affine_inverse())
		bindings[kind] = skin
	avatar.skin = bindings[kind]
	add_child(avatar)
	avatar.skeleton = NodePath("..")
	sync()


func bake(source: Array, rest: Array[Transform3D]) -> ArrayMesh:
	var surface := SurfaceTool.new()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in range(source.size()):
		var mesh: ArrayMesh = source[i]
		var count := mesh.surface_get_array_len(0)
		var start := bones.size()
		bones.resize(start + 4 * count)
		weights.resize(bones.size())
		var peer := -1
		var pivot := Vector3.ZERO
		var label := String(get_bone_name(i)).left(-1)
		# Blend the shoulder cap, elbow and knee rings. Sword grip, wrist
		# guards, boots, armour and carried items retain a rigid transform.
		if label in ["Shin", "Hand"]:
			peer = get_bone_parent(i)
			pivot = rest[i].origin
		elif label in ["Thigh", "Arm"]:
			peer = get_bone_children(i)[0]
			pivot = rest[peer].origin
		var verts: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var knee := label in ["Thigh", "Shin"]
		var shoulder := get_bone_parent(i) if label == "Arm" else -1
		for n in range(count):
			var j := start + n * 4
			bones[j] = i
			weights[j] = 1.
			# The sleeve's top ring rests below the fixed pauldron. It must
			# follow the torso when the weapon arm rotates under the plate.
			if shoulder >= 0 and verts[n].y > -.115:
				var sleeve := .72 * smoothstep(-.115, -.012, verts[n].y)
				bones[j + 1] = shoulder
				weights[j + 1] = sleeve
				weights[j] -= sleeve
				continue
			if peer < 0:
				continue
			var radius := (rest[i] * verts[n]).distance_to(pivot)
			var influence := (
				.5 * (1. - smoothstep(.079 if knee else .067, .126 if knee else .096, radius))
			)
			if influence > 0.:
				bones[j + 1] = peer
				weights[j] -= influence
				weights[j + 1] = influence
		surface.append_from(mesh, 0, rest[i])
	var arrays = surface.commit_to_arrays()
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var combined := ArrayMesh.new()
	combined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return combined


func sync():
	for i in range(joints.size()):
		set_bone_pose(i, joints[i].transform)
