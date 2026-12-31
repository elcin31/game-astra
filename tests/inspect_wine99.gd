extends SceneTree
# Read primary files copied from the disposable Xvfb/Wine test after each exit.
const Ledger = preload("res://game/chronicle.gd")
const Office = preload("res://game/mandate.gd")
var ledger = Ledger.new()
var checks = 0
var errors = 0


func expect(ok: bool, what: String):
	checks += 1
	if not ok:
		printerr("FAIL ", what)
		errors += 1


func _initialize():
	var directory = OS.get_cmdline_user_args()[0]
	var before = directory.path_join("init")
	var after = directory.path_join("cold")
	for chronicle in ["history", "alternative"]:
		for n in range(1, 4):
			var name = "roma_" + chronicle + "_" + str(n)
			var slot = ledger.read_one(before.path_join(name), 11)
			expect(
				not slot.is_empty() and slot == ledger.read_one(after.path_join(name), 11),
				"unchanged " + name
			)
	var old = ledger.read_one(before.path_join("roma_history_1"), 11)
	var first = ledger.read_one(before.path_join("roma_history_0"), 11)
	var second = ledger.read_one(after.path_join("roma_history_0"), 11)
	var basin = ledger.read_one(after.path_join("roma_alternative_0"), 11)
	var prior = ledger.read_one(before.path_join("roma_alternative_2"), 11)
	for row in [first, second, basin]:
		var expected = "caesar" if row == first or row == second else "agrippa"
		expect(row.saga.mode == ("hist" if expected == "caesar" else "alt"), "mode")
		expect(Office.identity(row.saga.mode, row.saga.place) == expected, "role")
		expect(row.saga.get("invoked", false), "action")
		expect(row.get("orbit", Vector3.INF).is_finite(), "view")
		print(
			"WINDOWS ",
			row.saga.mode,
			" ",
			row.saga.place,
			" ",
			expected,
			" step=",
			row.saga.step,
			" posts=",
			row.saga.get("posts", []),
			" coins=",
			row.coins,
			" view=",
			row.get("orbit"),
			" position=",
			row.army[0][0]
		)
	expect(old.saga.step == 0 and old.saga.get("posts", []).is_empty(), "old slot")
	expect(not "orbit" in old and not "orbit" in prior, "previous schema")
	expect(
		first.saga.place == "harbour" and first.saga.step == 0 and first.saga.posts.size() == 1,
		"appointment"
	)
	expect(first.coins == old.coins and second.coins == old.coins + 2, "award")
	expect(second.saga.place == "harbour" and second.saga.step == 1, "progress")
	expect(first.cargo == old.cargo and second.cargo == old.cargo, "inventory")
	expect(
		(
			prior.saga.place == "basin"
			and basin.saga.place == "basin"
			and basin.saga.step == prior.saga.step
		),
		"port"
	)
	expect(prior.cargo == basin.cargo and prior.coins == basin.coins, "port inventory")
	var moved = ledger.read_one(directory.path_join("drive/roma_alternative_0"), 11)
	var reloaded = ledger.read_one(directory.path_join("recheck/roma_alternative_0"), 11)
	var distance = moved.army[0][0].distance_to(basin.army[0][0])
	var shift = moved.army[0][0].distance_to(reloaded.army[0][0])
	print("WINDOWS Agrippa travel_m=", distance, " after_restart_delta_m=", shift)
	expect(distance > .01, "moved in third process")
	expect(shift < .01, "same point in fourth process")
	expect(
		(
			moved.saga.place == "basin"
			and moved.saga.mode == "alt"
			and moved.saga.get("invoked", false)
		),
		"extra crew"
	)
	expect(
		moved.saga.step == reloaded.saga.step and moved.saga.place == reloaded.saga.place,
		"same episode"
	)
	expect(moved.cargo == reloaded.cargo and moved.coins == reloaded.coins, "goods on restart")
	print("WINE99 ", checks, " FAILED ", errors)
	quit(int(errors > 0))
