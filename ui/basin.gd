extends Control
# Hand-drawn coastline in geographic coordinates. Intended for orientation, not navigation.
const COAST = [
	[
		[-12, 44],
		[-9, 43],
		[-9, 38],
		[-6, 36],
		[-2, 36],
		[0, 38],
		[1, 40],
		[4, 43],
		[7, 43],
		[9, 44],
		[11, 43],
		[12, 42],
		[13, 41],
		[15, 40],
		[16, 38],
		[15.4, 37.8],
		[16, 37.8],
		[17, 39],
		[16.4, 40],
		[18.5, 40],
		[17, 41],
		[15, 42],
		[13, 44],
		[13, 45.5],
		[15, 44.5],
		[17, 43],
		[19, 42],
		[20, 40],
		[21.5, 39],
		[21.4, 38],
		[22.3, 36.4],
		[23.6, 37.3],
		[23.3, 39],
		[22.6, 40.5],
		[24, 40.6],
		[26, 41],
		[29, 41],
		[28, 42],
		[30, 45],
		[40, 48],
		[40, 55],
		[-12, 55]
	],
	[
		[-12, 34],
		[-6, 35.6],
		[-4, 35],
		[0, 36],
		[8, 37],
		[11, 37],
		[10.4, 34],
		[13, 32.5],
		[15, 32],
		[17, 31],
		[20, 30],
		[21, 32.8],
		[23, 32],
		[26, 31.5],
		[29, 31],
		[31, 31.6],
		[33, 31],
		[35, 32],
		[36, 36],
		[34, 36.7],
		[29, 36.2],
		[27, 37.3],
		[26, 39],
		[28, 40.4],
		[32, 41],
		[37, 41.6],
		[40, 42],
		[40, 25],
		[-12, 25]
	],
	[[12.4, 38], [15.5, 38.2], [15.1, 36.6]],
	[[8.1, 41.1], [9.6, 41.4], [9.4, 39], [8.5, 38.9]],
	[[8.8, 43], [9.5, 42.7], [9.2, 41.6]],
	[[23.4, 35.6], [26.3, 35.2], [24.6, 35]]
]
const SITES = {
	"harbour": [29.9, 31.2],
	"winter": [12.4, 43.1],
	"brundisium": [17.95, 40.64],
	"strait": [20.7, 38.9],
	"breakout": [20.7, 38.9],
	"pharos": [29.9, 31.2],
	"treaty": [29.9, 31.2],
	"names": [8.2, 51.],
	"accounts": [14.5, 40.9],
	"cistern": [29.9, 31.2],
	"survey": [12.9, 42.2],
	"signals": [34.9, 36.9],
	"passage": [12.5, 42.0],
	"beach": [20.7, 38.9],
	"asylum": [12.9, 42.2],
	"witnesses": [14.5, 40.9],
	"causeway": [8.2, 51.],
	"nile": [29.9, 31.2],
	"reserve": [22.38, 39.29],
	"wedge": [22.38, 39.29],
	"wake": [17.94, 40.64],
	"basin": [14.08, 40.83],
	"harpax": [14.08, 40.83],
	"surety": [34.9, 36.9],
	"africa": [11., 35.6],
	"hispania": [-4.7, 37.6],
	"philippi": [24.3, 41],
	"perusia": [12.4, 43.1],
	"refuge": [12.9, 42.2],
	"mutiny": [12.9, 42.2],
	"actium": [20.7, 38.9],
	"grapples": [20.7, 38.9],
	"naulochus": [15.4, 38.2],
	"fall": [29.9, 31.2],
	"tarsus": [34.9, 36.9],
	"saltus": [8.1, 52.4],
	"rhine": [8.2, 51.],
	"nola": [14.5, 40.9]
}
const ROMA = [12.48, 41.9]
var m
var en := false


func project(p: Array) -> Vector2:
	return Vector2((p[0] + 12) * size.x / 52, (55 - p[1]) * size.y / 30)


func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color("27434a"))
	for coast in COAST:
		var polygon = PackedVector2Array()
		for p in coast:
			polygon.append(project(p))
		draw_colored_polygon(polygon, Color("897553"))
		draw_polyline(polygon, Color("d4b887"), 1.5, true)
	for i in range(1, 13):
		draw_line(Vector2(i * 50, 0), Vector2(i * 50, size.y), Color(1, 1, 1, .054))
	for i in range(1, 7):
		draw_line(Vector2(0, i * 50), Vector2(size.x, i * 50), Color(1, 1, 1, .054))
	var here = project(SITES.get(m.story.saga.place, ROMA))
	var last = project(ROMA)
	for id in m.story.saga.seen:
		if not preload("res://game/books/catalog.gd").scene(id):
			continue
		var x = project(SITES.get(id, ROMA))
		draw_dashed_line(last, x, Color("dac6a3"), 1.35, 5.)
		draw_circle(x, 3.8, Color("f6dcab"))
		last = x
	for label in [
		["ROMA", 12, 41.3],
		["AEGYPTVS", 29., 29.],
		["HISPANIA", -7., 41.],
		["GERMANIA", 6., 49.],
		["ASIA", 29., 39.],
		["AFRICA", 6., 33.]
	]:
		draw_string(
			preload("res://art/DejaVuSerif.ttf"),
			project(label.slice(1)),
			label[0],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			13,
			Color("ffefcb")
		)
	draw_circle(here, 11, Color("ffe799"))
	draw_circle(here, 7, Color("963224"))
