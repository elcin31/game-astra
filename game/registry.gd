extends RefCounted
# Optional receipts in the existing saga. A recipient is chosen by walking to a
# real counter. No stock, gear, money or task indices belong to this component.
const Baker = preload("res://game/rations.gd")
var bakery
const LABELS = {
	"perusia": [["Ворота", "Gate"], ["Мельница", "Mill"]],
	"will": [["Трибуны", "Tribunes"], ["Всадники", "Equites"]],
	"truce": [["Легаты", "Legates"], ["Ветераны", "Veterans"]],
	"nola": [["Гонцы", "Riders"], ["Архив", "Archive"]],
}
const BENEFIT = {
	"perusia": [["Народ +1", "People +1"], ["Доверие +1", "Trust +1"]],
	"will": [["Народ +1", "People +1"], ["Сенат +1", "Senate +1"]],
	"truce":
	[["Караван под охраной", "Caravan escort"], ["Один мятежник уйдёт", "One fewer rebel"]],
	"nola":
	[
		["Гонцы привезут образец", "Riders bring the seal"],
		["Копия останется в архиве", "Archive a copy"]
	],
}
const TRAITS = {
	"will": [[1, 2, 1, 2, 0, 3, 0, 3, 0, 0], [8, 6, 3, 0, 2, 0, 2, 1, 0, 0]],
	"nola": [[4, 3, 2, 1, 1, 1, 1, 1, 0, 0], [9, 2, 5, 0, 0, 3, 3, 4, 0, 0]],
	"truce": [[7, 5, 4, 0, 0, 1, 1, 3, 0, 0], [2, 1, 0, 4, 2, 2, 2, 2, 2, 0]]
}
var points: Array[Vector3] = []
var desks: Array[Node3D] = []
var offering := false
var site := ""
var elapsed := 0.
var assigned := -1
var tops: Array[MeshInstance3D] = []
var plain: Mesh
var inlaid: Mesh


static func valid(a: Dictionary) -> bool:
	var ledger = a.get("receipts", {})
	if not ledger is Dictionary or ledger.size() > LABELS.size():
		return false
	for key in ledger:
		if (
			not key is String
			or key not in LABELS
			or not ledger[key] is int
			or ledger[key] not in [0, 1]
		):
			return false
		if key == "truce" and a.mode != "alt":
			return false
		if key == a.place and a.step < (3 if key == "nola" else 2):
			return false
	return true


func setup(m, a):
	site = a.state.place
	if site == "witnesses" and a.state.step == 0 and a.state.get("receipts", {}).has("nola"):
		# The original sample stays in its old place in pre-receipt slots.
		var messenger = m.roster[5]
		var side: int = a.state.receipts.nola
		messenger.outfit.apply(messenger, TRAITS.nola[side], messenger.outfit.kit)
		messenger.position = a.objective(m) + Vector3(.74, 0, -.62)
		messenger.reset_physics_interpolation()
	offering = site in LABELS and a.task[0] == "drop"
	if site in ["perusia", "winter"]:
		if not bakery:
			bakery = Baker.new()
		bakery.setup(m, a, self)
		return
	if not offering and not (site == "will" and a.state.step == 2):
		return
	assigned = a.state.get("receipts", {}).get(site, -1)
	if desks.is_empty():
		var delivery = a.place[8][1 if site == "will" else a.place[8].size() - 1]
		var point := Vector3(delivery[1], 0, delivery[2])
		points.assign([point, Vector3(-point.x, 0, point.z)])
		for i in range(2):
			var desk = preload("res://art/registry.glb").instantiate()
			m.world.zone.add_child(desk)
			desk.position = points[i]
			if site != "will":
				desk.rotation.y = PI
			for piece in desk.get_children():
				piece.material_override = m.world.land
			var proxy = desk.get_node("Outlying")
			plain = proxy.mesh
			proxy.free()
			var top = desk.get_node("Mensa")
			tops.append(top)
			inlaid = top.mesh
			var block := StaticBody3D.new()
			var shape := CollisionShape3D.new()
			var bounds := BoxShape3D.new()
			bounds.size = Vector3(1.63, .8, .78)
			shape.shape = bounds
			block.add_child(shape)
			desk.add_child(block)
			block.position.y = .4
			desks.append(desk)
			var clerk = m.roster[3 + i * 2]
			clerk.position = desk.to_global(Vector3(0, 0, -.8))
			clerk.rotation.y = PI if site == "will" else 0.
			clerk.velocity = Vector3.ZERO
			clerk.outfit.apply(clerk, TRAITS[site][i], clerk.outfit.kit)
			clerk.reset_physics_interpolation()
	for i in range(2):
		for child in ["Cover", "Cista", "Deed"]:
			desks[i].get_node(child).visible = i == assigned
		if i == assigned:
			desks[i].get_node("Cover").rotation.x = -1.62


