extends Control

const MENU_SCREEN = preload(
	"res://scripts/ui/menu_screen.gd"
)

const BACKDROP = preload(
	"res://scripts/visuals/menu_backdrop.gd"
)

const ARCADE = preload(
	"res://scripts/ui/arcade_theme.gd"
)

var menu

var credits_screen: CenterContainer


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

	menu.background.color = Color(
		0.03, 0.04, 0.06, 0.25
	)

	show_main_menu()
	
	build_menu_footer()

	AudioManager.play_music(
		"res://assets/audio/arcade_menu.wav"
	)
	
	if GameState.best_time > 0.0:

		VoiceManager.play_sequence(
			"title",
			"welcome",
			30
		)

	else:

		VoiceManager.play_line(
			"title",
			true,
			30
		)


func show_main_menu() -> void:

	var records = (
		"You forgot something.\n\n"
		+ "Best wave: %d\n" % GameState.best_wave
		+ "Best survival: %s\n" % GameState.format_time(
			GameState.best_time
		)
		+ "Most kills: %d\n" % GameState.best_kills
		+ "High score: %d" % GameState.best_score
	)

	menu.show_menu(
		"KNIFE TO A\nGUNFIGHT",
		records,
		[
			["Play", GameState.start_run],
			["Tutorial", GameState.start_tutorial],
			["Settings", show_settings],
			["Credits", show_credits],
			["Quit", quit_game]
		]
	)


func show_settings() -> void:

	menu.show_settings(show_main_menu)


func show_credits() -> void:

	if is_instance_valid(credits_screen):
		return

	menu.hide()

	# Full-screen centered container
	credits_screen = CenterContainer.new()

	add_child(credits_screen)

	credits_screen.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	credits_screen.theme = ARCADE.make_theme()

	# Credits panel
	var panel = PanelContainer.new()

	panel.custom_minimum_size = Vector2(520, 0)

	credits_screen.add_child(panel)

	var style = StyleBoxFlat.new()

	style.bg_color = Color("#0D101B")

	style.border_color = Color("#34394F")

	style.set_border_width_all(2)

	style.set_corner_radius_all(8)

	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 20
	style.content_margin_bottom = 20

	panel.add_theme_stylebox_override(
		"panel",
		style
	)

	var content = VBoxContainer.new()

	content.add_theme_constant_override(
		"separation",
		12
	)

	panel.add_child(content)

	# Title
	var title = Label.new()

	title.text = "CREDITS"

	title.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	ARCADE.style_heading(title, 32)

	content.add_child(title)

	content.add_child(HSeparator.new())

	# Creator
	add_credits_section(
		content,
		"CREATED BY",
		"CARSONCODESS\n"
		+ "Game design, development and creative direction"
	)

	# Playtesters
	add_credits_section(
		content,
		"PLAYTESTERS",
		"AnCatt\nMatPat\nHookTek\nImated"
	)

	# AI acknowledgement
	add_credits_section(
		content,
		"AI-ASSISTED DEVELOPMENT",
		"ChatGPT\n"
		+ "Programming assistance, debugging, design "
		+ "refinement, music, sound effects and "
		+ "promotional artwork."
	)

	# Engine
	add_credits_section(
		content,
		"GAME ENGINE",
		"Godot 4"
	)

	content.add_child(HSeparator.new())

	# Closing message
	var thanks = Label.new()

	thanks.text = (
		"Thanks for playing.\n"
		+ "Next time, bring a gun."
	)

	thanks.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	thanks.add_theme_color_override(
		"font_color",
		ARCADE.CYAN
	)

	thanks.add_theme_font_size_override(
		"font_size",
		16
	)

	content.add_child(thanks)

	# Back button
	var back = Button.new()

	back.text = "BACK"

	back.custom_minimum_size = Vector2(
		180,
		42
	)

	back.size_flags_horizontal = (
		Control.SIZE_SHRINK_CENTER
	)

	ARCADE.style_button(
		back,
		ARCADE.CYAN
	)

	content.add_child(back)

	back.pressed.connect(close_credits)


func add_credits_section(
	parent: VBoxContainer,
	heading: String,
	body: String
) -> void:

	var section = VBoxContainer.new()

	section.add_theme_constant_override(
		"separation",
		4
	)

	parent.add_child(section)

	# Pink heading
	var header = Label.new()

	header.text = heading

	header.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	header.add_theme_color_override(
		"font_color",
		ARCADE.PINK
	)

	header.add_theme_font_size_override(
		"font_size",
		16
	)

	section.add_child(header)

	# Section content
	var description = Label.new()

	description.text = body

	description.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	description.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	description.add_theme_font_size_override(
		"font_size",
		15
	)

	section.add_child(description)


func close_credits() -> void:

	AudioManager.play_sfx("click")

	if is_instance_valid(credits_screen):

		credits_screen.hide()

		credits_screen.queue_free()

		credits_screen = null

	menu.show()

	show_main_menu()


func quit_game() -> void:

	get_tree().quit()

func build_menu_footer() -> void:

	# Version number
	var version_label = Label.new()

	version_label.theme = ARCADE.make_theme()

	add_child(version_label)

	version_label.set_anchors_preset(
		Control.PRESET_BOTTOM_LEFT
	)

	version_label.offset_left = 20
	version_label.offset_right = 250
	version_label.offset_top = -40
	version_label.offset_bottom = -15

	version_label.text = "v" + GameState.GAME_VERSION

	version_label.add_theme_font_size_override(
		"font_size",
		18
	)

	version_label.add_theme_color_override(
		"font_color",
		Color("#76849D")
	)

	version_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	# Developer name
	var developer_label = Label.new()

	developer_label.theme = ARCADE.make_theme()

	add_child(developer_label)

	developer_label.set_anchors_preset(
		Control.PRESET_BOTTOM_RIGHT
	)

	developer_label.offset_left = -250
	developer_label.offset_right = -20
	developer_label.offset_top = -40
	developer_label.offset_bottom = -15

	developer_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)

	developer_label.text = "CarsonCodess"

	developer_label.add_theme_font_size_override(
		"font_size",
		18
	)

	developer_label.add_theme_color_override(
		"font_color",
		Color("#76849D")
	)

	developer_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)
