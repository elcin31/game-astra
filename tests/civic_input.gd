extends "res://tests/run.gd"
# Real game loop, virtual joystick, look and action through the touch dispatcher.
# We select the starting scene and dialogue replies directly. No simulated
# teleports, mission.advance(), manual physics ticks or pose edits along the route.
const ITINERARY = {
	"harbour": ["caesar", "cistern"],
	"brundisium": ["octavian", "basin"],
	"accounts": ["augustus", "nola"]
}


func contact(index: int, point: Vector2, down: bool):
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = down
	g._input(event)


func drag(index: int, point: Vector2, delta: Vector2):
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = point
	event.relative = delta
	g._input(event)


func tap(id: String):
	var spot: Vector3 = g.hud.controls()[id]
	var point := Vector2(spot.x, spot.y)
	contact(2, point, true)
	contact(2, point, false)


func approach(destination := Vector3.INF) -> bool:
	var m = g.mission
	if not destination.is_finite():
		destination = m.objective()
	var area: Vector3 = g.hud.controls().move
	var base := Vector2(area.x, area.y)
	var origin: Vector3 = m.hero.position
	var yaw: float = g.cam.yaw
	var center: Vector2 = g.hud.size * .5
	contact(0, base, true)
	contact(1, center, true)
	drag(1, center + Vector2(40, 0), Vector2(40, 0))
	var initial: float = origin.distance_to(destination)
	for tick in range(610):
		var offset: Vector3 = destination - m.hero.position
		if offset.length() <= 1.65:
			break
		var steer := offset.normalized().rotated(Vector3.UP, -g.cam.yaw)
		drag(0, base + Vector2(steer.x, steer.z) * area.z * .77, Vector2.ZERO)
		await physics_frame
	contact(1, center, false)
	contact(0, base, false)
	expect(g.hud.stick == Vector2.ZERO and g.hud.fingers.is_empty(), "release both fingers")
	expect(g.cam.yaw != yaw, "pan while walking")
	if initial > 3.:
		expect(m.hero.position.distance_to(origin) > 1., "walk from stick")
	return m.hero.position.distance_to(destination) <= m.arc.radius


func episode(id: String):
	var m = g.mission
	m.Annals.travel(m, id)
	g.act("skip")
	await process_frame
	await process_frame
	var role: String = ITINERARY[id][0]
	var before: int = m.arc.mandate.rank(m.story.saga)
	var key: String = m.arc.mandate.lineage()
	var restored := false
	var used := false
	var steps := 0
	expect(m.arc.mandate.role == role and m.hero.subjective, "enter " + id)
	for attempt in range(12):
		if m.story.saga.place != id:
			break
		if g.hud.page == "debate":
			g.act("vote1")
		elif g.hud.page == "evidence":
			g.act("record")
		elif g.hud.page == "play":
			var act: String = m.arc.task[0]
			var buttons = g.hud.controls()
			expect("use" in buttons and "hit" not in buttons, "civilian toolbar")
			if not used and "orders" in buttons:
				tap("orders")
				expect(m.story.saga.get("invoked", false), "tap " + role)
				used = true
			else:
				if not await approach():
					expect(false, "unreachable " + id + " " + act + " from " + str(m.hero.position))
					return
				tap("use")
				steps += 1
		else:
			expect(false, "unexpected page " + g.hud.page)
			return
		await process_frame
		if not restored and m.story.saga.get("posts", []).size() == 1:
			var checkpoint = m.story.read_slot(0, 11)
			expect(checkpoint.saga.posts == m.story.saga.posts, id + " assignment")
			g.launch(checkpoint)
			await process_frame
			await process_frame
			expect(m.story.saga.invoked and "orders" not in g.hud.controls(), "one use")
			expect(m.arc.mandate.rank(m.story.saga) == before and m.hero.subjective, "resume")
			restored = true
	var saved := Dictionary(m.story.read_slot(0, 11))
	expect(used and restored and steps > 1, "interact " + id)
	expect(
		saved.saga.place == ITINERARY[id][1] and m.hero.subjective == (id == "brundisium"),
		"role at destination"
	)
	expect(saved.saga.get("career", {}).get(key, -1) == before + 1, "career " + role)
	print(
		"INPUT ",
		id,
		" ",
		role,
		" actions=",
		steps,
		" resume=",
		restored,
		" career=",
		saved.saga.get("career", {})
	)
	g.act("skip")


func run():
	g = preload("res://game/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.options.touch = true
	g.options.profile = 1
	g.options.configure(g.world)
	for left in [false, true]:
		g.options.southpaw = left
		g.options.english = left
		g.options.size = 1.16 if left else .8
		g.launch()
		var s = g.mission.story
		s.saga = s.Archive.begin("hist")
		s.path = s.Archive.PATHS.hist
		for place in ITINERARY:
			await episode(place)
			if errors:
				break
		expect(g.mission.story.saga.get("career", {}) == {"caesar": 1, "octavian": 2}, "lineage")
		if errors:
			break
	g.music.silence()
	print("CIVIC_INPUT ", checks, " FAILED ", errors)
	quit(int(errors > 0))
