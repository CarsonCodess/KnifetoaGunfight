extends CharacterBody2D

const BULLET_SCENE = preload(
	"res://scenes/projectiles/enemy_bullet.tscn"
)

enum Attack {
	BARRAGE,
	SHOCKWAVE,
	SPIRAL
}

# Visual information
var visual_angle: float = 0.0
var hit_flash: float = 0.0

@onready var combat_fx = (
	get_parent().get_node_or_null("CombatFX")
)

@export var boss_number: int = 1

@onready var arena = (
	get_tree().current_scene.get_node("Arena")
)

var path_follower = preload(
	"res://scripts/systems/path_follower.gd"
).new()

# Boss statistics
var max_health: float = 600.0
var health: float = 600.0
var move_speed: float = 85.0
var bullet_damage: float = 20.0
var preferred_distance: float = 130.0

# Attack information
var attack_pattern: int = Attack.BARRAGE

@export var spawn_wave: int = 1

var attack_timer: float = 1.5
var warning_timer: float = 0.0
var warning_active: bool = false

var locked_angle: float = 0.0

# Spiral attack
var spiral_remaining: int = 0
var spiral_timer: float = 0.0
var spiral_angle: float = 0.0

var spiral_arms: int = 3
var spiral_bullets_fired: int = 0

var player


func _ready() -> void:

	add_to_group("bosses")

	var late_waves: int = maxi(
		0,
		spawn_wave - 6
	)

	# Boss health scaling
	max_health = (
		600.0
		* pow(2.0, boss_number - 1)
		* pow(1.08, late_waves)
	)

	# Boss damage scaling
	bullet_damage = (
		(bullet_damage + 6.0 * (boss_number - 1))
		* pow(1.15, late_waves)
	)

	if boss_number >= 2:

		var current_player = get_tree().get_first_node_in_group(
			"player"
		)

		if is_instance_valid(current_player):

			var player_damage: float = maxf(
				current_player.stab_damage,
				current_player.lunge_damage
			)

			max_health = maxf(
				max_health,
				player_damage * 12.0
			)

		# Apply buffs after minimum health calculation
		max_health *= 1.25

		bullet_damage *= 1.10

	health = max_health

	print("Boss ", boss_number, " spawned!")

	VoiceManager.play_sequence(
		"boss_incoming",
		"boss_entrance",
		80
	)

func _physics_process(delta: float) -> void:

	visual_angle += delta * 1.2

	hit_flash = maxf(0.0, hit_flash - delta)

	if not is_instance_valid(player):

		player = get_tree().get_first_node_in_group(
			"player"
		)

	if not is_instance_valid(player):
		return

	if player.is_queued_for_deletion():
		return

	var offset = (
		player.global_position - global_position
	)

	var distance = offset.length()

	var clear_shot = arena.has_clear_shot(
		global_position,
		player.global_position
	)

	# Stand still while charging or performing a spiral
	if warning_active or spiral_remaining > 0:

		velocity = Vector2.ZERO

		path_follower.reset()

	# Approach player
	elif distance > preferred_distance or not clear_shot:

		var speed = move_speed

		if is_enraged():

			speed *= 1.3

		var movement_direction = path_follower.direction_to(
			arena,
			global_position,
			player.global_position,
			delta
		)

		velocity = movement_direction * speed

	else:

		velocity = Vector2.ZERO

		path_follower.reset()

	move_and_slide()

	# Continue active attacks even if vision becomes blocked
	if clear_shot or warning_active or spiral_remaining > 0:

		update_attack(delta)

	queue_redraw()


func is_enraged() -> bool:

	return health <= max_health * 0.5


func update_attack(delta: float) -> void:

	# Charging an attack
	if warning_active:

		warning_timer -= delta

		if warning_timer <= 0.0:

			warning_active = false

			execute_attack()

		return

	# Active spiral attack
	if spiral_remaining > 0:

		spiral_timer -= delta

		if spiral_timer <= 0.0:

			for i in range(spiral_arms):

				var angle = (
					spiral_angle
					+ TAU * i / float(spiral_arms)
				)

				fire_bullet(angle, 400.0)

				spiral_bullets_fired += 1

			spiral_angle += deg_to_rad(16.0)

			spiral_remaining -= 1

			spiral_timer = 0.085

			if is_enraged():

				spiral_timer = 0.065

			if spiral_remaining == 0:

				print(
					"Spiral bullets fired: ",
					spiral_bullets_fired
				)

				finish_attack()

		return

	# Waiting for the next attack
	attack_timer -= delta

	if attack_timer <= 0.0:

		locked_angle = (
			player.global_position - global_position
		).angle()

		warning_active = true

		warning_timer = 0.65

		# Play once when charging begins
		AudioManager.play_sfx("boss_charge", -10.0)


