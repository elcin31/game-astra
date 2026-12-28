extends SceneTree
# Drive the actual audio component under accelerated game time, with the
# independent audio thread still running. No audio devices or save files needed.
const Ambience = preload("res://game/audio.gd")
var bad := 0
var checks := 0


func _initialize():
	run.call_deferred()


func expect(value: bool, label: String):
	checks += 1
	if not value:
		if bad < 6:
			printerr("FAIL ", label)
		bad += 1


func run():
	var baseline := AudioServer.bus_count
	var original := AudioServer.get_bus_volume_db(0)
	var calls := 0
	for cycle in range(3):
		var mixer = Ambience.new()
		root.add_child(mixer)
		expect(mixer.pool.size() == 7 and mixer.loops.size() == 6, "source counts")
		expect(AudioServer.bus_count == baseline + 6, "no duplicate buses")
		var streams = mixer.loops.map(func(p): return p.stream)
		var channels = mixer.channels.duplicate()
		for i in range(1800):
			var phase := (i / 120) % 4
			var volume := .18 if i % 240 < 120 else .82
			mixer.mix(
				1. / 60.,
				-16. if phase == 0 else 21.,
				phase == 1,
				volume,
				.2 if phase == 2 else 50.,
				phase == 3
			)
			calls += 1
			if i % 8 == 0:
				mixer.play(Ambience.CUES.keys()[(i / 8) % Ambience.CUES.size()])
			if i % 5 == 0:
				for k in range(streams.size()):
					var player = mixer.loops[k]
					expect(
						player.stream == streams[k] and player.volume_db == 0., "immutable voice"
					)
					expect(AudioServer.get_bus_index(player.bus) == channels[k], "permanent bus")
					expect(
						is_equal_approx(AudioServer.get_bus_volume_db(channels[k]), mixer.gains[k]),
						"bus gain"
					)
				expect(
					is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(volume)),
					"master"
				)
			if i % 120 == 119:
				expect(
					is_equal_approx(mixer.gains[1], -10. if phase == 1 else -58.),
					"battle transition"
				)
				expect(
					is_equal_approx(mixer.gains[5], -14. if phase == 3 else -63.), "city transition"
				)
			await process_frame
		mixer.silence()
		mixer.silence()
		for player in mixer.loops + mixer.pool:
			expect(not player.playing and player.stream == null, "release")
		mixer.free()
		await process_frame
		print(
			"MIXER cycle ",
			cycle + 1,
			" layers ",
			AudioServer.bus_count - baseline,
			" calls ",
			calls
		)
	AudioServer.set_bus_volume_db(0, original)
	print("MIXER ", checks, " FAILED ", bad)
	quit(int(bad > 0))
