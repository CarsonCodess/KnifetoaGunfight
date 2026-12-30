extends Label

@export var streak_duration: float = 3.0

var streak: int = 0
var streak_timer: float = 0.0

var timer_bar: ProgressBar
var fill_style: StyleBoxFlat

var pop_tween: Tween

var upgrade_dimmed: bool = false

const STREAK_VOICE_LINES = {
	2: "streak_2",
	3: "streak_3",
	4: "streak_4",
	5: "streak_5",
	10: "streak_10",
	15: "streak_15",
	25: "streak_25",
	50: "streak_50"
}

var last_voice_streak: int = 0

func _ready() -> void:

	add_to_group("kill_streak_display")

	build_timer_bar()

	hide()


func build_timer_bar() -> void:

	timer_bar = ProgressBar.new()

	add_child(timer_bar)

	timer_bar.set_anchors_preset(
		Control.PRESET_CENTER_BOTTOM
	)

	timer_bar.offset_left = -95
	timer_bar.offset_right = 95
	timer_bar.offset_top = 4
	timer_bar.offset_bottom = 9

	timer_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	timer_bar.max_value = streak_duration

	timer_bar.step = 0.01

	timer_bar.value = 0.0

	timer_bar.show_percentage = false

	# Background
	var background = StyleBoxFlat.new()

	background.bg_color = Color("#171C30")

	timer_bar.add_theme_stylebox_override(
		"background",
		background
	)

	# Neon timer line
	fill_style = StyleBoxFlat.new()

	fill_style.bg_color = Color("#00E5FF")

	timer_bar.add_theme_stylebox_override(
		"fill",
		fill_style
	)


func _process(delta: float) -> void:

	if get_tree().paused:
		return

	if streak_timer > 0.0:

		streak_timer = maxf(
			0.0,
			streak_timer - delta
		)

		timer_bar.value = streak_timer

		update_opacity()

		if streak_timer <= 0.0:

			streak = 0

			last_voice_streak = 0

			hide()


func update_opacity() -> void:

	var alpha = 1.0

	if streak_timer < 0.4:

		alpha = streak_timer / 0.4

	if upgrade_dimmed:

		alpha *= 0.15

	modulate.a = alpha


func set_upgrade_dim(active: bool) -> void:

	upgrade_dimmed = active

	z_index = 1 if active else 0

	update_opacity()


func register_kill() -> void:

	if GameState.tutorial_mode:
		return

	streak += 1

	streak_timer = streak_duration

	if streak < 2:
		return

	timer_bar.value = streak_timer

	update_announcement()
	
	play_streak_voice()

	update_opacity()

	show()

	# Cancel previous animation
	if pop_tween and pop_tween.is_valid():

		pop_tween.kill()

	pivot_offset = size / 2.0

	scale = Vector2(1.15, 1.15)

	pop_tween = create_tween()

	pop_tween.set_pause_mode(
		Tween.TWEEN_PAUSE_STOP
	)

	pop_tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.18
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


func update_announcement() -> void:

	var announcement: String = ""

	var color = Color("#00E5FF")

	if streak >= 50:

		announcement = "ILLEGAL AMOUNTS OF SKILL"
		color = Color("#B026FF")

	elif streak >= 25:

		announcement = "WHO NEEDS A GUN?"
		color = Color("#FF416C")

	elif streak >= 15:

		announcement = "ABSOLUTE MENACE"
		color = Color("#FF2D95")

	elif streak >= 10:

		announcement = "UNSTOPPABLE"
		color = Color("#FF9F43")

	elif streak >= 5:

		announcement = "RAMPAGE"
		color = Color("#FFD700")

	elif streak == 4:

		announcement = "QUAD KILL"

	elif streak == 3:

		announcement = "TRIPLE KILL"

	else:

		announcement = "DOUBLE KILL"

	text = "%dX COMBO\n%s" % [
		streak,
		announcement
	]

	add_theme_color_override(
		"font_color",
		color
	)

	fill_style.bg_color = color

func play_streak_voice() -> void:

	if GameState.tutorial_mode:
		return

	if streak <= last_voice_streak:
		return

	if not STREAK_VOICE_LINES.has(streak):
		return

	last_voice_streak = streak

	var line_id: String = STREAK_VOICE_LINES[streak]

	var interrupt: bool = streak >= 5

	VoiceManager.play_line(
		line_id,
		interrupt,
		40
	)
