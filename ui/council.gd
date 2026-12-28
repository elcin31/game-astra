extends RefCounted
const Archive = preload("res://game/legacy.gd")
const Regalia = preload("res://ui/regalia.gd")
const Outfit = preload("res://characters/outfit.gd")


# Static marble portraits. Render only once, in an isolated world.
static func portrait(ui, key: String):
	var data: Array = Archive.ROLES[key]
	if key in Regalia.KEYS:
		Regalia.attach(ui, key)
	var frame = SubViewportContainer.new()
	frame.custom_minimum_size = Vector2(244, 178)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var v = SubViewport.new()
	v.size = Vector2i(244, 178)
	v.own_world_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	ui.panel.add_child(frame)
	frame.add_child(v)
	var lens = Camera3D.new()
	v.add_child(lens)
	lens.position = Vector3(-.32, .154, -.72)
	lens.look_at(Vector3(0, .122, 0))
	lens.fov = 31
	for i in [0, 1]:
		var beam = DirectionalLight3D.new()
		v.add_child(beam)
		beam.rotation_degrees = Vector3(-28, -55 if i == 0 else 105, 0)
		beam.light_color = Color("ffeed0" if i == 0 else "ffbc77")
		beam.light_energy = 1.45 if i == 0 else 1.8
	var mat = StandardMaterial3D.new()
	mat.roughness = .85
	mat.vertex_color_use_as_albedo = true
	mat.emission_enabled = true
	mat.emission = Color("483735")
	if key in ["caesar", "octavian", "augustus", "pompey", "agrippa", "antony", "cleopatra"]:
		var bust = load("res://art/" + key + "_bust.glb").instantiate()
		v.add_child(bust)
		bust.get_child(0).material_override = mat
		lens.position = Vector3(-.25, .134, -.78)
		lens.look_at(Vector3(0, .071, 0))
		lens.fov = 25.5
		mat.metallic = .18 if key == "augustus" else 0.
		mat.emission = Color("2c2424")
		var fill = DirectionalLight3D.new()
		v.add_child(fill)
		fill.rotation_degrees = Vector3(-25, 147, 0)
		fill.light_color = Color("cfdfec")
		fill.light_energy = .78
		ui.label(data[int(ui.options.english)], 24, true, ui.GOLD)
		return
	var model = Node3D.new()
	v.add_child(model)
	Outfit.part(model, mat, "Face" + str(data[2]))
	var hair = mat.duplicate()
	hair.albedo_color = Color("997753" if key != "augustus" else "dfc197")
	Outfit.part(model, hair, "Hair" + str(data[3]))
	var base = preload("res://art/intaglio.glb").instantiate()
	v.add_child(base)
	for part in base.get_children():
		part.visible = (
			part.name == "Drape"
			or (part.name == "Laurel" and key in ["augustus", "caesar"])
			or (part.name == "Diadem" and key == "cleopatra")
		)
		part.material_override = mat
	ui.label(data[int(ui.options.english)], 24, true, ui.GOLD)


static func choose(g):
	var ui = g.hud
	var st = g.mission.story
	var en = g.options.english
	ui.start("chronicles")
	ui.label("The civil wars" if en else "Гражданские войны", 30, true, ui.GOLD)
	ui.label(
		(
			"Play civic missions in first person and fight in the ranks of the XIII."
			if en
			else "Личные миссии от первого лица и сражения в рядах XIII легиона."
		),
		20
	)
	for mode in ["hist", "alt"]:
		var name = "HISTORICA" if mode == "hist" else "ALTERNATIVA"
		var p = st.path
		st.path = Archive.PATHS[mode]
		var saved = st.read_slot(0, g.mission.ROSTER_SIZE)
		if [1, 2, 3].any(func(i): return not st.read_slot(i, g.mission.ROSTER_SIZE).is_empty()):
			ui.button("slots_" + mode, name + "   ·   " + ui.word("slots"))
		st.path = p
		if saved:
			var id = saved.get("destination", saved.saga.place)
			var loc: String = (
				preload("res://game/books/catalog.gd").scene(id)[5][int(en)]
				if id
				else ui.word("q" + str(saved.stage))
			)
			ui.button(
				"resume_" + mode, name + "   ·   " + ui.word("continue") + "   ·   " + loc.left(25)
			)
		ui.button("new_" + mode, name + "   ·   " + ui.word("start"))
	ui.label(
		"Each chronicle has its own slots." if en else "У каждой хроники свои ячейки сохранения.",
		19
	)
	ui.button("return_title", "back")
	ui.finish()


static func orders(g):
	var ui = g.hud
	ui.start("orders_caesar")
	portrait(ui, "caesar")
	ui.label(
		"Ravenna, January 49 BC" if g.options.english else "Равенна, январь 49 г. до н. э.", 19
	)
	(
		ui
		. label(
			(
				"My men can march through the night. Shall we send the scouts ahead or keep the baggage close?"
				if g.options.english
				else "Легион готов идти всю ночь. С кем отправим передовой отряд, с разведчиками или с обозом лекаря?"
			)
		)
	)
	ui.button(
		"scouts",
		"Take scouts  ·  +2 pila" if g.options.english else "Выслать разведчиков  ·  +2 пилума"
	)
	ui.button(
		"physician",
		(
			"Bring the doctor  ·  +2 dressings"
			if g.options.english
			else "Взять лекаря  ·  +2 перевязки"
		)
	)
	ui.button("return_title", "back")
	ui.finish()
