extends Node2D

const ENEMY_SCENE = preload(
	"res://scenes/enemies/enemy.tscn"
)

const BOSS_SCENE = preload(
	"res://scenes/enemies/boss.tscn"
)

@export var wave_interval: float = 30.0
@export var spawn_interval: float = 0.08

@export var min_spawn_distance: float = 400.0
@export var max_spawn_distance: float = 680.0

@export var max_active_enemies: int = 500

@export var levels_per_boss: int = 5

const HEALTH_PICKUP_SCENE = preload(
	"res://scenes/world/health_pickup.tscn"
)

@export var health_spawn_interval: float = 30.0

var health_spawn_timer: float = 20.0

var bosses_spawned: int = 0
var boss_spawn_timer: float = 0.0

var wave: int = 0
var time_until_wave: float = 0.0
var elapsed_time: float = 0.0

var pending_enemies: int = 0
var spawn_timer: float = 0.0

var player
var arena

var spawn_shape = CircleShape2D.new()
var spawn_query = PhysicsShapeQueryParameters2D.new()


func _ready() -> void:

	add_to_group("wave_manager")

	arena = get_parent().get_node("Arena")

	spawn_shape.radius = 36.0

	spawn_query.shape = spawn_shape

	# Player, enemy and world collision layers
	spawn_query.collision_mask = 7


func _physics_process(delta: float) -> void:

	if GameState.tutorial_mode:
		return

	if not is_instance_valid(player):

		player = get_tree().get_first_node_in_group(
			"player"
		)

	if not is_instance_valid(player):
		return

	if player.is_queued_for_deletion():
		return

	elapsed_time += delta
	
	if Input.is_action_just_pressed("skip_wave"):
		skip_wave()
	
	update_health_spawn(delta)
	
	update_boss_spawn(delta)

	time_until_wave -= delta

	if time_until_wave <= 0.0:
		start_wave()

	# Gradually spawn the new wave
	if pending_enemies > 0:

		spawn_timer -= delta

		if spawn_timer <= 0.0:

			match wave:
				1:
					spawn_timer = 2.0
				2:
					spawn_timer = 1.25
				3:
					spawn_timer = 0.75
				4:
					spawn_timer = 0.45
				5:
					spawn_timer = 0.25
				_:
					spawn_timer = spawn_interval

			var active_enemies = (
				get_tree().get_nodes_in_group("enemies").size()
			)

			if active_enemies < max_active_enemies:

				if spawn_enemy():
					pending_enemies -= 1


func start_wave() -> void:

	wave += 1
	
	if wave > 1:

		VoiceManager.play_line(
			"wave_incoming",
			false,
			10
		)

	time_until_wave = wave_interval

	var enemy_count = ceili(
		5.0
		+ 1.5 * wave
		+ 0.4 * pow(wave, 2)
		+ 4.0 * sin(wave)
	)

	match wave:
		1:
			enemy_count = 6
		2:
			enemy_count = 8
		3:
			enemy_count = 10

	pending_enemies = mini(
		enemy_count,
		max_active_enemies
	)

	spawn_timer = 0.0

	print(
		"Wave ", wave,
		" | New enemies: ", pending_enemies
	)


func spawn_enemy() -> bool:

	var spawn_position = find_spawn_position()

	if spawn_position == Vector2.INF:
		return false

	var enemy = ENEMY_SCENE.instantiate()

	enemy.weapon_type = choose_weapon()
	enemy.spawn_wave = wave

	enemy.position = get_parent().to_local(
		spawn_position
	)

	get_parent().add_child(enemy)

	return true


func find_spawn_position(
	min_dist: float = -1.0,
	max_dist: float = -1.0
) -> Vector2:

	if min_dist < 0.0:
		min_dist = min_spawn_distance

	if max_dist < 0.0:
		max_dist = max_spawn_distance

	for attempt in range(24):

		var angle = randf_range(0.0, TAU)

		var distance = randf_range(
		min_dist,
		max_dist
		)

		var candidate = (
			player.global_position
			+ Vector2.RIGHT.rotated(angle) * distance
		)

		var local_candidate = arena.to_local(candidate)

		var valid_area = Rect2(
			Vector2(50, 50),
			arena.arena_size - Vector2(100, 100)
		)

		# Prevent spawning outside the arena
		if not valid_area.has_point(local_candidate):
			continue
			
		if not arena.is_valid_spawn(candidate):
			continue

		# Prevent spawning inside another body
		spawn_query.transform = Transform2D(
			0.0,
			candidate
		)

		var collisions = (
			get_world_2d()
			.direct_space_state
			.intersect_shape(spawn_query, 1)
		)

		if collisions.is_empty():

			return candidate

	return Vector2.INF


func choose_weapon() -> int:

	var pool = [0, 0, 0, 0]

	# Shotguns
	if wave >= 2:
		pool.append_array([1, 1])

	# SMGs
	if wave >= 3:
		pool.append(4)

	# Assault rifles
	if wave >= 4:
		pool.append_array([3, 3])

	# Snipers
	if wave >= 5:
		pool.append(2)

	# Full enemy distribution
	if wave >= 6:
		pool.append_array([2, 4, 4])

	return pool.pick_random()

func update_boss_spawn(delta: float) -> void:

	boss_spawn_timer = maxf(
		0.0,
		boss_spawn_timer - delta
	)

	if boss_spawn_timer > 0.0:
		return

	# Only allow one active boss
	if not get_tree().get_nodes_in_group(
		"bosses"
	).is_empty():

		return

	# Wait until the player finishes selecting upgrades
	if player.pending_upgrades > 0:
		return

	var required_level = (
		1 + (bosses_spawned + 1) * levels_per_boss
	)

	if player.level < required_level:
		return

	boss_spawn_timer = 0.3

	var spawn_position = find_spawn_position()

	if spawn_position == Vector2.INF:
		return

	var boss = BOSS_SCENE.instantiate()

	boss.boss_number = bosses_spawned + 1
	boss.spawn_wave = wave

	boss.position = get_parent().to_local(
		spawn_position
	)

	get_parent().add_child(boss)

	bosses_spawned += 1

func update_health_spawn(delta: float) -> void:

	health_spawn_timer -= delta

	if health_spawn_timer > 0.0:
		return

	var active_pickups = get_tree().get_nodes_in_group(
		"health_pickups"
	)

	if not active_pickups.is_empty():

		health_spawn_timer = 2.0
		return

	var spawn_position = find_spawn_position(
		220.0,
		400.0
	)

	if spawn_position == Vector2.INF:

		health_spawn_timer = 2.0
		return

	var pickup = HEALTH_PICKUP_SCENE.instantiate()

	pickup.position = get_parent().to_local(
		spawn_position
	)

	get_parent().add_child(pickup)

	health_spawn_timer = health_spawn_interval

func can_skip_wave() -> bool:

	if GameState.tutorial_mode:
		return false

	if get_tree().paused:
		return false

	if not is_instance_valid(player):
		return false

	if player.is_queued_for_deletion():
		return false

	return (
		wave > 0
		and pending_enemies == 0
		and time_until_wave > 0.0
	)


func skip_wave() -> void:

	if not can_skip_wave():
		return
	
	VoiceManager.play_line(
		"wave_skipped",
		false,
		10
	)

	time_until_wave = 0.0
