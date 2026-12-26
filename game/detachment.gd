extends RefCounted

# Equipment issued by the cohort expires when leaving the theatre.
const FIELD = ["africa", "hispania", "philippi", "rhine", "mutiny", "refuge"]
const RIDING = ["africa", "hispania", "philippi"]


static func formation(m):
	var s = m.story
	if not m.arc:
		return
	var state = s.saga
	for i in [1, 2]:
		var u = m.roster[i]
		var spear = state.get("spears", false)
		u.archetype = "spearman" if spear else "regular"
		u.outfit.kit[6] = 2 if spear else 0
		u.outfit.blade.mesh = u.outfit.pieces.Hasta if spear else u.outfit.pieces.Blade0
		u.reach = 2.52 if spear else 2.05
		u.perks[0] = state.get("morale", 2)
		u.perks[6] = 1 if state.get("ration", 0) > 0 else 0
	if state.get("field", "") == "bow" and not m.hero.outfit.bow:
		m.hero.set_archer()
	if state.get("field", "") == "ride" and not m.hero.horse:
		m.hero.mount_horse(m.world.land)


static func can_choose(m) -> bool:
	return (
		not m.navy
		and not m.story.combat()
		and m.arc
		and m.story.saga.place in FIELD
		and m.story.saga.step == 0
	)


static func issue(m, key: String):
	if key == "commander":
		preload("res://game/command.gd").issue(m)
		return
	if not can_choose(m):
		return
	var a = m.story.saga
	if key == "spears":
		a.spears = not a.get("spears", false)
	elif key in ["bow", "ride"] and not a.get("field", ""):
		if key == "ride" and not a.place in RIDING:
			return
		a.field = key
	elif key == "ration" and m.story.coins >= 3 and not a.get("ration", 0):
		a.ration = 1
		m.story.coins -= 3
		a.morale = mini(5, a.get("morale", 2) + 1)
	else:
		return
	formation(m)
	m.checkpoint()


static func leave(m):
	var a = m.story.saga
	var losses = 0
	for u in m.friends:
		if u != m.hero and u.hp <= 0:
			losses += 1
	a.losses = a.get("losses", 0) + losses
	a.morale = clampi(a.get("morale", 2) + (1 if not losses else -losses), 0, 5)
	a.ration = 0
	if losses:
		a.fund = maxi(0, a.fund - losses)
		m.story.loyalty = maxi(0, m.story.loyalty - 1)
