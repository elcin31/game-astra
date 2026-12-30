extends SceneTree
# Read back the isolated Windows test profile with the shipped game decoder.
# Direct read_one checks the primary, without allowing fallback to a backup.
const Storage = preload("res://game/chronicle.gd")


func _initialize():
	var args = OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(2)
		return
	var reader = Storage.new()
	for alt in [false, true]:
		var suffix = "alternative" if alt else "history"
		var stem = args[0].path_join("roma_" + suffix + "_")
		var old = reader.read_one(stem + "3", 11)
		var fresh = reader.read_one(stem + "0", 11)
		var manual = reader.read_one(stem + "2", 11)
		if not old or not manual or not fresh:
			printerr("FAIL missing or invalid primary in ", suffix)
			quit(3)
			return
		var ok = old.cargo.tracking.is_empty() and fresh.cargo.tracking == "vigilia"
		ok = ok and manual.cargo == fresh.cargo
		var distance = manual.army[0][0].distance_to(old.army[0][0])
		ok = ok and distance > .1 and manual.army[0][0].is_equal_approx(fresh.army[0][0])
		for slot in [old, fresh, manual]:
			ok = ok and slot.saga.mode == ("alt" if alt else "hist")
			ok = ok and slot.saga.place == "basin" and slot.saga.step == 1
			ok = ok and slot.saga.soundings == ([1, 2] if alt else [0])
			ok = ok and slot.coins == 39 and slot.cargo.jobs.get("vigilia", 0) == 0
		print(
			"PORT EXE ",
			suffix,
			" readings=",
			fresh.saga.soundings,
			" tracking=",
			fresh.cargo.tracking,
			" denarii=",
			fresh.coins,
			" manual_move_m=",
			distance,
			" ok=",
			ok
		)
		if not ok:
			quit(4)
			return
	quit(0)
