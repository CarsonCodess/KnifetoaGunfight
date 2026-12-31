extends CharacterBody2D

signal upgrade_requested
signal died(final_level: int)

var level: int = 1
var xp: int = 0
var xp_needed: int = 18
var pending_upgrades: int = 0

var upgrade_history: Dictionary = {}

# Rare upgrades
var vampirism_heal: float = 0.0
var critical_chance: float = 0.0
var blade_range_multiplier: float = 1.0

# One-time loadout upgrades
var acquired_loadout_upgrades: Dictionary = {}

# Legendary upgrade
var second_chance_unlocked: bool = false
var second_chance_used: bool = false

signal second_chance_triggered

# Death animation
var death_started: bool = false
var death_progress: float = 0.0

const DEATH_ANIMATION_DURATION: float = 1.4

# Movement
@export var move_speed: float = 300.0

# Health
@export var max_health: float = 100.0
@onready var health: float = max_health

@onready var combat_fx = (
	get_parent().get_node_or_null("CombatFX")
)

# Stab
@export var stab_damage: float = 30.0
@export var stab_cooldown: float = 0.25

# Lunge
@export var lunge_damage: float = 60.0
@export var lunge_speed: float = 850.0
@export var lunge_duration: float = 0.18
@export var lunge_cooldown: float = 1.5

# Dash
@export var dash_unlocked: bool = false
@export var dash_speed: float = 1000.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 2.5

# Shield
@export var shield_unlocked: bool = false
@export var shield_duration: float = 2.0
@export var shield_cooldown: float = 8.0

# Cooldown timers
var stab_timer: float = 0.0
var lunge_timer: float = 0.0
var dash_timer: float = 0.0
var shield_timer: float = 0.0

# Active ability timers
var lunge_remaining: float = 0.0
var dash_remaining: float = 0.0
var shield_remaining: float = 0.0

# Ability directions
var lunge_direction: Vector2 = Vector2.ZERO
var dash_direction: Vector2 = Vector2.ZERO

# Attack information
var attack_flash: float = 0.0
var enemies_hit: Dictionary = {}

var attack_shape = RectangleShape2D.new()
var attack_query = PhysicsShapeQueryParameters2D.new()


func _ready() -> void:

	add_to_group("player")

	attack_shape.size = Vector2(50, 40)
	attack_query.shape = attack_shape
	attack_query.collision_mask = 2
	attack_query.collide_with_bodies = true


func _physics_process(delta: float) -> void:

	update_timers(delta)

	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	# Shield can be activated while moving or attacking
	if Input.is_action_just_pressed("shield"):
		activate_shield()
		

	# Player can only start movement abilities
	# when not already lunging or dashing
	if dash_remaining <= 0.0 and lunge_remaining <= 0.0:

		velocity = direction * move_speed

		var mouse_direction = (
			get_global_mouse_position() - global_position
		)

		if mouse_direction.length_squared() > 0.1:
			rotation = mouse_direction.angle()

		# Dash
		if Input.is_action_just_pressed("dash"):
			if dash_unlocked and dash_timer <= 0.0:
				start_dash(direction)
				

		# Lunge
		elif Input.is_action_just_pressed("lunge"):
			if lunge_timer <= 0.0:
				start_lunge()
				

		# Stab
		elif Input.is_action_just_pressed("stab"):
			if stab_timer <= 0.0:
				stab()
				

	# Active dash movement
	if dash_remaining > 0.0:

		velocity = dash_direction * dash_speed

		move_and_slide()

	# Active lunge movement
	elif lunge_remaining > 0.0:

		velocity = lunge_direction * lunge_speed

		move_and_slide()

		attack_flash = 0.06

		deal_attack_damage(lunge_damage)

	# Normal movement
	else:
		move_and_slide()

	queue_redraw()


func update_timers(delta: float) -> void:

	stab_timer = maxf(0.0, stab_timer - delta)
	lunge_timer = maxf(0.0, lunge_timer - delta)
	dash_timer = maxf(0.0, dash_timer - delta)
	shield_timer = maxf(0.0, shield_timer - delta)

	lunge_remaining = maxf(0.0, lunge_remaining - delta)
	dash_remaining = maxf(0.0, dash_remaining - delta)
	shield_remaining = maxf(0.0, shield_remaining - delta)

	attack_flash = maxf(0.0, attack_flash - delta)


func stab() -> void:

	stab_timer = stab_cooldown
	attack_flash = 0.1

	enemies_hit.clear()

	deal_attack_damage(stab_damage)
	
	AudioManager.play_sfx("stab")


func start_lunge() -> void:

	lunge_timer = lunge_cooldown
	lunge_remaining = lunge_duration

	lunge_direction = Vector2.RIGHT.rotated(rotation)

	enemies_hit.clear()
	
	AudioManager.play_sfx("lunge")


