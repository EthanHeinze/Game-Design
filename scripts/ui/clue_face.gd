class_name ClueFace
extends Control
## A hero's face in a small round frame of their own colour, to say who noticed something.

## Where each face is, in one of their own card paintings: the card, then left, top and width in its pixels.
const FACES := {
	"warden": ["shield_wall", 166, 10, 124],
	"striker": ["twin_cut", 136, 12, 126],
	"mender": ["insight", 112, 14, 140],
	"hexer": ["wither", 84, 24, 128],
	"runesmith": ["overcharge", 122, 4, 120],
	"bard": ["small_names", 108, 14, 124],
	"duelist": ["quick_words", 112, 14, 126],
	"keeper": ["feed", 72, 4, 128],
	"sexton": ["headstone", 136, 4, 106],
}
const POINTS := 32

var _id := ""
var _picture: Texture2D # kept, or it would be gone before it is drawn


func setup(id: String, across: float) -> ClueFace:
	_id = id
	if FACES.has(id):
		_picture = load("res://assets/cards/%s.webp" % FACES[id][0])
	custom_minimum_size = Vector2.ONE * across
	size = custom_minimum_size
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return self


## "Robin saw".
static func saw(id: String) -> String:
	return "%s saw" % PartyLibrary.MEMBERS[id]["person"]


func _draw() -> void:
	if _picture == null:
		return
	var face: Array = FACES[_id]
	var middle := size / 2
	var radius := size.x / 2 - 1.0
	var ring := PackedVector2Array()
	var on_picture := PackedVector2Array()
	for i in POINTS:
		var way := Vector2.from_angle(TAU * i / POINTS)
		ring.append(middle + way * radius)
		on_picture.append((Vector2(face[1], face[2]) + (way + Vector2.ONE) / 2 * face[3]) / _picture.get_size())
	draw_colored_polygon(ring, Color.WHITE, on_picture, _picture)
	draw_arc(middle, radius, 0.0, TAU, POINTS + 1, Kit.INK, 4.0, true)
	draw_arc(middle, radius, 0.0, TAU, POINTS + 1, PartyLibrary.MEMBERS[_id]["color"], 2.0, true)
