extends RefCounted
# Optional commissions use existing inhabitants or an object in a safe area.
const LOCAL = {
	"vigilia": ["basin", "Crate"],
	"freight": ["brundisium", "linum"],
	"marks": ["petition", "Tablets"],
	"bond": ["winter", "Planks"],
	"pilots": ["harbour", "acetum"],
	"ration": ["nile", "far"],
	"vineyard": ["survey", "Tablets"],
	"wax": ["funeral", "Tablets"],
	"exilefood": ["passage", "Well"],
	"rowing": ["tarsus", "linum"],
	"quay": ["fall", "Crate"],
	"quarry": ["marble", "acetum"],
	"oathroll": ["witnesses", "Tablets"],
	"ferry": ["causeway", "Planks"]
}
const ROWS = {
	"vigilia": [[24], Vector3(-4.75, 0, -10.21), Vector3(3.21, 0, -13.1), 7],
	"freight": [[24], Vector3(-5.9, 0, -6), Vector3(6.1, 0, -9.6), 7],
	"marks": [[24], Vector3(-1, 0, -10), Vector3(5, 0, 5), 7],
	"bond": [[24], Vector3(4, 0, -6), Vector3(-5, 0, 4), 7],
	"pilots": [[24], Vector3(-5.7, 0, 4), Vector3(5.8, 0, 3), 7],
	"ration": [[24], Vector3(-6, 0, -12), Vector3(4, 0, -6), 7],
	"vineyard": [[24], Vector3(-6, 0, -12), Vector3(-5, 0, 4), 7],
	"wax": [[24], Vector3(-6, 0, -12), Vector3(-5, 0, 4), 7],
	"exilefood": [[24], Vector3(-6, 0, -12), Vector3(-5, 0, 4), 7],
	"rowing": [[24], Vector3(-6, 0, -12), Vector3(4, 0, -6), 7],
	"quay": [[24], Vector3(-6, 0, -12), Vector3(-5, 0, 4), 7],
	"quarry": [[24], Vector3(-6, 0, -12), Vector3(4, 0, -6), 7],
	"oathroll": [[24], Vector3(-6, 0, -12), Vector3(-5, 0, 4), 7],
	"ferry": [[24], Vector3(-3, 0, 7), Vector3(-5, 0, 4), 7],
	"letter": [[0, 1, 3], Vector3(-3.9, 0, 6.1), Vector3(1.81, 0, -6), 3],
	"bread": [[5, 6, 7], Vector3(-4.3, 0, 4.4), Vector3(4.4, 0, -5), 5],
	"ledger": [[5, 6, 7], Vector3(5.2, 0, 1.), Vector3(-5.1, 0, -9.6), 4],
	"pila": [[9, 10, 11], Vector3(-2., 0, 4.), Vector3(2., 0, -18.), 5],
	"petitioners": [[15, 16, 17], Vector3(-4.1, 0, 10.), Vector3(.5, 0, -8.), 6],
	"watch": [[19, 20], Vector3(-3., 0, 5.), Vector3(-4., 0, -13.), 7],
	"line": [[22, 23], Vector3(3., 0, 6.), Vector3(-2., 0, -5.), 6]
}


static func available(s) -> Array:
	var keys := []
	for key in ROWS:
		if key in LOCAL:
			if s.saga.get("place") == LOCAL[key][0] and not s.saga.battle:
				keys.append(key)
		elif s.stage in ROWS[key][0]:
			keys.append(key)
	return keys


static func location(s, id: String) -> Vector3:
	return ROWS[id][1 if s.cargo.jobs.get(id, 0) == 0 else 2]


static func nearby(m) -> String:
	if m.yard.style >= 0 or m.navy:
		return ""
	var s = m.story
	if (
		s.cargo.tracking in available(s)
		and s.cargo.jobs.get(s.cargo.tracking, 0) < 2
		and m.hero.position.distance_to(location(s, s.cargo.tracking)) < 2.1
	):
		return s.cargo.tracking
	return ""


static func step(m, key: String) -> bool:
	if m.unsaved or nearby(m) != key or key == "":
		return false
	var s = m.story
	if s.cargo.jobs.get(key, 0) == 0:
		s.cargo.jobs[key] = 1
	else:
		var cost = "far" if key == "bread" else LOCAL.get(key, ["", ""])[1]
		if cost in ["far", "linum", "acetum"]:
			if s.cargo.bag.get(cost, 0) < 1:
				return false
			s.cargo.bag[cost] -= 1
		if key in ["exilefood", "rowing"]:
			s.bandages = mini(5, s.bandages + 1)
		if key in LOCAL:
			s.saga.trust = mini(999, s.saga.trust + 1)
		s.cargo.jobs[key] = 2
		s.cargo.tracking = ""
		s.coins = mini(999, s.coins + ROWS[key][3])
		s.cargo.experience += 1
		if key in ["pila", "watch", "line"]:
			s.pila = mini(5, s.pila + 1)
			s.loyalty += 1
		else:
			s.people += 1
		if s.service:
			s.service.xp += 5
			s.service.trust += 1
			m.hero.perks = preload("res://game/service.gd").stats(s.service)
	if key == "vigilia":
		m.arc.mandate.survey.galley.refresh(m)
	m.hero.gesture_for("take", .68)
	m.checkpoint()
	return true
