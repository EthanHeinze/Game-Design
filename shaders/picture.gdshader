shader_type canvas_item;
render_mode unshaded;
// Brings one painted picture to life. `map` says what is where: see tools/paint/scenes.py.

uniform sampler2D map : filter_linear;
uniform vec2 lean = vec2(0.0); // how far the view has moved, in pixels
uniform float wind = 0.0; // 0 when the air is still, up to 1 in a gust
uniform float shade = 0.2; // the shadows of clouds crossing the ground
uniform vec4 shade_color : source_color = vec4(0.45, 0.50, 0.72, 1.0);
uniform vec2 size = vec2(1280.0, 910.0);
uniform float drained = 0.0; // how much of the colour has gone out of the world
uniform vec2 heart = vec2(640.0, 600.0); // where it comes back from, in pixels
uniform float spread = 0.0; // how far it has come back, in pixels

const float ROOM = 0.970; // shows a little less than the whole, so leaning never finds the edge

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)),
		dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	float t = TIME;
	vec2 uv = vec2((UV.x - 0.5) * ROOM + 0.5, UV.y * ROOM);
	vec3 m = texture(map, uv).rgb;
	float water = max(0.0, m.b * 2.0 - 1.0);
	float sky = max(0.0, 1.0 - m.b * 2.0 - 0.02);
	vec2 px = uv * size;
	vec2 off = -lean * m.r;
	// Gusts cross from left to right, and leaves inside them shiver. Between gusts they hold still.
	float gust = wind * 1.4 * noise(vec2(px.x * 0.004 - t * 0.55, t * 0.12));
	off += m.g * gust * vec2(sin(t * 1.5 + px.x * 0.021 + px.y * 0.013) * 2.6 + sin(t * 3.7 + px.x * 0.11 + px.y * 0.07) * 0.8,
		sin(t * 1.9 + px.x * 0.034) * 1.1);
	// Clouds take a minute to cross a hand's width, and swell as they go.
	off += sky * vec2(sin(t * 0.045) * 16.0 + sin(px.y * 0.02 + t * 0.10) * 2.0, sin(px.x * 0.012 + t * 0.13) * 1.6);
	off.x += water * sin(px.y * 0.55 + t * 1.8 + sin(px.x * 0.02) * 2.0) * 1.7;
	vec3 c = texture(TEXTURE, uv + off / size).rgb;
	float n = noise(px * vec2(0.0024, 0.0078) + vec2(-t * 0.055, t * 0.02)) * 0.65 + noise(px * vec2(0.0055, 0.018) + 7.0 - t * 0.05) * 0.35;
	c = mix(c, c * shade_color.rgb, smoothstep(0.45, 0.72, n) * shade * 1.6 * smoothstep(0.05, 0.35, m.r) * (1.0 - water));
	float glint = noise(vec2(px.x * 0.03 + sin(t * 0.4) * 2.0, px.y * 0.21 - t * 1.2));
	c += vec3(0.80, 0.95, 0.80) * smoothstep(0.80, 0.97, glint) * 0.20 * water;
	if (drained > 0.001) {
		// It soaks back in like water into paper, with a ragged edge and a bright line where it's wet.
		float ragged = (noise(px * 0.011) - 0.5) * 120.0 + (noise(px * 0.045) - 0.5) * 34.0;
		float dry = distance(px * vec2(1.0, 1.25), heart * vec2(1.0, 1.25)) + ragged - spread;
		vec3 pale = vec3(dot(c, vec3(0.32, 0.56, 0.12))) * vec3(0.86, 0.85, 0.96) * 0.80 + 0.03;
		c = mix(c, pale, drained * smoothstep(-14.0, 14.0, dry));
		c += vec3(1.0, 0.86, 0.52) * drained * smoothstep(-130.0, -8.0, dry) * (1.0 - smoothstep(-8.0, 12.0, dry)) * 0.34 * step(1.0, spread);
	}
	COLOR.rgb = c;
}
