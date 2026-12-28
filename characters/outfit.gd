extends RefCounted
# Module order is also the save format. Never reorder these fields.
const TRAITS = [12, 8, 6, 7, 5, 6, 4, 5, 3, 3]
const OPTIONS = [3, 3, 2, 2, 2, 2, 3, 2, 3]
const HAIR = ["261b18", "50301c", "774728", "a27242", "453e36", "aaa59a"]
const SKIN = ["f5bf9e", "eeb38c", "da986d", "c5875e", "ad6e4a", "85533a"]
const IRIS = ["472919", "97532a", "516440", "66818e", "4c595f"]
const SIZE = [
	Vector3(1, 1, 1), Vector3(.92, 1.025, .94), Vector3(1.11, 1.02, 1.09), Vector3(1.05, .957, 1.06)
]
const DYE = [Color.WHITE, Color("d9b786"), Color("849cc0"), Color("cc877b")]
static var pieces: Dictionary = {}
static var heads: Dictionary = {}
var head: MeshInstance3D
var blade: MeshInstance3D
var guard: MeshInstance3D
var spare: MeshInstance3D
var sheath: MeshInstance3D
var spear: MeshInstance3D
var bow: MeshInstance3D
var civil := false
var torso: Node3D
var shape: Array
var kit: Array
var mat: ShaderMaterial
var role: String


static func part(parent: Node3D, surface: Material, key: String = "") -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	parent.add_child(mesh)
	mesh.material_override = surface
	if key != "":
		mesh.mesh = pieces[key]
	return mesh


func setup(u, kind: String):
	if pieces.is_empty():
		var bank = preload("res://art/fittings.glb").instantiate()
		for item in bank.get_children():
			pieces[item.name] = item.mesh
		bank.free()
		var pilum = preload("res://art/pilum.glb").instantiate()
		pieces["Pilum"] = pilum.get_child(0).mesh
		pilum.free()
	role = kind
	mat = u.surface
	torso = u.picture.get_node("Body/Torso")
	civil = not torso.has_node("ArmR/HandR/GripR")
	head = part(torso, mat)
	head.name = "Head"
	head.position = Vector3(0, .435, 0)
	if not civil:
		var right = torso.get_node("ArmR/HandR/GripR")
		blade = part(right, mat)
		guard = part(torso.get_node("ArmL/HandL/GripL"), mat)
		spare = part(u.picture.get_node("Body"), mat, "Blade2")
		spare.position = Vector3(-.216, .026, .067)
		spare.rotation.x = 2.7
		sheath = part(u.picture.get_node("Body"), mat)
		spear = part(right, mat, "Pilum")
		spear.hide()
	var i: int = u.slot
	var officer: bool = kind in ["tribune", "lucius"]
	var helmet := 0 if civil else (3 if officer else 1 + i % 2)
	var beard := 0 if officer else (i * 5 % 7 if i % 3 else 0)
	var age := 4 if kind == "delegate" else i % 4
	var gear := [
		helmet,
		i % 3,
		i % 2,
		i % 2,
		i % 2,
		int(officer),
		0,
		int(officer),
		2 if u.side < 0 else i % 2
	]
	if not i:
		gear = [helmet, 0, 0, 0, 0, 1, 0, 1, 0]
	apply(
		u,
		[
			(i * 5 + 2) % 12,
			1 + (i * 3) % 7,
			5 if age == 4 else i % 5,
			beard,
			i % 5,
			(i + 2) % 5,
			i % 4,
			age,
			i % 3 if i % 2 else 0,
			0
		],
		gear
	)


func apply(u, f: Array, g: Array, wear := 0):
	shape = f.duplicate()
	kit = g.duplicate()
	u.picture.scale = SIZE[f[6]]
	var modules := ["Face" + str(f[0])]
	if g[0] > 0 and not civil:
		modules.append("Helm" + str(g[0]))
	elif f[1]:
		modules.append("Hair" + str(f[1]))
	if f[3]:
		modules.append("Beard" + str(f[3]))
	if f[7] >= 3:
		modules.append("Lines")
	if f[8]:
		modules.append("Scar" + str(f[8]))
	if f[9]:
		modules.append("Mark" + str(f[9]))
	var key := ".".join(modules)
	if not heads.has(key):
		var st := SurfaceTool.new()
		for name in modules:
			st.append_from(pieces[name], 0, Transform3D.IDENTITY)
		if heads.size() >= 36:
			heads.erase(heads.keys()[0])
		heads[key] = st.commit()
	compact = false
	detailed = null
	head.mesh = heads[key]
	mat.set_shader_parameter("skin", Color(SKIN[f[5]]))
	mat.set_shader_parameter("eyes", Color(IRIS[f[4]]))
	mat.set_shader_parameter(
		"hair", Color(HAIR[f[2]]).lerp(Color("aaa095"), [0., 0., .08, .24, .63][f[7]])
	)
	mat.set_shader_parameter("wear", clampf(wear * .01, 0, 1))
	mat.set_shader_parameter("colors", Vector3(g[1], g[3], g[4]))
	mat.set_shader_parameter("bronze", g[2] == 1)
	if civil:
		mat.set_shader_parameter("dye", DYE[u.slot % 4])
		return
	torso.get_node("Cloak").visible = g[5] > 0
	blade.mesh = pieces["Hasta" if g[6] == 2 else "Blade" + str(g[6])]
	sheath.mesh = blade.mesh
	# Sling long shafts diagonally on the back. A blade hangs from the belt.
	if g[6] == 2:
		sheath.position = Vector3(-.14, -.03, .239)
		sheath.rotation = Vector3(-.115, 0., -.315)
	else:
		sheath.position = Vector3(.22, .03, .046)
		sheath.rotation = Vector3(2.83, 0, 0)
	sheath.visible = false
	spare.visible = g[7] > 0
	guard.mesh = pieces["Shield" + str(g[8])]


var detailed: Mesh
var compact := false


func lod(distance: float):
	var simplify := distance > (6.6 if compact else 8.3)
	if simplify == compact:
		return
	compact = simplify
	if simplify:
		detailed = head.mesh
		head.mesh = pieces["FarHead" + str(0 if civil else mini(kit[0], 2))]
	else:
		head.mesh = detailed
