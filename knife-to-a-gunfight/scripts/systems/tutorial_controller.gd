extends Node

const ENEMY_SCENE = preload(
	"res://scenes/enemies/enemy.tscn"
)

const XP_SCENE = preload(
	"res://scenes/world/experience_orb.tscn"
)

const DUMMY_SCRIPT = preload(
	"res://scripts/enemies/training_dummy.gd"
)

const VOICE_LINES = {
	Lesson.MOVE: "tutorial_move",
	Lesson.STAB: "tutorial_stab",
	Lesson.LUNGE: "tutorial_lunge",
	Lesson.PISTOL: "tutorial_pistol",
	Lesson.SHOTGUN: "tutorial_shotgun",
	Lesson.ASSAULT_RIFLE: "tutorial_ar",
	Lesson.SNIPER: "tutorial_sniper",
	Lesson.SMG: "tutorial_smg",
	Lesson.EXPERIENCE: "tutorial_xp",
	Lesson.DASH: "tutorial_dash",
	Lesson.SHIELD: "tutorial_shield",
	Lesson.CHEST: "tutorial_chest",
	Lesson.BUILD: "tutorial_build",
	Lesson.FINISH: "tutorial_finish"
}

enum Lesson {
	MOVE,
	STAB,
	LUNGE,
	PISTOL,
	SHOTGUN,
	ASSAULT_RIFLE,
	SNIPER,
	SMG,
	EXPERIENCE,
	DASH,
	SHIELD,
	CHEST,
	BUILD,
	FINISH
}

const DIALOGUE = [

	"So, you had one job. Bring a gun.\n"
	+ "And yet, here we are. Use WASD to move "
	+ "and your mouse to aim.",

	"Fortunately, you remembered your knife. "
	+ "Unfortunately, everyone else remembered their guns.\n"
	+ "Left-click to stab the training dummy.",

	"Running directly at your problems is apparently "
	+ "your preferred strategy.\nRight-click to lunge "
	+ "and hit the dummy.",

	"This guy has a pistol. Unlike you, "
	+ "he read the equipment list.\n"
	+ "Dodge his shots and eliminate him.",

	"That's a shotgun. Getting close is a terrible idea.\n"
	+ "Unfortunately, getting close is your only idea.",

	"An assault rifle. He fires in three-round bursts.\n"
	+ "Move between bursts and take him out.",

	"A sniper. See that red line? "
	+ "That's your invitation to move somewhere else.\n"
	+ "Dodge the shot and eliminate him.",

	"An SMG. Apparently one bullet wasn't enough.\n"
	+ "Keep moving through the rapid bursts.",

	"You survived. Frankly, I'm surprised.\n"
	+ "Enemies drop green experience orbs. Collect them "
	+ "to fill your XP bar. Go ahead, collect this one.",

	"I've temporarily unlocked your dash.\n"
	+ "Hold a movement key and press SPACE to dodge. "
	+ "You're invulnerable while dashing, but it has a cooldown.",

	"Introducing personal space: industrial edition.\n"
	+ "Press Q to activate your temporary shield. "
	+ "It blocks incoming damage for a short time.\n"
	+ "In real runs, dash and shield must be unlocked through upgrades.",
	
	"Apparently, someone left supplies lying around.\n"
	+ "Approach the golden chest and press E to open it. "
	+ "Chests reward you with free upgrades.",

	"Press TAB to inspect your current statistics and "
	+ "every upgrade you've collected.\n"
	+ "Some powerful upgrades have drawbacks. "
	+ "Press TAB again when you're done.",

	"You're technically qualified now."
]

var step: int = Lesson.MOVE

var player
var arena
var game_ui

var target

var chest_manager

var distance_walked: float = 0.0
var last_position: Vector2

var starting_level: int

var dialogue_panel: PanelContainer
var lesson_label: Label
var dialogue_label: Label


func _ready() -> void:

	set_physics_process(false)

	if not GameState.tutorial_mode:
		return

	call_deferred("initialize_tutorial")

