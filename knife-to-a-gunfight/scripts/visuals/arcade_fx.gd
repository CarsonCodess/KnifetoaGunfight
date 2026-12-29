extends CanvasLayer

var screen_effect: ColorRect

const ARCADE_SHADER = preload(
	"res://assets/shaders/arcade_screen.gdshader"
)


func _ready() -> void:

	layer = 100

	screen_effect = ColorRect.new()

	add_child(screen_effect)

	screen_effect.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	screen_effect.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	var shader_material = ShaderMaterial.new()

	shader_material.shader = ARCADE_SHADER

	screen_effect.material = shader_material

	screen_effect.visible = GameState.crt_enabled
	
func set_enabled(value: bool):
	if is_instance_valid(screen_effect):
		screen_effect.visible = value
