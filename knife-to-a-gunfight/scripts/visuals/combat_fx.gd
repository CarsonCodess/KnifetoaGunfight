extends Node2D

@export var shake_enabled: bool = true
@export var hitstop_enabled: bool = true

@export var max_particles: int = 500

var particles: Array[Dictionary] = []
var damage_numbers: Array[Dictionary] = []
var ghosts: Array[Dictionary] = []

var shake_strength: float = 0.0
var hitstop_token: int = 0

@onready var camera = (
	get_parent().get_node_or_null("Player/Camera2D")
	as Camera2D
)


func _ready() -> void:

	z_index = 5


func burst(
	world_position: Vector2,
	color: Color,
	count: int = 12,
	speed: float = 180.0
) -> void:

	for i in range(count):

		if particles.size() >= max_particles:
			break

		var angle = randf_range(0.0, TAU)

		var lifetime = randf_range(0.2, 0.5)

		particles.append({
			"position": to_local(world_position),
			"velocity": (
				Vector2.RIGHT.rotated(angle)
				* randf_range(speed * 0.4, speed)
			),
			"color": color,
			"life": lifetime,
			"max_life": lifetime,
			"size": randf_range(1.5, 3.5)
		})


func damage_number(
	world_position: Vector2,
	amount: float,
	color: Color = Color.WHITE
) -> void:

	if damage_numbers.size() >= 60:

		damage_numbers.remove_at(0)

	damage_numbers.append({
		"position": (
			to_local(world_position)
			+ Vector2(randf_range(-10, 10), -20)
		),
		"text": str(roundi(amount)),
		"color": color,
		"life": 0.65,
		"max_life": 0.65
	})


func dash_ghost(
	world_position: Vector2,
	angle: float
) -> void:

	if ghosts.size() >= 40:

		ghosts.remove_at(0)

	ghosts.append({
		"position": to_local(world_position),
		"angle": angle,
		"life": 0.20,
		"max_life": 0.20
	})


func shake(amount: float) -> void:

	if not GameState.screen_shake_enabled:
		return

	if not shake_enabled:
		return

	shake_strength = minf(
		maxf(shake_strength, amount),
		8.0
	)


func hitstop(duration: float = 0.035) -> void:

	if not hitstop_enabled:
		return

	hitstop_token += 1

	var token = hitstop_token

	Engine.time_scale = 0.2

	await get_tree().create_timer(
		duration,
		true,
		false,
		true
	).timeout

	if token == hitstop_token:

		Engine.time_scale = 1.0


func _process(delta: float) -> void:

	update_particles(delta)

	update_damage_numbers(delta)

	update_ghosts(delta)

	update_camera(delta)

	queue_redraw()


func update_particles(delta: float) -> void:

	for i in range(particles.size() - 1, -1, -1):

		var particle = particles[i]

		particle.life -= delta

		if particle.life <= 0.0:

			particles.remove_at(i)

			continue

		particle.position += particle.velocity * delta

		particle.velocity *= exp(-5.0 * delta)


func update_damage_numbers(delta: float) -> void:

	for i in range(damage_numbers.size() - 1, -1, -1):

		var number = damage_numbers[i]

		number.life -= delta

		if number.life <= 0.0:

			damage_numbers.remove_at(i)

			continue

		number.position.y -= 55.0 * delta


func update_ghosts(delta: float) -> void:

	for i in range(ghosts.size() - 1, -1, -1):

		ghosts[i].life -= delta

		if ghosts[i].life <= 0.0:

			ghosts.remove_at(i)


func update_camera(delta: float) -> void:

	if not GameState.screen_shake_enabled:
		var active_camera = get_viewport().get_camera_2d()

		if active_camera:
			active_camera.offset = Vector2.ZERO

		return

	if not is_instance_valid(camera):
		return

	shake_strength = move_toward(
		shake_strength,
		0.0,
		28.0 * delta
	)

	if shake_enabled and shake_strength > 0.0:

		camera.offset = Vector2(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * shake_strength

	else:

		camera.offset = Vector2.ZERO


func _draw() -> void:

	# Dash afterimages
	for ghost in ghosts:

		var alpha = (
			ghost.life / ghost.max_life
		) * 0.45

		var color = Color(
			0.0, 0.9, 1.0, alpha
		)

		draw_arc(
			ghost.position,
			14.0,
			0.0,
			TAU,
			32,
			color,
			2.0,
			true
		)

		var direction = Vector2.RIGHT.rotated(
			ghost.angle
		)

		draw_line(
			ghost.position + direction * 10,
			ghost.position + direction * 30,
			color,
			2.0,
			true
		)

	# Glowing debris
	for particle in particles:

		var alpha = particle.life / particle.max_life

		var color: Color = particle.color

		color.a = alpha

		var direction = particle.velocity.normalized()

		draw_line(
			particle.position,
			particle.position
			- direction * particle.size * 2.0,
			color,
			particle.size,
			true
		)

	# Floating damage numbers
	for number in damage_numbers:

		var color: Color = number.color

		color.a = number.life / number.max_life

		draw_string(
			ThemeDB.fallback_font,
			number.position + Vector2(1, 1),
			number.text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			16,
			Color(0, 0, 0, color.a)
		)

		draw_string(
			ThemeDB.fallback_font,
			number.position,
			number.text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			16,
			color
		)


func _exit_tree() -> void:

	Engine.time_scale = 1.0
