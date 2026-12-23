extends RefCounted
const BOOKS = [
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
	var kind = place[8][a.step][0]
	if a.battle != (kind in ["guard", "fight", "escape"]):
		return false
	if not a.get("time", 0.) is float or not is_finite(a.get("time", 0.)):
		return false
	for key in a.flags:
		if key != "ravenna" and a.flags[key] not in [0, 1]:
			return false
	return true
