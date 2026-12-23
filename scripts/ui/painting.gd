class_name Painting
extends Control
## A painting in a thin wooden frame.

const WOOD := Color(0.47, 0.30, 0.17)
const WOOD_EDGE := Color(0.20, 0.11, 0.08)
const WOOD_SHINE := Color(0.80, 0.58, 0.34)

var texture: Texture2D
var _wood := 5.0


## `path` is under assets/people/. `tall` is without the frame, which adds `wood` on every side.
func setup(path: String, tall: float, wood := 5.0) -> Painting:
	_wood = wood
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	show_picture(path)
	custom_minimum_size = texture.get_size() * (tall / texture.get_height()) + Vector2.ONE * wood * 2
	size = custom_minimum_size
	return self


func show_picture(path: String) -> void:
	texture = load("res://assets/people/%s.webp" % path)
	queue_redraw()


func _draw() -> void:
	var all := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(all.position + Vector2(2, 4), all.size), Color(0.10, 0.05, 0.08, 0.30))
	draw_rect(all, WOOD_EDGE)
	draw_rect(all.grow(-1.2), WOOD)
	draw_rect(all.grow(-2.0), WOOD_SHINE, false, 1.0, true)
	draw_rect(all.grow(1.2 - _wood), WOOD_EDGE)
	draw_texture_rect(texture, all.grow(-_wood), false)
