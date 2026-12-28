extends SceneTree
# Parse the original synthetic profiles from the EXE test. No writes to user://.
const Storage = preload("res://game/chronicle.gd")


func _initialize():
	var args = OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(2)
		return
	var reader = Storage.new()
	var manual := []
	for phase in ["landing", "first"]:
		reader.path = args[0].path_join(phase).path_join("roma_history_")
		var slots = []
		for i in range(4):
			var data = reader.read_one(reader.path + str(i), 11)
			if not data or data.saga.mode != "hist":
				printerr("FAIL invalid profile ", phase, " ", i)
				quit(3)
				return
			slots.append(data)
		var auto = slots[0]
		var harbour = slots[1]
		var old = slots[2]
		var nile = slots[3]
		var ok = old.stage == 4 and nile.saga.place == "nile" and nile.saga.step == 4
		ok = ok and harbour.saga.place == "harbour" and harbour.saga.step == 0
		ok = ok and harbour.coins == nile.coins + 2 and harbour.bandages == nile.bandages + 1
		ok = ok and harbour.saga.flags.court == nile.saga.flags.court
		ok = ok and harbour.cargo == nile.cargo and auto.cargo == harbour.cargo
		ok = ok and auto.coins == harbour.coins and auto.saga.place == "harbour"
		if phase == "landing":
			manual = slots.slice(1)
			ok = ok and auto == harbour and not auto.saga.get("posts", [])
		else:
			ok = ok and slots.slice(1) == manual and auto.saga.get("posts", []) == [1]
			ok = ok and auto.people == harbour.people + 1
		print(
			"EXE files ",
			phase,
			" coins ",
			nile.coins,
			" -> ",
			auto.coins,
			" posts ",
			auto.saga.get("posts", []),
			" OK ",
			ok
		)
		if not ok:
			quit(4)
			return
	quit(0)
