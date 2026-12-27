extends RefCounted
const VariantRoute = preload("res://game/books/alternative.gd")
const Mandates = preload("res://game/books/mandates.gd")
const BOOKS = [
	Mandates,
	preload("res://game/books/operations.gd"),
	VariantRoute,
	preload("res://game/books/caesar.gd"),
	preload("res://game/books/heirs.gd"),
	preload("res://game/books/principate.gd")
]


static func scene(id: String) -> Array:
	for b in BOOKS:
		if id in b.MAP:
			return b.MAP[id]
	return []


static func vote(id: String) -> Array:
	for b in BOOKS:
		if id in b.VOTES:
			return b.VOTES[id]
	return []


static func valid(a: Dictionary) -> bool:
	var place = scene(a.place)
	if not place or a.step >= place[8].size():
		return false
	if not preload("res://game/mandate.gd").valid(a, place[8]):
		return false
	if (
		a.mode != "alt"
		and (a.place in ["strait", "ballot"] or "fleet_side" in a.flags or "restore" in a.flags)
	):
		return false
	if a.place in Mandates.EAST and a.flags.get("fleet_side") != 1:
		return false
	if a.place in Mandates.REPUBLIC and a.flags.get("restore") != 1:
		return false
	if a.get("done", false) and (place[4] or a.step != place[8].size() - 1):
		return false
	if not preload("res://game/fieldwork.gd").valid(a):
		return false
	if a.place == "asylum" and (a.mode != "alt" or a.flags.get("oars") != 0):
		return false
	if a.mode != "alt" and (a.place in VariantRoute.MAP or "rescue" in a.flags):
		return false
	if a.place in VariantRoute.MAP and a.flags.get("rescue") != 0:
		return false
	if a.get("field", "") not in ["", "bow", "ride"] or not a.get("spears", false) is bool:
		return false
	for k in ["morale", "losses", "ration"]:
		if not a.get(k, 0) is int or a.get(k, 0) < 0 or a.get(k, 0) > 999:
			return false
	for key in a.seen:
		if not key is String:
			return false
	if not a.get("issued", false) is bool:
		return false
	if not a.get("done", false) is bool:
		return false
	var kind = place[8][a.step][0]
	if a.battle != (kind in ["guard", "fight", "escape"]):
		return false
	if not a.get("time", 0.) is float or not is_finite(a.get("time", 0.)):
		return false
	for key in a.flags:
		if (
			key != "ravenna"
			and (
				not key is String
				or not vote(key)
				or not a.flags[key] is int
				or a.flags[key] not in [0, 1]
			)
		):
			return false
	return true


# Never modify the shared scenarios. Replay and both timelines may coexist.
static func route(state: Dictionary) -> Array:
	var entry = scene(state.place).duplicate(true)
	if state.mode == "alt":
		if state.place == "donations":
			entry[4] = "strait"
		if state.place == "strait" and state.flags.get("fleet_side") == 1:
			entry[4] = "breakout"
		if state.place in ["fall", "asylum"]:
			entry[4] = "ballot"
		if state.place == "ballot" and state.flags.get("restore") == 1:
			entry[4] = "urns"
		if state.place == "ides":
			entry[8][-1][4] = "rescue"
		if state.place == "tarsus" and state.flags.get("rescue") == 0:
			var lines = VariantRoute.bridge()
			entry[6] = lines[0]
			entry[7] = lines[1]
	if state.place == "marble" and state.flags.get("reform") == 1:
		entry[4] = "watchfire"
	if state.mode == "alt" and state.place == "fall" and state.flags.get("oars") == 0:
		entry[4] = "asylum"
	if state.place == "brundisium" and state.flags.get("miller") == 0:
		entry[6] = [
			"Из Перузии пришли вьючные мулы. Освобождённый мельник сдержал слово. Солдаты уже делят хлеб у стен Брундизия.",
			"Pack mules have arrived from Perusia. The freed miller kept his word. The men are sharing bread outside Brundisium."
		]
	if state.place == "names" and state.flags.get("widows") == 0:
		entry[6] = [
			"Семьи получили деньги от Августа. Теперь они просят вернуть имена. Проводник узнал на обломке знак своей центурии.",
			"The families have received Augustus’ money. Now they ask for names. A guide recognised his century’s mark on a fragment."
		]
	return entry
