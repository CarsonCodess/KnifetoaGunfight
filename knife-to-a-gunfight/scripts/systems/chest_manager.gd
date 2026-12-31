extends Node2D

@export var first_chest_time: float = 15.0

@export var min_spawn_interval: float = 40.0
@export var max_spawn_interval: float = 45.0

@export var max_chests: int = 2

@export var interact_distance: float = 55.0

var chest_timer: float = 0.0
var visual_time: float = 0.0

var training_chest_opened: bool = false

var chests: Array[Vector2] = []

var arena
var player


func _ready() -> void:

	add_to_group("chest_manager")

	process_mode = Node.PROCESS_MODE_PAUSABLE

	z_index = -1

	arena = get_parent().get_node("Arena")

	chest_timer = first_chest_time

	if GameState.tutorial_mode:
		set_physics_process(false)


func _physics_process(delta: float) -> void:

	if not is_instance_valid(player):

		player = get_tree().get_first_node_in_group(
			"player"
		)

	if not is_instance_valid(player):
		return

	if player.is_queued_for_deletion():
		return

	if player.health <= 0.0:
		return

	visual_time += delta

	chest_timer -= delta

	if not GameState.tutorial_mode:

		chest_timer -= delta

		if chest_timer <= 0.0:

			if chests.size() < max_chests:

				if spawn_chest():

					reset_spawn_timer()

				else:

					chest_timer = 3.0

			else:

				reset_spawn_timer()

	if Input.is_action_just_pressed("interact"):

		try_open_chest()

	queue_redraw()


func reset_spawn_timer() -> void:

	chest_timer = randf_range(
		min_spawn_interval,
		max_spawn_interval
	)


func spawn_chest() -> bool:

	for attempt in range(60):

		var candidate = arena.to_global(
			Vector2(
				randf_range(
					80.0,
					arena.arena_size.x - 80.0
				),
				randf_range(
					80.0,
					arena.arena_size.y - 80.0
				)
			)
		)

		var distance = candidate.distance_to(
			player.global_position
		)

		if distance < 500.0 or distance > 1200.0:
			continue

		if not arena.is_valid_spawn(candidate):
			continue

		var valid = true

		for chest in chests:
			
			if chest.distance_to(candidate) < 350.0:

				valid = false

				break

		if not valid:
			continue

		chests.append(candidate)

		VoiceManager.play_line(
			"chest_spawn",
			false,
			15
		)

		print("Upgrade chest spawned!")

		return true

	return false


func try_open_chest() -> void:

	if player.pending_upgrades > 0:
		return

	for i in range(chests.size()):

		var chest = chests[i]

		if player.global_position.distance_to(chest) > interact_distance:
			continue

		if not arena.has_clear_shot(
			player.global_position,
			chest
		):
			continue

		chests.remove_at(i)

		queue_redraw()

		if GameState.tutorial_mode:

			training_chest_opened = true

		else:

			VoiceManager.play_line(
				"chest_open",
				false,
				15
			)

		player.request_upgrades(1)

		print("Upgrade chest opened!")

		return


func get_hint() -> String:

	if chests.is_empty():
		return ""

	if not is_instance_valid(player):
		return ""

	var nearest = chests[0]

	for chest in chests:

		if chest.distance_to(player.global_position) < nearest.distance_to(player.global_position):

			nearest = chest

	var offset = nearest - player.global_position

	var distance = offset.length()

	var directions = [
		"E", "SE", "S", "SW",
		"W", "NW", "N", "NE"
	]

	var index = posmod(
		roundi(offset.angle() / (TAU / 8.0)),
		8
	)

	return "CHEST // %s | %d px" % [
		directions[index],
		roundi(distance)
	]


func _draw() -> void:

	var gold = Color("#FFD700")

	var pulse = (
		sin(visual_time * 3.0) + 1.0
	) / 2.0

	for chest in chests:

		var center = to_local(chest)

		# Animated outer glow
		draw_circle(
			center,
			30.0 + pulse * 5.0,
			Color(1.0, 0.8, 0.0, 0.07 + pulse * 0.06)
		)

		# Pulsating outer ring
		draw_arc(
			center,
			36.0 + pulse * 5.0,
			0.0,
			TAU,
			48,
			Color(1.0, 0.8, 0.0, 0.15 + pulse * 0.2),
			1.5,
			true
		)

		# Chest body
		var body = Rect2(
			center - Vector2(22, 16),
			Vector2(44, 32)
		)

		draw_rect(
			body,
			Color("#211D16")
		)

		# Gold outline
		draw_rect(
			body,
			gold,
			false,
			2.5
		)

		# Chest lid
		draw_line(
			center + Vector2(-22, -3),
			center + Vector2(22, -3),
			gold,
			2.0,
			true
		)

		# Decorative vertical lines
		for x in [-14, 14]:

			draw_line(
				center + Vector2(x, -16),
				center + Vector2(x, -3),
				gold,
				1.5,
				true
			)

		# Lock
		draw_rect(
			Rect2(
				center - Vector2(4, 7),
				Vector2(8, 12)
			),
			Color("#FFF2A2")
		)

		# Floating interaction prompt
		if is_instance_valid(player):

			if player.global_position.distance_to(chest) <= interact_distance:

				var prompt_position = center + Vector2(-65, -65)

				draw_rect(
					Rect2(
						prompt_position,
						Vector2(130, 28)
					),
					Color(0.03, 0.04, 0.06, 0.9)
				)

				draw_rect(
					Rect2(
						prompt_position,
						Vector2(130, 28)
					),
					gold,
					false,
					1.5
				)

				draw_string(
					ThemeDB.fallback_font,
					prompt_position + Vector2(0, 19),
					"[E] OPEN",
					HORIZONTAL_ALIGNMENT_CENTER,
					130,
					16,
					gold
				)

func spawn_training_chest(world_position: Vector2) -> void:

	if not GameState.tutorial_mode:
		return

	chests.clear()

	training_chest_opened = false

	chests.append(world_position)

	set_physics_process(true)

	queue_redraw()
