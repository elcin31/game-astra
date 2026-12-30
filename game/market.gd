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
	if (
		town(s) == "brundisium"
		and id == "linum"
		and s.saga.get("short_weight", false)
		and s.saga.flags.get("east") == 1
	):
		supply += 3
	if town(s) == "brundisium" and id == "far":
		supply = (
			9 if s.cargo.jobs.get("bond") == 2 else (6 if s.saga.flags.get("miller") == 0 else 3)
		)
	# A baker with a naval contract keeps supplying Rome. Only initial stock
	# changes. Explicit shop balances, including zero, always take precedence.
	if town(s) == "marble" and id == "far" and s.cargo.jobs.get("vigilia") == 2:
		supply += 3 if preload("res://game/galley_bread.gd").contract(s) else 1
	return s.cargo.stock.get(town(s) + id, supply)


static func worn(s, id: String) -> bool:
	var row = STOCK[id]
	return row[1] >= 0 and gear(s)[row[1]] == row[2]


const LIMIT := 30
const REPAIR_COST := 2
const JOURNAL := -2


# One immutable-by-convention quote per gesture, including the values used to
# draw the purchase and the exact balances to which the gesture refers.
static func quote(m, id: String, action: String, count: int, shop: int) -> Dictionary:
	var s = m.story
	var result := {
		"id": id,
		"shop": shop,
		"action": action,
		"count": count,
		"site": town(s),
		"session": s.get_instance_id(),
		"coins": s.coins,
		"stock": 0,
		"owned": 0,
		"unit": 0,
		"total": 0,
		"worn": false,
		"error": ""
	}
	if id == "repair":
		result.unit = REPAIR_COST
		result.total = REPAIR_COST
		result.wear = s.service.get("wear", 0)
		if action != "repair" or shop not in [0, 1, JOURNAL] or count != 1 or not s.service:
			result.error = "invalid"
		elif result.wear <= 0:
			result.error = "intact"
		elif s.coins < REPAIR_COST:
			result.error = "poor"
		return result
	if id not in STOCK or action not in ["buy", "sell", "use"] or count < 1 or count > LIMIT:
		result.error = "invalid"
		return result
	var row: Array = STOCK[id]
	result.stock = left(s, id)
	result.owned = s.cargo.bag.get(id, 0)
	result.worn = worn(s, id)
	if action == "use":
		if result.owned == 0 or count != 1:
			result.error = "empty"
		elif id == "far" and m.hero.stamina >= 100.:
			result.error = "rested"
		elif id == "sal" and s.pila >= 5:
			result.error = "quiver"
		elif id == "linum" and s.bandages >= 999:
			result.error = "full"
		elif id == "acetum" and m.hero.hp >= 100:
			result.error = "healthy"
		return result
	result.unit = price(s, id) if action == "buy" else maxi(1, row[3] / 3)
	result.total = result.unit * count
	if row[0] != shop:
		result.error = "vendor"
	elif action == "buy":
		if not unlocked(s, id):
			result.error = "rank"
		elif result.stock < count:
			result.error = "sold" if result.stock == 0 else "low"
		elif result.owned + count > LIMIT:
			result.error = "full"
		elif s.coins < result.total:
			result.error = "poor"
	else:
		if result.owned < count:
			result.error = "empty" if result.owned == 0 else "few"
		elif result.worn:
			result.error = "equipped"
		elif s.coins + result.total > 999 or result.stock + count > 999:
			result.error = "capacity"
	return result


# A commit is synchronous. The UI never queues currency deltas. Re-check the
# whole quote and merchant, persist through the existing atomic slot writer,
# and only then change visible equipment. Restore all changed fields on failure.
static func settle(m, offer: Dictionary) -> String:
	var o := quote(m, offer.id, offer.action, offer.count, offer.shop)
	if o != offer or (o.shop >= 0 and o.shop != m.vendor()):
		return "stale"
	if o.error:
		return o.error
	var s = m.story
	var h = m.hero
	var prior := [
		s.coins,
		s.cargo.duplicate(true),
		s.service.duplicate(true),
		s.bandages,
		s.pila,
		h.hp,
		h.stamina
	]
	match o.action:
		"buy", "sell":
			var signum := 1 if o.action == "buy" else -1
			s.coins -= o.total * signum
			s.cargo.bag[o.id] = o.owned + signum * o.count
			s.cargo.stock[o.site + o.id] = o.stock - signum * o.count
		"repair":
			s.coins -= o.total
			s.service.wear = 0
		"use":
			if o.id in FOOD:
				match o.id:
					"far":
						h.stamina = minf(100., h.stamina + 55.)
					"sal":
						s.pila += 1
					"linum":
						s.bandages += 1
					"acetum":
						h.hp = mini(100, h.hp + 35)
				s.cargo.bag[o.id] -= 1
			else:
				var row: Array = STOCK[o.id]
				var kit := gear(s)
				kit[row[1]] = 0 if o.worn else row[2]
				s.cargo.changed = true
	if not m.save():
		s.coins = prior[0]
		s.cargo = prior[1]
		s.service = prior[2]
		s.bandages = prior[3]
		s.pila = prior[4]
		h.hp = prior[5]
		h.stamina = prior[6]
		return "write"
	if o.action == "repair" or (o.action == "use" and o.id not in FOOD):
		apply(m)
	return ""
