extends RefCounted
enum Stage {
	CAMP,
	BRIDGE,
	BATTLE,
	ROAD,
	END,
	COUNCIL,
	MARKET,
	DELIVERY,
	FINISHED,
	VANGUARD,
	SIEGE,
	PURSUIT,
	VICTORY,
	VOYAGE,
	ESCAPED,
	SCRIBE,
	PETITION,
	DECREE,
	SETTLED,
	COLOURS,
	RETREAT,
	WITHDRAWN,
	RESERVE,
	CHARGE,
	CHAPTER
}
const VERSION := 6
const Archive = preload("res://game/legacy.gd")
var saga: Dictionary = {}
const Market = preload("res://game/market.gd")
var cargo := Market.fresh()
var service: Dictionary = {}
var stage := Stage.CAMP
var escort := false
var pila := 2
var grain := 0
var levy := false
var treasury := 0
var decree := ""
var coins := 4
var loyalty := 0
var people := 0
var herbs := false
var peace := false
var bandages := 1
var fleet: Dictionary = {}
var path := "user://roma_"


func enlist(with_men: bool):
	if stage != Stage.CAMP:
		return
	escort = with_men
	if escort:
		loyalty += 1
	else:
		coins += 12
	stage = Stage.BRIDGE


func bargain(pay: bool) -> bool:
	if stage != Stage.BRIDGE:
		return false
	if pay and coins < 12:
		return false
	if pay:
		coins -= 12
		people += 2
		peace = true
		stage = Stage.ROAD
	else:
		stage = Stage.BATTLE
	return true


func complete():
	if stage == Stage.ROAD:
		coins += 8
		loyalty += 1
		stage = Stage.END


func capture(roster: Array, order: int, anchor: Vector3) -> Dictionary:
	var army := []
	for unit in roster:
		army.append([unit.position, unit.rotation.y, unit.hp, unit.stamina])
	return {
		"saga": saga.duplicate(true),
		"treasury": treasury,
		"decree": decree,
		"fleet": fleet.duplicate(true),
		"version": VERSION,
		"cargo": cargo.duplicate(true),
		"service": service.duplicate(true),
		"pila": pila,
		"stage": stage,
		"grain": grain,
		"levy": levy,
		"escort": escort,
		"coins": coins,
		"loyalty": loyalty,
		"people": people,
		"herbs": herbs,
		"peace": peace,
		"bandages": bandages,
		"army": army,
		"order": order,
		"anchor": anchor
	}


func restore(data: Dictionary, roster: Array):
	saga = data.get("saga", {}).duplicate(true)
	path = Archive.PATHS[saga.get("mode", "line")]
	service = data.get("service", {}).duplicate(true)
	cargo = data.get("cargo", Market.fresh()).duplicate(true)
	if not data.has("cargo") and service:
		cargo.issued = service.gear.duplicate()
	treasury = data.get("treasury", 0)
	decree = data.get("decree", "")
	fleet = data.get("fleet", {}).duplicate(true)
	pila = data.get("pila", 2)
	grain = data.get("grain", 0)
	levy = data.get("levy", false)
	for k in ["stage", "escort", "coins", "loyalty", "people", "herbs", "peace", "bandages"]:
		set(k, data[k])
	for i in range(roster.size()):
		var u = roster[i]
		var row = data.army[i]
		u.position = row[0]
		u.rotation.y = row[1]
		u.hp = row[2]
		u.stamina = row[3]
		if u.hp <= 0:
			u.collision_mask = 0
			u.collision_layer = 0


func valid(data: Variant, count: int) -> bool:
	if not data is Dictionary or data.get("version") not in [1, 2, 3, 4, 5, VERSION]:
		return false
	# Optional for pre-0.9.9 files. Invalid view data must not poison camera transforms.
	if "orbit" in data:
		var v = data.orbit
		if (
			not v is Vector3
			or not v.is_finite()
			or absf(v.x) > PI + .00001
			or v.y < -.27001
			or v.y > .91001
			or v.z < 1.69999
			or v.z > 5.50001
		):
			return false
	if not Archive.valid(data) or not valid_transfer(data):
		return false
	if data.get("saga", {}).get("place", ""):
		var book = preload("res://game/books/catalog.gd").scene(data.saga.place)
		if (
			book[8][data.saga.step][0] == "sea"
			and not preload("res://game/naval.gd").valid(data.get("fleet"))
		):
			return false
	if (data.version >= 3 or data.has("cargo")) and not Market.valid(data.get("cargo")):
		return false
	if not preload("res://game/service.gd").valid(data.get("service", {})):
		return false
	if (
		data.has("hour")
		and (not data.hour is float or not is_finite(data.hour) or data.hour < 0 or data.hour >= 24)
	):
		return false
	for k in ["stage", "coins", "loyalty", "people", "bandages", "order"]:
		if not data.get(k) is int or data[k] < 0 or data[k] > 999:
			return false
	for k in ["escort", "herbs", "peace"]:
		if not data.get(k) is bool:
			return false
	if data.stage > Stage.END:
		if not data.get("grain") is int or not data.get("levy") is bool:
			return false
		if data.grain < 0 or data.grain > 2:
			return false
	if not data.get("pila", 2) is int or data.get("pila", 2) not in range(6):
		return false
	if data.stage >= Stage.SCRIBE:
		if not data.get("treasury") is int or data.treasury not in [0, 4, 12]:
			return false
		if data.get("decree") not in ["", "wages", "breadline", "both"]:
			return false
	if (
		data.stage in [Stage.VOYAGE, Stage.ESCAPED]
		and not preload("res://game/naval.gd").valid(data.get("fleet"))
	):
		return false
	if data.stage > Stage.CHAPTER or data.order > 5 or not data.get("anchor") is Vector3:
		return false
	if not data.get("army") is Array or data.army.size() != count:
		return false
	for row in data.army:
		if not row is Array or row.size() != 4 or not row[0] is Vector3 or not row[0].is_finite():
			return false
		if (
			not row[1] is float
			or not is_finite(row[1])
			or not row[2] is int
			or row[2] not in range(101)
		):
			return false
		if not row[3] is float or not is_finite(row[3]) or row[3] < 0 or row[3] > 100:
			return false
	return count > 0 and data.army[0][2] > 0


