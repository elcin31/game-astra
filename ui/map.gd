extends Control
var m


func dot(p: Vector3, c: Color, r: float):
	var pixel := Vector2(size.x * .5 + p.x * 14., clampf((p.z + 44.) * 5.2, 10., size.y - 10.))
	if m.arc:
		pixel = Vector2(size.x * (.5 + p.x / 19.), (p.z + 19.) * size.y / 30.)
	draw_circle(pixel, r, c)


func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color("2d332f"))
	for x in range(0, int(size.x), 35):
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color("3a4139"))
	for y in range(0, int(size.y), 35):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color("3a4139"))
	if m.story.stage < 5:
		draw_line(Vector2(0, 146), Vector2(size.x, 146), Color("385c62"), 46.)
	draw_line(Vector2(size.x * .5, 0), Vector2(size.x * .5, size.y), Color("83694b"), 44.)
	for u in m.roster:
		if u.hp > 0 and u.visible:
			dot(u.position, Color("d36c55") if u.side < 0 else Color("968473"), 4)
	if m.market_open():
		for i in range(4, 9):
			dot(m.trader(i).position, Color("67c8ed"), 7)
	for key in m.Jobs.available(m.story):
		if m.story.cargo.jobs.get(key, 0) < 2:
			dot(m.Jobs.location(m.story, key), Color("94cb70"), 8)
	if m.arc and m.arc.registry.offering:
		for pos in m.arc.registry.points:
			dot(pos, Color("8ed9ce"), 8)
	dot(m.objective(), Color("fcd373"), 9)
	dot(m.hero.position, Color.WHITE, 6)
