extends Node

const GAME_VERSION = "1.2.2"

const GAME_SCENE = "res://scenes/world/game.tscn"
const MAIN_MENU = "res://scenes/ui/main_menu.tscn"

const SAVE_PATH = "user://knife_settings.cfg"

const RESOLUTIONS = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]

var tutorial_mode: bool = false

# Current run
var kills: int = 0
var boss_kills: int = 0

var crt_enabled: bool = true
var screen_shake_enabled: bool = true

# Personal records
var best_wave: int = 0
var best_level: int = 1
var best_kills: int = 0
var best_time: float = 0.0
var best_score: int = 0

# Settings
var fullscreen: bool = false
var resolution_index: int = 0

var volumes = {
	"Master": 0.8,
	"Music": 0.6,
	"SFX": 0.9,
	"Voice": 0.85
}


func _ready() -> void:

	create_audio_buses()

	load_data()

	apply_audio_settings()

	apply_display_settings()


func start_run(restarting: bool = false) -> void:

	VoiceManager.stop()

	AudioManager.play_music(
	"res://assets/audio/arcade_combat.wav"
	)

	tutorial_mode = false

	kills = 0
	boss_kills = 0

	get_tree().paused = false

	get_tree().change_scene_to_file(GAME_SCENE)
	
	if restarting:

		VoiceManager.play_line(
			"restart",
			true,
			30
		)

	else:

		VoiceManager.play_line(
			"run_start",
			true,
			30
		)


func go_to_main_menu() -> void:

	VoiceManager.stop()

	AudioManager.stop_music()

	tutorial_mode = false

	get_tree().paused = false

	get_tree().change_scene_to_file(MAIN_MENU)


func record_run(
	wave: int,
	level: int,
	survival_time: float
) -> Dictionary:

	var score: int = (
		kills * 100
		+ boss_kills * 1500
		+ floori(survival_time) * 5
	)

	# Compare records BEFORE updating them
	var results = {
		"score": score,

		"previous_score": best_score,
		"previous_time": best_time,
		"previous_wave": best_wave,
		"previous_kills": best_kills,

		"new_score": not tutorial_mode and score > best_score,

		"new_time": not tutorial_mode and floori(survival_time) > floori(best_time),

		"new_wave": not tutorial_mode and wave > best_wave,

		"new_kills": not tutorial_mode and kills > best_kills
	}

	# Tutorial runs cannot set records
	if tutorial_mode:

		return results

	best_score = maxi(best_score, score)

	best_wave = maxi(best_wave, wave)

	best_level = maxi(best_level, level)

	best_kills = maxi(best_kills, kills)

	best_time = maxf(best_time, survival_time)

	save_data()

	return results


func format_time(seconds: float) -> String:

	var total = int(seconds)

	return "%02d:%02d" % [
		floori(total / 60.0),
		total % 60
	]


func create_audio_buses() -> void:

	for bus_name in ["Music", "SFX", "Voice"]:

		if AudioServer.get_bus_index(bus_name) == -1:

			AudioServer.add_bus()

			var index = AudioServer.bus_count - 1

			AudioServer.set_bus_name(
				index,
				bus_name
			)

			AudioServer.set_bus_send(
				index,
				"Master"
			)


func set_volume(
	bus_name: String,
	value: float
) -> void:

	volumes[bus_name] = clampf(value, 0.0, 1.0)

	apply_audio_settings()

	save_data()


func apply_audio_settings() -> void:

	for bus_name in volumes:

		var index = AudioServer.get_bus_index(bus_name)

		if index == -1:
			continue

		var volume = float(volumes[bus_name])

		AudioServer.set_bus_mute(
			index,
			volume <= 0.0
		)

		AudioServer.set_bus_volume_db(
			index,
			linear_to_db(maxf(volume, 0.0001))
		)


func set_fullscreen(value: bool) -> void:

	fullscreen = value

	apply_display_settings()

	save_data()


func set_resolution(index: int) -> void:

	resolution_index = clampi(
		index,
		0,
		RESOLUTIONS.size() - 1
	)

	apply_display_settings()

	save_data()


func apply_display_settings() -> void:

	if OS.has_feature("web"):
		return

	if fullscreen:

		get_window().mode = Window.MODE_FULLSCREEN

	else:

		get_window().mode = Window.MODE_WINDOWED

		get_window().size = RESOLUTIONS[
			resolution_index
		]


func save_data() -> void:

	var config = ConfigFile.new()

	config.set_value(
		"video", "fullscreen", fullscreen
	)

	config.set_value(
		"video", "resolution", resolution_index
	)
	
	config.set_value(
		"records", "score", best_score
	)

	for bus_name in volumes:

		config.set_value(
			"audio",
			bus_name,
			volumes[bus_name]
		)

	config.set_value(
		"records", "wave", best_wave
	)

	config.set_value(
		"records", "level", best_level
	)

	config.set_value(
		"records", "kills", best_kills
	)

	config.set_value(
		"records", "time", best_time
	)

	config.set_value("video", "crt_enabled", crt_enabled)

	config.set_value(
		"video",
		"screen_shake_enabled",
		screen_shake_enabled
	)

	config.save(SAVE_PATH)


func load_data() -> void:

	var config = ConfigFile.new()

	if config.load(SAVE_PATH) != OK:
		return

	fullscreen = config.get_value(
		"video", "fullscreen", false
	)
	
	best_score = int(
		config.get_value("records", "score", 0)
	)

	resolution_index = clampi(
		int(config.get_value("video", "resolution", 0)),
		0,
		RESOLUTIONS.size() - 1
	)

	for bus_name in volumes:

		volumes[bus_name] = config.get_value(
			"audio",
			bus_name,
			volumes[bus_name]
		)

	best_wave = config.get_value(
		"records", "wave", 0
	)

	best_level = config.get_value(
		"records", "level", 1
	)

	best_kills = config.get_value(
		"records", "kills", 0
	)

	best_time = config.get_value(
		"records", "time", 0.0
	)
	
	crt_enabled = config.get_value(
	"video", "crt_enabled", true
	)

	screen_shake_enabled = config.get_value(
		"video", "screen_shake_enabled", true
	)

func start_tutorial() -> void:

	VoiceManager.stop()

	tutorial_mode = true

	kills = 0
	boss_kills = 0

	get_tree().paused = false

	get_tree().change_scene_to_file(GAME_SCENE)


func restart_run() -> void:

	if tutorial_mode:

		start_tutorial()

	else:

		start_run(true)

func set_crt_enabled(value: bool):
	crt_enabled = value

	var fx = get_node_or_null("/root/ArcadeFX")

	if fx:
		fx.set_enabled(value)

	save_data()


func set_screen_shake_enabled(value: bool):
	screen_shake_enabled = value
	save_data()
