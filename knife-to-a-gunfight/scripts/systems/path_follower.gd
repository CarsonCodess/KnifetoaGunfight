extends RefCounted

var path = PackedVector2Array()

var repath_timer: float = 0.0

var last_position: Vector2 = Vector2.INF
var progress_timer: float = 0.0

var stuck: bool = false


func direction_to(
	arena,
	origin: Vector2,
	target: Vector2,
	delta: float
) -> Vector2:

	repath_timer -= delta
	progress_timer += delta

	if last_position == Vector2.INF:

		last_position = origin

	# Check whether the enemy is making progress.
	if progress_timer >= 0.45:

		if not path.is_empty():

			if origin.distance_to(last_position) < 8.0:

				stuck = true
				repath_timer = 0.0

		last_position = origin
		progress_timer = 0.0

	# Refresh the path periodically.
	if repath_timer <= 0.0:

		path = arena.get_navigation_path(
			origin,
			target
		)

		repath_timer = randf_range(0.45, 0.75)

	# Remove reached waypoints.
	while not path.is_empty():

		if origin.distance_to(path[0]) > 8.0:
			break

		path.remove_at(0)

	if path.is_empty():

		return Vector2.ZERO

	return origin.direction_to(path[0])


func reset() -> void:

	path.clear()

	repath_timer = 0.0
	progress_timer = 0.0

	last_position = Vector2.INF

	stuck = false
