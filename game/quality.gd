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
var opacity := 1.
var shake := true
var southpaw := false
var reverse := false
var overlay := false
var fine := {
	"pixels": -1,
	"textures": -1,
	"shadows": -1,
	"leaves": -1,
	"distance": -1,
	"locals": -1,
	"particles": -1,
	"poses": -1,
	"reflection": -1,
	"fx": -1,
	"fps": -1
}
var config := ConfigFile.new()


func load_options():
	if config.load("user://options.cfg") == OK:
		for k in ["shake", "reverse", "southpaw", "overlay", "touch"]:
			set(k, bool(config.get_value("game", k, get(k))))
		opacity = clampf(float(config.get_value("game", "opacity", 1.)), .35, 1)
		for k in fine:
			fine[k] = clampi(int(config.get_value("custom", k, -1)), -1, 3)
		profile = clampi(int(config.get_value("video", "profile", 0)), 0, 4)
		english = bool(config.get_value("game", "english", false))
		size = clampf(float(config.get_value("game", "size", 1.)), .8, 1.4)
		sensitivity = clampf(float(config.get_value("game", "sensitivity", 1.)), .5, 2.)
		volume = clampf(float(config.get_value("game", "volume", .64)), 0, 1)


func store():
	config.set_value("video", "profile", profile)
	for k in fine:
		config.set_value("custom", k, fine[k])
	for key in [
		"opacity",
		"shake",
		"reverse",
		"southpaw",
		"overlay",
		"touch",
		"english",
		"sensitivity",
		"size",
		"volume"
	]:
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
	scale = SCALES[tier("pixels")]
	bad = 0
	good = 0
	frames = 0
	time = 0
	apply(world)


func tier(prop: String) -> int:
	return fine[prop] if fine[prop] >= 0 else level


func apply(world):
	Engine.max_fps = [30, 30, 60, 60][tier("fps")]
	var v = world.get_viewport()
	v.scaling_3d_scale = scale
	v.msaa_3d = [0, 0, 1, 2][tier("fx")]
	v.texture_mipmap_bias = [.93, .42, 0., -.25][tier("textures")]
	world.sun.shadow_enabled = tier("shadows") > 0
	world.sun.directional_shadow_max_distance = [16, 23, 36, 49][tier("shadows")]
	world.light_limit = [0, 1, 2, 3][tier("particles")]
	world.rate = [1.57, 1.22, 1., .75][tier("poses")]
	world.population = [2, 4, 6, 8][tier("locals")]
	world.horizon = [79., 108., 147., 192.][tier("distance")]
	world.glint = [.15, .42, .76, 1.][tier("reflection")]
	world.shore_detail = tier("reflection")
	if world.zone:
		var coast = world.zone.get_node_or_null("Shore")
		if coast:
			coast.mesh = preload("res://world/theatre.gd").water_mesh(world.shore_detail)
	for water in world.water:
		water.set_shader_parameter("glint", world.glint)
	for mm in world.tufts:
		mm.visible_instance_count = [82, 151, 226, 300][tier("leaves")]
	for fx in world.fires:
		fx.detail(tier("particles"))
	for torch in world.dressing.lamps:
		torch.detail(mini(1, tier("particles")))
	world.env.adjustment_enabled = tier("fx") > 0
	world.env.adjustment_contrast = 1.025
	world.env.adjustment_saturation = .94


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
	elif good >= 6 and scale < SCALES[tier("pixels")]:
		scale = minf(SCALES[tier("pixels")], scale + .04)
		good = 0
		apply(world)
