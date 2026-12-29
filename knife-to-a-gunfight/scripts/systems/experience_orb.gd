extends Node2D

@export var xp_value: int = 10
@export var attraction_radius: float = 100.0
@export var collect_radius: float = 18.0
@export var attraction_speed: float = 500.0

var attracted: bool = false
var player


func _physics_process(delta: float) -> void:

	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")

	if not is_instance_valid(player):
		return

	if player.is_queued_for_deletion():
		return

	var distance = global_position.distance_to(
		player.global_position
	)

	if distance <= attraction_radius:
		attracted = true

	if attracted:

		global_position = global_position.move_toward(
			player.global_position,
			attraction_speed * delta
		)

	if global_position.distance_to(
		player.global_position
	) <= collect_radius:

		queue_free()
		AudioManager.play_sfx("xp", -16.0)
		player.add_xp(xp_value)


func _draw() -> void:

	var color = Color("#6AFFB2")

	draw_circle(
		Vector2.ZERO,
		10.0,
		Color(0.3, 1.0, 0.65, 0.07)
	)

	draw_circle(
		Vector2.ZERO,
		6.0,
		Color(0.3, 1.0, 0.65, 0.15)
	)

	var diamond = PackedVector2Array([
		Vector2(0, -5),
		Vector2(5, 0),
		Vector2(0, 5),
		Vector2(-5, 0)
	])

	draw_colored_polygon(
		diamond,
		color
	)

	draw_circle(
		Vector2.ZERO,
		1.5,
		Color.WHITE
	)
