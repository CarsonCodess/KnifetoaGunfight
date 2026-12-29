extends Area2D

@export var heal_percentage: float = 0.20
@export var lifetime: float = 35.0

var elapsed: float = 0.0
var collected: bool = false

const GREEN = Color("#39FF8B")


func _ready() -> void:

	add_to_group("health_pickups")

	body_entered.connect(on_body_entered)


func _process(delta: float) -> void:

	elapsed += delta

	if elapsed >= lifetime:

		queue_free()
		return

	queue_redraw()


func on_body_entered(body: Node2D) -> void:

	if collected:
		return

	if not body.is_in_group("player"):
		return

	if not body.has_method("heal"):
		return

	var healed = body.heal(
		body.max_health * heal_percentage
	)

	if healed <= 0.0:
		return

	collected = true

	AudioManager.play_sfx("heal", -6.0)

	var combat_fx = get_parent().get_node_or_null(
		"CombatFX"
	)

	if is_instance_valid(combat_fx):

		combat_fx.burst(
			global_position,
			GREEN,
			24,
			180.0
		)

		combat_fx.damage_number(
			global_position,
			healed,
			GREEN
		)

	queue_free()


func _draw() -> void:

	var pulse = 1.0 + sin(elapsed * 4.0) * 0.12

	# Outer glow
	draw_circle(
		Vector2.ZERO,
		32.0 * pulse,
		Color(0.2, 1.0, 0.5, 0.06)
	)

	# Rotating diamond
	var points = PackedVector2Array()

	for i in range(5):

		var angle = (
			i * TAU / 4.0
			+ elapsed * 0.5
		)

		points.append(
			Vector2.from_angle(angle)
			* 22.0 * pulse
		)

	draw_polyline(
		points,
		GREEN,
		2.0,
		true
	)

	# Medical cross
	draw_line(
		Vector2(-9, 0),
		Vector2(9, 0),
		GREEN,
		6.0,
		true
	)

	draw_line(
		Vector2(0, -9),
		Vector2(0, 9),
		GREEN,
		6.0,
		true
	)

	# Bright inner cross
	draw_line(
		Vector2(-8, 0),
		Vector2(8, 0),
		Color.WHITE,
		2.0
	)

	draw_line(
		Vector2(0, -8),
		Vector2(0, 8),
		Color.WHITE,
		2.0
	)
