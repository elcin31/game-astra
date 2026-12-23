extends RefCounted
# In-game hour per minute. Update atmosphere at 5 Hz, interpolate sun direction.
var hour := 16.5
var next := 0.
var lanterns: Array[OmniLight3D] = []
var direction: Vector3
var energy: float
var haze: Color
var ambient: float
var limit := 2


func begin(world, at: float):
	hour = at
	next = 0.
	lanterns.clear()
	direction = world.sun.position.normalized()
	energy = world.sun.light_energy
	haze = world.env.fog_light_color
	ambient = world.env.ambient_light_energy
	for i in range(3):
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("ff9c4a")
		lamp.omni_range = 7.6
		lamp.light_energy = 2.7
		lamp.hide()
		world.zone.add_child(lamp)
		lanterns.append(lamp)
	apply(world, Vector3.ZERO)


func tick(dt: float, world, focus: Vector3):
	hour = fmod(hour + dt / 60., 24.)
	next -= dt
	if next <= 0:
		apply(world, focus)
		next = .2


func apply(world, focus: Vector3):
	var a: float = (hour - 6.) * TAU / 24.
	var light := smoothstep(-.17, .29, sin(a))
	var gold := clampf(1. - absf(sin(a)) * 1.13, 0, 1)
	var dir := direction.rotated(Vector3.UP, cos(a) * .32)
	dir.y = maxf(.158, absf(sin(a)) * .95)
	world.sun.position = dir.normalized() * 24.
	world.sun.look_at(Vector3.ZERO)
	world.sun.light_energy = lerpf(.18, energy, light)
	world.sun.light_color = Color("9fbef9").lerp(Color("fff3db").lerp(Color("ffc27a"), gold), light)
	world.env.ambient_light_color = Color("849ed4").lerp(Color("c3d0f9"), light)
	world.env.ambient_light_energy = lerpf(.35, ambient, light)
	world.env.fog_light_color = Color("273b60").lerp(haze, light)
	world.env.sky.sky_material.set_shader_parameter("day", light)
	for torch in world.dressing.lamps:
		torch.visible = light < .83
	var locations: Array[Vector3] = []
	if light < .84:
		if world.town:
			for z in [-12., -3., 5.]:
				for side in [-1, 1]:
					locations.append(Vector3(6.7 * side, 2., z))
		else:
			for fx in world.fires:
				locations.append(fx.position + Vector3.UP * .43)
		locations.sort_custom(
			func(x, y): return x.distance_squared_to(focus) < y.distance_squared_to(focus)
		)
	for i in range(lanterns.size()):
		lanterns[i].visible = i < mini(locations.size(), world.light_limit)
		if lanterns[i].visible:
			lanterns[i].position = locations[i]
			lanterns[i].light_energy = (1. - light) * 3.3


func begin_for_probe(w, at: float, focus: Vector3):
	hour = at
	apply(w, focus)
