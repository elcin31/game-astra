extends RefCounted
# Per-operation orders bind the command perspective to live field and ship state.
const ORDERS = {
	"caesar": ["Сомкнуть строй и выдать запасные пилумы", "Close ranks and issue reserve pila"],
	"antony":
	["Раздать походный паёк и поднять дух отряда", "Distribute field rations and rally the men"],
	"octavian":
	[
		"Взять заём у всадников · народ −1, казна +2",
		"Borrow from the equites · people −1, funds +2"
	],
	"agrippa":
	[
		"Сменить гребцов и ускорить восстановление сил",
		"Relieve the rowers and improve their recovery"
	],
	"augustus":
	["Снарядить лекарей · казна −1, перевязки +2", "Equip the surgeons · funds −1, dressings +2"],
	"tiberius":
	[
		"Вернуть неистраченные средства · доверие −1, казна +1",
		"Recall unspent allowances · trust −1, funds +1"
	],
	"germanicus":
	["Прикрыть фланг и пополнить запас перевязок", "Screen the flank and replenish dressings"]
}


static func eligible(m) -> bool:
	var a = m.story.saga
	var key = m.arc.place[3]
	if key not in ORDERS or a.mode == "line" or a.get("issued", false) or a.get("done", false):
		return false
	match key:
		"octavian":
			return m.story.people > 0 and a.fund <= 997
		"tiberius":
			return a.trust > 0 and a.fund < 999
		"augustus":
			return a.fund > 0 and m.story.bandages < 5
		"agrippa":
			return m.navy != null
		"antony":
			return a.get("morale", 2) < 5 or not a.get("ration", 0)
	return true


static func issue(m):
	if not eligible(m):
		return
	var s = m.story
	var a = s.saga
	var key = m.arc.place[3]
	match key:
		"caesar":
			m.ai.command(5, m.hero.position)
			s.pila = mini(5, s.pila + 2)
		"antony":
			a.ration = 1
			a.morale = mini(5, a.get("morale", 2) + 1)
			m.arc.Company.formation(m)
		"octavian":
			s.people -= 1
			a.fund += 2
		"agrippa":
			m.navy.rowers = 100.
			m.navy.reserve = true
		"augustus":
			a.fund -= 1
			s.bandages = mini(5, s.bandages + 2)
		"tiberius":
			a.trust -= 1
			a.fund += 1
		"germanicus":
			m.ai.command(3, m.hero.position)
			s.bandages = mini(5, s.bandages + 1)
	a.issued = true
	m.cue.emit("mail")
	m.checkpoint()
