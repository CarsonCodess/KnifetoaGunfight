extends RefCounted

const CYAN = Color("#54ffe5")
const PINK = Color("#ff4785")
const GOLD = Color("#ffcc55")
const PURPLE = Color("#ad83ff")
const WHITE = Color("#e2f4ff")
const DARK = Color("#080e18")


static func make_theme() -> Theme:
	var t = Theme.new()

	var font_path = "res://assets/fonts/VT323-Regular.ttf"

	if ResourceLoader.exists(font_path):
		t.default_font = load(font_path)

	t.default_font_size = 24

	t.set_color("font_color", "Label", WHITE)

	t.set_color("font_color", "Button", CYAN)
	t.set_color("font_hover_color", "Button", WHITE)
	t.set_color("font_pressed_color", "Button", WHITE)
	t.set_color("font_disabled_color", "Button", Color("#617080"))

	t.set_stylebox("normal", "Button",
		make_box(CYAN, DARK))

	t.set_stylebox("hover", "Button",
		make_box(CYAN, Color("#14383d")))

	t.set_stylebox("pressed", "Button",
		make_box(WHITE, Color("#20575d")))

	t.set_stylebox("disabled", "Button",
		make_box(Color("#334452"), DARK))

	var focus = make_box(WHITE, Color.TRANSPARENT)
	t.set_stylebox("focus", "Button", focus)

	t.set_stylebox("background", "ProgressBar",
		make_box(Color("#253744"), DARK))

	t.set_stylebox("fill", "ProgressBar",
		make_box(CYAN, CYAN))

	t.set_constant("separation", "VBoxContainer", 10)
	t.set_constant("separation", "HBoxContainer", 16)

	return t


static func make_box(border: Color, background: Color) -> StyleBoxFlat:
	var box = StyleBoxFlat.new()

	box.bg_color = background
	box.border_color = border
	box.set_border_width_all(2)
	box.set_corner_radius_all(2)

	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 8
	box.content_margin_bottom = 8

	return box


static func style_heading(label: Label, font_size: int = 24) -> void:
	var font_path = "res://assets/fonts/PressStart2P-Regular.ttf"

	if ResourceLoader.exists(font_path):
		label.add_theme_font_override("font", load(font_path))

	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", CYAN)


static func style_button(button: Button, accent: Color) -> void:
	button.add_theme_color_override("font_color", accent)
	button.add_theme_color_override("font_hover_color", WHITE)
	button.add_theme_color_override("font_disabled_color", accent)

	button.add_theme_stylebox_override(
		"normal", make_box(accent, DARK)
	)

	button.add_theme_stylebox_override(
		"hover", make_box(accent, accent.darkened(0.8))
	)

	button.add_theme_stylebox_override(
		"pressed", make_box(WHITE, accent.darkened(0.6))
	)

	button.add_theme_stylebox_override(
		"disabled", make_box(accent.darkened(0.4), DARK)
	)
