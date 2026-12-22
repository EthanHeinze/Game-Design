shader_type canvas_item;
// Grass along the front of the picture. Gusts travel through it, and the roots stay put.

uniform float strength = 0.012;

void fragment() {
	float up = 1.0 - UV.y;
	float gust = 0.55 + 0.45 * sin(TIME * 0.55 - UV.x * 5.0);
	float x = UV.x + up * up * strength * (sin(TIME * 1.7 - UV.x * 17.0) * gust + 0.8 * gust + 0.25 * sin(TIME * 4.1 + UV.x * 61.0));
	COLOR = texture(TEXTURE, vec2(x, UV.y));
}
