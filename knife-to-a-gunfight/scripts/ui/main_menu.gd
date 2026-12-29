extends Control

const MENU_SCREEN = preload(
	"res://scripts/ui/menu_screen.gd"
)

const BACKDROP = preload(
	"res://scripts/visuals/menu_backdrop.gd"
)

var menu


func _ready():
	set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Animated background
	var backdrop = BACKDROP.new()
	add_child(backdrop)

	backdrop.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Main menu
	menu = MENU_SCREEN.new()
	add_child(menu)

	menu.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	menu.background.color = Color(0.03, 0.04, 0.06, 0.25)

	show_main_menu()
	
	AudioManager.play_music(
	"res://assets/audio/arcade_menu.wav"
	)


func show_main_menu() -> void:

	var records = (
		"You forgot something.\n\n"
		+ "Best wave: %d\n" % GameState.best_wave
		+ "Best survival: %s\n" % GameState.format_time(
			GameState.best_time
		)
		+ "Most kills: %d" % GameState.best_kills
	)

	menu.show_menu(
		"KNIFE TO A\nGUNFIGHT",
		records,
		[
			["Play", GameState.start_run],
			["Tutorial", GameState.start_tutorial],
			["Settings", show_settings],
			["Quit", quit_game]
		]
	)


func show_settings() -> void:

	menu.show_settings(show_main_menu)


func quit_game() -> void:

	get_tree().quit()
