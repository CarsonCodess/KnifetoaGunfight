extends CanvasLayer

const ARCADE = preload("res://scripts/ui/arcade_theme.gd")

var dash_label: Label
var shield_label: Label
var kills_label: Label

var low_health_fx

var upgrade_subtitle: Label

var build_overlay: ColorRect

var tutorial_build_allowed: bool = false

var build_overview_seen: bool = false

var build_overview_stats: RichTextLabel
var build_overview_list: RichTextLabel

const UPGRADE_NAMES = {
	"health": "Second Wind",
	"speed": "Adrenaline",
	"damage": "Sharpened Edge",
	"dash": "Dash",
	"shield": "Shield",
	"vampirism": "Vampirism",
	"overdrive": "Overdrive",
	"critical_strike": "Critical Strike",
	"extended_blade": "Extended Blade",
	"second_chance": "Second Chance",
	"glass_cannon": "Glass Cannon",
	"juggernaut": "Juggernaut",
	"quick_hands": "Quick Hands",
	"kinetic_blade": "Kinetic Blade",
	"afterburner": "Afterburner",
	"reinforced_shield": "Reinforced Shield",
	"last_stand": "Last Stand",
	"momentum": "Momentum"
}

const LOADOUT_CARDS = {

	"glass_cannon":
		"RARE\n\nGLASS CANNON\n\n+45% DAMAGE\n-20% MAX HP",

	"juggernaut":
		"RARE\n\nJUGGERNAUT\n\n+50% MAX HP\n-15% SPEED",

	"quick_hands":
		"RARE\n\nQUICK HANDS\n\n-30% STAB CD\n-15% STAB DMG",

	"kinetic_blade":
		"RARE\n\nKINETIC BLADE\n\n+35% LUNGE SPEED\n+20% LUNGE CD",

	"afterburner":
		"RARE\n\nAFTERBURNER\n\n+30% DASH SPEED\n+25% DASH CD",

	"reinforced_shield":
		"RARE\n\nREINFORCED\nSHIELD\n\n+1s DURATION\n+2s COOLDOWN",

	"last_stand":
		"RARE\n\nLAST STAND\n\n+40% DAMAGE\nBELOW 35% HP",

	"momentum":
		"RARE\n\nMOMENTUM\n\n-0.18s LUNGE CD\nPER KILL"
}

var tutorial_upgrade_explained: bool = false

var streak_label

var boss_flash: ColorRect
var boss_flash_tween: Tween

var announcement: Label
var announcement_tween: Tween

var last_wave_title: String = ""
var boss_was_active: bool = false

var player

var wave_manager
var wave_label: Label

# HUD
var hp_bar: ProgressBar
var xp_bar: ProgressBar
var hp_label: Label
var level_label: Label
var ability_label: Label

signal tutorial_build_completed

var boss_panel: VBoxContainer
var boss_bar: ProgressBar
var boss_label: Label

# Upgrade menu
var overlay: ColorRect
var cards: HBoxContainer

const MENU_SCREEN = preload(
	"res://scripts/ui/menu_screen.gd"
)

var run_menu

var is_game_over: bool = false

func _ready() -> void:

	process_mode = Node.PROCESS_MODE_ALWAYS

	player = get_tree().get_first_node_in_group(
		"player"
	)

	wave_manager = get_parent().get_node_or_null(
		"WaveManager"
	)

	low_health_fx = preload(
		"res://scripts/ui/low_health_fx.gd"
	).new()

	add_child(low_health_fx)

	low_health_fx.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	build_boss_warning()

	build_hud()

	build_boss_hud()

	build_announcements()

	setup_kill_streak()

	build_upgrade_menu()

	overlay.visibility_changed.connect(
		func():
			streak_label.set_upgrade_dim(overlay.visible)
	)
	

	# Create pause and game-over menus
	run_menu = MENU_SCREEN.new()

	add_child(run_menu)

	run_menu.hide()
	
	build_overview_menu()

	if is_instance_valid(player):

		player.upgrade_requested.connect(show_upgrades)

		player.died.connect(on_player_died)
		
		player.second_chance_triggered.connect(
		func():
			announce("SECOND CHANCE ACTIVATED", Color.GOLD)
		)


