extends "res://tests/battle.gd"
var preview
var instance
var next := 0.
var index := 0
var elapsed := 0.


func _ready():
	started = Time.get_ticks_msec()
	if OS.get_cmdline_user_args():
		duration = float(OS.get_cmdline_user_args()[0])
	cam.free()
	# The inherited valley has not yet parented its light in _ready.
	world.sun.free()
	world.free()
	instance = preload("res://game/main.tscn").instantiate()
	add_child(instance)
	instance.options.profile = 1
	instance.options.configure(instance.world)
	instance.edit_soldier()
	preview = instance.atelier
	units = [preview.actor]
	load_ms = Time.get_ticks_msec() - started


func _physics_process(dt):
	elapsed += dt
	preview.turn = elapsed * .87
	if elapsed > next:
		next += .37
		if index > 0 and index % 9 == 0:
			preview.tab()
		preview.change(index % 9, 1)
		index += 1
		rounds += 1


func _process(dt):
	if (
		instance.is_processing()
		and begin > 0
		and Time.get_ticks_usec() >= begin + (duration - .5) * 1e6
	):
		instance.set_process(false)
		instance.music._exit_tree()
	super._process(dt)
