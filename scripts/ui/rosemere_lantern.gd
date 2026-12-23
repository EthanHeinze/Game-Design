class_name RosemereLantern
extends Button
## One person's place on the strings in Rosemere: an empty hook, a dim lantern or a bright one.
## It hangs still, and swings only when a gust goes through (Place.gust).

const ART := preload("res://assets/items/grave_lantern.png")
const GLOW := preload("res://assets/ui/glow.png")
const ROPE := 7.0 # from the string to the top of the lantern
const IRON := Color(0.17, 0.12, 0.15)
const IRON_EDGE := Color(0.74, 0.70, 0.80)
const DIM := Color(0.56, 0.55, 0.70)

## 0 is an empty hook, 1 a lantern with a sleeper's light, 2 one that is awake.
var lit := 0.0:
	set(v):
		lit = v
		_shine()

var _tall := 0.0
var _swing := Node2D.new()
var _lantern := Sprite2D.new()
var _halo := Sprite2D.new()
var _flame := Sprite2D.new()
var _ring := Sprite2D.new()
var _tag: Label
var _time := 0.0


func setup(short: String, state: String, tall: float, wide: float) -> RosemereLantern:
	_tall = tall
	size = Vector2(wide, tall + ROPE + 22.0)
	for s in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	Motion.liven(self, "card_select", 1.07)
	_swing.position = Vector2(wide / 2, 0)
	add_child(_swing)
	var big := tall / 256.0
	for s in [_ring, _halo, _lantern, _flame]:
		s.position.y = ROPE + tall / 2
		_swing.add_child(s)
	_lantern.texture = ART
	_lantern.scale = Vector2.ONE * big
	_lantern.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for s in [_ring, _halo, _flame]:
		s.texture = GLOW
		s.position.y += tall * 0.16
	_halo.scale = Vector2.ONE * tall / 52.0
	_ring.scale = Vector2.ONE * tall / 58.0
	_ring.modulate = Color(1.0, 0.98, 0.9, 0.0)
	_flame.scale = Vector2.ONE * tall / 92.0
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flame.material = add
	_swing.draw.connect(_draw_hook)
	_tag = Kit.painted(short, 16, Kit.SUNNY)
	_tag.position = Vector2(-20, tall + ROPE - 2.0)
	_tag.size = Vector2(wide + 40, 22)
	add_child(_tag)
	_time = randf() * 6.0
	lit = ["away", "asleep", "awake"].find(state)
	return self


## Goes to a new state while you watch.
func show_state(state: String) -> void:
	var tw := create_tween()
	tw.tween_property(self, "lit", float(["away", "asleep", "awake"].find(state)), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Motion.pop(self, 1.35)


func choose(on: bool) -> void:
	create_tween().tween_property(_ring, "modulate:a", 0.85 if on else 0.0, 0.2)
	Motion.of(self).glide(Vector2.ZERO, 1.16 if on else 1.0, 0.0, 0.2)


func _shine() -> void:
	var there := clampf(lit, 0.0, 1.0)
	var bright := clampf(lit - 1.0, 0.0, 1.0)
	_lantern.modulate = Color(DIM.lerp(Color(1.12, 1.08, 1.0), bright), there)
	_halo.modulate = Color(1.0, 0.80, 0.36, 0.13 * there + 0.50 * bright)
	_flame.modulate = Color(1.0, 0.70, 0.30, 0.24 * there + 0.48 * bright)
	_tag.modulate.a = bright
	_swing.queue_redraw()


## The hook is there first. A lantern's ring goes over it.
func _draw_hook() -> void:
	var foot := ROPE + _tall * 0.06
	_swing.draw_line(Vector2(0, -2), Vector2(0, foot), IRON, 3.0, true)
	var gone := 1.0 - clampf(lit, 0.0, 1.0)
	if gone > 0.0:
		var r := _tall * 0.095
		_swing.draw_line(Vector2(0, foot), Vector2(0, foot + r), Color(IRON_EDGE, 0.75 * gone), 5.0, true)
		_swing.draw_line(Vector2(0, -2), Vector2(0, foot + r), IRON, 3.0, true)
		_swing.draw_arc(Vector2(-r, foot + r), r, 0.0, PI * 1.1, 18, Color(IRON_EDGE, 0.75 * gone), 5.6, true)
		_swing.draw_arc(Vector2(-r, foot + r), r, 0.0, PI * 1.1, 18, Color(IRON, gone), 3.0, true)


func _process(delta: float) -> void:
	if Place.gust <= 0.0:
		if _swing.rotation != 0.0:
			_swing.rotation = 0.0
		return
	_time += delta
	_swing.rotation = Place.gust * (sin(_time * 3.1) * 0.10 - 0.05)
