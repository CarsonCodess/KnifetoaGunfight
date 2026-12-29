extends RefCounted

var path = PackedVector2Array()

var repath_timer: float = 0.0


func direction_to(
	arena,
	origin: Vector2,
	target: Vector2,
	delta: float
) -> Vector2:

	repath_timer -= delta

	if repath_timer <= 0.0:

		path = arena.get_navigation_path(
			origin,
			target
		)

		repath_timer = randf_range(0.3, 0.5)

	# Remove waypoints that have been reached
	while not path.is_empty():

		if origin.distance_to(path[0]) > 14.0:
			break

		path.remove_at(0)

	if path.is_empty():

		return Vector2.ZERO

	return origin.direction_to(path[0])


func reset() -> void:

	path.clear()

	repath_timer = 0.0
