extends RefCounted
# First-person civic chapters and third-person field service share a campaign.
const PATHS = {
	"line": "user://roma_", "hist": "user://roma_history_", "alt": "user://roma_alternative_"
}
const ROLES = {
	"pompey": ["Гней Помпей Магн", "Gnaeus Pompeius Magnus", 9, 6],
	"caesar": ["Гай Юлий Цезарь", "Gaius Julius Caesar", 8, 1],
	"antony": ["Марк Антоний", "Mark Antony", 4, 7],
	"octavian": ["Октавиан", "Octavian", 0, 3],
	"agrippa": ["Марк Випсаний Агриппа", "Marcus Vipsanius Agrippa", 1, 2],
	"augustus": ["Август", "Augustus", 6, 3],
	"tiberius": ["Тиберий", "Tiberius", 2, 4],
	"germanicus": ["Германик", "Germanicus", 3, 5],
	"cleopatra": ["Клеопатра VII", "Cleopatra VII", 5, 6]
}


static func begin(mode: String) -> Dictionary:
	return {
		"mode": mode,
		"place": "",
		"step": 0,
		"flags": {},
		"battle": false,
		"senate": 2,
		"trust": 2,
		"fund": 6,
		"seen": []
	}


static func valid(data: Dictionary) -> bool:
	var a = data.get("saga", {})
	if not a is Dictionary:
		return false
	if not a:
		return true
	if not (
		a.get("mode") in PATHS
		and a.get("flags") is Dictionary
		and a.get("place") is String
		and a.get("seen") is Array
		and a.get("battle") is bool
	):
		return false
	for k in ["step", "senate", "trust", "fund"]:
		if not a.get(k) is int or a[k] < 0 or a[k] > 999:
			return false
	return (
		(a.place == "" and a.step == 0 and not a.battle)
		or (data.stage == 24 and preload("res://game/books/catalog.gd").valid(a))
	)