# An optional commit record in the existing v6 envelope. Only a legal successor
# of the just completed mission is accepted. A resumed transfer never re-awards.
func valid_transfer(data: Dictionary) -> bool:
	if not data.has("destination"):
		return true
	var a = data.get("saga", {})
	var dest = data.destination
	if not a.get("place", ""):
		return (
			(data.stage == 24 and dest == "nile")
			or (data.stage in [21, 24] and a.get("mode") == "alt" and dest == "reserve")
		)
	var entry = preload("res://game/books/catalog.gd").route(a)
	if a.step != entry[8].size() - 1 or a.get("done", false):
		return false
	var next = "refuge" if a.place == "ides" and a.flags.get("rescue") == 0 else entry[4]
	return next != "" and dest == next


func read_one(file: String, count: int) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var f := FileAccess.open(file, FileAccess.READ)
	if not f or f.get_length() < 65 or f.get_length() > 65536:
		return {}
	var checksum := f.get_buffer(64).get_string_from_ascii()
	var payload := f.get_buffer(f.get_length() - 64)
	if payload.hex_encode().sha256_text() != checksum:
		return {}
	var data = bytes_to_var(payload)
	return data if valid(data, count) else {}


func read_slot(slot: int, count: int) -> Dictionary:
	var file := path + str(slot)
	var data := read_one(file, count)
	for suffix in ["", ".bak"]:
		if suffix:
			data = read_one(file + suffix, count)
		if data:
			var mode = data.get("saga", {}).get("mode", "line")
			if path not in Archive.PATHS.values() or path == Archive.PATHS[mode]:
				return data
	return {}


func save(slot: int, data: Dictionary) -> bool:
	var count: int = data.army.size()
	if not valid(data, count):
		return false
	var file := ProjectSettings.globalize_path(path + str(slot))
	var tmp := file + ".new"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f:
		return false
	var payload := var_to_bytes(data)
	f.store_buffer(payload.hex_encode().sha256_text().to_ascii_buffer())
	f.store_buffer(payload)
	f.flush()
	var complete := f.get_error() == OK and f.get_position() == 64 + payload.size()
	f.close()
	if not complete or not read_one(tmp, count):
		return false
	if read_one(file, count):
		if DirAccess.rename_absolute(file, file + ".bak") != OK:
			return false
	elif FileAccess.file_exists(file):
		if DirAccess.remove_absolute(file) != OK:
			return false
	if DirAccess.rename_absolute(tmp, file) == OK:
		return true
	# On interruption read_slot also recovers the backup without modifying it.
	if not FileAccess.file_exists(file) and read_one(file + ".bak", count):
		DirAccess.copy_absolute(file + ".bak", file)
	return false


func city_action(id: String) -> bool:
	match stage:
		Stage.SCRIBE:
			if id != "listen":
				return false
			treasury = 12
			stage = Stage.PETITION
		Stage.PETITION:
			if id != "ledger":
				return false
			stage = Stage.DECREE
		Stage.DECREE:
			if id == "both":
				if people < 3 or coins < 4:
					return false
				coins -= 4
				people += 2
				loyalty += 2
				treasury = 0
			elif id == "wages":
				treasury -= 8
				people = maxi(0, people - 1)
				loyalty += 2
			elif id == "breadline":
				treasury -= 8
				people += 2
				loyalty = maxi(0, loyalty - 1)
			else:
				return false
			decree = id
			stage = Stage.SETTLED
		Stage.COUNCIL:
			if id not in ["charter", "levy"]:
				return false
			levy = id == "levy"
			if levy:
				loyalty += 1
			else:
				people += 1
			stage = Stage.MARKET
		Stage.MARKET:
			var price := 8 if peace else 12
			if id == "trade" and coins >= price:
				coins -= price
				grain = 2
				people += 1
			elif id == "seize" and levy:
				grain = 2
				people = maxi(0, people - 2)
			elif id == "portion":
				grain = 1
				people += 2
			else:
				return false
			stage = Stage.DELIVERY
		Stage.DELIVERY:
			if id != "deliver":
				return false
			loyalty += grain - 1
			bandages += grain
			coins += 2 * grain
			stage = Stage.FINISHED
		_:
			return false
	return true


func combat() -> bool:
	return (
		saga.get("battle", false)
		or stage in [Stage.BATTLE, Stage.SIEGE, Stage.COLOURS, Stage.RETREAT, Stage.CHARGE]
	)
