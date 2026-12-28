extends Node
const CUES = {
	"draw": preload("res://art/sound/draw.wav"),
	"parry": preload("res://art/sound/parry.wav"),
	"stone": preload("res://art/sound/stone.wav"),
	"mail": preload("res://art/sound/mail.wav"),
	"hit": preload("res://art/sound/hit.wav"),
	"sword": preload("res://art/sound/sword.wav"),
	"step": preload("res://art/sound/step.wav"),
	"board": preload("res://art/sound/board.wav"),
	"clang": preload("res://art/sound/clang.wav")
}
var pool: Array[AudioStreamPlayer] = []
var loops: Array[AudioStreamPlayer] = []
# Keep each continuously playing source on one bus. A fade must never
# rewire an active playback or allocate a fresh routing map every frame.
var channels := PackedInt32Array()
var gains := PackedFloat32Array()
var master := -1.
var next := 0
var stopped_at := -1


func _ready():
	for i in range(7):
		var player := AudioStreamPlayer.new()
		pool.append(player)
		add_child(player)
	for sample in [
		preload("res://art/sound/march.wav"),
		preload("res://art/sound/battle.wav"),
		preload("res://art/sound/wind.wav"),
		preload("res://art/sound/river.wav"),
		preload("res://art/sound/camp.wav"),
		preload("res://art/sound/forum.wav")
	]:
		var player := AudioStreamPlayer.new()
		sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sample.loop_end = sample.get_length() * sample.mix_rate
		player.stream = sample
		var key := StringName("RomaLayer" + str(loops.size()))
		var index := AudioServer.get_bus_index(key)
		if index < 0:
			index = AudioServer.bus_count
			AudioServer.add_bus()
			AudioServer.set_bus_name(index, key)
		AudioServer.set_bus_volume_db(index, -62.)
		player.bus = key
		channels.append(index)
		gains.append(-62.)
		add_child(player)
		loops.append(player)


func play(key: String):
	var player := pool[next]
	stopped_at = -1
	next = (next + 1) % pool.size()
	player.stream = CUES[key]
	player.pitch_scale = randf_range(.89, 1.08)
	player.volume_db = -20 if key == "mail" else (-13 if key in ["step", "board", "stone"] else -6)
	player.play()


func mix(
	dt: float,
	z: float,
	battle: bool,
	volume: float,
	fire: float = 50.,
	town := false,
	camp := false
):
	if not is_equal_approx(master, volume):
		master = volume
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, .00001)))
	var levels := [
		-58 if battle else -13,
		-10 if battle else -58,
		-19,
		-11 - minf(50, absf(z + 16) * 3),
		-6 - minf(56, fire * 6.),
		-14 if town else (-26 if camp else -63)
	]
	for i in range(loops.size()):
		var level := move_toward(gains[i], levels[i], dt * 42)
		if not is_equal_approx(level, gains[i]):
			gains[i] = level
			AudioServer.set_bus_volume_db(channels[i], level)
		var player = loops[i]
		var audible = levels[i] >= -54 or level >= -54
		if audible and player.stream and not player.playing:
			player.play()
			stopped_at = -1
		elif not audible and player.playing:
			player.stop()


func silence():
	if stopped_at >= 0:
		return
	stopped_at = Time.get_ticks_msec()
	for player in loops + pool:
		player.stream_paused = false
		player.stop()
		player.stream = null


func _exit_tree():
	silence()
	# On engine-driven exit there is no more SceneTree timer. Let the independent
	# mixer consume the stop commands before AudioServer discards its playback list.
	var remaining = 165 - (Time.get_ticks_msec() - stopped_at)
	if remaining > 0:
		OS.delay_msec(remaining)
