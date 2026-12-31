extends CharacterBody2D

enum Weapon {
	PISTOL,
	SHOTGUN,
	SNIPER,
	ASSAULT_RIFLE,
	SMG
}

@export var weapon_type: Weapon = Weapon.PISTOL
@export var spawn_wave: int = 1

const BULLET_SCENE = preload(
	"res://scenes/projectiles/enemy_bullet.tscn"
)
const XP_SCENE = preload(
	"res://scenes/world/experience_orb.tscn"
)

@onready var arena = (
	get_tree().current_scene.get_node("Arena")
)

@onready var combat_fx = (
	get_parent().get_node_or_null("CombatFX")
)

var path_follower = preload(
	"res://scripts/systems/path_follower.gd"
).new()

@export var drop_xp: bool = true

var separation_shape = CircleShape2D.new()

var separation_query = (
	PhysicsShapeQueryParameters2D.new()
)

var separation_timer: float = 0.0
var separation_force: Vector2 = Vector2.ZERO

const SEPARATION_RADIUS = 64.0
const SEPARATION_STRENGTH = 0.9

# Enemy stats
var health: float = 50.0
var move_speed: float = 110.0
var preferred_distance: float = 220.0

# Weapon stats
var bullet_speed: float = 400.0
var bullet_damage: float = 10.0
var fire_interval: float = 1.4
var bullet_color: Color = Color.YELLOW

var flank_angle: float = 0.0
var flank_timer: float = 0.0
var flank_target: Vector2 = Vector2.ZERO

# Burst system
var burst_count: int = 1
var burst_interval: float = 0.1
var shots_remaining: int = 0
var burst_timer: float = 0.0
var fire_timer: float = 0.0

# Sniper aiming
var locked_angle: float = 0.0

# Player reference
var player: Node2D


func _ready() -> void:

	separation_shape.radius = SEPARATION_RADIUS

	separation_query.shape = separation_shape

	# Only detect enemy collision bodies.
	separation_query.collision_mask = 2

	separation_query.exclude = [get_rid()]

	separation_timer = randf_range(0.0, 0.15)

	add_to_group("enemies")

	configure_weapon()
	configure_flanking()

	# Difficulty scaling
	# Early game difficulty
	var early_waves = clampi(
		spawn_wave - 1,
		0,
		4
	)

	# Exponential difficulty after Wave 5
	var late_waves = maxi(
		0,
		spawn_wave - 5
	)

	# Enemy health
	health *= (
		(1.0 + 0.08 * early_waves)
		* pow(1.22, late_waves)
	)

	# Enemy damage
	bullet_damage *= (
		(1.0 + 0.04 * early_waves)
		* pow(1.28, late_waves)
	)

	# Enemy movement speed
	move_speed *= minf(
		1.0 + 0.015 * (spawn_wave - 1),
		1.50
	)

	# Faster attacks in late-game waves
	fire_interval *= maxf(
		0.50,
		pow(0.975, late_waves)
	)

	# Faster projectiles
	bullet_speed *= minf(
		1.35,
		1.0 + 0.012 * late_waves
	)
	
	apply_endgame_scaling()

	$NeonBody.style_index = int(weapon_type) + 1

	bullet_color = $NeonBody.get_neon_color()

	$NeonBody.queue_redraw()

	$Sprite2D.modulate = bullet_color

	fire_timer = randf_range(0.6, 1.2)


func configure_weapon() -> void:

	match weapon_type:

		Weapon.PISTOL:
			health = 50
			move_speed = 110
			preferred_distance = 220
			bullet_speed = 400
			bullet_damage = 10
			fire_interval = 1.4
			burst_count = 1
			bullet_color = Color.YELLOW

		Weapon.SHOTGUN:
			health = 75
			move_speed = 130
			preferred_distance = 140
			bullet_speed = 360
			bullet_damage = 6
			fire_interval = 2.0
			burst_count = 1
			bullet_color = Color.ORANGE

		Weapon.SNIPER:
			health = 50
			move_speed = 90
			preferred_distance = 400
			bullet_speed = 1000
			bullet_damage = 35
			fire_interval = 3.2
			burst_count = 1
			bullet_color = Color.RED

		Weapon.ASSAULT_RIFLE:
			health = 100
			move_speed = 100
			preferred_distance = 280
			bullet_speed = 500
			bullet_damage = 8
			fire_interval = 1.8
			burst_count = 3
			burst_interval = 0.15
			bullet_color = Color.GREEN

		Weapon.SMG:
			health = 75
			move_speed = 150
			preferred_distance = 180
			bullet_speed = 450
			bullet_damage = 4
			fire_interval = 1.4
			burst_count = 6
			burst_interval = 0.08
			bullet_color = Color.MEDIUM_PURPLE


