extends Node2D

const CELL_SIZE = 64.0

const NAV_CELL_SIZE = 32.0
const NAV_CLEARANCE = 36.0

var nav_grid_size: Vector2i

@export var map_seed: int = 0
@export var max_obstacles: int = 14

var arena_size: Vector2
var grid_size: Vector2i

var rng = RandomNumberGenerator.new()

var obstacles: Array[Rect2] = []
var obstacle_cells: Array[Rect2i] = []

var navigation = AStarGrid2D.new()


func _ready() -> void:

	z_index = -10

	# Initialize random seed
	if map_seed == 0:

		rng.randomize()
		map_seed = rng.seed

	else:

		rng.seed = map_seed

	print("Map seed: ", map_seed)

	# Random arena dimensions
	if GameState.tutorial_mode:

		grid_size = Vector2i(24, 18)

	else:

		grid_size = Vector2i(
			rng.randi_range(26, 32),
			rng.randi_range(20, 24)
		)

	arena_size = Vector2(grid_size) * CELL_SIZE

	create_boundaries()

	if not GameState.tutorial_mode:
		generate_obstacles()

	build_navigation_grid()

	setup_player()

	queue_redraw()


func create_boundaries() -> void:

	var width = arena_size.x
	var height = arena_size.y
	var thickness = 64.0

	create_wall(
		Vector2(width / 2, -thickness / 2),
		Vector2(width + thickness * 2, thickness)
	)

	create_wall(
		Vector2(width / 2, height + thickness / 2),
		Vector2(width + thickness * 2, thickness)
	)

	create_wall(
		Vector2(-thickness / 2, height / 2),
		Vector2(thickness, height)
	)

	create_wall(
		Vector2(width + thickness / 2, height / 2),
		Vector2(thickness, height)
	)


func generate_obstacles() -> void:

	var center_cell = Vector2i(
		grid_size.x / 2,
		grid_size.y / 2
	)

	for attempt in range(250):

		if obstacles.size() >= max_obstacles:
			break

		# Choose a random obstacle size
		var width = rng.randi_range(1, 5)
		var height = rng.randi_range(1, 4)

		var x = rng.randi_range(
			3,
			grid_size.x - width - 3
		)

		var y = rng.randi_range(
			3,
			grid_size.y - height - 3
		)

		var candidate = Rect2i(
			x, y, width, height
		)

		# Keep the center clear
		if candidate.grow(3).has_point(center_cell):
			continue

		var valid = true

		# Keep obstacles separated
		for existing in obstacle_cells:

			if candidate.grow(3).intersects(existing):

				valid = false

				break

		if not valid:
			continue

		obstacle_cells.append(candidate)

		var obstacle = Rect2(
			Vector2(candidate.position) * CELL_SIZE,
			Vector2(candidate.size) * CELL_SIZE
		)

		obstacles.append(obstacle)

		create_wall(
			obstacle.get_center(),
			obstacle.size
		)


func create_wall(
	wall_position: Vector2,
	wall_size: Vector2
) -> void:

	var wall = StaticBody2D.new()

	wall.position = wall_position
	wall.collision_layer = 4
	wall.collision_mask = 0

	var collision = CollisionShape2D.new()

	var shape = RectangleShape2D.new()

	shape.size = wall_size

	collision.shape = shape

	wall.add_child(collision)

	add_child(wall)


func setup_player() -> void:

	var player = get_parent().get_node("Player")

	player.global_position = to_global(
		arena_size / 2.0
	)

	var camera = player.get_node("Camera2D")

	camera.limit_left = 0
	camera.limit_top = 0

	camera.limit_right = int(arena_size.x)
	camera.limit_bottom = int(arena_size.y)

	camera.call_deferred("reset_smoothing")


func build_navigation_grid() -> void:

	nav_grid_size = Vector2i(
		ceili(arena_size.x / NAV_CELL_SIZE),
		ceili(arena_size.y / NAV_CELL_SIZE)
	)

	navigation.region = Rect2i(
		Vector2i.ZERO,
		nav_grid_size
	)

	navigation.cell_size = Vector2(
		NAV_CELL_SIZE,
		NAV_CELL_SIZE
	)

	navigation.offset = Vector2.ONE * NAV_CELL_SIZE * 0.5

	navigation.diagonal_mode = (
		AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	)

	navigation.update()

	for x in range(nav_grid_size.x):

		for y in range(nav_grid_size.y):

			var cell = Vector2i(x, y)

			var center = (
				Vector2(cell) * NAV_CELL_SIZE
				+ navigation.offset
			)

			if not point_has_clearance(center):

				navigation.set_point_solid(cell)


func get_cell(local_position: Vector2) -> Vector2i:

	return Vector2i(
		clampi(
			floori(local_position.x / NAV_CELL_SIZE),
			0,
			nav_grid_size.x - 1
		),

		clampi(
			floori(local_position.y / NAV_CELL_SIZE),
			0,
			nav_grid_size.y - 1
		)
	)