func initialize_tutorial() -> void:

	player = get_parent().get_node("Player")

	arena = get_parent().get_node("Arena")

	game_ui = get_parent().get_node("GameUI")

	chest_manager = get_parent().get_node("ChestManager")

	last_position = player.global_position

	# Verify HUD initialization
	if not is_instance_valid(game_ui.wave_label):

		push_error("GameUI wave label was not initialized!")
		return

	game_ui.wave_label.hide()

	build_dialogue_ui()

	player.upgrade_requested.connect(
		_on_tutorial_upgrade_requested
	)

	player.upgrade_requested.connect(
		on_tutorial_level_up
	)

	game_ui.tutorial_build_completed.connect(
		_on_build_tutorial_completed
	)

	begin_lesson()

	set_physics_process(true)

func build_dialogue_ui() -> void:

	var canvas = CanvasLayer.new()

	canvas.layer = 1

	add_child(canvas)

	dialogue_panel = PanelContainer.new()

	canvas.add_child(dialogue_panel)

	dialogue_panel.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_BOTTOM
	)

	dialogue_panel.offset_left = -440
	dialogue_panel.offset_right = 440
	dialogue_panel.offset_top = -145
	dialogue_panel.offset_bottom = -20

	dialogue_panel.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	var style = StyleBoxFlat.new()

	style.bg_color = Color(0.04, 0.05, 0.08, 0.95)

	style.border_color = Color(0.8, 0.2, 0.2)

	style.set_border_width_all(2)

	style.set_corner_radius_all(8)

	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12

	dialogue_panel.add_theme_stylebox_override(
		"panel",
		style
	)

	var content = VBoxContainer.new()

	content.mouse_filter = Control.MOUSE_FILTER_IGNORE

	dialogue_panel.add_child(content)

	lesson_label = Label.new()

	lesson_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.3, 0.3)
	)

	content.add_child(lesson_label)

	dialogue_label = Label.new()

	dialogue_label.add_theme_font_size_override(
		"font_size",
		18
	)

	dialogue_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	content.add_child(dialogue_label)


func begin_lesson() -> void:

	player.health = player.max_health

	dialogue_panel.show()

	lesson_label.text = "NARRATOR | LESSON %d / %d" % [
		step + 1,
		DIALOGUE.size()
	]

	dialogue_label.text = DIALOGUE[step]

	if VOICE_LINES.has(step):

		VoiceManager.play_line(
			VOICE_LINES[step],
			true
		)

	match step:

		Lesson.MOVE:

			distance_walked = 0.0

			last_position = player.global_position

		Lesson.STAB:

			spawn_dummy(100.0)

		Lesson.LUNGE:

			player.lunge_timer = 0.0

			spawn_dummy(180.0)

		Lesson.PISTOL:

			spawn_enemy(0)

		Lesson.SHOTGUN:

			spawn_enemy(1)

		Lesson.ASSAULT_RIFLE:

			spawn_enemy(3)

		Lesson.SNIPER:

			spawn_enemy(2)

		Lesson.SMG:

			spawn_enemy(4)

		Lesson.EXPERIENCE:

			starting_level = player.level

			var orb = XP_SCENE.instantiate()

			orb.xp_value = (
				player.xp_needed - player.xp
			)

			orb.position = get_parent().to_local(
				spawn_point(150.0)
			)

			get_parent().add_child(orb)

		Lesson.DASH:

			player.dash_unlocked = true

			player.dash_timer = 0.0

		Lesson.SHIELD:

			player.shield_unlocked = true

			player.shield_timer = 0.0

		Lesson.CHEST:

			chest_manager.spawn_training_chest(
				spawn_point(150.0)
			)

		Lesson.BUILD:

			game_ui.tutorial_build_allowed = true

			game_ui.build_overview_seen = false

		Lesson.FINISH:

			dialogue_panel.hide()

			call_deferred("finish_tutorial")


