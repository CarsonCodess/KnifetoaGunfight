extends Control

const ARCADE = preload("res://scripts/ui/arcade_theme.gd")

var content: VBoxContainer

var settings_open: bool = false

var background: ColorRect

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	theme = ARCADE.make_theme()

	# Fullscreen background
	background = ColorRect.new()
	background.color = Color(0.03, 0.04, 0.06, 0.95)

	add_child(background)

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Fullscreen centering container
	var center = CenterContainer.new()

	add_child(center)

	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Menu content
	content = VBoxContainer.new()

	content.custom_minimum_size = Vector2(420, 0)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 12)

	center.add_child(content)


func clear_content() -> void:

	for child in content.get_children():

		content.remove_child(child)

		child.queue_free()


func add_label(
	value: String,
	font_size: int = 18
) -> Label:

	var label = Label.new()

	label.text = value

	label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	content.add_child(label)

	return label


func add_button(
	value: String,
	callback: Callable
) -> void:

	var button = Button.new()

	button.mouse_entered.connect(
	func(): AudioManager.play_sfx("hover", -18.0)
	)

	button.pressed.connect(
		func(): AudioManager.play_sfx("click", -10.0)
	)

	button.text = value

	button.custom_minimum_size = Vector2(420, 48)
	button.add_theme_font_size_override("font_size", 28)

	button.pressed.connect(callback)

	content.add_child(button)


func show_menu(
	heading: String,
	summary: String,
	actions: Array
) -> void:

	clear_content()

	settings_open = false

	var title_label = add_label(heading, 24)
	ARCADE.style_heading(title_label, 24)

	if not summary.is_empty():

		add_label(summary, 18)

	for action in actions:

		add_button(
			action[0],
			action[1]
		)

	show()


func show_settings(back_callback: Callable) -> void:

	clear_content()

	settings_open = true

	add_label("SETTINGS", 38)

	add_volume_slider("Master")

	add_volume_slider("Music")

	add_volume_slider("SFX")
	
	add_volume_slider("Voice")

	var fullscreen_button = CheckButton.new()

	fullscreen_button.text = "Fullscreen"

	fullscreen_button.button_pressed = GameState.fullscreen

	fullscreen_button.toggled.connect(
		GameState.set_fullscreen
	)

	content.add_child(fullscreen_button)

	add_label("Windowed resolution")

	var resolution = OptionButton.new()

	for size in GameState.RESOLUTIONS:

		resolution.add_item(
			"%d x %d" % [size.x, size.y]
		)

	resolution.select(GameState.resolution_index)

	resolution.item_selected.connect(
		GameState.set_resolution
	)

	content.add_child(resolution)

	var crt_toggle = CheckButton.new()

	crt_toggle.text = "CRT Screen Effects"
	crt_toggle.button_pressed = GameState.crt_enabled

	crt_toggle.toggled.connect(
		GameState.set_crt_enabled
	)

	content.add_child(crt_toggle)


	var shake_toggle = CheckButton.new()

	shake_toggle.text = "Screen Shake"
	shake_toggle.button_pressed = GameState.screen_shake_enabled

	shake_toggle.toggled.connect(
		GameState.set_screen_shake_enabled
	)

	content.add_child(shake_toggle)

	add_button("Back", back_callback)

	show()


func add_volume_slider(bus_name: String) -> void:

	var volume = float(GameState.volumes[bus_name])

	var label = add_label(
		"%s: %d%%" % [
			bus_name,
			roundi(volume * 100)
		]
	)

	var slider = HSlider.new()

	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1

	slider.value = volume * 100

	slider.custom_minimum_size = Vector2(420, 25)

	slider.value_changed.connect(
		on_volume_changed.bind(bus_name, label)
	)

	content.add_child(slider)


func on_volume_changed(
	value: float,
	bus_name: String,
	label: Label
) -> void:

	label.text = "%s: %d%%" % [
		bus_name,
		int(value)
	]

	GameState.set_volume(
		bus_name,
		value / 100.0
	)
