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
var next := 0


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
		player.volume_db = -62
		add_child(player)
		player.play()
		loops.append(player)


func play(key: String):
	var player := pool[next]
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
		loops[i].volume_db = move_toward(loops[i].volume_db, levels[i], dt * 42)
		loops[i].stream_paused = loops[i].volume_db < -54 and levels[i] < -54


func silence():
	for player in loops + pool:
		player.stream_paused = false
		player.stop()
		player.stream = null


func _exit_tree():
	silence()