func serve(m, index: int, dt: float) -> bool:
	if site == "perusia":
		return bakery.serve(m, index, dt)
	if desks.is_empty() or index not in [3, 5]:
		return false
	if index == 3:
		elapsed += dt
	var clerk = m.roster[index]
	var range_sq: float = clerk.position.distance_squared_to(m.hero.position)
	var near := range_sq < 8.
	var top := tops[0 if index == 3 else 1]
	var threshold := 5. if top.mesh == plain else 6.
	var detail: bool = m.world.rate < 1.2 or range_sq < threshold * threshold
	var model := inlaid if detail else plain
	if top.mesh != model:
		top.mesh = model
	clerk.intent = Vector3.ZERO
	clerk.activity = (
		("address" if near else "scribe") if fmod(elapsed + index, 5.) < 3. else "listen"
	)
	clerk.look_angle = .09 * sin(elapsed + index)
	return true


func nearest(m) -> int:
	return int(
		(
			m.hero.position.distance_squared_to(points[1])
			< m.hero.position.distance_squared_to(points[0])
		)
	)


func goal(m, en: bool) -> String:
	var i := nearest(m)
	var lang := int(en)
	if m.hero.position.distance_squared_to(points[i]) < 9.:
		return LABELS[site][i][lang] + "  ·  " + BENEFIT[site][i][lang]
	return (
		("Deliver to " if en else "Передача  ·  ")
		+ LABELS[site][0][lang]
		+ (" or " if en else " или ")
		+ LABELS[site][1][lang]
	)


func mark(m, view, cam):
	var selected := nearest(m)
	for i in range(2):
		var pos := points[i] + Vector3.UP * 2.15
		var text: String = LABELS[site][i][int(view.options.english)]
		var d := roundi(m.hero.position.distance_to(points[i]))
		if d > 2:
			text += "  " + str(d) + " " + view.word("meter")
		m.pin(view, cam, pos, view.GOLD if selected == i else Color("8ed9ce"), text, selected == i)
		# A pinned off-screen diamond should not cut the caption at the edge.
		if not view.hints.is_empty():
			var hint = view.hints[-1]
			if hint[2] == text:
				hint[0].x = clampf(hint[0].x, 92., view.size.x - 92.)
				# Keep the entire label below the career and treasury line.
				hint[0].y = maxf(hint[0].y, 159.)
				if i == 1 and view.hints.size() > 1:
					var other: Vector2 = view.hints[-2][0]
					if absf(other.x - hint[0].x) < 182. and absf(other.y - hint[0].y) < 58.:
						hint[0].y = other.y + (58. if other.y < view.size.y * .6 else -58.)


func deliver(m, a):
	if not offering or m.unsaved or not a.active:
		return
	var i := nearest(m)
	if m.hero.position.distance_to(points[i]) > a.radius:
		return
	if not a.state.has("receipts"):
		a.state.receipts = {}
	if site in a.state.receipts:
		return
	a.state.receipts[site] = i
	offering = false
	if site == "perusia":
		Baker.handover(m, a, i)
	if site == "will":
		if i == 0:
			m.story.people = mini(999, m.story.people + 1)
		else:
			a.state.senate = mini(999, a.state.senate + 1)
	m.cue.emit("board")
	a.advance(m)
	# Play only after the normal checkpoint has been installed. Restoring it
	# skips the shot and cannot pay or deliver twice.
	if site == "will" and not m.unsaved and m.arc == a:
		m.transition.emit("reading")
