shader_type canvas_item;
render_mode unshaded;
// Lights a whole figure at once, after its parts have been put together: the colour of the air, a rim
// of sun along the edges that face it, shade towards the feet, and flashes from hits and spells.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform vec4 air : source_color = vec4(1.0);
uniform vec4 sun : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec2 sun_from = vec2(-0.6, -0.8);
uniform float rim = 0.55;
uniform float rim_width = 3.0;
uniform vec4 spell : source_color = vec4(1.0, 0.7, 0.4, 0.0); // light thrown by magic; alpha is how much
uniform float flash = 0.0;
uniform float grey = 0.0;
uniform vec4 rising : source_color = vec4(1.0, 0.8, 0.4, 0.0); // light climbing them from the ground; alpha is how much
uniform float risen = 0.0; // how high it has come, in the painter's units
uniform float dissolve = 0.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)),
		dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	vec4 c = textureLod(screen_tex, SCREEN_UV, 0.0);
	if (c.a > 0.0001) {
		c.rgb /= c.a;
	}
	// 720 lines tall, so the rim is as wide on every screen. SCREEN_UV's y points down.
	vec2 px = vec2(SCREEN_PIXEL_SIZE.x / SCREEN_PIXEL_SIZE.y, 1.0) / 720.0 * rim_width;
	float open_sky = 1.0 - textureLod(screen_tex, SCREEN_UV + sun_from * px, 0.0).a;
	float open_far = 1.0 - textureLod(screen_tex, SCREEN_UV + sun_from * px * 2.4, 0.0).a;
	float behind = 1.0 - textureLod(screen_tex, SCREEN_UV - sun_from * px * 2.4, 0.0).a;
	vec3 col = c.rgb * air.rgb;
	col = mix(col, col * vec3(0.80, 0.77, 0.90), smoothstep(-70.0, 0.0, at.y) * 0.45);
	col += (c.rgb * 0.6 + 0.25) * sun.rgb * (open_sky * 0.75 + open_far * 0.35) * rim;
	col += (c.rgb * 0.7 + 0.2) * spell.rgb * spell.a * (0.35 + behind * 1.2);
	if (rising.a > 0.0) {
		float under = risen + at.y; // at.y is 0 at the feet, and less further up
		float band = smoothstep(-16.0, 4.0, under) * (1.0 - smoothstep(4.0, 95.0, under));
		col += (c.rgb * 0.75 + 0.25) * rising.rgb * rising.a * band;
	}
	col = mix(col, vec3(dot(col, vec3(0.3, 0.6, 0.1))) * vec3(0.95, 0.95, 1.02), grey);
	col = mix(col, vec3(1.0, 0.98, 0.92), flash);
	if (dissolve > 0.0) {
		float n = noise(at * 0.07) * 0.7 + noise(at * 0.21) * 0.3;
		float edge = n - dissolve * 1.15 + 0.08;
		col = mix(vec3(1.0, 0.93, 0.75), col, smoothstep(0.0, 0.22, edge));
		c.a *= smoothstep(-0.05, 0.03, edge);
	}
	COLOR = vec4(col, c.a) * COLOR;
}
