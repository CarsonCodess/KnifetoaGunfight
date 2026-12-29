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

# Enemy stats
var health: float = 50.0
var move_speed: float = 110.0
var preferred_distance: float = 220.0

# Weapon stats
var bullet_speed: float = 400.0
var bullet_damage: float = 10.0
var fire_interval: float = 1.4
var bullet_color: Color = Color.YELLOW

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

	add_to_group("enemies")

	configure_weapon()

	# Difficulty scaling
	health *= 1.0 + 0.08 * (spawn_wave - 1)

	bullet_damage *= 1.0 + 0.04 * (spawn_wave - 1)

	# Early-game difficulty adjustment
	match spawn_wave:
		1:
			bullet_damage *= 0.85
			fire_interval *= 1.30

		2:
			bullet_damage *= 0.92
			fire_interval *= 1.15

		3:
			bullet_damage *= 0.97
			fire_interval *= 1.05

	move_speed *= minf(
		1.0 + 0.01 * (spawn_wave - 1),
		1.35
	)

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

			var movement_direction = path_follower.direction_to(
				arena,
				global_position,
				player.global_position,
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
