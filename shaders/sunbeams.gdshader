shader_type canvas_item;
render_mode unshaded, blend_add;
// Broad, slow shafts of light from one corner of the sky.

uniform vec4 color : source_color = vec4(1.0, 0.92, 0.7, 1.0);
uniform vec2 from = vec2(0.12, -0.25);
uniform float strength = 0.22;
uniform float count = 9.0;

float hash(float n) {
	return fract(sin(n * 91.7) * 43758.5);
}

float beam(float a) {
	float i = floor(a);
	float f = fract(a);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash(i), hash(i + 1.0), f);
}

void fragment() {
	vec2 d = (UV - from) * vec2(1.78, 1.0);
	float a = atan(d.x, d.y) * count;
	float b = beam(a + TIME * 0.06) * beam(a * 1.9 - TIME * 0.045 + 4.0) * 1.7;
	float reach = 1.0 - smoothstep(0.15, 1.45, length(d));
	COLOR = vec4(color.rgb, b * reach * strength);
}
