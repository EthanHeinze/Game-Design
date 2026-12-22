shader_type canvas_item;
// Ground, with the shadows of clouds crossing it, or light rippling over it if it is water.

uniform float shade = 0.22;
uniform vec4 shade_color : source_color = vec4(0.45, 0.50, 0.72, 1.0);
uniform float ripple = 0.0;
uniform float water_line = 0.36;

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)),
		dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	float deep = max(0.0, uv.y - water_line);
	if (ripple > 0.0) {
		uv.x += sin(uv.y * 190.0 / (0.4 + deep * 3.0) + t * 1.7) * 0.0016 * ripple * step(0.0, uv.y - water_line);
	}
	vec4 c = texture(TEXTURE, uv);
	vec2 q = vec2(uv.x * 3.0, uv.y * 7.0) + vec2(t * 0.055, t * 0.02);
	float n = noise(q) * 0.65 + noise(q * 2.3 + 7.0) * 0.35;
	c.rgb = mix(c.rgb, c.rgb * shade_color.rgb, smoothstep(0.42, 0.68, n) * shade * 2.0);
	if (ripple > 0.0) {
		float g = noise(vec2(uv.x * 34.0 + sin(t * 0.4) * 2.0, uv.y * 150.0 - t * 1.2));
		c.rgb += vec3(0.80, 0.95, 0.80) * smoothstep(0.80, 0.97, g) * 0.22 * ripple * smoothstep(0.0, 0.04, uv.y - water_line);
	}
	COLOR = c;
}
