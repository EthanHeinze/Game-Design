shader_type canvas_item;
// Light CRT pass over the whole screen: scanlines, a little colour fringing,
// soft vignette and a gentle glow. Keep it subtle so text stays readable.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float scanline_strength = 0.05;
uniform float fringe = 0.0002;
uniform float vignette = 0.35;
uniform float glow = 0.13;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 col;
	col.r = texture(screen_tex, uv + vec2(fringe, 0.0)).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - vec2(fringe, 0.0)).b;
	vec3 blur = textureLod(screen_tex, uv, 2.5).rgb;
	col += blur * glow;
	float line = 0.5 + 0.5 * sin(FRAGCOORD.y * 3.14159);
	col *= 1.0 - scanline_strength * line;
	vec2 d = uv - 0.5;
	col *= 1.0 - vignette * dot(d, d) * 2.0;
	COLOR = vec4(col, 1.0);
}
