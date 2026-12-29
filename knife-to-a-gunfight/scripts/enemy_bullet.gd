extends Node2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 400.0
var damage: float = 10.0
var lifetime: float = 5.0

var bullet_color: Color = Color.YELLOW
var bullet_radius: float = 4.0


func setup(
	new_direction: Vector2,
	new_speed: float,
	new_damage: float,
	new_color: Color
) -> void:

	direction = new_direction.normalized()
	speed = new_speed
	damage = new_damage
	bullet_color = new_color

	queue_redraw()

func _ready() -> void:

	add_to_group("enemy_projectiles")

func _physics_process(delta: float) -> void:

	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()
		return

	var next_position = (
		global_position + direction * speed * delta
	)

	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		next_position,
		5
	)

	query.hit_from_inside = true

	var hit = get_world_2d().direct_space_state.intersect_ray(
		query
	)

	if not hit.is_empty():

		var body = hit["collider"]

		if body.is_in_group("player"):
			if body.has_method("take_damage"):
				body.take_damage(damage)

		queue_free()
		return

	global_position = next_position


func _draw() -> void:

	# Outer glow
	draw_circle(
		Vector2.ZERO,
		8.0,
		Color(
			bullet_color.r,
			bullet_color.g,
			bullet_color.b,
			0.08
		)
	)

	# Projectile trail
	draw_line(
		-direction * 13.0,
		Vector2.ZERO,
		Color(
			bullet_color.r,
			bullet_color.g,
			bullet_color.b,
			0.25
		),
		3.0,
		true
	)

	# Main projectile
	draw_circle(
		Vector2.ZERO,
		4.0,
		bullet_color
	)

	# Bright core
	draw_circle(
		Vector2.ZERO,
		1.5,
		Color.WHITE
	)