func build_hud() -> void:

	var hud = VBoxContainer.new()

	hud.theme = ARCADE.make_theme()

	add_child(hud)

	hud.position = Vector2(20, 20)
	hud.custom_minimum_size = Vector2(300, 0)

	hp_label = Label.new()
	hud.add_child(hp_label)

	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(300, 16)
	hp_bar.show_percentage = false
	hud.add_child(hp_bar)

	level_label = Label.new()
	hud.add_child(level_label)

	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(300, 10)
	xp_bar.show_percentage = false
	hud.add_child(xp_bar)

	ability_label = Label.new()
	hud.add_child(ability_label)
	
	ability_label.hide()

	dash_label = Label.new()
	dash_label.add_theme_color_override("font_color", ARCADE.CYAN)
	hud.add_child(dash_label)

	shield_label = Label.new()
	shield_label.add_theme_color_override("font_color", ARCADE.PURPLE)
	hud.add_child(shield_label)

	var hp_style = StyleBoxFlat.new()
	hp_style.bg_color = Color(0.9, 0.2, 0.2)

	hp_bar.add_theme_stylebox_override(
		"fill",
		hp_style
	)

	var xp_style = StyleBoxFlat.new()
	xp_style.bg_color = Color(0.2, 0.9, 0.4)

	xp_bar.add_theme_stylebox_override(
		"fill",
		xp_style
	)
	
	wave_label = Label.new()

	hud.add_child(wave_label)
	
	style_progress_bar(hp_bar, ARCADE.PINK)
	style_progress_bar(xp_bar, ARCADE.CYAN)

	hp_label.add_theme_color_override(
		"font_color", ARCADE.PINK
	)

	level_label.add_theme_color_override(
		"font_color", ARCADE.CYAN
	)
	
	kills_label = Label.new()
	kills_label.theme = ARCADE.make_theme()

	add_child(kills_label)

	kills_label.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_RIGHT
	)

	kills_label.offset_left = -220
	kills_label.offset_right = -20
	kills_label.offset_top = 20
	kills_label.offset_bottom = 60

	kills_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _process(_delta: float) -> void:

	if is_instance_valid(player) and not player.is_queued_for_deletion():

		low_health_fx.update_effect(
			_delta,
			player.health / maxf(player.max_health, 1.0),
			not get_tree().paused
			and not GameState.tutorial_mode
			and player.health > 0.0
		)

	else:

		low_health_fx.update_effect(
			_delta,
			1.0,
			false
		)

	kills_label.text = "KILLS %04d" % GameState.kills

	update_boss_hud()

	if not is_instance_valid(player):
		return

	hp_bar.max_value = player.max_health
	hp_bar.value = player.health

	xp_bar.max_value = player.xp_needed
	xp_bar.value = player.xp

	hp_label.text = "HP: %d / %d" % [
		roundi(player.health),
		roundi(player.max_health)
	]

	level_label.text = "LEVEL %d | %d / %d XP" % [
		player.level,
		player.xp,
		player.xp_needed
	]

	var dash_text = "LOCKED"
	var shield_text = "LOCKED"

	if player.dash_unlocked:

		if player.dash_timer <= 0.0:
			dash_text = "READY"
		else:
			dash_text = "%.1fs" % player.dash_timer

	if player.shield_unlocked:

		if player.shield_timer <= 0.0:
			shield_text = "READY"
		else:
			shield_text = "%.1fs" % player.shield_timer

	dash_label.text = "DASH // " + dash_text
	shield_label.text = "SHIELD // " + shield_text

	ability_label.text = (
		"Dash: " + dash_text
		+ " | Shield: " + shield_text
	)
	
	if is_instance_valid(wave_manager):

		wave_label.text = (
			"WAVE %d | Next wave: %ds\nPress F to skip wave." % [
				wave_manager.wave,
				ceili(wave_manager.time_until_wave)
			]
		)
	
	var chest_manager = get_tree().get_first_node_in_group(
	"chest_manager"
	)

	if is_instance_valid(chest_manager):

		var chest_hint: String = chest_manager.get_hint()

		if not chest_hint.is_empty():

			wave_label.text += "\n" + chest_hint
	
	check_announcements()

func build_upgrade_menu() -> void:

	overlay = ColorRect.new()

	add_child(overlay)

	overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	overlay.color = Color(0.03, 0.04, 0.06, 0.94)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var center = CenterContainer.new()

	overlay.add_child(center)
	
	center.z_index = 2

	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var content = VBoxContainer.new()
	
	content.theme = ARCADE.make_theme()

	content.add_theme_constant_override(
		"separation",
		20
	)

	center.add_child(content)

	var title = Label.new()

	title.text = "LEVEL UP!"
	ARCADE.style_heading(title, 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)

	content.add_child(title)

	upgrade_subtitle = Label.new()

	upgrade_subtitle.text = "Choose your upgrade"
	upgrade_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	content.add_child(upgrade_subtitle)

	cards = HBoxContainer.new()

	cards.add_theme_constant_override(
		"separation",
		16
	)

	content.add_child(cards)

	overlay.hide()


