extends ColorRect

var effect_material: ShaderMaterial

var heartbeat: AudioStreamPlayer

var beat_timer: float = 0.0
var beat_elapsed: float = 0.0


func _ready() -> void:

	mouse_filter = Control.MOUSE_FILTER_IGNORE

	color = Color.WHITE

	create_vignette()

	create_heartbeat()

	hide()


func create_vignette() -> void:

	var shader = Shader.new()

	shader.code = """
		shader_type canvas_item;

		uniform float strength = 0.0;

		void fragment() {

			float distance_from_center = length(
				(UV - vec2(0.5)) * 2.0
			);

			float vignette = smoothstep(
				0.85,
				1.15,
				max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0
			);

			COLOR = vec4(
				1.0,
				0.02,
				0.15,
				vignette * strength
			);
		}
	"""

	effect_material = ShaderMaterial.new()

	effect_material.shader = shader

	material = effect_material


func create_heartbeat() -> void:

	heartbeat = AudioStreamPlayer.new()

	add_child(heartbeat)

	# Use existing SFX volume settings
	if AudioServer.get_bus_index("SFX") >= 0:
		heartbeat.bus = "SFX"

	heartbeat.volume_db = -15.0

	var sample_rate = 22050

	var sample_count = int(
		sample_rate * 0.4
	)

	var data = PackedByteArray()

	data.resize(sample_count * 2)

	# Generate a double heartbeat sound
	for i in range(sample_count):

		var t = float(i) / sample_rate

		var sample: float = 0.0

		if t < 0.17:

			sample = (
				sin(TAU * 58.0 * t)
				* exp(-t * 28.0)
				* minf(t * 100.0, 1.0)
			)

		elif t >= 0.19:

			var local_t = t - 0.19

			sample = (
				sin(TAU * 45.0 * local_t)
				* exp(-local_t * 35.0)
				* minf(local_t * 100.0, 1.0)
				* 0.65
			)

		data.encode_s16(
			i * 2,
			int(clampf(sample, -1.0, 1.0) * 32767)
		)

	var stream = AudioStreamWAV.new()

	stream.format = AudioStreamWAV.FORMAT_16_BITS

	stream.mix_rate = sample_rate

	stream.stereo = false

	stream.data = data

	heartbeat.stream = stream


func update_effect(
	delta: float,
	health_ratio: float,
	active: bool
) -> void:

	if not active or health_ratio >= 0.25:

		hide()

		heartbeat.stop()

		beat_timer = 0.0

		return

	show()

	var severity = clampf(
		1.0 - health_ratio / 0.25,
		0.0,
		1.0
	)

	beat_timer -= delta

	beat_elapsed += delta

	if beat_timer <= 0.0:

		heartbeat.play()

		beat_elapsed = 0.0

		beat_timer = lerpf(
			0.95,
			0.50,
			severity
		)

	var pulse = exp(-beat_elapsed * 7.0)

	var strength = (
		0.04
		+ severity * 0.08
		+ pulse * 0.04
	)

	effect_material.set_shader_parameter(
		"strength",
		strength
	)
