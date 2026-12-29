extends Node

const SAMPLE_RATE = 22050
const MAX_PLAYERS = 24

var sounds: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var last_played: Dictionary = {}

var music_player: AudioStreamPlayer


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.volume_db = -8.0
	add_child(music_player)

	for i in range(MAX_PLAYERS):
		var player = AudioStreamPlayer.new()

		player.bus = "SFX"

		add_child(player)
		players.append(player)

	create_sounds()


func create_sounds():
	# Duration, starting pitch, ending pitch, noise amount

	sounds["stab"] = make_sound(0.10, 900, 180, 0.65)
	sounds["lunge"] = make_sound(0.23, 180, 1100, 0.45)
	sounds["dash"] = make_sound(0.18, 250, 1400, 0.25)
	sounds["shield"] = make_sound(0.35, 950, 350, 0.10)
	sounds["shield_break"] = make_sound(0.30, 1200, 100, 0.65)

	sounds["pistol"] = make_sound(0.09, 380, 100, 0.75)
	sounds["shotgun"] = make_sound(0.23, 170, 45, 0.90)
	sounds["sniper"] = make_sound(0.35, 800, 55, 0.65)
	sounds["ar"] = make_sound(0.08, 270, 80, 0.70)
	sounds["smg"] = make_sound(0.055, 650, 200, 0.55)

	sounds["enemy_death"] = make_sound(0.23, 320, 40, 0.75)
	sounds["player_hit"] = make_sound(0.16, 150, 45, 0.40)
	sounds["xp"] = make_sound(0.09, 700, 1400, 0.0)

	sounds["upgrade"] = make_sound(0.40, 300, 1700, 0.0)
	sounds["rare"] = make_sound(0.35, 500, 1900, 0.10)
	sounds["legendary"] = make_sound(0.65, 250, 2300, 0.05)

	sounds["wave"] = make_sound(0.40, 250, 700, 0.15)
	sounds["boss"] = make_sound(0.85, 100, 450, 0.30)
	sounds["game_over"] = make_sound(0.80, 550, 45, 0.05)

	sounds["hover"] = make_sound(0.045, 650, 850, 0.0)
	sounds["click"] = make_sound(0.10, 850, 400, 0.0)

	sounds["boss_spiral"] = make_sound(0.45, 1100, 250, 0.15)
	sounds["boss_shockwave"] = make_sound(0.65, 180, 25, 0.85)
	sounds["boss_barrage"] = make_sound(0.09, 400, 90, 0.75)
	sounds["boss_charge"] = make_sound(0.65, 80, 900, 0.20)
	sounds["boss_hit"] = make_sound(0.14, 180, 60, 0.45)
	sounds["boss_enrage"] = make_sound(0.85, 150, 1200, 0.40)
	sounds["boss_death"] = make_sound(1.20, 500, 30, 0.85)
	
	sounds["heal"] = make_sound(0.35, 350, 1400, 0.0)


func make_sound(
	duration: float,
	start_frequency: float,
	end_frequency: float,
	noise_amount: float
) -> AudioStreamWAV:

	var sample_count: int = int(duration * SAMPLE_RATE)

	var data = PackedByteArray()
	data.resize(sample_count * 2)

	var phase: float = 0.0

	for i in range(sample_count):
		var t: float = float(i) / float(sample_count)

		var frequency: float = lerpf(
			start_frequency,
			end_frequency,
			t
		)

		phase += TAU * frequency / SAMPLE_RATE

		var square: float = 1.0 if sin(phase) >= 0.0 else -1.0

		var noise: float = randf_range(-1.0, 1.0)

		var signal_value: float = lerpf(
			square,
			noise,
			noise_amount
		)

		var attack: float = minf(
			float(i) / (SAMPLE_RATE * 0.003),
			1.0
		)

		var envelope: float = attack * pow(1.0 - t, 2.0)

		var sample: int = int(
			signal_value * envelope * 22000
		)

		data.encode_s16(i * 2, sample)

	var stream = AudioStreamWAV.new()

	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data

	return stream


func play_sfx(
	sound_name: String,
	volume: float = -8.0,
	pitch: float = 1.0
):
	if not sounds.has(sound_name):
		return

	# Prevent too many identical sounds at once.
	var now = Time.get_ticks_msec()

	if last_played.has(sound_name):
		if now - int(last_played[sound_name]) < 35:
			return

	for player in players:
		if not player.playing:
			player.stream = sounds[sound_name]
			player.volume_db = volume

			player.pitch_scale = pitch * randf_range(
				0.94, 1.06
			)

			player.play()

			last_played[sound_name] = now
			return


func play_music(path: String):
	if not ResourceLoader.exists(path):
		return

	var stream = load(path) as AudioStream

	if stream == null:
		return

	if music_player.stream == stream and music_player.playing:
		return

	music_player.stream = stream
	music_player.play()


func stop_music():
	music_player.stop()