func show_upgrades() -> void:

	if is_game_over:
		return

	if not is_instance_valid(player):
		return

	get_tree().paused = true

	AudioManager.play_sfx("upgrade", -5.0)

	overlay.show()

	if GameState.tutorial_mode and not tutorial_upgrade_explained:

		tutorial_upgrade_explained = true

		upgrade_subtitle.add_theme_font_size_override(
			"font_size",
			16
		)

		upgrade_subtitle.text = (
			"Congratulations! You're slightly less doomed.\n"
			+ "Choose ONE upgrade. Combat is paused.\n\n"
			+ "COMMON / RARE / EPIC: Increasing stat bonuses\n"
			+ "Health, damage and speed improve your stats.\n"
			+ "Dash and shield unlock new abilities.\n\n"
			+ "SPECIAL RARES: Vampirism, Overdrive, Critical Strike "
			+ "and Extended Blade.\n"
			+ "LEGENDARY: Second Chance saves you from "
			+ "one lethal hit."
		)

	else:

		upgrade_subtitle.remove_theme_font_size_override(
			"font_size"
		)

		upgrade_subtitle.text = "Choose your upgrade"

	# Remove previous cards
	for child in cards.get_children():

		cards.remove_child(child)
		child.queue_free()

	# Create upgrade pool
	var pool = [
		"health",
		"speed",
		"damage"
	]

	if not GameState.tutorial_mode:

		if not player.dash_unlocked:
			pool.append("dash")

		if not player.shield_unlocked:
			pool.append("shield")

	pool.shuffle()

	var selected_ids = pool.slice(0, 3)

	var rare_pool: Array[String] = []

	for id in [
		"vampirism",
		"overdrive",
		"critical_strike",
		"extended_blade"
	]:

		if player.can_receive_rare_upgrade(id):

			rare_pool.append(id)
			
	# New one-time loadout upgrades
	for id in LOADOUT_CARDS:

		if player.can_receive_rare_upgrade(id):

			rare_pool.append(id)

	var special_roll = randf()

	# 1% chance of a legendary upgrade
	if special_roll < 0.01:

		if player.can_receive_rare_upgrade("second_chance"):

			selected_ids[randi_range(0, 2)] = "second_chance"

	# 30% chance of a special rare upgrade
	elif special_roll < 0.31:

		if not rare_pool.is_empty():

			selected_ids[randi_range(0, 2)] = rare_pool.pick_random()

	var reveal_tween = create_tween().set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	# Create three different cards
	for i in range(3):

		var upgrade = roll_upgrade(selected_ids[i])

		var button = Button.new()

		button.text = upgrade["text"]

		button.custom_minimum_size = Vector2(240, 240)

		button.add_theme_font_size_override(
			"font_size", 28
		)

		button.add_theme_color_override(
			"font_color",
			upgrade["color"]
		)

		var style = StyleBoxFlat.new()

		style.bg_color = Color(0.10, 0.12, 0.16)
		style.border_color = upgrade["color"]

		style.set_border_width_all(2)
		style.set_corner_radius_all(10)

		button.add_theme_stylebox_override(
			"normal",
			style
		)
		
		ARCADE.style_button(button, upgrade["color"])

		button.disabled = true
		button.modulate.a = 0.0

		cards.add_child(button)

		button.pressed.connect(
			choose_upgrade.bind(upgrade)
		)

		reveal_tween.tween_property(
			button,
			"modulate:a",
			1.0,
			0.20
		)

	reveal_tween.finished.connect(enable_cards)
	


func enable_cards() -> void:

	for child in cards.get_children():

		if child is Button:
			child.disabled = false


func roll_upgrade(id: String) -> Dictionary:
	
	if LOADOUT_CARDS.has(id):

		return {
			"id": id,
			"multiplier": 1.0,
			"color": Color.CORNFLOWER_BLUE,
			"text": LOADOUT_CARDS[id]
		}
	
	if id in [
	"vampirism",
	"overdrive",
	"critical_strike",
	"extended_blade",
	"second_chance"
	]:

		return roll_rare_upgrade(id)

	if id == "dash":

		return {
			"id": "dash",
			"multiplier": 1.0,
			"color": Color.GOLD,
			"text": "ABILITY\n\nDASH\n\nUnlock dash"
		}

	if id == "shield":

		return {
			"id": "shield",
			"multiplier": 1.0,
			"color": Color.GOLD,
			"text": "ABILITY\n\nSHIELD\n\nUnlock shield"
		}

	var roll = randf()

	var rarity: int = 0

	if roll < 0.05:
		rarity = 2

	elif roll < 0.30:
		rarity = 1

	var rarity_names = [
		"COMMON",
		"RARE",
		"EPIC"
	]

	var rarity_colors = [
		Color.LIGHT_GRAY,
		Color.CORNFLOWER_BLUE,
		Color.MEDIUM_PURPLE
	]

	var multiplier: float = 1.0
	var upgrade_name: String = ""

	match id:

		"health":

			upgrade_name = "SECOND WIND"

			multiplier = [1.25, 1.50, 1.75][rarity]

		"speed":

			upgrade_name = "ADRENALINE"

			multiplier = [1.10, 1.15, 1.20][rarity]

		"damage":

			upgrade_name = "SHARPENED EDGE"

			multiplier = [1.20, 1.35, 1.50][rarity]

	var improvement = roundi(
		(multiplier - 1.0) * 100
	)

	var card_text = "%s\n\n%s\n\n+%d%% %s" % [
		rarity_names[rarity],
		upgrade_name,
		improvement,
		id.to_upper()
	]

	return {
		"id": id,
		"multiplier": multiplier,
		"color": rarity_colors[rarity],
		"text": card_text
	}


