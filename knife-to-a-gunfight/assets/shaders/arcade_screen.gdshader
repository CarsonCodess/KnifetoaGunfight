shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex :
	hint_screen_texture,
	repeat_disable,
	filter_linear_mipmap;

uniform float glow_strength :
	hint_range(0.0, 2.0) = 1.4;

uniform float scanline_strength :
	hint_range(0.0, 0.3) = 0.12;

uniform float vignette_strength :
	hint_range(0.0, 0.5) = 0.14;


void fragment() {

	vec2 uv = SCREEN_UV;

	vec3 original = textureLod(
		screen_tex, uv, 0.0
	).rgb;

	// Sample blurred versions of the screen
	vec3 near_glow = textureLod(
		screen_tex, uv, 2.0
	).rgb;

	vec3 far_glow = textureLod(
		screen_tex, uv, 4.0
	).rgb;

	// Reduce glow from dark background surfaces
	near_glow = max(
		near_glow - vec3(0.055),
		vec3(0.0)
	);

	far_glow = max(
		far_glow - vec3(0.055),
		vec3(0.0)
	);

	vec3 glow = (
		near_glow * 0.65
		+ far_glow * 0.35
	);

	vec3 color = original + glow * glow_strength;

	// CRT scanlines
	float pixel_y = uv.y / SCREEN_PIXEL_SIZE.y;

	float scanline = mod(
		floor(pixel_y),
		2.0
	);

	color *= 1.0 - scanline * scanline_strength;

	// Darken the screen edges slightly
	vec2 centered = uv * 2.0 - 1.0;

	float vignette = dot(
		centered,
		centered
	) * 0.5;

	color *= 1.0 - vignette * vignette_strength;

	COLOR = vec4(
		clamp(color, 0.0, 1.0),
		1.0
	);
}
