class_name Place
extends Control
## The painted world behind everything: a picture whose near parts slide past its far ones, drifting
## clouds, moving light and whatever is in the air. Also decides what light the figures stand in.
## The pictures come from tools/paint/scenes.py.

const FADE := 0.9
const FINE := {
	"title": {"air": Color(1.0, 0.97, 0.95), "sun": Color(1.0, 0.88, 0.74), "from": Vector2(-0.6, -0.8), "beams": 0.12, "shade": 0.12, "motes": "pages"},
	"table": {"air": Color.WHITE, "sun": Color(1.0, 0.86, 0.60), "from": Vector2(-0.8, -0.6), "beams": 0.10, "shade": 0.0, "motes": "dust"},
	"pedlar": {"air": Color(1.0, 0.92, 0.90), "sun": Color(1.0, 0.75, 0.50), "from": Vector2(-0.8, -0.5), "beams": 0.0, "shade": 0.10, "motes": "fireflies"},
	"dawn": {"air": Color(1.0, 0.98, 0.92), "sun": Color(1.0, 0.86, 0.55), "from": Vector2(0.5, -0.7), "beams": 0.20, "shade": 0.10, "motes": "petals"},
	"valley": {"air": Color(1.0, 1.0, 0.98), "sun": Color(1.0, 0.95, 0.78), "from": Vector2(-0.6, -0.8), "beams": 0.16, "shade": 0.20, "motes": "petals"},
	"fields": {"air": Color(1.0, 0.95, 0.87), "sun": Color(1.0, 0.82, 0.48), "from": Vector2(-0.75, -0.66), "beams": 0.24, "shade": 0.17, "motes": "seeds"},
	"archive": {"air": Color(0.86, 0.97, 0.94), "sun": Color(0.80, 1.0, 0.78), "from": Vector2(-0.2, -0.98), "beams": 0.30, "shade": 0.07, "motes": "dust"},
	"crown": {"air": Color(1.0, 0.89, 0.89), "sun": Color(1.0, 0.72, 0.45), "from": Vector2(-0.85, -0.5), "beams": 0.22, "shade": 0.10, "motes": "petals"},
	"rite": {"air": Color(0.78, 0.75, 1.0), "sun": Color(0.80, 0.72, 1.0), "from": Vector2(0.55, -0.84), "beams": 0.14, "shade": 0.14, "motes": "wisps"},
	# The terrace of Rosemere, by how many are awake. The same picture twice, and "wash" makes a morning of it.
	"rosemere_night": {"picture": "rite", "air": Color(0.84, 0.80, 0.98), "sun": Color(0.90, 0.80, 0.90), "from": Vector2(0.55, -0.84), "beams": 0.10, "shade": 0.14, "motes": "fireflies"},
	"rosemere_dusk": {"picture": "crown", "air": Color(1.0, 0.89, 0.89), "sun": Color(1.0, 0.72, 0.45), "from": Vector2(-0.85, -0.5), "beams": 0.18, "shade": 0.10, "motes": "petals"},
	"rosemere_dawn": {"picture": "crown", "air": Color(1.0, 0.98, 0.92), "sun": Color(1.0, 0.90, 0.66), "from": Vector2(0.1, -0.9), "beams": 0.26, "shade": 0.06, "motes": "petals",
		"wash": [Color(0.66, 0.86, 1.0, 0.40), Color(1.0, 0.98, 0.84, 0.30), Color(1.0, 0.98, 0.90, 0.10)]},
	"camp": {"air": Color(0.80, 0.82, 0.98), "sun": Color(1.0, 0.62, 0.30), "from": Vector2(0.3, 0.9), "beams": 0.0, "shade": 0.10, "motes": "fireflies"},
}
const REACH := 15.0 # how far the nearest things may slide
## Fights look further down, so that the ground in the picture reaches the fighters' feet.
const DOWN := 184.0
const PAN := 1.1
const GUST_EVERY := 13.0
const GUST_LASTS := 3.6

static var _me: Place
## The wind, from 0 to 1. Most of the time there is none, and then a gust goes through everything at once.
static var gust := 0.0

var here := ""
var _picture: TextureRect
var _view: Control
var _low := false
var _lean := Vector2.ZERO
var _push := Vector2.ZERO
var _soaking: Tween
var _time := 0.0


func _ready() -> void:
	_me = self
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