func choose_upgrade(upgrade: Dictionary) -> void:

	if not is_instance_valid(player):
		return

	var success = player.apply_upgrade(
		upgrade["id"],
		upgrade["multiplier"]
	)

	if not success:
		return

	var rarity_text = str(upgrade["text"]).to_upper()

	var rarity = rarity_text.get_slice("\n", 0)

	# Announce rare or better upgrades
	if not GameState.tutorial_mode:

		if rarity in ["RARE", "EPIC", "LEGENDARY"]:

			VoiceManager.play_line(
				"rare_upgrade",
				true,
				30
			)

	if player.pending_upgrades > 0:

		show_upgrades()

	else:

		if "LEGENDARY" in rarity_text:

			AudioManager.play_sfx("legendary", -5.0)

		elif "RARE" in rarity_text:

			AudioManager.play_sfx("rare", -6.0)

		else:

			AudioManager.play_sfx("click")

		overlay.hide()

		get_tree().paused = false

func build_boss_hud() -> void:

	boss_panel = VBoxContainer.new()

	add_child(boss_panel)

	boss_panel.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_BOTTOM
	)

	boss_panel.offset_left = -275
	boss_panel.offset_right = 275
	boss_panel.offset_top = -80
	boss_panel.offset_bottom = -20

	boss_label = Label.new()

	boss_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	boss_label.add_theme_font_size_override(
		"font_size",
		20
	)

	boss_panel.add_child(boss_label)

	boss_bar = ProgressBar.new()

	boss_bar.custom_minimum_size = Vector2(550, 18)

	boss_bar.show_percentage = false

	var style = StyleBoxFlat.new()

	style.bg_color = Color(0.9, 0.1, 0.2)

	boss_bar.add_theme_stylebox_override(
		"fill",
		style
	)

	boss_panel.add_child(boss_bar)

	boss_panel.hide()


func update_boss_hud() -> void:

	var boss = get_tree().get_first_node_in_group(
		"bosses"
	)

	if not is_instance_valid(boss):

		boss_panel.hide()

		return

	if boss.is_queued_for_deletion():

		boss_panel.hide()

		return

	boss_panel.show()

	boss_bar.max_value = boss.max_health
	boss_bar.value = boss.health

	boss_label.text = "THE OVERKILL | %d / %d HP" % [
		roundi(boss.health),
		roundi(boss.max_health)
	]

	if boss.is_enraged():

		boss_label.text += " | ENRAGED"

func _unhandled_input(event: InputEvent) -> void:

	if not is_game_over:

		if is_instance_valid(player):

			if player.death_started:
				return

	if is_game_over:

		if not GameState.tutorial_mode:

			if event.is_action_pressed("restart_run"):

				if not event.is_echo() and run_menu.visible:

					get_viewport().set_input_as_handled()

					GameState.restart_run()

		return

	# Do not interrupt upgrade selection
	if overlay.visible:
		return

	if event.is_action_pressed("pause"):

		if event.is_echo():
			return

		get_viewport().set_input_as_handled()

		if run_menu.visible:

			if run_menu.settings_open:

				show_pause_menu()

			else:

				resume_game()

		else:

			show_pause_menu()


func show_pause_menu() -> void:

	get_tree().paused = true

	run_menu.show_menu(
		"PAUSED",
		"",
		[
			["Resume", resume_game],
			["Settings", show_pause_settings],
			["Restart run", GameState.restart_run],
			["Main menu", GameState.go_to_main_menu]
		]
	)
	


func resume_game() -> void:

	run_menu.hide()

	get_tree().paused = false


func show_pause_settings() -> void:

	run_menu.show_settings(show_pause_menu)


func on_player_died(final_level: int) -> void:

	is_game_over = true
	
	AudioManager.play_sfx("game_over", -5.0)
	AudioManager.stop_music()

	call_deferred(
		"show_game_over",
		final_level
	)


func show_game_over(final_level: int) -> void:

	get_tree().paused = true

	overlay.hide()

	var final_wave = 0
	var survival_time = 0.0

	if is_instance_valid(wave_manager):

		final_wave = wave_manager.wave

		survival_time = wave_manager.elapsed_time

	var records = GameState.record_run(
		final_wave,
		final_level,
		survival_time
	)

	# Calculate final score
	var score: int = records["score"]

	# Calculate performance grade
	var result = get_run_rank(score)

	var summary = (
		result["title"] + "\n\n"
		+ "FINAL SCORE: %d\n\n" % score
		+ "Survival time: %s\n" % GameState.format_time(
			survival_time
		)
		+ "Wave reached: %d\n" % final_wave
		+ "Level reached: %d\n" % final_level
		+ "Enemies killed: %d\n" % GameState.kills
		+ "Bosses defeated: %d\n\n" % GameState.boss_kills
		+ "[R] QUICK RESTART"
	)

	run_menu.show_menu(
		"GAME OVER // RANK " + result["rank"],
		summary,
		[
			["Try again", GameState.restart_run],
			["Main menu", GameState.go_to_main_menu]
		]
	)
	
	color_game_over_rank(result["rank"])
	
	build_rank_panel()
	
	build_personal_best_panel(records)
	
	play_results_voice(
		result["rank"],
		records
	)
	
