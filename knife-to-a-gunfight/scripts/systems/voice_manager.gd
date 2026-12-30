extends Node

const VOICE_PATH = "res://assets/audio/voice/"

var voice_player: AudioStreamPlayer

var current_priority: int = 0
var playback_id: int = 0

# Music ducking
@export var duck_amount_db: float = -9.0

@export var duck_attack_speed: float = 60.0
@export var duck_release_speed: float = 20.0

var current_duck_db: float = 0.0

var death_lines: Array[String] = [
	"death_01",
	"death_02",
	"death_03",
	"death_04",
	"death_05"
]


func _ready() -> void:

	process_mode = Node.PROCESS_MODE_ALWAYS

	voice_player = AudioStreamPlayer.new()

	add_child(voice_player)

	voice_player.bus = "Voice"

	voice_player.volume_db = -3.0


func play_line(
	line_id: String,
	interrupt: bool = false,
	priority: int = 0
) -> float:

	var path = VOICE_PATH + line_id + ".wav"

	if not ResourceLoader.exists(path):

		push_warning("Missing voice line: " + path)

		return 0.0

	if voice_player.playing:

		if not interrupt:
			return 0.0

		if priority < current_priority:
			return 0.0

		voice_player.stop()

	var stream = load(path) as AudioStream

	if stream == null:
		return 0.0

	playback_id += 1

	current_priority = priority

	voice_player.stream = stream

	voice_player.play()

	return stream.get_length()


func play_death() -> float:

	var line: String = death_lines.pick_random()

	return play_line(line, true, 100)


func is_speaking() -> bool:

	return voice_player.playing


func stop() -> void:

	playback_id += 1

	current_priority = 0

	voice_player.stop()
	
func play_sequence(
	first_line: String,
	second_line: String,
	priority: int
) -> void:

	var duration = play_line(
		first_line,
		true,
		priority
	)

	if duration <= 0.0:
		return

	var sequence_id = playback_id

	await get_tree().create_timer(
		duration + 0.2,
		true,
		false,
		true
	).timeout

	# Cancel if interrupted or the scene changed
	if sequence_id != playback_id:
		return

	play_line(
		second_line,
		true,
		priority
	)

func _process(delta: float) -> void:

	if not is_instance_valid(voice_player):
		return

	var music_bus = AudioServer.get_bus_index("Music")

	if music_bus == -1:
		return

	var voice_volume: float = float(
		GameState.volumes.get("Voice", 0.85)
	)

	var speaking: bool = (
		voice_player.playing
		and voice_volume > 0.0
	)

	var target_db: float = (
		duck_amount_db if speaking else 0.0
	)

	var fade_speed: float = (
		duck_attack_speed if speaking
		else duck_release_speed
	)

	# Nothing to update
	if is_zero_approx(current_duck_db) and not speaking:
		return

	current_duck_db = move_toward(
		current_duck_db,
		target_db,
		fade_speed * delta
	)

	# Respect the player's music volume setting
	var music_volume: float = float(
		GameState.volumes.get("Music", 0.6)
	)

	var base_volume_db = linear_to_db(
		maxf(music_volume, 0.0001)
	)

	AudioServer.set_bus_volume_db(
		music_bus,
		base_volume_db + current_duck_db
	)
