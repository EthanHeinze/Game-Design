class_name Place
extends Control
## The painted world behind everything: layers that slide past each other, drifting clouds, moving
## light and whatever is in the air. Also decides what light the figures stand in.
## The pictures come from tools/paint/scenes.py.

const FADE := 0.9
const FINE := {
	"valley": {"air": Color(1.0, 1.0, 0.98), "sun": Color(1.0, 0.95, 0.78), "from": Vector2(-0.6, -0.8), "beams": 0.16, "shade": 0.20, "motes": "petals"},
	"fields": {"air": Color(1.0, 0.95, 0.87), "sun": Color(1.0, 0.82, 0.48), "from": Vector2(-0.75, -0.66), "beams": 0.24, "shade": 0.17, "motes": "seeds"},
	"archive": {"air": Color(0.86, 0.97, 0.94), "sun": Color(0.80, 1.0, 0.78), "from": Vector2(-0.2, -0.98), "beams": 0.30, "shade": 0.07, "motes": "dust", "ripple": 1.0},
	"crown": {"air": Color(1.0, 0.89, 0.89), "sun": Color(1.0, 0.72, 0.45), "from": Vector2(-0.85, -0.5), "beams": 0.22, "shade": 0.10, "motes": "petals"},
	"rite": {"air": Color(0.78, 0.75, 1.0), "sun": Color(0.80, 0.72, 1.0), "from": Vector2(0.55, -0.84), "beams": 0.14, "shade": 0.14, "motes": "wisps"},
	"camp": {"air": Color(0.80, 0.82, 0.98), "sun": Color(1.0, 0.62, 0.30), "from": Vector2(0.3, 0.9), "beams": 0.0, "shade": 0.10, "motes": "fireflies"},
}
## How far each layer slides, back to front.
const DEPTH := {"sky": 0.0, "cloud": 0.15, "far": 0.35, "near": 0.8, "front": 2.0}
const OVER := 14.0 # spare picture past each edge, so sliding never shows a gap

static var _me: Place

var here := ""
var _layers: Array[Control] = []
var _view: Control
var _lean := Vector2.ZERO
var _push := Vector2.ZERO
var _time := 0.0


func _ready() -> void:
	_me = self
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


## Dissolves to another place. New figures will stand in its light.
func go(to: String) -> void:
	if to == here:
		return
	here = to
	var f: Dictionary = FINE[to]
	Actor.air = f["air"]
	Actor.sun = f["sun"]
	Actor.sun_from = f["from"]
	var old := _view
	_view = Control.new()
	_view.size = Vector2(1280, 720)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	_layers.clear()
	for key in DEPTH:
		var path := "res://assets/scenes/%s_%s.webp" % [to, key]
		if ResourceLoader.exists(path):
			_add_layer(key, load(path), f)
		if key == "near" and f["beams"] > 0.0:
			_add_beams(f)
	_view.add_child(_motes(f["motes"]))
	if old != null:
		_view.modulate.a = 0.0
		var tw := _view.create_tween()
		tw.tween_property(_view, "modulate:a", 1.0, FADE).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(old.queue_free)


func _add_layer(key: String, tex: Texture2D, f: Dictionary) -> void:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w := 1280.0 + OVER * 2 * maxf(1.0, DEPTH[key])
	match key:
		"cloud":
			t.size = Vector2(1920, 720)
			t.material = _shaded("clouds")
			t.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		"front":
			t.size = Vector2(w + 24, 150)
			t.material = _shaded("wind")
		_:
			t.size = Vector2(w, w * 720.0 / 1280.0)
			if key == "near":
				t.material = _shaded("land")
				t.material.set_shader_parameter("shade", f["shade"])
				t.material.set_shader_parameter("ripple", f.get("ripple", 0.0))
	t.set_meta("depth", DEPTH[key])
	t.set_meta("home", Vector2(1280 - t.size.x, 720 - t.size.y) / 2 if key != "front" else Vector2((1280 - t.size.x) / 2, 590))
	if key == "cloud":
		t.set_meta("home", Vector2(-20, 0))
	t.position = t.get_meta("home")
	_view.add_child(t)
	_layers.append(t)


