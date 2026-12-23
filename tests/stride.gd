extends SceneTree


# Measure sole displacement in world space within each left support phase.
# A level track, no steering, neutral body proportions and no armour perks.
func _initialize():
	run.call_deferred()


func run():
	var failed := false
	for speed in [1.4688, 1.53, 4.32, 5.7024]:
		var actor = preload("res://characters/unit.gd").new()
		root.add_child(actor)
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://world/cloth.gdshader")
		actor.setup("lucius", Vector3.ZERO, mat, 0)
		actor.in_city = true
		actor.intent = Vector3.FORWARD * speed
		var sole = actor.motion.legs[0][2]
		var start: Vector3
		var support := false
		var maximum := 0.
		var height := 0.
		var contacts := 0
		var threshold := .56 if speed < 2 else .34
		for i in range(510):
			await physics_frame
			actor.tick(1. / 60, [], 0)
			if i < 60:
				continue
			var point: Vector3 = sole.to_global(Vector3(0, -.085, 0))
			if actor.motion.phase / TAU < threshold:
				if not support:
					start = point
					support = true
					contacts += 1
				maximum = maxf(maximum, Vector2(point.x - start.x, point.z - start.z).length())
				height = maxf(height, absf(point.y))
			else:
				support = false
		print(
			"STRIDE ",
			JSON.stringify(
				{
					"speed": speed,
					"support_phases": contacts,
					"max_displacement_cm": maximum * 100.,
					"max_height_error_cm": height * 100.
				}
			)
		)
		failed = failed or contacts < 6 or not is_finite(maximum) or maximum > .08 or height > .06
		actor.queue_free()
	quit(int(failed))
