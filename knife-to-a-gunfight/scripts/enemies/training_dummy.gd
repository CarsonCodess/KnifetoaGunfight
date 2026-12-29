extends StaticBody2D

var stabbed: bool = false
var lunged: bool = false


func _ready() -> void:

	collision_layer = 2
	collision_mask = 0

	var collision = CollisionShape2D.new()

	var shape = CircleShape2D.new()

	shape.radius = 16.0

	collision.shape = shape

	add_child(collision)


func take_damage(_amount: float) -> void:

	var player = get_tree().get_first_node_in_group(
		"player"
	)

	if not is_instance_valid(player):
		return

	if player.lunge_remaining > 0.0:

		lunged = true

	else:

		stabbed = true

	queue_redraw()


func _draw() -> void:

	var color = Color.ORANGE

	if stabbed or lunged:

		color = Color.GREEN

	draw_circle(
		Vector2.ZERO,
		16.0,
		color
	)

	draw_circle(
		Vector2.ZERO,
		10.0,
		Color(0.1, 0.1, 0.12)
	)

	draw_circle(
		Vector2.ZERO,
		5.0,
		color
	)
