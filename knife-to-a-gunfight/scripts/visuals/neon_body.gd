extends Node2D

@export_enum(
	"Player",
	"Pistol",
	"Shotgun",
	"Sniper",
	"Assault Rifle",
	"SMG"
)
var style_index: int = 0

var colors = [
	Color("#00E5FF"),
	Color("#FFE45B"),
	Color("#FF923D"),
	Color("#FF416C"),
	Color("#69FF83"),
	Color("#C879FF")
]

var flash_remaining: float = 0.0


func _ready() -> void:

	set_process(false)


func flash_hit() -> void:

	flash_remaining = 0.09

	set_process(true)

	queue_redraw()


func _process(delta: float) -> void:

	flash_remaining -= delta

	if flash_remaining <= 0.0:

		flash_remaining = 0.0

		set_process(false)

	queue_redraw()

func get_neon_color() -> Color:

	return colors[
		clampi(style_index, 0, colors.size() - 1)
	]


func _draw() -> void:

	var color = get_neon_color()

	if flash_remaining > 0.0:

		color = color.lerp(Color.WHITE, 0.8)

	# Soft outer glow
	draw_circle(
		Vector2.ZERO,
		24.0,
		Color(color.r, color.g, color.b, 0.035)
	)

	draw_circle(
		Vector2.ZERO,
		20.0,
		Color(color.r, color.g, color.b, 0.08)
	)

	match style_index:

		0:
			draw_player(color)

		1:
			draw_ring(color)
			draw_weapon(color)

		2:
			draw_polygon_body(4, PI / 4.0, color)
			draw_weapon(color)

		3:
			draw_polygon_body(4, 0.0, color)
			draw_weapon(color)

		4:
			draw_polygon_body(6, 0.0, color)
			draw_weapon(color)

		5:
			draw_polygon_body(3, 0.0, color)
			draw_weapon(color)


func draw_player(color: Color) -> void:

	draw_ring(color)

	# Knife
	var knife = PackedVector2Array([
		Vector2(12, -4),
		Vector2(25, -4),
		Vector2(36, 0),
		Vector2(25, 4),
		Vector2(12, 4)
	])

	draw_colored_polygon(
		knife,
		Color("#D4FFFF")
	)

	draw_line(
		Vector2(25, -4),
		Vector2(36, 0),
		color,
		1.5,
		true
	)


func draw_ring(color: Color) -> void:

	draw_circle(
		Vector2.ZERO,
		14.0,
		Color("#111522")
	)

	draw_arc(
		Vector2.ZERO,
		14.0,
		0.0,
		TAU,
		48,
		color,
		2.0,
		true
	)

	draw_circle(
		Vector2.ZERO,
		4.0,
		color
	)


func draw_polygon_body(
	sides: int,
	angle_offset: float,
	color: Color
) -> void:

	var points = PackedVector2Array()

	for i in range(sides):

		var angle = (
			TAU * i / float(sides)
			+ angle_offset
		)

		points.append(
			Vector2.RIGHT.rotated(angle) * 16.0
		)

	draw_colored_polygon(
		points,
		Color("#111522")
	)

	points.append(points[0])

	draw_polyline(
		points,
		color,
		2.0,
		true
	)

	draw_circle(
		Vector2.ZERO,
		4.0,
		color
	)


func draw_weapon(color: Color) -> void:

	draw_line(
		Vector2(10, 0),
		Vector2(26, 0),
		color,
		4.0,
		true
	)

	draw_line(
		Vector2(18, 0),
		Vector2(26, 0),
		Color.WHITE,
		1.0,
		true
	)
