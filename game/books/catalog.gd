extends RefCounted
const VariantRoute = preload("res://game/books/alternative.gd")
const BOOKS = [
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
	return entry
