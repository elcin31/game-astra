extends RefCounted
# Stable catalogue keys. Slot -1 denotes a consumable. Prices are denarii.
const STOCK = {
	"ensis": [0, 6, 1, 6],
	"hasta": [0, 6, 2, 7],
	"pugio": [0, 7, 1, 4],
	"galea": [1, 0, 2, 9],
	"hamata": [1, 2, 1, 11],
	"parma": [1, 8, 2, 6],
	"levis": [1, 8, 1, 5],
	"far": [2, -1, 0, 2],
	"sal": [2, -1, 1, 3],
	"linum": [3, -1, 2, 2],
	"acetum": [3, -1, 3, 4],
	"sagum": [4, 5, 1, 5],
	"tunica": [4, 1, 2, 3],
	"caligae": [4, 4, 1, 4],
	"cingulum": [4, 3, 1, 5]
}
const Service = preload("res://game/service.gd")
const VENDORS = ["Lucius Faber", "Titus Atilius", "Aulus Messor", "Gaius Medicus", "Quintus Textor"]
const BASE = [1, 0, 0, 0, 0, 1, 0, 1, 0]
const FOOD = ["far", "sal", "linum", "acetum"]


static func fresh() -> Dictionary:
	return {
		"gear": BASE.duplicate(),
		"issued": BASE.duplicate(),
		"bag": {},
		"stock": {},
		"jobs": {},
		"tracking": "",
		"experience": 0,
		"paid": [],
		"changed": false
	}


static func valid(c) -> bool:
	if not c is Dictionary:
		return false
	for k in ["gear", "issued"]:
		if not Service.valid_set(c.get(k), Service.Outfit.OPTIONS):
			return false
	for k in ["bag", "stock", "jobs"]:
		if not c.get(k) is Dictionary:
			return false
		for id in c[k]:
			if not id is String or not c[k][id] is int or c[k][id] < 0 or c[k][id] > 999:
				return false
			if k == "bag" and not STOCK.has(id):
				return false
	if (
		not c.get("paid") is Array
		or not c.get("changed") is bool
		or not c.get("tracking") is String
	):
		return false
	return c.get("experience") is int and c.experience >= 0 and c.experience <= 9999


static func gear(s) -> Array:
	return s.service.gear if s.service else s.cargo.gear


static func allowed(s, slot: int, variant: int) -> bool:
	if variant == 0 or s.cargo.issued[slot] == variant:
		return true
	if slot == 6 and variant == 2 and s.service and s.service.drill == 4:
		return true
	for key in s.cargo.bag:
		var row = STOCK[key]
		if row[1] == slot and row[2] == variant and s.cargo.bag[key] > 0:
			return true
	return false


static func apply(m):
	var s = m.story
	if s.service:
		Service.fit(m.hero, s.service)
	elif s.cargo.changed and not m.hero.outfit.civil:
		var hero = m.hero
		hero.outfit.apply(hero, hero.outfit.shape, s.cargo.gear)
		var attributes := [0, 0, 0, 0, 0, 0, 0, 0, 0]
		for slot in range(9):
			attributes[Service.GEAR_STATS[slot][s.cargo.gear[slot]]] += 1
		hero.perks = attributes
	if not m.hero.outfit.civil and (not s.service or s.service.drill > 0):
		m.hero.outfit.blade.visible = m.hero.draw
		m.hero.outfit.sheath.visible = not m.hero.draw


static func town(s) -> String:
	if s.saga.get("place", ""):
		return s.saga.place
	return "arim" if s.stage in [5, 6, 7] else "rome" if s.stage in [15, 16, 17] else "camp"


static func price(s, id: String) -> int:
	var change := 1 if s.levy else (-1 if s.peace else 0)
	if s.decree == "both" or s.people > 2:
		change -= 1
	if town(s) == "rome":
		change += 1
	if s.saga:
		if town(s) == "brundisium" and id == "far" and s.saga.flags.get("miller") == 1:
			change += 2
		if town(s) == "brundisium" and id == "linum" and s.saga.flags.get("berth") == 0:
			change += 1
		if s.saga.flags.get("spring") == 0 and id in FOOD:
			change -= 1
		if s.saga.flags.get("exile") == 1 and town(s) == "tarsus":
			change -= 1
		if s.saga.flags.get("refugees") == 0 and town(s) == "marble":
			change -= 1
		if s.saga.trust >= 4:
			change -= 1
		if s.saga.senate < 2:
			change += 1
		if s.saga.flags.get("egypt") == 0 and id in FOOD:
			change -= 1
		if s.saga.flags.get("mandate") == 0 and town(s) == "marble":
			change -= 1
	return maxi(1, STOCK[id][3] + change)


static func unlocked(s, id: String) -> bool:
	return (
		id != "hamata"
		or s.loyalty >= 1
		or s.cargo.experience >= 2
		or (s.service and s.service.rank > 0)
	)


static func left(s, id: String) -> int:
	var supply = 6 if id in FOOD else 1
	if town(s) == "brundisium" and id == "far":
		supply = (
			9 if s.cargo.jobs.get("bond") == 2 else (6 if s.saga.flags.get("miller") == 0 else 3)
		)
	return s.cargo.stock.get(town(s) + id, supply)


static func worn(s, id: String) -> bool:
	var row = STOCK[id]
	return row[1] >= 0 and gear(s)[row[1]] == row[2]


static func trade(m, id: String, buy: bool) -> bool:
	if not STOCK.has(id):
		return false
	var s = m.story
	var bag: Dictionary = s.cargo.bag
	var quantity: int = bag.get(id, 0)
	var available := left(s, id)
	var cost := price(s, id)
	if buy:
		if s.coins < cost or available == 0 or not unlocked(s, id) or quantity >= 30:
			return false
		s.coins -= cost
	else:
		if quantity < 1 or worn(s, id) or s.coins >= 990:
			return false
		s.coins += maxi(1, STOCK[id][3] / 3)
	bag[id] = quantity + (1 if buy else -1)
	s.cargo.stock[town(s) + id] = available + (-1 if buy else 1)
	return true


static func use(m, id: String) -> bool:
	if not STOCK.has(id):
		return false
	var s = m.story
	var row = STOCK[id]
	if s.cargo.bag.get(id, 0) <= 0:
		return false
	if id in FOOD:
		match id:
			"far":
				if m.hero.stamina >= 100:
					return false
				m.hero.stamina = minf(100., m.hero.stamina + 55.)
			"sal":
				if s.pila >= 5:
					return false
				s.pila += 1
			"linum":
				s.bandages += 1
			"acetum":
				if m.hero.hp >= 100:
					return false
				m.hero.hp = mini(100, m.hero.hp + 35)
		s.cargo.bag[id] -= 1
	else:
		var kit := gear(s)
		kit[row[1]] = 0 if worn(s, id) else row[2]
		s.cargo.changed = true
		apply(m)
	return true