func _physics_process(delta: float) -> void:

	if not is_instance_valid(player):

		player = get_tree().get_first_node_in_group(
			"player"
		) as Node2D

	if not is_instance_valid(player):
		return

	if player.is_queued_for_deletion():
		return

	var offset = player.global_position - global_position

	var distance = offset.length()
	var direction = offset.normalized()

	var clear_shot = arena.has_clear_shot(
		global_position,
		player.global_position
	)

	var sniper_aiming = (
		weapon_type == Weapon.SNIPER
		and shots_remaining > 0
	)

	if sniper_aiming:

		rotation = locked_angle

		velocity = Vector2.ZERO

		path_follower.reset()

	else:

		if distance > 0.1:

			rotation = direction.angle()

		# Approach the player if too far away
		# or if a wall blocks the shot
		if distance > preferred_distance + 35 or not clear_shot:

			var approach_target = get_approach_target(delta)

			var movement_direction = path_follower.direction_to(
				arena,
				global_position,
				approach_target,
				delta
			)

			velocity = movement_direction * move_speed

		# Retreat if too close
		elif distance < preferred_distance - 35:

			var retreat_target = (
				global_position - direction * 220.0
			)

			var movement_direction = path_follower.direction_to(
				arena,
				global_position,
				retreat_target,
				delta
			)

			velocity = movement_direction * move_speed

		else:

			velocity = Vector2.ZERO

			path_follower.reset()

	update_separation(delta)

	move_and_slide()

	# Only begin attacking with a clear line of sight
	if clear_shot or shots_remaining > 0:

		update_weapon(delta, distance)

	queue_redraw()


func update_weapon(
	delta: float,
	distance: float
) -> void:

	if shots_remaining > 0:

		burst_timer -= delta

		if burst_timer <= 0.0:

			shoot()

			shots_remaining -= 1
			burst_timer = burst_interval

			if shots_remaining == 0:
				fire_timer = fire_interval

		return

	fire_timer -= delta

	if fire_timer <= 0.0:

		if distance <= preferred_distance + 150:

			shots_remaining = burst_count

			if weapon_type == Weapon.SNIPER:
				
				locked_angle = rotation
				burst_timer = 0.7

			else:
				burst_timer = 0.0


func shoot() -> void:

	match weapon_type:

		Weapon.SHOTGUN:
			AudioManager.play_sfx("shotgun", -16.0)
			for i in range(-2, 3):
				fire_bullet(deg_to_rad(i * 14.0))

		Weapon.SMG:

			var spread = randf_range(-9.0, 9.0)
			AudioManager.play_sfx("smg", -23.0)
			fire_bullet(deg_to_rad(spread))

		Weapon.SNIPER:
			AudioManager.play_sfx("sniper", -15.0)
			fire_bullet(0.0)
			
		Weapon.ASSAULT_RIFLE:
			AudioManager.play_sfx("ar", -21.0)
			fire_bullet(0.0)
			
		Weapon.PISTOL:
			AudioManager.play_sfx("pistol", -18.0)
			fire_bullet(0.0)


func fire_bullet(angle_offset: float) -> void:

	var bullet = BULLET_SCENE.instantiate()

	var direction = Vector2.RIGHT.rotated(
		rotation + angle_offset
	)

	get_tree().current_scene.add_child(bullet)

	bullet.global_position = (
		global_position + Vector2.RIGHT.rotated(rotation) * 20
	)

	bullet.setup(
		direction,
		bullet_speed,
		bullet_damage,
		bullet_color
	)


func take_damage(amount: float) -> void:

	if is_queued_for_deletion():
		return

	health = maxf(0.0, health - amount)
	
	$NeonBody.flash_hit()

	if is_instance_valid(combat_fx):

		combat_fx.burst(
			global_position,
			bullet_color,
			6,
			130.0
		)

		combat_fx.damage_number(
			global_position,
			amount
		)

	print("Enemy HP: ", health)

	if health <= 0.0:
		die()


func die() -> void:
	AudioManager.play_sfx("enemy_death", -15.0)
	GameState.kills += 1
	get_tree().call_group(
	"kill_streak_display",
	"register_kill"
	)
	
	var current_player = get_tree().get_first_node_in_group(
	"player"
	)

	if is_instance_valid(current_player):

		if current_player.has_method("on_enemy_killed"):

			current_player.call("on_enemy_killed")

	if is_instance_valid(combat_fx):

		combat_fx.burst(
			global_position,
			bullet_color,
			24,
			260.0
		)

	if not drop_xp:

		queue_free()

		return

	var orb = XP_SCENE.instantiate()

	match weapon_type:

		Weapon.PISTOL:
			orb.xp_value = 10

		Weapon.ASSAULT_RIFLE:
			orb.xp_value = 20

		_:
			orb.xp_value = 15

	get_tree().current_scene.add_child(orb)

	orb.global_position = global_position

	print("Enemy eliminated!")

	queue_free()