func start_dash(direction: Vector2) -> void:

	dash_timer = dash_cooldown
	dash_remaining = dash_duration

	# Dash in the movement direction
	if direction.length_squared() > 0.0:

		dash_direction = direction.normalized()

	# Dash toward the mouse if standing still
	else:

		dash_direction = Vector2.RIGHT.rotated(rotation)

	AudioManager.play_sfx("dash")
	print("Dash activated!")


func activate_shield() -> void:

	if not shield_unlocked:
		return

	if shield_timer > 0.0:
		return

	shield_timer = shield_cooldown
	shield_remaining = shield_duration

	AudioManager.play_sfx("shield")
	print("Shield activated!")


func deal_attack_damage(damage: float) -> void:

	attack_query.transform = global_transform * Transform2D(
		0.0,
		Vector2(16.0 + 25.0 * blade_range_multiplier, 0.0)
	)

	var results = get_world_2d().direct_space_state.intersect_shape(
		attack_query,
		32
	)

	var hit_something = false

	for result in results:

		var enemy = result["collider"]

		var enemy_id = enemy.get_instance_id()

		if enemies_hit.has(enemy_id):
			continue

		if enemy.has_method("take_damage"):

			enemies_hit[enemy_id] = true

			var actual_damage: float = damage
			
			# Last Stand damage bonus
			if acquired_loadout_upgrades.has("last_stand"):

				if health <= max_health * 0.35:

					actual_damage *= 1.40

			if randf() < critical_chance:

				actual_damage *= 2.0

				print("CRITICAL HIT!")

			enemy.take_damage(actual_damage)

			hit_something = true

	# Impact feedback
	if hit_something and is_instance_valid(combat_fx):

		if lunge_remaining > 0.0:

			combat_fx.shake(2.8)

			combat_fx.hitstop(0.035)

		else:

			combat_fx.shake(1.0)


func take_damage(amount: float) -> void:

	if death_started:
		return

	if is_queued_for_deletion():
		return

	# Invulnerability during dash
	if dash_remaining > 0.0:

		print("Damage dodged!")

		return

	# Protection from shield
	if shield_remaining > 0.0:
		AudioManager.play_sfx("shield_break")
		print("Damage blocked!")

		return

	# Normal damage
	var previous_health: float = health

	health = maxf(0.0, health - amount)

	if not GameState.tutorial_mode:

		if previous_health > max_health * 0.25:

			if health <= max_health * 0.25 and health > 0.0:

				VoiceManager.play_line(
					"low_health",
					true,
					60
				)
	
	if GameState.tutorial_mode:

		health = maxf(1.0, health)

	$NeonBody.flash_hit()

	if is_instance_valid(combat_fx):

		combat_fx.burst(
			global_position,
			Color("#FF416C"),
			10,
			180.0
		)

		combat_fx.damage_number(
			global_position,
			amount,
			Color("#FF416C")
		)

		combat_fx.shake(3.0)
		
	AudioManager.play_sfx("player_hit")
	print("Player HP: ", health)

	if health <= 0.0:

		if second_chance_unlocked and not second_chance_used:

			second_chance_used = true

			VoiceManager.play_line(
				"second_chance",
				true,
				90
			)

			health = max_health * 0.5

			second_chance_triggered.emit()

			if is_instance_valid(combat_fx):

				combat_fx.burst(
					global_position,
					Color.GOLD,
					50,
					280.0
				)

				combat_fx.shake(6.0)

			print("SECOND CHANCE ACTIVATED!")

			return

		die()


func die() -> void:

	if death_started:
		return

	death_started = true

	velocity = Vector2.ZERO

	set_physics_process(false)

	get_tree().paused = true

	# Hide the normal player appearance
	$NeonBody.hide()

	var sprite = get_node_or_null("Sprite2D")

	if sprite:
		sprite.hide()

	# Play a randomized death voice line
	var voice_duration = VoiceManager.play_death()

	# Animate while the game is paused
	var death_tween = create_tween()

	death_tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	death_tween.set_ignore_time_scale(true)

	death_tween.tween_method(
		update_death_animation,
		0.0,
		1.0,
		DEATH_ANIMATION_DURATION
	)

	# Wait for both the animation and dialogue
	var wait_duration = maxf(
		DEATH_ANIMATION_DURATION,
		voice_duration + 0.2
	)

	await get_tree().create_timer(
		wait_duration,
		true,
		false,
		true
	).timeout

	print("Player died!")

	queue_free()

	died.emit(level)

func update_death_animation(progress: float) -> void:

	death_progress = progress

	queue_redraw()
	
