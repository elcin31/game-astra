extends RefCounted
# In-person civic missions use a first-person camera. One persistent record per career.
const ROLES = {
	"capitol": "pompey",
	"tarsus": "antony",
	"surety": "antony",
	"basin": "agrippa",
	"harpax": "agrippa",
	"harbour": "caesar",
	"truce": "caesar",
	"triumph": "caesar",
	"petition": "caesar",
	"will": "octavian",
	"pact": "octavian",
	"winter": "octavian",
	"brundisium": "octavian",
	"donations": "octavian",
	"fall": "octavian",
	"ballot": "octavian",
	"consuls": "octavian",
	"settlement": "octavian",
	"marble": "augustus",
	"accounts": "augustus"
}
const POSTS = [Vector3(5, 0, -13), Vector3(-5, 0, 3), Vector3(5, 0, 2)]
const BADGES = [["Сенат", "Senate"], ["Народ", "People"], ["Казна", "Treasury"]]
const SPECIAL = {
	"pompey": ["Поручиться за пленных · казна −1, Сенат +2", "Post bail · funds −1, Senate +2"],
	"antony":
	["Грамота · доверие +1, быстрее вести людей", "Safe conduct · trust +1, faster escort"],
	"agrippa": ["Вторая смена · ускорить работы", "Extra crew · faster field work"],
	"caesar": ["Созыв · позвать людей к себе", "Muster · call the staff to you"],
	"octavian": ["Поручители · казна +2", "Sureties · funds +2"],
	"augustus": ["Отставка · нанять смену без затрат", "Relief · dispatch replacements"]
}
var role := ""
var staff = []
var rally := Vector3.ZERO
var summoned := false
var posts: Node3D
var fixtures = []
const MARKS = [Vector3(-4, 0, 1), Vector3(4, 0, -6), Vector3(-3, 0, -13)]
const DEPTH = [3, 5, 7]
var stakes = []


func survey(m, a):
	if a.state.place != "basin":
		return
	if stakes.is_empty():
		for p in MARKS:
			stakes.append(a.work.item(m.world.zone, "Groma", p, m.world, .84))
	for j in range(3):
		stakes[j].position.y = 0. if j in a.state.get("soundings", []) else -.85


func nearest_mark(m) -> int:
	var chosen = -1
	var d = INF
	for i in range(3):
		if i in m.story.saga.get("soundings", []):
			continue
		var distance = m.hero.position.distance_squared_to(MARKS[i])
		if distance < d:
			d = distance
			chosen = i
	return chosen


func sound(m, a):
	var i = nearest_mark(m)
	if i < 0 or m.hero.position.distance_to(MARKS[i]) > a.radius:
		return
	if not a.state.has("soundings"):
		a.state.soundings = []
	a.state.soundings.append(i)
	survey(m, a)
	m.cue.emit("board")
	if a.state.soundings.size() == 3:
		a.advance(m)
	else:
		m.checkpoint()


static func valid(a, task) -> bool:
	var career = a.get("career", {})
	if not career is Dictionary or not a.get("invoked", false) is bool:
		return false
	for id in career:
		if (
			id not in ["caesar", "octavian", "antony", "agrippa", "pompey"]
			or not career[id] is int
			or career[id] not in range(100)
		):
			return false
	if a.get("invoked", false) and (a.mode == "line" or a.place not in ROLES):
		return false
	if "rally" in a:
		if (
			ROLES.get(a.place) != "caesar"
			or not a.get("invoked", false)
			or not a.rally is Vector3
			or not a.rally.is_finite()
			or a.rally.length() > 32.
		):
			return false
	var sites = a.get("soundings", [])
	if not sites is Array or sites.size() > 3 or (sites and a.place != "basin"):
		return false
	if (
		a.place == "basin"
		and (
			(a.step == 0 and sites)
			or (a.step == 1 and sites.size() == 3)
			or (a.step > 1 and sites.size() != 3)
		)
	):
		return false
	for i in sites:
		if not i is int or i not in range(3) or sites.count(i) != 1:
			return false
	var assigned = a.get("posts", [])
	if not assigned is Array or assigned.size() > 2:
		return false
	if assigned and not task.any(func(t): return t[0] == "staff"):
		return false
	for i in assigned:
		if not i is int or i not in range(3) or assigned.count(i) != 1:
			return false
	if task[a.step][0] == "staff" and assigned.size() == 2:
		return false
	return true


func begin(m):
	if m.story.saga.mode != "line":
		role = ROLES.get(m.story.saga.place, "")
	m.hero.subjective = role != ""
	if role:
		m.hero.picture.hide()
	if "rally" in m.story.saga:
		rally = m.story.saga.rally
		summoned = true
	staff = m.roster.slice(3, 6)


