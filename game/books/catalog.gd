extends RefCounted
const VariantRoute = preload("res://game/books/alternative.gd")
const Mandates = preload("res://game/books/mandates.gd")
const Commanders = preload("res://game/books/commanders.gd")
const BOOKS = [
	Commanders,
	Mandates,
	preload("res://game/books/operations.gd"),
	VariantRoute,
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
	if not preload("res://game/cydnus.gd").valid(a):
		return false
	if not preload("res://game/registry.gd").valid(a):
		return false
	if not preload("res://game/mandate.gd").valid(a, place[8]):
		return false
	if (
		a.mode != "alt"
		and (a.place in ["strait", "ballot"] or "fleet_side" in a.flags or "restore" in a.flags)
	):
		return false
	if (
		a.mode != "alt"
		and (
			a.place in Commanders.POMPEY
			or a.place in ["wake", "arrears"]
			or "ford" in a.flags
			or "clemency" in a.flags
		)
	):
		return false
	if a.place in ["wedge", "capitol"] and not "ford" in a.flags:
		return false
	if a.place == "wake" and (a.flags.get("fleet_side") != 1 or not "grainpeace" in a.flags):
		return false
	if a.place == "arrears" and (a.flags.get("restore") != 1 or not "audit" in a.flags):
		return false
	if a.place in Mandates.EAST and a.flags.get("fleet_side") != 1:
		return false
	if a.place in Mandates.REPUBLIC and a.flags.get("restore") != 1:
		return false
	if a.get("done", false) and (place[4] or a.step != place[8].size() - 1):
		return false
	if not preload("res://game/fieldwork.gd").valid(a):
		return false
	if a.place == "asylum" and (a.mode != "alt" or a.flags.get("oars") != 0):
		return false
	if a.mode != "alt" and (a.place in VariantRoute.MAP or "rescue" in a.flags):
		return false
	if a.place in VariantRoute.MAP and a.flags.get("rescue") != 0:
		return false
	if a.get("field", "") not in ["", "bow", "ride"] or not a.get("spears", false) is bool:
		return false
	for k in ["morale", "losses", "ration"]:
		if not a.get(k, 0) is int or a.get(k, 0) < 0 or a.get(k, 0) > 999:
			return false
	for key in a.seen:
		if not key is String:
			return false
	if not a.get("issued", false) is bool:
		return false
	if not a.get("done", false) is bool:
		return false
	var kind = place[8][a.step][0]
	if a.battle != (kind in ["guard", "fight", "escape"]):
		return false
	if not a.get("time", 0.) is float or not is_finite(a.get("time", 0.)):
		return false
	for key in a.flags:
		if (
			key != "ravenna"
			and (
				not key is String
				or not vote(key)
				or not a.flags[key] is int
				or a.flags[key] not in [0, 1]
			)
		):
			return false
	return true


# Never modify the shared scenarios. Replay and both timelines may coexist.
static func route(state: Dictionary) -> Array:
	var entry = scene(state.place).duplicate(true)
	if state.mode == "alt":
		# Keep saved 0.9.3 victories terminal. Fresh campaigns must deliver on the promises made.
		if not state.get("done", false):
			if state.place == "consuls":
				entry[4] = "arrears"
			if state.place == "treaty":
				entry[4] = "wake"
		if state.place == "arrears" and state.flags.get("audit") == 0:
			entry[6] = [
				"Счета опубликованы. Большинство ветеранов разошлось. Остались люди, дважды вписавшие свои имена.",
				"After the public audit most veterans went home. Only men who entered their names twice remain."
			]
			entry[8][1][5] = 2
		if state.place == "wake" and state.flags.get("grainpeace") == 0:
			entry[6] = [
				"Казна оплатила фрахт. В Брундизии у причала ждут семьи гребцов. Отведите их к кассе.",
				"The treasury paid the freight. The rowers’ families are waiting in Brundisium. Escort them to the pay chest."
			]
			entry[8][0] = [
				"escort",
				3,
				"Проводите старшего гребца к кассе",
				"Escort the head oarsman to the pay chest",
				-5,
				-11
			]
			entry[8][1] = [
				"take",
				4,
				-2,
				"Проверьте итоговую ведомость",
				"Read the final tally",
				"Знак поставлен против каждого имени. Двадцать семей в списке. Двадцать выплат.",
				"A stamp beside each name. Twenty families on the roll. Twenty payments."
			]
			entry[8][2] = [
				"field",
				1,
				-6,
				"Снимите печать с первого груза",
				"Unseal the first shipment",
				"post",
				"Crate"
			]
		if state.place == "wedge" and state.flags.get("ford") == 0:
			entry[8][1][5] = 3
			entry[6] = [
				"Лучники расчистили дорогу. К броду идут три противника. Продержитесь, пока пройдёт конница.",
				"The archers cleared the road. Three enemies approach the ford. Hold out until the horsemen pass."
			]
		if state.place == "donations":
			entry[4] = "strait"
		if state.place == "strait" and state.flags.get("fleet_side") == 1:
			entry[4] = "breakout"
		if state.place in ["fall", "asylum"]:
			entry[4] = "ballot"
		if state.place == "ballot" and state.flags.get("restore") == 1:
			entry[4] = "urns"
		if state.place == "ides":
			entry[8][-1][4] = "rescue"
		if state.place == "tarsus" and state.flags.get("rescue") == 0:
			var lines = VariantRoute.bridge()
			entry[6] = lines[0]
			entry[7] = lines[1]
	if state.place == "signals" and state.flags.get("bondage") == 0:
		entry[6] = [
			"Гребцы свободны от долга. Двое принесли запасной светильник. Их помощь сэкономила одну долю казны.",
			"Free of the bond, two rowers brought a spare lamp. Their help saved one unit of funds."
		]
	if state.place == "marble" and state.flags.get("reform") == 1:
		entry[4] = "watchfire"
	if state.mode == "alt" and state.place == "fall" and state.flags.get("oars") == 0:
		entry[4] = "asylum"
	if state.place == "brundisium" and state.flags.get("miller") == 0:
		entry[6] = [
			"Из Перузии пришли вьючные мулы. Освобождённый мельник сдержал слово. Солдаты уже делят хлеб у стен Брундизия.",
			"Pack mules have arrived from Perusia. The freed miller kept his word. The men are sharing bread outside Brundisium."
		]
	if state.place == "names" and state.flags.get("widows") == 0:
		entry[6] = [
			"Семьи получили деньги от Августа. Теперь они просят вернуть имена. Проводник узнал на обломке знак своей центурии.",
			"The families have received Augustus’ money. Now they ask for names. A guide recognised his century’s mark on a fragment."
		]
	# A consequence may change the next witness or work site, never the number
	# of saved steps. A missing decision preserves the original 0.9.4 route.
	var steps = entry[8]
	var receipts = state.get("receipts", {})
	preload("res://game/rations.gd").route(steps, state)
	match state.place:
		"mutiny":
			if receipts.get("truce") == 0:
				steps[1][6] = 10
				steps[1][3] = "Удержите дорогу до подхода охраны легатов"
				steps[1][4] = "Hold the road until the legates’ guard arrives"
			elif receipts.get("truce") == 1:
				steps[1][5] -= 1
				steps[1][3] = "Один ветеран сложил меч. Защитите остальных"
				steps[1][4] = "One veteran stood down. Defend the caravan"
		"witnesses":
			if receipts.get("nola") == 0:
				steps[0][1] = 4
				steps[0][2] = 1
				steps[0][3] = "Заберите образец у прибывшего гонца"
				steps[0][4] = "Collect the sample from the returning rider"
			elif receipts.get("nola") == 1:
				steps[0][1] = -4
				steps[0][2] = -8
				steps[0][3] = "Найдите заверенную копию в архиве"
				steps[0][4] = "Recover the certified copy in the archive"
		"triumph":
			if state.flags.get("register") == 0:
				steps[1] = [
					"escort",
					5,
					"Проводите соседа-поручителя к ветеранам",
					"Escort the neighbour who stood surety to the veterans",
					4,
					-5
				]
			elif state.flags.get("register") == 1:
				steps[1] = [
					"escort",
					3,
					"Отведите писца на проверку наделов",
					"Take the clerk to the allotment audit",
					-5,
					-12
				]
		"pact":
			if state.flags.get("bequest") == 0:
				steps[2] = [
					"escort",
					3,
					"Выведите вольноотпущенника через проданный сад",
					"Lead the freedman out through the garden you sold",
					-5,
					6
				]
			elif state.flags.get("bequest") == 1:
				steps[1] = [
					"take",
					5,
					1,
					"Получите копию списка у всадников-заимодавцев",
					"Get a copy of the list from your equestrian creditors",
					"Вместе с распиской вернули список. Имя Цицерона уже на других досках. Его вольноотпущенник ждёт у двери.",
					"They returned the list with your bond. Cicero’s name is already on other tablets. His freedman waits by the door."
				]
		"harpax":
			if state.flags.get("channel") == 1:
				steps[0] = [
					"field",
					5,
					1,
					"Снимите груз с галеры на отмели",
					"Unload the galley on the shoal",
					"post",
					"Crate"
				]
				steps[2] = [
					"escort",
					5,
					"Проведите плотника к облегчённой галере",
					"Take the shipwright to the lightened galley",
					4,
					-2
				]
		"marble":
			if state.flags.get("mandate") == 0:
				steps[0][1] = -4
				steps[0][2] = -11
				steps[0][3] = "Запросите у комиссии Сената счета артели"
				steps[0][4] = "Collect the builders’ accounts from the Senate commission"
			elif state.flags.get("mandate") == 1:
				steps[0][1] = 4
				steps[0][2] = -5
				steps[0][3] = "Сверьте счета артели у своего доверенного"
				steps[0][4] = "Check the builders’ accounts with your own agent"
		"nola":
			if state.flags.get("widows") == 1:
				steps[2] = [
					"cargo",
					-5,
					-10,
					"Заберите у писца показания и письмо Ливии",
					"Collect the depositions and Livia’s letter from the clerk"
				]
				steps[3] = [
					"drop",
					4,
					4,
					"Передайте пакет гонцам у конюшен",
					"Hand the packet to the couriers at the stables"
				]
		"names":
			if state.flags.get("widows") == 0:
				steps[1] = [
					"field",
					5,
					-12,
					"Сделайте для семей оттиск у обозной повозки",
					"Make the families’ impression at the baggage cart",
					"writ",
					"Tablets"
				]
	return entry
