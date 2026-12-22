class_name Motion
extends RefCounted
## Moves, scales and fades a Control without touching its layout. Containers own their children's
## position and size, so this only changes where the control is *drawn*. Clicks still land on
## its real rectangle, and a re-layout half way through can't make it jump.
## Use the static helpers for menus; Motion.of(control) gives finer control.

const ENTER_TIME := 0.30
const STAGGER := 0.05

var offset := Vector2.ZERO:
	set(v):
		offset = v
		_apply()
## Scale used by entrances and flights.
var zoom := 1.0:
	set(v):
		zoom = v
		_apply()
## Scale used by hover and press. Separate, so pressing something mid-entrance works.
var press := Vector2.ONE:
	set(v):
		press = v
		_apply()
var turn := 0.0:
	set(v):
		turn = v
		_apply()

var _control: Control
var _moving: Tween
var _pressing: Tween


static func of(control: Control) -> Motion:
	if not control.has_meta("motion"):
		var m := Motion.new()
		m._control = control
		# Godot resets the drawn transform when a control moves or redraws.
		control.item_rect_changed.connect(m._apply)
		control.draw.connect(m._apply)
		control.set_meta("motion", m)
	return control.get_meta("motion")


func _apply() -> void:
	var middle := _control.size / 2
	var t := Transform2D(turn, press * zoom, 0.0, Vector2.ZERO)
	t.origin = middle + offset - t.basis_xform(middle)
	RenderingServer.canvas_item_set_transform(_control.get_canvas_item(), _control.get_transform() * t)


## Eases back to rest from wherever it is now.
func settle(time := ENTER_TIME, delay := 0.0, trans := Tween.TRANS_BACK) -> Tween:
	return glide(Vector2.ZERO, 1.0, 0.0, time, delay, trans)


func glide(to: Vector2, to_zoom: float, to_turn: float, time: float, delay := 0.0, trans := Tween.TRANS_CUBIC) -> Tween:
	if _moving != null:
		_moving.kill()
	_moving = _control.create_tween().set_parallel().set_trans(trans).set_ease(Tween.EASE_OUT)
	_moving.tween_property(self, "offset", to, time).set_delay(delay)
	_moving.tween_property(self, "zoom", to_zoom, time).set_delay(delay)
	_moving.tween_property(self, "turn", to_turn, time).set_delay(delay)
	return _moving


func squash(to: Vector2, time: float, trans := Tween.TRANS_CUBIC) -> void:
	if _pressing != null:
		_pressing.kill()
	_pressing = _control.create_tween()
	_pressing.tween_property(self, "press", to, time).set_trans(trans).set_ease(Tween.EASE_OUT)


# ------------------------------------------------------------------ helpers

## Fades and slides a control into its place.
static func enter(control: Control, delay := 0.0, from := Vector2(0, 22), from_zoom := 1.0) -> void:
	var m := of(control)
	m.offset = from
	m.zoom = from_zoom
	m.settle(ENTER_TIME, delay)
	var alpha := control.modulate.a
	control.modulate.a = 0.0
	control.create_tween().tween_property(control, "modulate:a", alpha, ENTER_TIME * 0.6).set_delay(delay)


## Brings in a list of controls one after another. Returns when the next one would start.
static func enter_each(controls: Array, delay := 0.0, from := Vector2(0, 22)) -> float:
	for c in controls:
		if c is Control:
			enter(c, delay, from)
			delay += STAGGER
	return delay


static func fade_out(control: Control, time: float) -> Tween:
	var tw := control.create_tween()
	tw.tween_property(control, "modulate:a", 0.0, time)
	return tw


## A quick bounce to draw the eye to something that changed.
static func pop(control: Control, amount := 1.18) -> void:
	var m := of(control)
	m.press = Vector2.ONE * amount
	m.squash(Vector2.ONE, 0.28, Tween.TRANS_BACK)


## Makes a button answer to the pointer: bounces on hover, sinks when held, springs back.
## It always comes to rest at its true size, because pixel text looks ragged at any other.
static func liven(b: BaseButton, sound: String, grow := 1.05) -> void:
	var m := of(b)
	b.mouse_entered.connect(func():
		if not b.disabled:
			pop(b, grow)
			Sfx.hover())
	b.button_down.connect(func(): m.squash(Vector2(0.96, 0.90), 0.05))
	b.button_up.connect(func(): m.squash(Vector2.ONE, 0.25, Tween.TRANS_BACK))
	b.pressed.connect(func(): Sfx.play(sound))


## Writes a label out from the start, fast enough to stay ahead of the reader.
static func write_out(label: Label, delay := 0.1) -> void:
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	label.visible_ratio = 0.0
	label.create_tween().tween_property(label, "visible_ratio", 1.0, clampf(label.text.length() / 600.0, 0.2, 1.0)).set_delay(delay)
