shader_type canvas_item;
// Slides a band of clouds past, for ever. The picture repeats sideways.

uniform float speed = 0.0022;

void fragment() {
	COLOR = texture(TEXTURE, vec2(fract(UV.x + TIME * speed), UV.y)); // COLOR already holds the picture in place, so leave it out
}
