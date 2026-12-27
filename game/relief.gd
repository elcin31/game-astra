extends RefCounted
# Service characters are fictional and appear only on the command paths.
const OFFICES = {
	"titus":
	[
		"Тит · сапёр",
		"Titus · engineer",
		"guard",
		[6, 5, 0, 3, 2, 3, 2, 2, 1, 0],
		[1, 1, 0, 0, 0, 0, 0, 1, 1]
	],
	"severus":
	[
		"Север · страж",
		"Severus · watchman",
		"tribune",
		[10, 2, 2, 1, 4, 1, 3, 3, 0, 0],
		[2, 2, 1, 0, 0, 1, 0, 0, 1]
	],
	"nauta":
	[
		"Вибий · моряк",
		"Vibius · sailor",
		"guard",
		[1, 6, 1, 5, 0, 4, 0, 1, 2, 0],
		[0, 2, 0, 1, 1, 0, 0, 1, 2]
	],
	"felix":
	[
		"Феликс · посыльный",
		"Felix · courier",
		"tribune",
		[3, 3, 3, 0, 3, 2, 1, 0, 0, 0],
		[0, 1, 0, 1, 0, 1, 0, 1, 0]
	]
}


static func office(a) -> String:
	if a.mode == "line":
		return ""
	match a.place:
		"cistern", "survey", "aqueduct", "causeway":
			return "titus"
		"urns", "funeral", "passage", "watchfire", "asylum":
			return "severus"
		"strait", "pharos", "breakout", "signals", "beach", "grapples", "naulochus", "actium":
			return "nauta"
		"names", "nola", "witnesses", "accession", "rhine", "procession", "saltus":
			return "felix"
	return ""


static func assign(m):
	var a = m.story.saga
	var id = office(a)
	if not id:
		return
	var u = m.hero
	var data = OFFICES[id]
	u.outfit.apply(u, data[3], data[4], min(65, 7 * a.get("merit", {}).get(id, 0)))
	u.outfit.blade.visible = u.draw
	u.outfit.sheath.visible = not u.draw
	u.max_hp = 100
	u.hp = 100


static func duration(a) -> float:
	var id = office(a)
	var base = .76 if id == "titus" else 1.1
	return base - .05 * mini(4, a.get("merit", {}).get(id, 0))
