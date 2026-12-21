shader_type canvas_item;
// Slow, painterly swirl for the combat backdrop. Pixelated to match the sprites.

uniform vec4 color_deep : source_color = vec4(0.09, 0.05, 0.16, 1.0);
uniform vec4 color_mid : source_color = vec4(0.30, 0.12, 0.42, 1.0);
uniform vec4 color_glow : source_color = vec4(0.16, 0.42, 0.52, 1.0);
uniform float pixel_size = 4.0;
uniform float speed = 0.06;
uniform float bands = 7.0;

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 uv = floor(FRAGCOORD.xy / pixel_size) * pixel_size / res.y;
	vec2 c = vec2(res.x / res.y * 0.5, 0.5);
	vec2 p = uv - c;
	float t = TIME * speed;
	// domain warp: a few rotated sine layers
	for (int i = 1; i < 5; i++) {
		float fi = float(i);
		p += 0.35 / fi * vec2(
			sin(fi * 2.1 * p.y + t * (1.0 + fi * 0.3) + fi),
			cos(fi * 1.7 * p.x - t * (1.2 + fi * 0.2) + fi * 1.3));
	}
	float r = length(p);
	float a = atan(p.y, p.x);
	float v = 0.5 + 0.5 * sin(r * bands - a * 2.0 + t * 6.0);
	v = floor(v * 5.0) / 5.0; // posterise into flat bands
	vec3 col = mix(color_deep.rgb, color_mid.rgb, v);
	col = mix(col, color_glow.rgb, smoothstep(0.75, 1.0, v) * 0.5);
	// darken toward the edges
	float vig = smoothstep(1.1, 0.25, length(uv - c));
	COLOR = vec4(col * (0.55 + 0.45 * vig), 1.0);
}