func _add_beams(f: Dictionary) -> void:
	var r := ColorRect.new()
	r.size = Vector2(1280, 720)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = _shaded("sunbeams")
	r.material.set_shader_parameter("color", f["sun"])
	r.material.set_shader_parameter("strength", f["beams"])
	r.material.set_shader_parameter("from", Vector2(0.72 if f["from"].x > 0 else (0.5 if f["from"].x > -0.3 else 0.10), -0.25))
	_view.add_child(r)


static func _shaded(shader: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	return m


## Whatever is floating about: seeds, petals, dust, fireflies.
static func _motes(kind: String) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = Vector2(640, 330)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(700, 300)
	p.gravity = Vector2.ZERO
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.randomness = 0.6
	p.texture = load("res://assets/ui/glow.png")
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.75, 1.0])
	var c := Color.WHITE
	match kind:
		"petals", "seeds":
			p.amount = 16 if kind == "petals" else 22
			p.texture = load("res://assets/ui/petal.png")
			p.direction = Vector2(1, 0.35)
			p.spread = 14.0
			p.initial_velocity_min = 26.0
			p.initial_velocity_max = 62.0
			p.angular_velocity_min = -90.0
			p.angular_velocity_max = 120.0
			p.angle_max = 360.0
			p.scale_amount_min = 0.25
			p.scale_amount_max = 0.62
			p.tangential_accel_min = -7.0
			p.tangential_accel_max = 9.0
			c = Color(1.0, 0.86, 0.86) if kind == "petals" else Color(1.0, 0.90, 0.58)
		"dust":
			p.amount = 34
			p.direction = Vector2(0.4, -1)
			p.spread = 60.0
			p.initial_velocity_min = 3.0
			p.initial_velocity_max = 13.0
			p.scale_amount_min = 0.03
			p.scale_amount_max = 0.09
			c = Color(1.0, 1.0, 0.82, 0.85)
		"wisps", "fireflies":
			p.amount = 26
			p.position.y = 420
			p.emission_rect_extents = Vector2(660, 220)
			p.direction = Vector2(0, -1)
			p.spread = 90.0
			p.lifetime = 6.0
			p.initial_velocity_min = 6.0
			p.initial_velocity_max = 24.0
			p.tangential_accel_min = -10.0
			p.tangential_accel_max = 10.0
			p.scale_amount_min = 0.07
			p.scale_amount_max = 0.17
			c = Color(0.86, 0.66, 1.0) if kind == "wisps" else Color(1.0, 0.92, 0.50)
	var none := Color(c, 0.0)
	fade.colors = PackedColorArray([none, c, c, none])
	p.color_ramp = fade
	return p


## The view gives when something heavy lands.
static func jolt(v: Vector2) -> void:
	if _me != null:
		_me._push += v


func _process(delta: float) -> void:
	_time += delta
	var want := Vector2(sin(_time * 0.11), sin(_time * 0.17) * 0.3) * 4.0
	if not Sfx.on_touch(): # a look round with the pointer
		var m := get_viewport().get_mouse_position() / Vector2(1280, 720) - Vector2(0.5, 0.5)
		want -= m.clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5)) * Vector2(14, 6)
	_push = _push.lerp(Vector2.ZERO, 1.0 - exp(-delta * 7.0))
	_lean = _lean.lerp(want, 1.0 - exp(-delta * 2.0))
	for l in _layers:
		var d: float = l.get_meta("depth")
		var at: Vector2 = (_lean + _push) * d
		var room := OVER * maxf(1.0, d)
		l.position = l.get_meta("home") + at.clamp(Vector2(-room, -6), Vector2(room, 6))