func _physics_process(_delta: float) -> void:

	if not is_instance_valid(player):
		return

	match step:

		Lesson.MOVE:

			distance_walked += (
				player.global_position.distance_to(
					last_position
				)
			)

			last_position = player.global_position

			if distance_walked >= 150.0:

				advance()

		Lesson.STAB:

			if is_instance_valid(target):

				if target.stabbed:

					advance()

		Lesson.LUNGE:

			if is_instance_valid(target):

				if target.lunged:

					advance()

		Lesson.PISTOL, Lesson.SHOTGUN, \
		Lesson.ASSAULT_RIFLE, Lesson.SNIPER, Lesson.SMG:

			if not is_instance_valid(target):

				advance()

			elif target.is_queued_for_deletion():

				advance()

		Lesson.EXPERIENCE:

			if player.level > starting_level:

				if player.pending_upgrades == 0:

					advance()

		Lesson.DASH:

			if player.dash_remaining > 0.0:

				advance()

		Lesson.SHIELD:

			if player.shield_remaining > 0.0:

				if player.shield_remaining <= player.shield_duration - 1.0:

					advance()

		Lesson.CHEST:

			if chest_manager.training_chest_opened:

				if player.pending_upgrades == 0:

					advance()

func advance() -> void:

	if is_instance_valid(target):

		if not target.is_queued_for_deletion():

			target.queue_free()

	target = null

	clear_projectiles()

	step += 1

	begin_lesson()


func clear_projectiles() -> void:

	for bullet in get_tree().get_nodes_in_group(
		"enemy_projectiles"
	):

		bullet.queue_free()


func spawn_dummy(distance: float) -> void:

	var dummy = DUMMY_SCRIPT.new()

	dummy.position = get_parent().to_local(
		spawn_point(distance)
	)

	get_parent().add_child(dummy)

	target = dummy


func spawn_enemy(weapon: int) -> void:

	var enemy = ENEMY_SCENE.instantiate()

	enemy.weapon_type = weapon

	enemy.drop_xp = false

	enemy.position = get_parent().to_local(
		spawn_point(280.0)
	)

	get_parent().add_child(enemy)

	target = enemy


func spawn_point(distance: float) -> Vector2:

	var valid_area = Rect2(
		Vector2(80, 80),
		arena.arena_size - Vector2(160, 160)
	)

	for i in range(8):

		var angle = (
			player.rotation + TAU * i / 8.0
		)

		var candidate = (
			player.global_position
			+ Vector2.RIGHT.rotated(angle) * distance
		)

		if valid_area.has_point(
			arena.to_local(candidate)
		):

			return candidate

	return arena.to_global(
		arena.arena_size / 2.0
	)


func finish_tutorial() -> void:

	game_ui.is_game_over = true

	get_tree().paused = true

	game_ui.run_menu.show_menu(
		"TRAINING COMPLETE",

		"You are now officially underqualified.\n\n"

		+ "WAVES\n"
		+ "New enemies arrive every 30 seconds.\n"
		+ "Press F to skip the countdown when you're ready.\n\n"

		+ "BOSSES\n"
		+ "Every five XP-earned levels summons a boss.\n"
		+ "Defeat it to earn a free upgrade.\n\n"

		+ "SURVIVAL\n"
		+ "Collect health pickups to recover health.\n"
		+ "Chain kills within 3 seconds to build combos.\n\n"

		+ "BUILD & EXPLORATION\n"
		+ "Find golden chests and press E for free upgrades.\n"
		+ "Powerful upgrades may come with drawbacks.\n"
		+ "Press TAB to review your stats and acquired upgrades.\n\n"

		+ "SCORE\n"
		+ "Earn points from kills, bosses and survival time.\n"
		+ "Reach 150,000 points to achieve S+ rank.\n\n"

		+ "Try to survive. Preferably longer than I expect.",

		[
			["Start real run", GameState.start_run],
			["Main menu", GameState.go_to_main_menu]
		]
	)

func on_tutorial_level_up() -> void:

	if step == Lesson.EXPERIENCE or step == Lesson.CHEST:

		dialogue_panel.hide()

func _on_tutorial_upgrade_requested() -> void:

	if step != Lesson.EXPERIENCE:
		return

	var duration = VoiceManager.play_line(
		"tutorial_upgrade",
		true
	)

	await get_tree().create_timer(
		duration + 0.25,
		true
	).timeout

	if not is_instance_valid(player):
		return

	if step != Lesson.EXPERIENCE:
		return

	if player.pending_upgrades > 0:

		VoiceManager.play_line(
			"tutorial_rarity",
			true
		)

func _on_build_tutorial_completed() -> void:

	if step != Lesson.BUILD:
		return

	game_ui.tutorial_build_allowed = false

	advance()