func style_progress_bar(bar: ProgressBar, color: Color):
	var background = StyleBoxFlat.new()
	background.bg_color = color.darkened(0.85)

	var fill = StyleBoxFlat.new()
	fill.bg_color = color

	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)

	bar.show_percentage = false

func build_announcements():
	announcement = Label.new()

	announcement.theme = ARCADE.make_theme()
	announcement.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	announcement.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	announcement.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(announcement)

	announcement.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_TOP
	)

	announcement.offset_left = -450
	announcement.offset_right = 450
	announcement.offset_top = 110
	announcement.offset_bottom = 180

	ARCADE.style_heading(announcement, 24)

	announcement.hide()


func announce(message: String, color: Color, duration: float = 1.5):
	if announcement_tween and announcement_tween.is_valid():
		announcement_tween.kill()

	announcement.text = message
	announcement.add_theme_color_override("font_color", color)

	announcement.modulate.a = 1.0
	announcement.show()

	announcement_tween = create_tween()

	announcement_tween.tween_interval(duration)

	announcement_tween.tween_property(
		announcement,
		"modulate:a",
		0.0,
		0.6
	)

	announcement_tween.finished.connect(
		func(): announcement.hide()
	)


func check_announcements():
	if GameState.tutorial_mode:
		return

	if is_instance_valid(wave_label):
		var wave_title = wave_label.text.get_slice("|", 0).strip_edges()

		if wave_title.begins_with("WAVE") and wave_title != last_wave_title:
			last_wave_title = wave_title
			announce(wave_title, ARCADE.CYAN)
			AudioManager.play_sfx("wave")

	var boss_active = not get_tree().get_nodes_in_group("bosses").is_empty()

	if boss_active and not boss_was_active:

		boss_entrance()

	boss_was_active = boss_active
	
func setup_kill_streak() -> void:

	streak_label = preload(
		"res://scripts/ui/kill_streak.gd"
	).new()

	streak_label.theme = ARCADE.make_theme()

	add_child(streak_label)

	streak_label.set_anchors_preset(
		Control.PRESET_CENTER_TOP
	)

	streak_label.offset_left = -450.0
	streak_label.offset_right = 450.0

	streak_label.offset_top = 160.0
	streak_label.offset_bottom = 220.0

	streak_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	streak_label.vertical_alignment = (
		VERTICAL_ALIGNMENT_CENTER
	)

	streak_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ARCADE.style_heading(streak_label, 20)

	streak_label.add_theme_constant_override(
		"outline_size",
		6
	)

	streak_label.add_theme_color_override(
		"font_outline_color",
		Color.BLACK
	)

func build_boss_warning() -> void:

	boss_flash = ColorRect.new()

	add_child(boss_flash)

	boss_flash.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	boss_flash.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	boss_flash.color = Color(
		1.0, 0.04, 0.15, 0.18
	)

	boss_flash.modulate.a = 0.0

	boss_flash.hide()

func boss_entrance() -> void:

	announce(
		"WARNING // BOSS INCOMING",
		ARCADE.PINK,
		2.2
	)

	AudioManager.play_sfx("boss", -5.0)

	# Camera shake
	var combat_fx = get_parent().get_node_or_null(
		"CombatFX"
	)

	if is_instance_valid(combat_fx):

		combat_fx.shake(8.0)

	# Cancel any previous entrance animation
	if boss_flash_tween and boss_flash_tween.is_valid():

		boss_flash_tween.kill()

	boss_flash.show()

	boss_flash.modulate.a = 0.0

	boss_flash_tween = create_tween()

	boss_flash_tween.set_pause_mode(
		Tween.TWEEN_PAUSE_STOP
	)

	# Red pulse
	boss_flash_tween.tween_property(
		boss_flash,
		"modulate:a",
		1.0,
		0.15
	)

	boss_flash_tween.tween_property(
		boss_flash,
		"modulate:a",
		0.0,
		0.8
	)

	boss_flash_tween.finished.connect(
		func():
			boss_flash.hide()
	)

func get_run_rank(score: int) -> Dictionary:

	if score >= 150000:

		return {
			"rank": "S+",
			"title": "THE GUN WAS UNNECESSARY"
		}

	elif score >= 75000:

		return {
			"rank": "S",
			"title": "ABSOLUTE MENACE"
		}

	elif score >= 35000:

		return {
			"rank": "A",
			"title": "CERTIFIED MENACE"
		}

	elif score >= 15000:

		return {
			"rank": "B",
			"title": "PROFESSIONAL STABBER"
		}

	elif score >= 6000:

		return {
			"rank": "C",
			"title": "SURVIVOR"
		}

	elif score >= 1500:

		return {
			"rank": "D",
			"title": "QUESTIONABLE STRATEGY"
		}

	return {
		"rank": "F",
		"title": "SHOULD'VE BROUGHT A GUN"
	}

