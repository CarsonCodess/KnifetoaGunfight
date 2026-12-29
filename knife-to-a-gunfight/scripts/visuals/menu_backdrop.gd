extends Control

var elapsed: float = 0.0
var particles: Array[Dictionary] = []

const GRID_SIZE: float = 64.0


func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	for i in range(28):
		particles.append({
			"position": Vector2(randf(), randf()),
			"speed": randf_range(0.01, 0.035),
			"radius": randf_range(3.0, 12.0),
			"phase": randf_range(0.0, TAU),
			"color": [
				Color("#54ffe5"),
				Color("#ff4785"),
				Color("#ad83ff")
			].pick_random()
		})


func _process(delta):
	elapsed += delta
	queue_redraw()


func _draw():
	draw_rect(
		Rect2(Vector2.ZERO, size),
		Color("#060911")
	)

	var grid_color = Color(0.1, 0.35, 0.45, 0.15)

	var x_offset = fmod(elapsed * 8.0, GRID_SIZE)
	var y_offset = fmod(elapsed * 5.0, GRID_SIZE)

	var x = x_offset - GRID_SIZE

	while x < size.x:
		draw_line(
			Vector2(x, 0),
			Vector2(x, size.y),
			grid_color
		)

		x += GRID_SIZE

	var y = y_offset - GRID_SIZE

	while y < size.y:
		draw_line(
			Vector2(0, y),
			Vector2(size.x, y),
			grid_color
		)

		y += GRID_SIZE

	for particle in particles:
		var p: Vector2 = particle["position"]

		p.y = fposmod(
			p.y - elapsed * particle["speed"],
			1.0
		)

		var center = p * size
		var radius: float = particle["radius"]
		var phase: float = particle["phase"]

		var color: Color = particle["color"]

		color.a = 0.25 + sin(elapsed * 2.0 + phase) * 0.12

		var points = PackedVector2Array()

		for i in range(5):
			var angle = i * TAU / 4.0 + elapsed * 0.3

			points.append(
				center + Vector2.from_angle(angle) * radius
			)

		draw_polyline(points, color, 2.0, true)