func draw_death_animation() -> void:

	var t = death_progress

	var alpha = 1.0 - t

	var cyan = Color("#00E5FF")

	# Initial white flash
	if t < 0.15:

		var flash_alpha = 1.0 - t / 0.15

		draw_circle(
			Vector2.ZERO,
			24.0 + t * 100.0,
			Color(1, 1, 1, flash_alpha)
		)

	# Expanding outer shockwave
	draw_arc(
		Vector2.ZERO,
		20.0 + t * 180.0,
		0.0,
		TAU,
		96,
		Color(0.0, 0.9, 1.0, alpha * 0.7),
		3.0 * alpha + 0.5,
		true
	)

	# Secondary shockwave
	draw_arc(
		Vector2.ZERO,
		12.0 + t * 100.0,
		0.0,
		TAU,
		64,
		Color(1.0, 1.0, 1.0, alpha * 0.5),
		1.5,
		true
	)

	# Neon fragments
	for i in range(36):

		var angle = TAU * i / 36.0

		var direction = Vector2.RIGHT.rotated(angle)

		var speed = 80.0 + float(i % 5) * 30.0

		var particle_position = (
			direction * speed * t
		)

		var particle_size = maxf(
			0.5,
			4.0 * alpha
		)

		var color = cyan

		if i % 3 == 0:
			color = Color.WHITE

		color.a = alpha

		# Particle glow
		draw_circle(
			particle_position,
			particle_size * 2.5,
			Color(
				color.r,
				color.g,
				color.b,
				alpha * 0.08
			)
		)

		# Particle core
		draw_circle(
			particle_position,
			particle_size,
			color
		)

		# Particle trail
		draw_line(
			particle_position,
			particle_position - direction * 15.0 * alpha,
			color,
			2.0,
			true
		)

	# Collapsing player core
	draw_circle(
		Vector2.ZERO,
		12.0 * alpha,
		Color(0.0, 0.9, 1.0, alpha)
	)

func _draw() -> void:

	var cyan = Color("#00E5FF")

	if death_started:

		draw_death_animation()

		return


	# Neon stabbing effect
	if attack_flash > 0.0:

		draw_set_transform(
			Vector2(
				16.0 * (1.0 - blade_range_multiplier),
				0.0
			),
			0.0,
			Vector2(blade_range_multiplier, 1.0)
		)

		var alpha = clampf(
			attack_flash / 0.1,
			0.0,
			1.0
		)

		var strike = PackedVector2Array([
			Vector2(14, -9),
			Vector2(50, -5),
			Vector2(66, 0),
			Vector2(50, 5),
			Vector2(14, 9)
		])

		draw_colored_polygon(
			strike,
			Color(0.0, 0.9, 1.0, alpha * 0.35)
		)

		draw_line(
			Vector2(15, 0),
			Vector2(66, 0),
			Color(0.8, 1.0, 1.0, alpha),
			2.5,
			true
		)

		draw_arc(
			Vector2.ZERO,
			48.0,
			deg_to_rad(-22.0),
			deg_to_rad(22.0),
			20,
			Color(0.0, 0.9, 1.0, alpha * 0.6),
			2.0,
			true
		)

		draw_set_transform(
			Vector2.ZERO,
			0.0,
			Vector2.ONE
		)

	# Animated shield
	if shield_remaining > 0.0:

		var angle = (
			shield_duration - shield_remaining
		) * TAU * 1.5

		draw_circle(
			Vector2.ZERO,
			32.0,
			Color(0.0, 0.8, 1.0, 0.08)
		)

		draw_arc(
			Vector2.ZERO,
			26.0,
			0.0,
			TAU,
			64,
			Color(0.0, 0.9, 1.0, 0.25),
			1.0,
			true
		)

		for i in range(4):

			var start = angle + i * TAU / 4.0

			draw_arc(
				Vector2.ZERO,
				30.0,
				start,
				start + 1.2,
				24,
				cyan,
				2.5,
				true
			)
			
func add_xp(amount: int) -> void:

	xp += amount

	var levels_gained: int = 0

	while xp >= xp_needed:

		xp -= xp_needed

		level += 1
		levels_gained += 1

		match level:
			2:
				xp_needed = 25
			3:
				xp_needed = 35
			4:
				xp_needed = 50
			_:
				xp_needed = ceili(
					30.0 * pow(1.25, level - 1)
				)

		print("Reached level ", level)

	if levels_gained > 0:

		if not GameState.tutorial_mode:

			VoiceManager.play_line(
				"level_up",
				true,
				30
			)

		request_upgrades(levels_gained)


func request_upgrades(amount: int) -> void:

	if amount <= 0:
		return

	var was_empty = pending_upgrades == 0

	pending_upgrades += amount

	if was_empty:
		upgrade_requested.emit()
	
