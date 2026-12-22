shader_type canvas_item;
// The last pass over the whole picture: light blooms softly out of bright places, corners fall away a
// touch, and there is a trace of paper under everything. Subtle on purpose, so text stays crisp.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float bloom = 0.16;
uniform float corners = 0.24;
uniform float tooth = 0.018;

void fragment() {
	vec3 c = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	vec3 soft = textureLod(screen_tex, SCREEN_UV, 3.0).rgb * 0.5 + textureLod(screen_tex, SCREEN_UV, 5.0).rgb * 0.5;
	vec3 bright = soft * smoothstep(0.55, 1.0, dot(soft, vec3(0.3, 0.6, 0.1)));
	c = 1.0 - (1.0 - c) * (1.0 - bright * bloom);
	vec2 d = SCREEN_UV - 0.5;
	c *= mix(vec3(1.0), vec3(0.72, 0.68, 0.82), dot(d, d) * corners * 2.0);
	vec2 q = floor(SCREEN_UV * vec2(1280.0, 720.0));
	c += (fract(sin(dot(q, vec2(12.99, 78.23))) * 43758.5) - 0.5) * tooth;
	COLOR = vec4(c, 1.0);
}
