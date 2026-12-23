class_name RosemerePicture
extends Button
## One person's place on the strings in Rosemere: an empty hook, a dim picture of a bed with a light asleep in it,
## or a bright one of them, awake. It hangs still, and swings only when a gust goes through (Place.gust).

const GLOW := preload("res://assets/ui/glow.png")
const ROPE := 13.0 # from the string to the top of the frame
const WOOD := 4.0
const IRON := Color(0.17, 0.12, 0.15)
const IRON_EDGE := Color(0.74, 0.70, 0.80)
const DIM := Color(0.66, 0.66, 0.82)
const STATES := ["away", "asleep", "awake"]

## 0 is an empty hook, 1 somebody asleep, 2 somebody awake.
var lit := 0.0:
	set(v):
		lit = v
		_shine()

var _tall := 0.0
var _swing := Node2D.new()
var _halo := Sprite2D.new()
var _ring := Panel.new()
var _bed: Painting
var _face: Painting
var _tag: Label
var _time := 0.0


## `tall` is the height of the frame, which is square.
func setup(id: String, short: String, state: String, tall: float, wide: float) -> RosemerePicture:
	_tall = tall
	size = Vector2(wide, tall + ROPE + 22.0)
	for s in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	Motion.liven(self, "card_select", 1.07)
	_swing.position = Vector2(wide / 2, 0)
	add_child(_swing)
	_halo.texture = GLOW
	_halo.position.y = ROPE + tall / 2
	_halo.scale = Vector2.ONE * tall / 46.0
	_swing.add_child(_halo)
	_bed = Painting.new().setup("faces/asleep", tall - WOOD * 2, WOOD)
	_face = Painting.new().setup("faces/" + id, tall - WOOD * 2, WOOD)
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color(1.0, 0.93, 0.66)
	edge.set_corner_radius_all(3)
	_ring.add_theme_stylebox_override("panel", edge)
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.size = Vector2.ONE * (tall + 8)
	_ring.position = Vector2(-tall / 2 - 4, ROPE - 4)
	_ring.modulate.a = 0.0
	_swing.add_child(_ring)
	for p in [_bed, _face]:
		p.position = Vector2(-tall / 2, ROPE)
		_swing.add_child(p)
	_swing.draw.connect(_draw_hook)
	_tag = Kit.painted(short, 16, Kit.SUNNY)
	_tag.position = Vector2(-20, tall + ROPE - 1.0)
	_tag.size = Vector2(wide + 40, 22)
	add_child(_tag)
	_time = randf() * 6.0
	lit = STATES.find(state)
	return self


## Goes to a new state while you watch.
func show_state(state: String) -> void:
	var tw := create_tween()
	tw.tween_property(self, "lit", float(STATES.find(state)), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Motion.pop(self, 1.35)


func choose(on: bool) -> void:
	z_index = 1 if on else 0
	create_tween().tween_property(_ring, "modulate:a", 1.0 if on and lit > 0.0 else 0.0, 0.2)
	Motion.of(self).glide(Vector2.ZERO, 1.16 if on else 1.0, 0.0, 0.2)


func _shine() -> void:
	var there := clampf(lit, 0.0, 1.0)
	var bright := clampf(lit - 1.0, 0.0, 1.0)
	_bed.modulate = Color(DIM, there)
	_face.modulate.a = bright
	_halo.modulate = Color(1.0, 0.80, 0.36, 0.10 * there + 0.40 * bright)
	_tag.modulate.a = bright
	_swing.queue_redraw()


## Two cords to the corners of the frame, or a hook while there is nothing to hang.
func _draw_hook() -> void:
	var there := clampf(lit, 0.0, 1.0)
	if there > 0.0:
		for side in [-1, 1]:
			_swing.draw_line(Vector2.ZERO, Vector2(side * _tall * 0.36, ROPE + 1), Color(IRON, there), 2.4, true)
		_swing.draw_circle(Vector2.ZERO, 3.4, Color(IRON, there), true, -1.0, true)
	if there < 1.0:
		var r := 8.5
		_swing.draw_line(Vector2(0, ROPE), Vector2(0, ROPE + r), Color(IRON_EDGE, 0.75 * (1.0 - there)), 5.0, true)
		_swing.draw_line(Vector2(0, -2), Vector2(0, ROPE + r), Color(IRON, 1.0 - there), 3.0, true)
		_swing.draw_arc(Vector2(-r, ROPE + r), r, 0.0, PI * 1.1, 18, Color(IRON_EDGE, 0.75 * (1.0 - there)), 5.6, true)
		_swing.draw_arc(Vector2(-r, ROPE + r), r, 0.0, PI * 1.1, 18, Color(IRON, 1.0 - there), 3.0, true)


func _process(delta: float) -> void:
	if Place.gust <= 0.0:
		if _swing.rotation != 0.0:
			_swing.rotation = 0.0
		return
	_time += delta
	_swing.rotation = Place.gust * (sin(_time * 3.1) * 0.10 - 0.05)