func nearest_walkable_cell(
	local_position: Vector2
) -> Vector2i:

	var origin = get_cell(local_position)

	if not navigation.is_point_solid(origin):

		return origin

	for radius in range(1, 8):

		var best = Vector2i(-1, -1)
		var best_distance = INF

		for x in range(-radius, radius + 1):

			for y in range(-radius, radius + 1):

				var cell = origin + Vector2i(x, y)

				if not navigation.is_in_boundsv(cell):
					continue

				if navigation.is_point_solid(cell):
					continue

				var distance = (
					Vector2(cell - origin).length_squared()
				)

				if distance < best_distance:

					best_distance = distance
					best = cell

		if best != Vector2i(-1, -1):

			return best

	return Vector2i(-1, -1)


func is_valid_spawn(world_position: Vector2) -> bool:

	var local_position = to_local(world_position)

	if not point_has_clearance(local_position):
		return false

	var cell = get_cell(local_position)

	return not navigation.is_point_solid(cell)


func has_clear_shot(
	origin: Vector2,
	target: Vector2
) -> bool:

	var query = PhysicsRayQueryParameters2D.create(
		origin,
		target,
		4
	)

	var hit = (
		get_world_2d()
		.direct_space_state
		.intersect_ray(query)
	)

	return hit.is_empty()


func get_navigation_path(
	origin: Vector2,
	target: Vector2
) -> PackedVector2Array:

	var origin_local = to_local(origin)

	var target_local = to_local(target).clamp(
		Vector2(40, 40),
		arena_size - Vector2(40, 40)
	)

	var result = PackedVector2Array()

	var world_target = to_global(target_local)

	# Use direct movement whenever it is physically safe.
	if can_move_directly(origin, world_target):

		result.append(world_target)
		return result

	var start = nearest_walkable_cell(origin_local)
	var end = nearest_walkable_cell(target_local)

	if start == Vector2i(-1, -1):
		return result

	if end == Vector2i(-1, -1):
		return result

	var points = navigation.get_point_path(
		start,
		end
	)

	if points.is_empty():
		return result

	for point in points:

		result.append(to_global(point))

	# Add the exact destination when safely reachable.
	if can_move_directly(result[-1], world_target):

		result.append(world_target)

	# Skip unnecessary nearby waypoints.
	for i in range(mini(result.size() - 1, 5), 0, -1):

		if can_move_directly(origin, result[i]):

			return result.slice(i)

	return result


func _draw() -> void:

	# Floor
	draw_rect(
		Rect2(Vector2.ZERO, arena_size),
		Color("#080910")
	)

	# Grid
	for x in range(
		0,
		int(arena_size.x),
		int(CELL_SIZE)
	):

		draw_line(
			Vector2(x, 0),
			Vector2(x, arena_size.y),
			Color("#171C30")
		)

	for y in range(
		0,
		int(arena_size.y),
		int(CELL_SIZE)
	):

		draw_line(
			Vector2(0, y),
			Vector2(arena_size.x, y),
			Color("#171C30")
		)

	# Obstacles
	for obstacle in obstacles:

		draw_rect(
			obstacle,
			Color("#151529")
		)

		draw_rect(
			obstacle,
			Color("#50477A"),
			false,
			3.0
		)

	# Arena border
	draw_rect(
		Rect2(Vector2.ZERO, arena_size),
		Color("#7062B7"),
		false,
		6.0
	)

func point_has_clearance(point: Vector2) -> bool:

	var margin = Vector2.ONE * NAV_CLEARANCE

	var safe_bounds = Rect2(
		margin,
		arena_size - margin * 2.0
	)

	if not safe_bounds.has_point(point):
		return false

	for obstacle in obstacles:

		if obstacle.grow(NAV_CLEARANCE).has_point(point):

			return false

	return true

func can_move_directly(
	origin: Vector2,
	target: Vector2
) -> bool:

	var a = to_local(origin)
	var b = to_local(target)

	if not point_has_clearance(a):
		return false

	if not point_has_clearance(b):
		return false

	for obstacle in obstacles:

		var expanded = obstacle.grow(NAV_CLEARANCE)

		if segment_hits_rect(a, b, expanded):

			return false

	return true


func segment_hits_rect(
	a: Vector2,
	b: Vector2,
	rect: Rect2
) -> bool:

	if rect.has_point(a) or rect.has_point(b):
		return true

	var top_left = rect.position

	var top_right = Vector2(
		rect.end.x,
		rect.position.y
	)

	var bottom_left = Vector2(
		rect.position.x,
		rect.end.y
	)

	var bottom_right = rect.end

	var corners = [
		top_left,
		top_right,
		bottom_right,
		bottom_left
	]

	for i in range(4):

		var hit = Geometry2D.segment_intersects_segment(
			a,
			b,
			corners[i],
			corners[(i + 1) % 4]
		)

		if hit != null:
			return true

	return false