## Dissolves to another place, or tips the view up or down in the same one. New figures will stand in
## its light.
func go(to: String, low := false) -> void:
	var down := -DOWN if low else 0.0
	if to == here:
		if low != _low:
			_low = low
			create_tween().tween_property(_picture, "position:y", down, PAN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return
	here = to
	_low = low
	var f: Dictionary = FINE[to]
	Actor.air = f["air"]
	Actor.sun = f["sun"]
	Actor.sun_from = f["from"]
	var old := _view
	_view = Control.new()
	_view.size = Vector2(1280, 720)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	_picture = TextureRect.new()
	var painting: String = f.get("picture", to)
	_picture.texture = load("res://assets/scenes/%s.webp" % painting)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.size = Vector2(1280, 910)
	_picture.position.y = down
	_picture.material = _shaded("picture")
	_picture.material.set_shader_parameter("map", load("res://assets/scenes/%s_map.png" % painting))
	_picture.material.set_shader_parameter("shade", f["shade"])
	_view.add_child(_picture)
	if f.has("wash"):
		_view.add_child(_wash(f["wash"]))
	if f["beams"] > 0.0:
		_add_beams(f)
	_view.add_child(_motes(f["motes"]))
	if old != null:
		_view.modulate.a = 0.0
		var tw := _view.create_tween()
		tw.tween_property(_view, "modulate:a", 1.0, FADE).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(old.queue_free)


func _add_beams(f: Dictionary) -> void:
	var r := ColorRect.new()
	r.size = Vector2(1280, 720)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = _shaded("sunbeams")
	r.material.set_shader_parameter("color", f["sun"])
	r.material.set_shader_parameter("strength", f["beams"])
	r.material.set_shader_parameter("from", Vector2(0.72 if f["from"].x > 0 else (0.5 if f["from"].x > -0.3 else 0.10), -0.25))
	_view.add_child(r)


## A thin coat of paint over the whole view: the sky, the horizon and the ground.
static func _wash(coats: Array) -> TextureRect:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.40, 1.0])
	g.colors = PackedColorArray(coats)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_to = Vector2(0, 1)
	var r := TextureRect.new()
	r.texture = t
	r.size = Vector2(1280, 720)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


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
		"pages":
			p.amount = 9
			p.texture = load("res://assets/ui/page.png")
			p.emission_rect_extents = Vector2(760, 240)
			p.direction = Vector2(1, -0.25)
			p.spread = 20.0
			p.initial_velocity_min = 22.0
			p.initial_velocity_max = 50.0
			p.angular_velocity_min = -40.0
			p.angular_velocity_max = 40.0
			p.angle_max = 360.0
			p.scale_amount_min = 0.22
			p.scale_amount_max = 0.6
			p.tangential_accel_min = -6.0
			p.tangential_accel_max = 6.0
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


## The colour goes out of the scenery, by `amount`. Whoever calls this must call refill() afterwards.
static func drain(amount: float, time: float) -> void:
	if _me == null or _me._picture == null:
		return
	var paint: ShaderMaterial = _me._picture.material
	var from := _me._drained()
	paint.set_shader_parameter("spread", 0.0)
	_me._soak().tween_method(func(v: float): paint.set_shader_parameter("drained", v), from, maxf(from, amount), time)


## The colour comes back, soaking outwards from `at`.
static func refill(at: Vector2, time: float) -> void:
	if _me == null or _me._picture == null or _me._drained() <= 0.0:
		return
	var paint: ShaderMaterial = _me._picture.material
	var tw := _me._soak()
	if Settings.still: # nothing travels; it only fades back
		tw.tween_method(func(v: float): paint.set_shader_parameter("drained", v), _me._drained(), 0.0, time)
		return
	paint.set_shader_parameter("heart", at - _me._picture.global_position)
	tw.tween_method(func(v: float): paint.set_shader_parameter("spread", v), 1.0, 1500.0, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func():
		paint.set_shader_parameter("drained", 0.0)
		paint.set_shader_parameter("spread", 0.0))


func _drained() -> float:
	var d = _picture.material.get_shader_parameter("drained")
	return 0.0 if d == null else d


func _soak() -> Tween:
	if _soaking != null:
		_soaking.kill()
	_soaking = create_tween()
	return _soaking


func _process(delta: float) -> void:
	_time += delta
	var day := fmod(_time, GUST_EVERY)
	gust = 0.0 if Settings.still else smoothstep(0.0, 0.7, day) * (1.0 - smoothstep(1.4, GUST_LASTS, day))
	var want := Vector2.ZERO
	if not Sfx.on_touch() and not Settings.still: # a look round with the pointer
		var m := get_viewport().get_mouse_position() / Vector2(1280, 720) - Vector2(0.5, 0.5)
		want -= m.clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5)) * Vector2(14, 6)
	_push = _push.lerp(Vector2.ZERO, 1.0 - exp(-delta * 7.0))
	_lean = _lean.lerp(want, 1.0 - exp(-delta * 2.0))
	if _picture != null:
		_picture.material.set_shader_parameter("wind", gust)
		var at := (_lean + _push) * 1.5
		_picture.material.set_shader_parameter("lean", at.clamp(Vector2(-REACH, -9), Vector2(REACH, 9)))