func build_rank_panel() -> void:

	var panel = PanelContainer.new()

	panel.theme = ARCADE.make_theme()

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(panel)

	panel.z_index = 5

	panel.set_anchors_preset(
		Control.PRESET_CENTER_RIGHT
	)

	panel.offset_left = -315
	panel.offset_right = -75
	panel.offset_top = -155
	panel.offset_bottom = 155

	# Panel styling
	var style = StyleBoxFlat.new()

	style.bg_color = Color("#10121F")

	style.border_color = Color("#33384D")

	style.set_border_width_all(1)

	style.set_corner_radius_all(6)

	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 15
	style.content_margin_bottom = 15

	panel.add_theme_stylebox_override(
		"panel",
		style
	)

	var content = VBoxContainer.new()

	content.mouse_filter = Control.MOUSE_FILTER_IGNORE

	content.add_theme_constant_override(
		"separation",
		12
	)

	panel.add_child(content)

	# Heading
	var heading = Label.new()

	heading.text = "RANK REQUIREMENTS"

	heading.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	ARCADE.style_heading(heading, 14)

	content.add_child(heading)

	content.add_child(HSeparator.new())

	# Rank information
	var ranks = [
		["S+", "150,000+", Color("#B026FF")],
		["S", "75,000+", Color("#FFD700")],
		["A", "35,000+", Color("#00E5FF")],
		["B", "15,000+", Color("#60A5FA")],
		["C", "6,000+", Color("#4ADE80")],
		["D", "1,500+", Color("#FF9F43")],
		["F", "BELOW 1,500", Color("#FF416C")]
	]

	for rank in ranks:

		var row = HBoxContainer.new()

		row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		content.add_child(row)

		var rank_name = Label.new()

		rank_name.text = rank[0]

		rank_name.add_theme_font_size_override(
			"font_size",
			18
		)

		rank_name.add_theme_color_override(
			"font_color",
			rank[2]
		)

		row.add_child(rank_name)

		var points = Label.new()

		points.text = rank[1]

		points.size_flags_horizontal = (
			Control.SIZE_EXPAND_FILL
		)

		points.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_RIGHT
		)

		points.add_theme_font_size_override(
			"font_size",
			14
		)

		row.add_child(points)

func color_game_over_rank(rank: String) -> void:

	var rank_colors = {
		"S+": Color("#B026FF"),
		"S": Color("#FFD700"),
		"A": Color("#00E5FF"),
		"B": Color("#60A5FA"),
		"C": Color("#4ADE80"),
		"D": Color("#FF9F43"),
		"F": Color("#FF416C")
	}

	var heading_text = "GAME OVER // RANK " + rank

	for node in run_menu.find_children(
		"*",
		"Label",
		true,
		false
	):

		if node is Label:

			if node.text == heading_text:

				node.add_theme_color_override(
					"font_color",
					rank_colors.get(rank, Color.WHITE)
				)

				break

func roll_rare_upgrade(id: String) -> Dictionary:

	match id:

		"vampirism":

			return {
				"id": id,
				"multiplier": 1.0,
				"color": Color.CORNFLOWER_BLUE,
				"text": "RARE\n\nVAMPIRISM\n\n+1 HP PER KILL"
			}

		"overdrive":

			var improvement = roundi(
				(1.0 - maxf(
					0.45,
					player.lunge_cooldown * 0.85
				) / player.lunge_cooldown) * 100
			)

			return {
				"id": id,
				"multiplier": 0.85,
				"color": Color.CORNFLOWER_BLUE,
				"text": "RARE\n\nOVERDRIVE\n\n-%d%% LUNGE\nCOOLDOWN" % improvement
			}

		"critical_strike":

			return {
				"id": id,
				"multiplier": 0.10,
				"color": Color.CORNFLOWER_BLUE,
				"text": "RARE\n\nCRITICAL\nSTRIKE\n\n+10% CRIT CHANCE"
			}

		"extended_blade":

			var improvement = roundi(
				(minf(
					1.8,
					player.blade_range_multiplier * 1.15
				) / player.blade_range_multiplier - 1.0) * 100
			)

			return {
				"id": id,
				"multiplier": 1.15,
				"color": Color.CORNFLOWER_BLUE,
				"text": "RARE\n\nEXTENDED\nBLADE\n\n+%d%% REACH" % improvement
			}

		"second_chance":

			return {
				"id": id,
				"multiplier": 1.0,
				"color": Color.GOLD,
				"text": "LEGENDARY\n\nSECOND\nCHANCE\n\nSURVIVE DEATH\nONCE"
			}

	return {}

