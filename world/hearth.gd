extends Node3D
# All pyres share two baked strips of opaque tongues and one optional smoke quad.
static var shapes := {}
static var haze: QuadMesh
var flame := MeshInstance3D.new()
var smoke := MeshInstance3D.new()


static func tongues(count: int) -> ArrayMesh:
	if shapes.has(count):
		return shapes[count]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(count):
		var angle := i * 2.39996
		var axis := Vector3(cos(angle), 0, sin(angle))
		var core := axis * .174 if i else Vector3.ZERO
		var length := .73 if not i else .45 + .14 * sin(i * 7.9)
		var prev: Array[Vector3] = []
		for j in range(4):
			var h := j / 3.
			var ring: Array[Vector3] = []
			for k in range(6):
				var t := TAU * k / 5.
				var rad: float = [.118, .128, .061, .003][j] * (1.23 if not i else .8)
				ring.append(
					core * (1. - h * .58) + Vector3(rad * cos(t), length * h - .09, rad * sin(t))
				)
				if j and k:
					for idx in [k - 1, k, k + 6, k - 1, k + 6, k + 5]:
						st.set_uv(Vector2(h if idx >= 6 else h - 1. / 3., angle))
						st.add_vertex(ring[idx - 6] if idx >= 6 else prev[idx])
			prev = ring
	st.index()
	var mesh := st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/flame.gdshader")
	mesh.surface_set_material(0, mat)
	shapes[count] = mesh
	return mesh


func _ready():
	if not haze:
		haze = QuadMesh.new()
		haze.size = Vector2(1.04, 1.76)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://world/smoke.gdshader")
		mat.set_shader_parameter("noise_tex", preload("res://art/grain.png"))
		haze.material = mat
	smoke.mesh = haze
	smoke.position.y = 1.28
	smoke.visibility_range_end = 9
	for obj in [flame, smoke]:
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(obj)
	detail(0)


func detail(level: int):
	flame.mesh = tongues(5 if level < 2 else 8)
	flame.visibility_range_end = [14, 20, 29, 39][level]
	smoke.visible = level > 1
