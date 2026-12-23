extends RefCounted
const Outfit = preload("res://characters/outfit.gd")
const AGES = [18, 22, 28, 34, 41]
const DUTIES = ["Miles", "Immunis", "Tesserarius", "Optio", "Centurio", "Primus Pilus"]
const AWARDS = [1, 4, 8, 12, 14, 18, 21, 24]
const STATS = [
	"strength",
	"endurance",
	"agility",
	"blade",
	"shieldskill",
	"throwing",
	"discipline",
	"leadership",
	"renown"
]
# Every origin presupposes Roman citizenship. Background gives three minor advantages.
const TALENTS = [[0, 1, 5], [0, 2, 4], [4, 6, 7], [2, 7, 8], [1, 2, 6], [3, 4, 5]]
const GEAR_STATS = [
	[2, 4, 6], [1, 2, 6], [2, 4], [2, 1], [1, 2], [2, 7], [3, 2, 5], [1, 3], [4, 2, 6]
]
const SLOTS = ["helm", "tunic", "mail", "belt", "boots", "cloak", "mainhand", "offhand", "scutum"]


static func fresh() -> Dictionary:
	return {
		"id": Crypto.new().generate_random_bytes(12).hex_encode(),
		"name": "Marcus",
		"family": "Valerius",
		"origin": 0,
		"trade": 0,
		"face": [0, 3, 1, 0, 2, 2, 0, 1, 0, 0],
		"age": 22,
		"gear": [1, 0, 0, 0, 0, 1, 0, 1, 0],
		"wear": 0,
		"rank": 0,
		"xp": 0,
		"drill": 0,
		"trust": 0,
		"history": [0],
		"achievements": [],
		"heir": "",
		"legacy": false
	}


static func valid_set(v, limits: Array) -> bool:
	if not v is Array or v.size() != limits.size():
		return false
	for i in range(limits.size()):
		if not v[i] is int or v[i] < 0 or v[i] >= limits[i]:
			return false
	return true


static func valid(v) -> bool:
	if not v is Dictionary:
		return false
	if v.is_empty():
		return true
	for k in ["name", "family", "id", "heir"]:
		if not v.get(k) is String or v[k].length() > 32:
			return false
	for k in ["history", "achievements"]:
		if not v.get(k) is Array:
			return false
		for n in v[k]:
			if not n is int or n < 0 or n > 24:
				return false
	var limits := {
		"drill": 5, "origin": 5, "trade": 6, "wear": 101, "rank": 3, "xp": 1000, "trust": 50
	}
	for k in limits:
		if not v.get(k) is int or v[k] < 0 or v[k] >= limits[k]:
			return false
	return (
		valid_set(v.get("face"), Outfit.TRAITS)
		and valid_set(v.get("gear"), Outfit.OPTIONS)
		and v.get("age") == AGES[v.face[7]]
		and v.get("legacy") is bool
	)


static func stats(v: Dictionary) -> Array:
	var values := [1, 1, 1, 1, 1, 1, 1, 1, 0]
	for k in TALENTS[v.trade]:
		values[k] += 2
	for slot in range(v.gear.size()):
		values[GEAR_STATS[slot][v.gear[slot]]] += 1
	values[8] += v.achievements.size() + v.trust
	values[7] += v.rank
	values[6] += int(v.drill == 4)
	values[3] += int(v.xp >= 60)
	values[4] += int(v.xp >= 100)
	return values


static func fit(hero, v: Dictionary):
	if not v:
		return
	var gear: Array = v.gear.duplicate()
	if not v.drill:
		gear = [0, gear[1], 0, 0, gear[4], 0, 0, 0, 0]
	hero.outfit.apply(hero, v.face, gear, v.wear)
	if not hero.outfit.civil:
		hero.outfit.guard.visible = v.drill > 0
		hero.outfit.blade.visible = v.drill > 0 and hero.draw
		hero.outfit.sheath.visible = v.drill > 0 and not hero.draw
	hero.perks = stats(v)


static func reward(story, hero) -> bool:
	var v: Dictionary = story.service
	if not v or story.stage not in AWARDS or story.stage in v.achievements:
		return false
	v.achievements.append(story.stage)
	var combat: bool = story.stage in [12, 21, 24] or (story.stage == 4 and not story.peace)
	v.wear = mini(100, v.wear + (14 if combat else 3))
	v.xp += 20 if combat else 10
	v.trust += 1 if story.loyalty > 0 or story.people > 1 else 0
	story.coins += 2 if combat else 1
	var attributes := stats(v)
	var rank: int = v.rank
	if v.xp >= 30 and v.drill == 4 and attributes[6] >= 2 and attributes[8] >= 3:
		rank = maxi(1, rank)
	if v.xp >= 80 and rank == 1 and v.trust >= 3 and attributes[7] >= 2 and attributes[8] >= 8:
		rank = 2
	var promoted: bool = rank != v.rank
	if promoted:
		v.history.append(story.stage)
		v.rank = rank
	hero.perks = stats(v)
	return promoted