func build_personal_best_panel(records: Dictionary) -> void:

	# Only display when a record is broken
	if not (
		records["new_score"]
		or records["new_time"]
		or records["new_wave"]
		or records["new_kills"]
	):
		return

	var panel = PanelContainer.new()

	panel.theme = ARCADE.make_theme()

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(panel)

	panel.z_index = 5

	panel.set_anchors_preset(
		Control.PRESET_CENTER_LEFT
	)

	panel.offset_left = 75
	panel.offset_right = 315
	panel.offset_top = -155
	panel.offset_bottom = 155

	# Gold panel styling
	var style = StyleBoxFlat.new()

	style.bg_color = Color("#15130D")

	style.border_color = Color.GOLD

	style.set_border_width_all(2)

	style.set_corner_radius_all(6)

	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 15
	style.content_margin_bottom = 15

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

	# Heading
	var heading_text = "NEW RECORD!"

	if records["new_score"]:

		heading_text = "NEW HIGH SCORE!"

	var heading = add_record_label(
		content,
		heading_text,
		Color.GOLD,
		18
	)

	content.add_child(HSeparator.new())

	# High score animation
	if records["new_score"]:

		var score_label = add_record_label(
			content,
			"0",
			Color.GOLD,
			28
		)

		add_record_label(
			content,
			"PREVIOUS: %d" % records["previous_score"],
			Color.LIGHT_GRAY,
			14
		)

		add_record_label(
			content,
			"+%d POINTS" % (
				records["score"] - records["previous_score"]
			),
			Color("#4ADE80"),
			16
		)

		var score_tween = create_tween()

		score_tween.set_pause_mode(
			Tween.TWEEN_PAUSE_PROCESS
		)

		score_tween.tween_method(
			func(value):
				score_label.text = "%d" % roundi(value),
			0.0,
			float(records["score"]),
			1.2
		).set_trans(
			Tween.TRANS_CUBIC
		).set_ease(
			Tween.EASE_OUT
		)

		content.add_child(HSeparator.new())

	# Other personal records
	if records["new_time"]:

		add_record_label(
			content,
			"NEW SURVIVAL RECORD",
			Color("#4ADE80"),
			14
		)

	if records["new_wave"]:

		add_record_label(
			content,
			"NEW WAVE RECORD",
			Color("#4ADE80"),
			14
		)

	if records["new_kills"]:

		add_record_label(
			content,
			"NEW KILL RECORD",
			Color("#4ADE80"),
			14
		)

	# Panel entrance animation
	panel.modulate.a = 0.0

	var entrance_tween = create_tween()

	entrance_tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	entrance_tween.tween_property(
		panel,
		"modulate:a",
		1.0,
		0.4
	)

	# Celebration sound
	entrance_tween.tween_callback(
		func():
			AudioManager.play_sfx("legendary", -5.0)
	)

	# Gold heading pulse
	var pulse = create_tween()

	pulse.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	pulse.set_loops(3)

	pulse.tween_property(
		heading,
		"modulate:a",
		0.55,
		0.4
	)

	pulse.tween_property(
		heading,
		"modulate:a",
		1.0,
		0.4
	)
	
func add_record_label(
	parent: VBoxContainer,
	message: String,
	color: Color,
	font_size: int
) -> Label:

	var label = Label.new()

	label.text = message

	label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	label.add_theme_color_override(
		"font_color",
		color
	)

	parent.add_child(label)

	return label


func play_results_voice(
	rank: String,
	records: Dictionary
) -> void:

	var rank_lines = {
		"S+": "rank_s_plus",
		"S": "rank_s",
		"A": "rank_a",
		"B": "rank_b",
		"C": "rank_c",
		"D": "rank_d",
		"F": "rank_f"
	}

	var rank_line: String = rank_lines.get(
		rank,
		"rank_f"
	)

	# New high score
	if records["new_score"]:

		VoiceManager.play_sequence(
			rank_line,
			"high_score",
			90
		)

	# Other personal records
	elif (
		records["new_time"]
		or records["new_wave"]
		or records["new_kills"]
	):

		VoiceManager.play_sequence(
			rank_line,
			"personal_best",
			90
		)

	# Normal game over
	else:

		VoiceManager.play_line(
			rank_line,
			true,
			80
		)

func build_overview_menu() -> void:

	build_overlay = ColorRect.new()

	add_child(build_overlay)

	build_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	build_overlay.color = Color(0.03, 0.04, 0.06, 0.94)

	build_overlay.z_index = 10

	build_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	# Center the content
	var center = CenterContainer.new()

	build_overlay.add_child(center)

	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var content = VBoxContainer.new()

	content.theme = ARCADE.make_theme()

	content.add_theme_constant_override(
		"separation",
		18
	)

	center.add_child(content)

	# Title
	var title = Label.new()

	title.text = "CURRENT BUILD"

	ARCADE.style_heading(title, 32)

	title.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	content.add_child(title)

	# Two columns
	var columns = HBoxContainer.new()

	columns.add_theme_constant_override(
		"separation",
		20
	)

	content.add_child(columns)

	# Statistics
	build_overview_stats = create_overview_panel(
		columns,
		"STATISTICS"
	)

	# Upgrade history
	build_overview_list = create_overview_panel(
		columns,
		"ACQUIRED UPGRADES"
	)

	# Close instructions
	var instructions = Label.new()

	instructions.text = "[TAB] CLOSE BUILD OVERVIEW"

	instructions.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	instructions.add_theme_color_override(
		"font_color",
		Color.LIGHT_GRAY
	)

	content.add_child(instructions)

	build_overlay.hide()

	build_overview_seen = true

	get_tree().paused = false


