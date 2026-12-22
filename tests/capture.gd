extends SceneTree
# Run in a disposable XDG_DATA_HOME. This script starts a fresh game.
var game
func _initialize():run.call_deferred()
func shot(key:String):
	for i in range(4):await process_frame
	await RenderingServer.frame_post_draw
	var pic:=root.get_texture().get_image()
	print(key," ",pic.get_size())
	pic.save_png("res://build/"+key+".png")
func run():
	game=preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.options.profile=3
	game.options.configure(game.world)
	await shot("title")
	game.launch()
	var m=game.mission
	var h=m.hero
	await shot("march")
	h.position.z=1.42
	game.act("use")
	await shot("brief")
	game.act("men")
	h.position.z=-14.4
	game.cam.yaw=.75
	game.cam.pitch=.22
	game.options.touch=true
	await shot("river")
	game.options.touch=false
	game.cam.yaw=0
	h.position.z=-22.9
	game.act("use")
	game.act("fight")
	await shot("duel")
	game.page("pause")
	game.act("journal")
	await shot("journal")
	game.music._exit_tree()
	for i in range(4):await process_frame
	quit()
