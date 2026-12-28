extends SceneTree
# Structural reachability and handoff legality. No claim of playing 2^N campaigns.
const Campaign = preload("res://game/chronicle.gd")
const Catalog = preload("res://game/books/catalog.gd")
const GATES = ["rescue", "fleet_side", "restore", "oars", "reform", "grainpeace", "audit", "ford"]
var c = Campaign.new()
var checks = 0
var failed = 0
var graph = {}
var paths = {}
var ends = {}
var declared = {}


func check(b: bool, what: String):
	checks += 1
	if not b:
		failed += 1
		printerr("FAIL ", what)


func walk(mode: String, mask: int, first: String):
	var a = Campaign.Archive.begin(mode)
	var sequence = []
	var id = first
	var data = {"stage": 24, "saga": a, "destination": id}
	check(c.valid_transfer(data), mode + first)
	for i in range(100):
		if not id or id in sequence:
			check(false, "cycle or empty destination " + id)
			return
		a.place = id
		a.step = 0
		a.battle = false
		sequence.append(id)
		var entry = Catalog.route(a)
		if not entry:
			check(false, "unknown " + id)
			return
		for task in entry[8]:
			if task[0] == "talk":
				var k = task[4]
				var vote = Catalog.vote(k)
				check(
					vote.size() == 4 and vote[2].size() == 7 and vote[3].size() == 7, "answers " + k
				)
				var bit = GATES.find(k)
				a.flags[k] = int(bit >= 0 and mask & (1 << bit))
		a.step = entry[8].size() - 1
		var dest = "refuge" if id == "ides" and a.flags.get("rescue") == 0 else Catalog.route(a)[4]
		var key = id + "-" + str(dest)
		if not graph.has(id):
			graph[id] = []
		if dest and not dest in graph[id]:
			graph[id].append(dest)
		data.destination = id
		check(not c.valid_transfer(data), "reject self " + key)
		if not dest:
			check(id in ["capitol", "procession", "wake", "arrears"], "ending " + id)
			check(mode == "alt" or id == "procession", "canonical ending")
			paths[mode + " " + ",".join(sequence)] = true
			ends[id] = true
			return
		data.destination = dest
		check(c.valid_transfer(data), "legal transfer " + key)
		id = dest
	check(false, "path too long")


func _initialize():
	for book in Catalog.BOOKS:
		for id in book.MAP:
			check(not declared.has(id), "duplicate " + id)
			declared[id] = true
	for mode in ["hist", "alt"]:
		for mask in range(1 << GATES.size()):
			walk(mode, mask, "nile")
			if mode == "alt":
				walk(mode, mask, "reserve")
	for k in declared:
		check(graph.has(k), "unreachable " + k)
	for mode in ["hist", "alt"]:
		var data = {"saga": Campaign.Archive.begin(mode), "stage": 21, "destination": "reserve"}
		check(c.valid_transfer(data) == (mode == "alt"), "defection " + mode)
		data.destination = "nile"
		check(not c.valid_transfer(data), "skip Pharsalus")
	print("EDGES ", JSON.stringify(graph))
	print("ITINERARIES ", JSON.stringify(paths.keys()))
	print(
		"GRAPH ",
		graph.size(),
		" episodes ",
		paths.size(),
		" itineraries ",
		ends.keys(),
		" checks ",
		checks,
		" FAILED ",
		failed
	)
	quit(int(failed > 0))