func create_overview_panel(
	parent: Control,
	heading: String
) -> RichTextLabel:

	var panel = PanelContainer.new()

	panel.custom_minimum_size = Vector2(360, 420)

	parent.add_child(panel)

	var style = StyleBoxFlat.new()

	style.bg_color = Color("#0C1120")
	style.border_color = Color("#334F65")

	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(16.0)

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

	var title = Label.new()

	title.text = heading

	title.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	title.add_theme_font_size_override(
		"font_size",
		22
	)

	title.add_theme_color_override(
		"font_color",
		Color("#00E5FF")
	)

	content.add_child(title)

	content.add_child(HSeparator.new())

	var information = RichTextLabel.new()

	information.bbcode_enabled = true

	information.scroll_active = true

	information.size_flags_vertical = (
		Control.SIZE_EXPAND_FILL
	)

	information.add_theme_font_size_override(
		"normal_font_size",
		18
	)

	content.add_child(information)

	return information

func refresh_build_overview() -> void:

	if not is_instance_valid(player):
		return

	var damage_multiplier: float = 1.0

	var last_stand_active = (
		player.acquired_loadout_upgrades.has("last_stand")
		and player.health <= player.max_health * 0.35
	)

	if last_stand_active:

		damage_multiplier = 1.40

	var stats = PackedStringArray()

	stats.append(
		"Health: %d / %d" % [
			roundi(player.health),
			roundi(player.max_health)
		]
	)

	stats.append(
		"Move speed: %d px/s" % roundi(player.move_speed)
	)

	stats.append(
		"Stab damage: %.1f" % (
			player.stab_damage * damage_multiplier
		)
	)

	stats.append(
		"Lunge damage: %.1f" % (
			player.lunge_damage * damage_multiplier
		)
	)

	stats.append(
		"Stab cooldown: %.2fs" % player.stab_cooldown
	)

	stats.append(
		"Lunge cooldown: %.2fs" % player.lunge_cooldown
	)

	stats.append(
		"Lunge speed: %d px/s" % roundi(player.lunge_speed)
	)

	stats.append(
		"Critical chance: %d%%" % roundi(
			player.critical_chance * 100.0
		)
	)

	stats.append(
		"Blade reach: +%d%%" % roundi(
			(player.blade_range_multiplier - 1.0) * 100.0
		)
	)

	stats.append(
		"Vampirism: %d HP / kill" % roundi(
			player.vampirism_heal
		)
	)

	if player.dash_unlocked:

		stats.append(
			"Dash: %.2fs cooldown" % player.dash_cooldown
		)

	else:

		stats.append("Dash: LOCKED")

	if player.shield_unlocked:

		stats.append(
			"Shield: %.1fs / %.1fs CD" % [
				player.shield_duration,
				player.shield_cooldown
			]
		)

	else:

		stats.append("Shield: LOCKED")

	if last_stand_active:

		stats.append(
			"[color=#FF416C]LAST STAND ACTIVE[/color]"
		)

	build_overview_stats.text = "\n".join(stats)

	# Refresh acquired upgrades
	var upgrades = PackedStringArray()

	for id in player.upgrade_history:

		var count: int = player.upgrade_history[id]

		var upgrade_name: String = UPGRADE_NAMES.get(
			id,
			id.capitalize()
		)

		var color: String = "#FFFFFF"

		if id == "second_chance":

			color = "#FFD700"

			if player.second_chance_used:

				upgrade_name += " (USED)"

		elif id in ["dash", "shield"]:

			color = "#FFD700"

		elif id not in ["health", "speed", "damage"]:

			color = "#6495ED"

		upgrades.append(
			"[color=%s]%s x%d[/color]" % [
				color,
				upgrade_name,
				count
			]
		)

	if upgrades.is_empty():

		upgrades.append(
			"[color=#A0AEC0]No upgrades acquired yet.[/color]"
		)

	build_overview_list.text = "\n".join(upgrades)
	
func _input(event: InputEvent) -> void:

	if not is_instance_valid(build_overlay):
		return

	if event.is_echo():
		return

	# Close an existing build overview
	if build_overlay.visible:

		if event.is_action_pressed("build_overview") \
		or event.is_action_pressed("pause"):

			build_overlay.hide()

			build_overview_seen = true

			get_tree().paused = false

			get_viewport().set_input_as_handled()

			if GameState.tutorial_mode and tutorial_build_allowed:

				tutorial_build_completed.emit()

		return

	# Only open during normal gameplay
	if not event.is_action_pressed("build_overview"):
		return

	if is_game_over:
		return

	if GameState.tutorial_mode and not tutorial_build_allowed:
		return

	if get_tree().paused:
		return

	if not is_instance_valid(player):
		return

	if player.death_started:
		return

	if overlay.visible or run_menu.visible:
		return

	refresh_build_overview()

	build_overlay.show()

	get_tree().paused = true

	get_viewport().set_input_as_handled()
