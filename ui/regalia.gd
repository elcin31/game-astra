extends Control
# A full-length portrait beside the decision. Render once, release with the panel.
const KEYS = ["caesar", "octavian", "augustus", "pompey", "antony", "agrippa", "cleopatra"]
const DIM = Vector2(310, 604)


static func attach(ui, key: String):
	var host = load("res://ui/regalia.gd").new()
	host.name = "Regalia"
	# A non-Control parent exempts the side plate from VBox packing.
	var frame = Node2D.new()
	frame.name = "Illustration"
	ui.panel.add_child(frame)
	frame.add_child(host)
	host.mouse_filter = MOUSE_FILTER_IGNORE
	host.size = DIM
	host.build(key)


func build(key: String):
	var container = SubViewportContainer.new()
	container.mouse_filter = MOUSE_FILTER_IGNORE
	container.stretch = false
	container.size = DIM
	add_child(container)
	var v = SubViewport.new()
	v.size = Vector2i(DIM)
	v.own_world_3d = true
	v.transparent_bg = true
	container.add_child(v)
	var lens = Camera3D.new()
	v.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 2.
	lens.position = Vector3(-1.04, 1.24, -4.)
	lens.look_at(Vector3(0, .875, 0))
	var person = load("res://art/regalia/" + key + ".glb").instantiate()
	v.add_child(person)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .86
	person.get_child(0).material_override = mat
	var sky = Environment.new()
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("c6c1ce")
	sky.ambient_light_energy = .66
	lens.environment = sky
	for i in [0, 1]:
		var light = DirectionalLight3D.new()
		v.add_child(light)
		light.rotation_degrees = Vector3(-37 if i == 0 else -12, 144 if i == 0 else -38, 0)
		light.light_color = Color("ffe1bf" if i == 0 else "ffbf6d")
		light.light_energy = 1.65 if i == 0 else 2.45
	v.render_target_update_mode = SubViewport.UPDATE_ONCE


func _draw():
	var center = Vector2(size.x * .5, size.y * .344)
	var edge = Color("e4b779", .48)
	for i in range(20):
		draw_circle(center, 149. - i * 6., Color("cf914a", .012))
	draw_arc(center, 149., 0, TAU, 92, edge, 1.2, true)
	draw_arc(center, 144., 0, TAU, 92, Color("e4b779", .2), 1., true)
	for i in range(36):
		var dir = Vector2.from_angle(i * TAU / 36.)
		draw_line(center + dir * 137., center + dir * 143., edge, 1., true)
	draw_set_transform(Vector2(155, 567), 0, Vector2(1, .139))
	for i in range(12):
		draw_circle(Vector2.ZERO, 114. - i * 6, Color("160f0c", .125))
