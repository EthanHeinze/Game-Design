class_name Framed
extends StyleBox
## A painted frame, sheet of paper or button, stretched to any size. Its corners keep their shape.
## Unlike StyleBoxTexture it is painted larger than it is shown, so it stays sharp on fine screens.
## The pictures come from tools/paint/ui.py.

const SHADOW := 12.0 # room around the picture for its shadow, in the picture's own pixels

var _texture: Texture2D
var _corner := 0.0
var _scale := 0.5


## `corner` is where the corners end, in the picture's pixels. Leave it out for a shape with round ends,
## which is then fitted to the height.
func setup(texture: Texture2D, corner := 0.0) -> Framed:
	_texture = texture
	_corner = corner
	return self


func _fit(rect: Rect2) -> float:
	if _corner == 0.0:
		return rect.size.y / (_texture.get_height() - SHADOW * 2.0)
	return minf(_scale, minf(rect.size.x, rect.size.y) / (_corner * 2.0))


func _draw(canvas: RID, rect: Rect2) -> void:
	var s := _fit(rect)
	var size := _texture.get_size()
	var m := size.y / 2.0 if _corner == 0.0 else _corner + SHADOW
	var to := rect.grow(SHADOW * s)
	var from_x := [0.0, m, size.x - m, size.x]
	var from_y := [0.0, m, size.y - m, size.y]
	var to_x := [to.position.x, to.position.x + m * s, to.end.x - m * s, to.end.x]
	var to_y := [to.position.y, to.position.y + m * s, to.end.y - m * s, to.end.y]
	for y in 3:
		for x in 3:
			var a := Rect2(to_x[x], to_y[y], to_x[x + 1] - to_x[x], to_y[y + 1] - to_y[y])
			var b := Rect2(from_x[x], from_y[y], from_x[x + 1] - from_x[x], from_y[y + 1] - from_y[y])
			if a.size.x > 0.01 and a.size.y > 0.01 and b.size.y > 0.01:
				if b.size.x < 0.01: # a round shape with nothing between its ends
					b = Rect2(b.position.x - 0.5, b.position.y, 1, b.size.y)
				_texture.draw_rect_region(canvas, a, b)


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow(SHADOW * _fit(rect))
