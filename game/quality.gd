extends RefCounted
const PRESETS := ["Auto", "Low", "Medium", "High", "Ultra"]
const SCALES := [.7, .85, 1., 1.]
var profile := 0
var level := 0
var time := 0.
var frames := 0
var bad := 0
var good := 0
var sensitivity := 1.
var size := 1.
var english := false
var volume := .64
var touch := OS.has_feature("mobile")
var scale := 1.
var config := ConfigFile.new()


func load_options():
	if config.load("user://options.cfg") == OK:
		profile = clampi(int(config.get_value("video", "profile", 0)), 0, 4)
		english = bool(config.get_value("game", "english", false))
		size = clampf(float(config.get_value("game", "size", 1.)), .8, 1.4)
		sensitivity = clampf(float(config.get_value("game", "sensitivity", 1.)), .5, 2.)
		volume = clampf(float(config.get_value("game", "volume", .64)), 0, 1)


func store():
	config.set_value("video", "profile", profile)
	for key in ["english", "sensitivity", "size", "volume"]:
		config.set_value("game", key, get(key))
	config.save("user://options.cfg")


func configure(world):
	level = profile - 1
	if profile == 0:
		var ram := int(OS.get_memory_info().get("physical", 0))
		var gpu := RenderingServer.get_video_adapter_name().to_lower()
		level = 1 if OS.has_feature("mobile") else 2
		if (
			(ram > 0 and ram < 4500000000)
			or OS.get_processor_count() < 5
			or "llvmpipe" in gpu
			or "adreno (tm) 610" in gpu
		):
			level = 0
		if level == 1 and ram > 7500000000 and OS.get_processor_count() >= 8:
			level = 2
	scale = SCALES[level]
	bad = 0
	good = 0
	frames = 0
	time = 0
	apply(world)


func apply(world):
	Engine.max_fps = 30 if level < 2 else 60
	world.get_viewport().scaling_3d_scale = scale
	world.get_viewport().msaa_3d = [0, 0, 1, 2][level]
	world.sun.shadow_enabled = level > 0
	world.sun.directional_shadow_max_distance = [16, 23, 36, 49][level]
	for mm in world.tufts:
		mm.visible_instance_count = [102, 175, 245, 300][level]
	for fx in world.fires:
		fx.amount_ratio = [.4, .65, .85, 1.][level]


func sample(dt: float, world):
	if profile != 0:
		return
	time += dt
	frames += 1
	if time < 4:
		return
	var fps := frames / time
	time = 0
	frames = 0
	bad = bad + 1 if fps < Engine.max_fps * .83 else 0
	good = good + 1 if fps >= Engine.max_fps * .96 else 0
	if bad >= 2:
		if scale > .61:
			scale = maxf(.6, scale - .08)
		elif level > 0:
			level -= 1
		bad = 0
		apply(world)
	elif good >= 6 and scale < SCALES[level]:
		scale = minf(SCALES[level], scale + .04)
		good = 0
		apply(world)