func apply_upgrade(
	upgrade_id: String,
	multiplier: float = 1.0
) -> bool:

	if pending_upgrades <= 0:
		return false

	match upgrade_id:

		"dash":

			if dash_unlocked:
				return false

			dash_unlocked = true
			
			if not GameState.tutorial_mode:

				VoiceManager.play_line(
					"dash_unlocked",
					true,
					30
				)

		"shield":

			if shield_unlocked:
				return false

			shield_unlocked = true
			
			if not GameState.tutorial_mode:

				VoiceManager.play_line(
					"shield_unlocked",
					true,
					30
				)

		"health":

			var old_health = max_health

			max_health *= multiplier

			health += max_health - old_health

		"speed":

			move_speed *= multiplier

		"damage":

			stab_damage *= multiplier
			lunge_damage *= multiplier

		# Rare upgrades

		"vampirism":

			if not can_receive_rare_upgrade(upgrade_id):
				return false

			vampirism_heal = minf(
				4.0,
				vampirism_heal + multiplier
			)

		"overdrive":

			if not can_receive_rare_upgrade(upgrade_id):
				return false

			lunge_cooldown = maxf(
				0.45,
				lunge_cooldown * multiplier
			)

			lunge_timer = minf(
				lunge_timer,
				lunge_cooldown
			)

		"critical_strike":

			if not can_receive_rare_upgrade(upgrade_id):
				return false

			critical_chance = minf(
				0.50,
				critical_chance + multiplier
			)

		"extended_blade":

			if not can_receive_rare_upgrade(upgrade_id):
				return false

			blade_range_multiplier = minf(
				1.8,
				blade_range_multiplier * multiplier
			)

			attack_shape.size = Vector2(
				50.0 * blade_range_multiplier,
				40.0
			)

		# Legendary upgrade

		"second_chance":

			if second_chance_unlocked:
				return false

			second_chance_unlocked = true
			second_chance_used = false

		_:
			if not apply_loadout_upgrade(upgrade_id):
				return false

	# Record successfully acquired upgrades
	upgrade_history[upgrade_id] = (
		upgrade_history.get(upgrade_id, 0) + 1
	)

	pending_upgrades -= 1

	print("Upgrade obtained: ", upgrade_id)

	return true
	
func heal(amount: float) -> float:

	if health <= 0.0 or is_queued_for_deletion():
		return 0.0

	var old_health = health

	health = minf(
		max_health,
		health + amount
	)

	return health - old_health

func can_receive_rare_upgrade(id: String) -> bool:

	match id:

		"vampirism":
			return vampirism_heal < 4.0

		"overdrive":
			return lunge_cooldown > 0.451

		"critical_strike":
			return critical_chance < 0.499

		"extended_blade":
			return blade_range_multiplier < 1.799

		"second_chance":
			return not second_chance_unlocked

	return can_receive_loadout_upgrade(id)

func on_enemy_killed() -> void:

	if GameState.tutorial_mode:
		return

	# Momentum
	if acquired_loadout_upgrades.has("momentum"):

		lunge_timer = maxf(
			0.0,
			lunge_timer - 0.18
		)

	# Vampirism
	if vampirism_heal <= 0.0:
		return

	var recovered = heal(vampirism_heal)

	if recovered > 0.0:

		print("Vampirism healed: ", recovered)

func can_receive_loadout_upgrade(id: String) -> bool:

	if GameState.tutorial_mode:
		return false

	if acquired_loadout_upgrades.has(id):
		return false

	match id:

		"glass_cannon", \
		"juggernaut", \
		"quick_hands", \
		"kinetic_blade", \
		"last_stand", \
		"momentum":

			return true

		"afterburner":

			return dash_unlocked

		"reinforced_shield":

			return shield_unlocked

	return false

func apply_loadout_upgrade(id: String) -> bool:

	if not can_receive_loadout_upgrade(id):
		return false

	match id:

		# Increased damage, reduced health
		"glass_cannon":

			stab_damage *= 1.45
			lunge_damage *= 1.45

			max_health *= 0.80
			health *= 0.80

		# Increased health, reduced speed
		"juggernaut":

			max_health *= 1.50
			health *= 1.50

			move_speed *= 0.85

		# Faster but weaker stabs
		"quick_hands":

			stab_cooldown *= 0.70
			stab_damage *= 0.85

			stab_timer = minf(
				stab_timer,
				stab_cooldown
			)

		# Faster and longer lunges
		"kinetic_blade":

			lunge_speed *= 1.35
			lunge_cooldown *= 1.20

		# Faster dashes
		"afterburner":

			dash_speed *= 1.30
			dash_cooldown *= 1.25

		# Longer shield protection
		"reinforced_shield":

			shield_duration += 1.0
			shield_cooldown += 2.0

		# Conditional abilities
		"last_stand", "momentum":

			pass

		_:

			return false

	health = minf(health, max_health)

	acquired_loadout_upgrades[id] = true

	print("Loadout upgrade acquired: ", id)

	return true
