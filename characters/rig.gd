extends Skeleton3D
# Combine the fixed armour and limbs of each reusable body. Vertices are
# authored in joint space, so bind transforms in this skin are identity.
static var skins: Dictionary = {}
var joints: Array[Node3D] = []
var avatar := MeshInstance3D.new()


func assemble(model: Node3D, parts: Array[Node], material: Material, kind: String):
	var joint_for: Dictionary = {}
	var source: Array = []
	for part in parts:
		if part.name == "Cloak":
			continue
		var idx := joints.size()
		add_bone(part.name)
		if joint_for.has(part.get_parent()):
			set_bone_parent(idx, joint_for[part.get_parent()])
		joint_for[part] = idx
		joints.append(part)
		set_bone_rest(idx, part.transform)
		source.append(part.mesh)
		part.mesh = null
	if not skins.has(kind):
		skins[kind] = bake(source)
	model.add_child(self)
	avatar.mesh = skins[kind]
	avatar.material_override = material
	avatar.custom_aabb = AABB(Vector3(-1.35, -.3, -1.45), Vector3(2.7, 2.7, 2.9))
	var skin := Skin.new()
	for i in range(joints.size()):
		skin.add_bind(i, Transform3D.IDENTITY)
	avatar.skin = skin
	add_child(avatar)
	avatar.skeleton = NodePath("..")
	sync()


func bake(source: Array) -> ArrayMesh:
	var surface := SurfaceTool.new()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in range(source.size()):
		var mesh: ArrayMesh = source[i]
		var count := mesh.surface_get_array_len(0)
		var start := bones.size()
		bones.resize(start + 4 * count)
		weights.resize(bones.size())
		for j in range(start, bones.size(), 4):
			bones[j] = i
			weights[j] = 1.
		surface.append_from(mesh, 0, Transform3D.IDENTITY)
	var arrays = surface.commit_to_arrays()
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var combined := ArrayMesh.new()
	combined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return combined


func sync():
	for i in range(joints.size()):
		set_bone_pose(i, joints[i].transform)
