extends SceneTree


# Deliver real app lifecycle notifications. Successful close exits via game/main.gd.
func _initialize():
	if (
		not OS.get_environment("XDG_DATA_HOME")
		or OS.get_environment("XDG_DATA_HOME") != OS.get_environment("ROMA_TEST_HOME")
	):
		quit(2)
		return
	run.call_deferred()


func run():
	var g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("new_hist")
	if g.hud.page == "overwrite":
		g.act("begin_chronicle")
	g.act("physician")
	g.act("skip")
	await physics_frame
	g.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	var before = g.mission.ai.clock
	for i in range(5):
		await physics_frame
	if g.hud.page != "pause" or not g.paused or g.mission.ai.clock != before:
		printerr("FAIL background simulation")
		quit(1)
		return
	g.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
	g.act("play")
	for i in range(3):
		await physics_frame
	if g.mission.ai.clock <= before:
		printerr("FAIL foreground")
		quit(1)
		return
	g.music.play("mail")
	g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var data = g.mission.story.read_slot(0, 11)
	if not data or data.bandages != 3 or not g.paused:
		printerr("FAIL shutdown checkpoint")
		quit(1)
		return
	print("LIFECYCLE pause, resume, close checkpoint OK")
	await create_timer(2.).timeout
	printerr("FAIL close timeout")
	quit(1)
