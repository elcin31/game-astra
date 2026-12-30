extends SceneTree
# Drive the same world-space arcs through the animation stack at three sample
# rates. Measure each boot's stance relative to the deck, independently.
const Unit = preload("res://characters/unit.gd")
var errors := 0


func _initialize():
	_check.call_deferred()


func _check():
	var version = ProjectSettings.get_setting("application/config/version")
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/cloth.gdshader")
	for rate in [20, 30, 60]:
		for mode in ["left", "right", "deck", "slow"]:
			var deviations := []
			var lift := 0.
			for build in range(4):
				var u = Unit.new()
				root.add_child(u)
				u.setup("lucius", Vector3.ZERO, mat, 0)
				var traits = u.outfit.shape.duplicate()
				traits[6] = build
				u.outfit.apply(u, traits, u.outfit.kit)
				var speed = 4.32 if mode == "right" else (1.1 if mode == "slow" else 1.53)
				var turn = 0. if mode == "deck" else (-2.45 if mode == "right" else 2.45)
				var dt = 1. / rate
				var anchors = [null, null]
				for frame in range(rate * 4):
					u.rotation.y += turn * dt
					u.velocity = -u.basis.z * speed
					u.position += u.velocity * dt
					u.picture.position.y = .088 if mode == "deck" else 0.
					u.motion.animate(u, dt, speed * dt)
					if frame < rate:
						continue
					for i in range(2):
						var t = fmod(u.motion.phase / TAU + i * .5, 1.)
						if t > (.30 if speed > 3 else .51):
							anchors[i] = null
							continue
						var points = []
						for z in [-.17, 0., .086]:
							var point = u.motion.legs[i][2].to_global(Vector3(0, -.085, z))
							points.append(point)
							lift = maxf(lift, absf(point.y - u.picture.position.y))
						if anchors[i] == null:
							anchors[i] = points
						else:
							for k in range(points.size()):
								var offset = points[k] - anchors[i][k]
								deviations.append(Vector2(offset.x, offset.z).length())
				u.free()
			deviations.sort()
			var p95 = deviations[ceili(.95 * deviations.size()) - 1]
			var peak = deviations[-1]
			print(
				"STEERING ",
				JSON.stringify(
					{
						"version": version,
						"hz": rate,
						"mode": mode,
						"samples": deviations.size(),
						"max_cm": peak * 100.,
						"p95_cm": p95 * 100.,
						"lift_cm": lift * 100.
					}
				)
			)
			if version != "0.9.8" and (peak > .01 or lift > .01):
				errors += 1
			if deviations.size() < 12 or not is_finite(peak) or not is_finite(lift):
				errors += 1
	print("STEERING FAILED ", errors)
	quit(int(errors > 0))