func execute_attack() -> void:

	match attack_pattern:

		# Wide targeted barrage
		Attack.BARRAGE:

			AudioManager.play_sfx(
				"boss_barrage",
				-16.0
			)

			var spread_count = 13

			if is_enraged():

				spread_count = 19

			var center = (
				(spread_count - 1) / 2.0
			)

			for i in range(spread_count):

				var offset = (
					(i - center) * deg_to_rad(8.0)
				)

				fire_bullet(
					locked_angle + offset,
					525.0
				)

			print(
				"Barrage bullets fired: ",
				spread_count
			)

			finish_attack()

		# Circular shockwave
		Attack.SHOCKWAVE:

			AudioManager.play_sfx(
				"boss_shockwave",
				-5.0
			)

			var bullet_count = 32

			if is_enraged():

				bullet_count = 44

			for i in range(bullet_count):

				var angle = (
					locked_angle
					+ TAU * i / float(bullet_count)
				)

				fire_bullet(angle, 360.0)

			print(
				"Shockwave bullets fired: ",
				bullet_count
			)

			finish_attack()

		# Three rotating projectile streams
		Attack.SPIRAL:

			AudioManager.play_sfx(
				"boss_spiral",
				-10.0
			)

			spiral_angle = locked_angle

			spiral_remaining = 18

			spiral_arms = 3

			spiral_timer = 0.0

			spiral_bullets_fired = 0

			if is_enraged():

				spiral_remaining = 24


func finish_attack() -> void:

	# Cycle through all three attacks
	attack_pattern = (attack_pattern + 1) % 3

	if is_enraged():

		attack_timer = 0.6

	else:

		attack_timer = 1.1


func fire_bullet(
	angle: float,
	speed: float
) -> void:

	var bullet = BULLET_SCENE.instantiate()

	var direction = Vector2.RIGHT.rotated(angle)

	get_tree().current_scene.add_child(bullet)

	bullet.global_position = (
		global_position + direction * 38.0
	)

	bullet.setup(
		direction,
		speed,
		bullet_damage,
		Color.HOT_PINK
	)


func take_damage(amount: float) -> void:

	if is_queued_for_deletion():
		return

	var was_enraged = is_enraged()

	health = maxf(0.0, health - amount)

	# Enrage sound plays once at half health
	if is_enraged() and not was_enraged and health > 0.0:

		AudioManager.play_sfx("boss_enrage", -5.0)

		VoiceManager.play_line(
			"boss_enraged",
			true,
			80
		)

	AudioManager.play_sfx(
		"boss_hit",
		-14.0
	)

	hit_flash = 0.09

	if is_instance_valid(combat_fx):

		combat_fx.burst(
			global_position,
			Color("#FF2D95"),
			10,
			180.0
		)

		combat_fx.damage_number(
			global_position,
			amount
		)

	print("Boss HP: ", health)

	if health <= 0.0:

		die()


func die() -> void:

	if is_queued_for_deletion():
		return

	GameState.boss_kills += 1

	AudioManager.play_sfx(
		"boss_death",
		-5.0
	)
	
	VoiceManager.play_sequence(
		"boss_defeated",
		"boss_reward",
		80
	)

	if is_instance_valid(combat_fx):

		combat_fx.burst(
			global_position,
			Color("#FF2D95"),
			80,
			380.0
		)

		combat_fx.shake(7.0)

		combat_fx.hitstop(0.05)

	print("Boss defeated!")

	queue_free()

	# Reward one free upgrade
	if is_instance_valid(player):

		if not player.is_queued_for_deletion():

			player.call_deferred(
				"request_upgrades",
				1
			)


func _draw() -> void:

	var color = Color("#FF2D95")

	if is_enraged():

		color = Color("#FF416C")

	if hit_flash > 0.0:

		color = color.lerp(Color.WHITE, 0.8)

	# Outer glow
	draw_circle(
		Vector2.ZERO,
		46.0,
		Color(color.r, color.g, color.b, 0.06)
	)

	# Main body
	draw_circle(
		Vector2.ZERO,
		32.0,
		Color("#190F1E")
	)

	draw_arc(
		Vector2.ZERO,
		32.0,
		0.0,
		TAU,
		64,
		color,
		3.0,
		true
	)

	# Rotating mechanical segments
	for i in range(6):

		var angle = visual_angle + i * TAU / 6.0

		var direction = Vector2.RIGHT.rotated(angle)

		draw_line(
			direction * 26.0,
			direction * 40.0,
			color,
			7.0,
			true
		)

		draw_arc(
			Vector2.ZERO,
			23.0,
			-angle,
			-angle + 0.65,
			12,
			color,
			2.0,
			true
		)

	# Glowing core
	draw_circle(
		Vector2.ZERO,
		12.0,
		Color(color.r, color.g, color.b, 0.18)
	)

	draw_circle(
		Vector2.ZERO,
		7.0,
		color
	)

	draw_circle(
		Vector2.ZERO,
		3.0,
		Color.WHITE
	)

	# Attack warning
	if warning_active:

		draw_arc(
			Vector2.ZERO,
			52.0,
			0.0,
			TAU,
			64,
			Color(1.0, 0.2, 0.2, 0.8),
			3.0,
			true
		)

		# Indicate barrage direction
		if attack_pattern == Attack.BARRAGE:

			var direction = (
				Vector2.RIGHT.rotated(locked_angle)
			)

			draw_line(
				direction * 32.0,
				direction * 450.0,
				Color(1.0, 0.2, 0.2, 0.5),
				2.0
			)
