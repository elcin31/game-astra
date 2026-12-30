extends RefCounted
# In canvas units. A caption and its diamond always move as one.
const TOP := 154.
const GAP := 6.
var occupied: Array[Rect2] = []
var widths := {}
var frame: Vector2


func begin(view, controls: Dictionary):
	frame = view.size
	occupied.clear()
	for circle in controls.values():
		var extent: Vector2 = Vector2.ONE * (circle.z + 7.)
		occupied.append(Rect2(Vector2(circle.x, circle.y) - extent, extent * 2.))
	if view.prompt or view.sailing or view.ttl > 0.:
		var y := 196. if view.ttl > 0. else 139.
		var w := 310. if view.sailing or view.ttl > 0. else 161.
		occupied.append(Rect2(frame.x * .5 - w, frame.y - y, 2. * w, y))


func width(font: Font, caption: String) -> float:
	if not widths.has(caption):
		if widths.size() >= 128:
			widths.clear()
		widths[caption] = maxf(
			16., ceilf(font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x * .5) + 6.
		)
	return widths[caption]


# Start at the projection. Skip over forbidden vertical intervals in one
# step, preferring the nearest free space above or below the projection.
func place(point: Vector2, half: float) -> Vector2:
	var h := Vector2(half, 39.)
	var size := Vector2(half * 2., 54.)
	var origin := point.clamp(Vector2(half + GAP, TOP), frame - Vector2(half + GAP, 26.))
	var best := INF
	var pick := origin
	for x in [origin.x, frame.x * .5, frame.x * .33, frame.x * .67]:
		if absf(x - origin.x) >= best:
			continue
		for direction in [-1, 1]:
			var p := Vector2(x, origin.y)
			while p.y >= TOP and p.y <= frame.y - 26.:
				var cost := p.distance_squared_to(origin)
				if cost >= best * best:
					break
				var bounds := Rect2(p - h, size)
				var valid := true
				for area in occupied:
					if area.intersects(bounds):
						p.y = (
							area.position.y - 15. - GAP if direction < 0 else area.end.y + 39. + GAP
						)
						valid = false
						break
				if valid:
					best = sqrt(cost)
					pick = p
					break
	occupied.append(Rect2(pick - h, size))
	return pick