func lineage() -> String:
	return "octavian" if role == "augustus" else role


func rank(a) -> int:
	return a.get("career", {}).get(lineage(), 0)


func complete(a):
	if not role:
		return
	if not a.has("career"):
		a.career = {}
	a.career[lineage()] = mini(99, rank(a) + 1)


func available(a) -> bool:
	if not role or a.state.get("invoked", false):
		return false
	if role == "pompey":
		return a.state.fund > 0 and a.state.senate <= 997
	if role == "antony":
		return a.state.trust < 999
	if role == "agrippa":
		return a.task[0] in ["field", "sound"]
	if role == "octavian":
		return a.state.fund <= 997
	return a.task[0] == "staff"


func power(m, a):
	if not available(a):
		return
	var s = a.state
	s.invoked = true
	match role:
		"pompey":
			s.fund -= 1
			s.senate += 2
			staff[0].gesture_for("salute", .72)
		"antony":
			s.trust += 1
			for member in staff:
				member.gesture_for("salute", .7)
		"agrippa":
			for member in staff:
				member.gesture_for("work", 1.3)
		"caesar":
			summoned = true
			rally = m.hero.position
			s.rally = rally
			for u in staff:
				u.gesture_for("salute", .72)
		"octavian":
			s.fund += 2
		"augustus":
			send(m, a, closest(m, a))
			return
	m.cue.emit("mail")
	m.checkpoint()


func setup(m, a):
	survey(m, a)
	var row = a.place[8].filter(func(t): return t[0] == "staff")
	if not row:
		return
	if not posts:
		posts = Node3D.new()
		m.world.zone.add_child(posts)
		for i in range(3):
			var p = POSTS[i]
			a.work.item(posts, "Crate", p, m.world)
			var item = a.work.item(posts, row[0][5 + i], p + Vector3.UP * .87, m.world, .77)
			fixtures.append(item)
	for i in range(3):
		fixtures[i].visible = i in a.state.get("posts", [])


func closest(m, a) -> int:
	var best = INF
	var pick = -1
	for i in range(3):
		if i in a.state.get("posts", []):
			continue
		var d = m.hero.position.distance_squared_to(staff[i].position)
		if d < best:
			pick = i
			best = d
	return pick


func send(m, a, i: int):
	if i < 0:
		return
	var s = a.state
	if not s.has("posts"):
		s.posts = []
	s.posts.append(i)
	staff[i].gesture_for("salute", .6)
	m.cue.emit("board")
	match i:
		0:
			s.senate = mini(999, s.senate + 1)
		1:
			m.story.people = mini(999, m.story.people + 1)
		2:
			s.fund = mini(999, s.fund + 1)
	setup(m, a)
	if s.posts.size() == 2:
		a.advance(m)
	else:
		m.checkpoint()


func guide(a, i: int, dt: float) -> bool:
	if not posts:
		return false
	var assigned = i in a.state.get("posts", [])
	if not assigned and not summoned:
		return false
	var unit = staff[i]
	var dest: Vector3 = (
		POSTS[i] + Vector3(0, 0, -1.15) if assigned else rally + Vector3((i - 1) * 1.35, 0, -1.45)
	)
	var dir = dest - unit.position
	unit.intent = (dir * 3.).limit_length(2.4 + .12 * mini(5, rank(a.state)))
	unit.face(dir if dir.length() > .12 else Vector3.BACK, dt)
	unit.activity = "work" if assigned and dir.length() < .24 else ""
	return true


func labels(m, a, view, cam):
	var en = int(view.options.english)
	if role:
		view.region += "   ·   " + m.story.Archive.ROLES[role][en] + "  ◆ " + str(rank(a.state))
		view.order = ("Funds  " if en else "Казна  ") + str(a.state.fund)
		if available(a):
			view.order += (
				("    XIII   " if view.options.touch else ("    RB   " if view.pad else "    C   "))
				+ SPECIAL[role][en]
			)
		else:
			view.order = ""
	if a.task[0] == "sound":
		for i in range(3):
			var measured = i in a.state.get("soundings", [])
			var caption = str(DEPTH[i]) + (" cubits" if en else " локт.") if measured else "?"
			m.pin(
				view,
				cam,
				MARKS[i] + Vector3.UP * 2.,
				Color("81c7bb") if measured else view.GOLD,
				caption,
				true
			)
	if a.task[0] != "staff":
		return
	for i in range(3):
		if i not in a.state.get("posts", []):
			m.pin(
				view,
				cam,
				staff[i].position + Vector3.UP * 2.,
				view.GOLD,
				BADGES[i][en] + " +1",
				true
			)