func _draw() -> void:

	if weapon_type == Weapon.SNIPER:
		if shots_remaining > 0:

			draw_line(
				Vector2(20, 0),
				Vector2(1000, 0),
				Color(1.0, 0.1, 0.1, 0.65),
				2.0
			)

func configure_flanking() -> void:

	var angle_degrees: float = 0.0

	match weapon_type:

		Weapon.PISTOL:
			angle_degrees = randf_range(10, 30)

		Weapon.SHOTGUN:
			angle_degrees = randf_range(10, 25)

		Weapon.SNIPER:
			angle_degrees = randf_range(20, 50)

		Weapon.ASSAULT_RIFLE:
			angle_degrees = randf_range(25, 55)

		Weapon.SMG:
			angle_degrees = randf_range(45, 80)

	# Randomly favor approaching from the left or right.
	if randf() < 0.5:

		angle_degrees *= -1.0

	flank_angle = deg_to_rad(angle_degrees)
	
func get_approach_target(delta: float) -> Vector2:

	flank_timer -= delta

	# Try the other side when blocked.
	if path_follower.stuck:

		flank_angle *= -1.0
		flank_timer = 0.0

		path_follower.stuck = false

	if flank_timer > 0.0:

		return flank_target

	flank_timer = randf_range(0.35, 0.6)

	# Direction from the player toward this enemy.
	var away = (
		global_position - player.global_position
	).normalized()

	if away.length_squared() < 0.01:

		away = Vector2.RIGHT

	var angles: Array[float] = [
		flank_angle,
		flank_angle * 0.5,
		-flank_angle,
		0.0
	]

	for angle in angles:

		var candidate = (
			player.global_position
			+ away.rotated(angle) * preferred_distance
		)

		if not arena.is_valid_spawn(candidate):
			continue

		if not arena.has_clear_shot(
			candidate,
			player.global_position
		):
			continue

		flank_target = candidate

		return flank_target

	# Fall back to normal pursuit.
	flank_target = player.global_position

	return flank_target

func update_separation(delta: float) -> void:

	separation_timer -= delta

	# Do not interfere with stationary attacks.
	if velocity.length_squared() < 0.1:
		return

	if separation_timer <= 0.0:

		separation_timer = randf_range(0.15, 0.23)

		separation_force = Vector2.ZERO

		separation_query.transform = Transform2D(
			0.0,
			global_position
		)

		var nearby = (
			get_world_2d()
			.direct_space_state
			.intersect_shape(separation_query, 10)
		)

		for result in nearby:

			var neighbor = result["collider"] as Node2D

			if not is_instance_valid(neighbor):
				continue

			if not neighbor.is_in_group("enemies"):
				continue

			var away = (
				global_position
				- neighbor.global_position
			)

			var distance = away.length()

			if distance <= 0.1:
				continue

			if distance >= SEPARATION_RADIUS:
				continue

			var strength = (
				1.0 - distance / SEPARATION_RADIUS
			)

			separation_force += (
				away.normalized() * strength
			)

		separation_force = separation_force.limit_length()

	if separation_force.length_squared() < 0.01:
		return

	var current_speed = velocity.length()

	var adjusted_direction = (
		velocity.normalized()
		+ separation_force * SEPARATION_STRENGTH
	).normalized()

	# Don't steer enemies toward walls.
	if arena.can_move_directly(
		global_position,
		global_position + adjusted_direction * 24.0
	):

		velocity = adjusted_direction * current_speed

func apply_endgame_scaling() -> void:

	if GameState.tutorial_mode:
		return

	if spawn_wave <= 8:
		return

	var current_player = get_tree().get_first_node_in_group(
		"player"
	)

	if not is_instance_valid(current_player):
		return

	var pressure = clampf(
		float(spawn_wave - 8) / 8.0,
		0.0,
		1.0
	)

	var health_factor: float = 1.0
	var damage_fraction: float = 0.02

	match weapon_type:

		Weapon.PISTOL:

			health_factor = 1.15
			damage_fraction = 0.025

		Weapon.SHOTGUN:

			health_factor = 1.50
			damage_fraction = 0.009

		Weapon.SNIPER:

			health_factor = 1.0
			damage_fraction = 0.08

		Weapon.ASSAULT_RIFLE:

			health_factor = 1.80
			damage_fraction = 0.017

		Weapon.SMG:

			health_factor = 1.30
			damage_fraction = 0.0085

	var minimum_health: float = (
		current_player.lunge_damage
		* health_factor
		* pressure
	)

	var minimum_damage: float = (
		current_player.max_health
		* damage_fraction
		* pressure
	)

	health = maxf(
		health,
		minimum_health
	)

	bullet_damage = maxf(
		bullet_damage,
		minimum_damage
	)
