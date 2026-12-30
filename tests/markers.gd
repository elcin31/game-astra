extends SceneTree


# Stress the corners where the receipt markers used to overlap Use and XIII.
func _initialize():
	run.call_deferred()


func run():
	var ui = preload("res://ui/overlay.gd").new()
	root.add_child(ui)
	ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ui.options = preload("res://game/quality.gd").new()
	ui.options.touch = true
	ui.subjective = true
	ui.prompt = "handoff"
	ui.order = "XIII"
	ui.ttl = 3.
	var n := 0
	var errors := 0
	for window in [Vector2(1280, 720), Vector2(1600, 720), Vector2(1920, 864)]:
		ui.size = window
		for left in [true, false]:
			ui.options.southpaw = left
			for scale in [.8, 1., 1.4]:
				ui.options.size = scale
				var controls = ui.controls()
				for x in range(0, int(window.x) + 1, 64):
					for y in range(0, int(window.y) + 1, 48):
						ui.markers.begin(ui, controls)
						for label in ["Всадники  17 м", "Tribunes  14 m", "Gaius Medicus"]:
							var half: float = ui.markers.width(ui.font, label)
							var p: Vector2 = ui.markers.place(Vector2(x, y), half)
							var area: Rect2 = ui.markers.occupied.back()
							if not Rect2(Vector2(0, 110), window - Vector2(0, 110)).encloses(area):
								errors += 1
							for i in range(ui.markers.occupied.size() - 1):
								if area.intersects(ui.markers.occupied[i]):
									errors += 1
							n += 1
	print("MARKERS ", n, " FAILED ", errors)
	quit(int(errors > 0))
