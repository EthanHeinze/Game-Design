class_name Brushwork
extends Control
## Paint that flies when something lands. A blow flicks strokes off the brush, a shield is one heavy sweep of
## it, a heal opens marigolds at somebody's feet, and waking somebody opens them all over the field.
## One of these draws everything for a fight. The marks come from tools/paint/brush.py.
## Positions are global. Under reduced motion nothing flies or bounces: marks appear where they are, and fade.

const SHEET := preload("res://assets/fx/brush.webp")
const CELL := 128.0
## Where each mark is on the sheet, counted in cells like the lines of a page.
const CELLS := {"streak": [0, 1, 2, 3], "drop": [4, 5], "splat": [6, 7], "marigold": [8, 9], "daisy": [10], "leaf": [11],
	"petal": [12, 13], "tuft": [14], "flake": [15]}
const ARC := Rect2(0, 512, 256, 256)
const RING := Rect2(256, 512, 256, 256)
const GRAVITY := 900.0
const STEM := Color(0.30, 0.50, 0.20)
const STEM_EDGE := Color(0.16, 0.29, 0.13)

## One mark. What it does depends on `kind`:
## "fly" falls and may leave a splat, "stroke" shoots out from its root, "drift" floats up like a petal,
## "flower" grows from the ground, "arc" and "ring" are the big sweeps.
class Mark:
	var kind := "fly"
	var piece := Rect2()
	var at := Vector2.ZERO
	var speed := Vector2.ZERO
	var turn := 0.0
	var spin := 0.0
	var size := 1.0
	var color := Color.WHITE
	var age := 0.0 # below zero, it hasn't started
	var life := 0.5
	var ground := INF # where it lands
	var tall := 0.0 # flowers: how high the head stands
	var lean := 0.0
	var mirrored := false

var _marks: Array[Mark] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


static func cell(what: String) -> Rect2:
	var n: int = CELLS[what].pick_random()
	return Rect2(Vector2(n % 4, floori(n / 4.0)) * CELL, Vector2.ONE * CELL)


func _add(kind: String, piece: Rect2, at: Vector2, life: float, delay := 0.0) -> Mark:
	var m := Mark.new()
	m.kind = kind
	m.piece = piece
	m.at = at
	m.life = life
	m.age = -delay
	_marks.append(m)
	set_process(true)
	return m


# ------------------------------------------------------------------ what can be painted

## Paint knocked off by a blow going `way`. `weight` is 0 to 1. `leak` is what the one who was hit is full of.
func hit(at: Vector2, way: float, weight: float, paint: Color, leak: Color, ground: float) -> void:
	var many := 3 + roundi(6 * weight)
	for i in many:
		# A fan, longest in the middle.
		var t := (i + 0.5) / many * 2.0 - 1.0
		var m := _add("stroke", cell("streak"), at, randf_range(0.26, 0.36) + 0.14 * weight, randf() * 0.02)
		m.turn = Vector2(way, -0.18).angle() + (t * 1.05 + randf_range(-0.12, 0.12)) * way
		m.size = (0.62 + 0.95 * weight) * (1.0 - 0.45 * absf(t)) * randf_range(0.85, 1.15)
		m.color = paint if i % 3 else paint.lerp(Color(1.0, 0.98, 0.90), 0.65)
	if Settings.still:
		return
	for i in 3 + roundi(9 * weight):
		var m := _add("fly", cell("drop"), at + Vector2(randf_range(-14, 14), randf_range(-24, 24)), 1.6)
		m.speed = Vector2(way * randf_range(40, 330) * (0.6 + 0.6 * weight), randf_range(-330, -40) * (0.7 + 0.5 * weight))
		m.size = randf_range(0.09, 0.19) * (1.0 + 0.5 * weight)
		m.color = leak if i % 3 else paint
		m.ground = ground + randf_range(-4, 12)


## A shield in the way of a blow coming from `side` (1 is the right). Broken, it goes to pieces.
func guard(at: Vector2, side: float, broken: bool, weight: float) -> void:
	var sky := Color(0.62, 0.85, 1.0)
	var arc := _add("arc", ARC, at, 0.26 if broken else 0.50)
	arc.mirrored = side < 0
	arc.size = 0.78 + 0.20 * weight
	arc.color = sky
	arc.speed = Vector2(-side * (90 if broken else 26), 0)
	if not broken:
		var ring := _add("ring", RING, at + Vector2(side * 34, 0), 0.34)
		ring.size = 0.55
		ring.color = Color(0.86, 0.96, 1.0)
		ring.lean = 0.42 # seen from the side
		ring.turn = 0.0
	if Settings.still:
		return
	for i in (9 + roundi(7 * weight)) if broken else 5:
		var m := _add("fly", cell("flake" if broken else "streak"), at + Vector2(side * 40, randf_range(-60, 60)), 1.3)
		# Off a shield that holds, sparks go back where they came from. Through a broken one, everything goes inwards.
		m.speed = Vector2((-side if broken else side) * randf_range(60, 300), randf_range(-280, 20))
		m.size = randf_range(0.12, 0.30) if broken else randf_range(0.16, 0.26)
		m.spin = randf_range(-12, 12) if broken else 0.0
		m.color = sky if i % 2 else Color(0.92, 0.98, 1.0)
		m.life = 1.3 if broken else 0.4
		m.ground = at.y + 90 if broken else INF


## One slow sweep, for somebody putting up a shield.
func raise_guard(at: Vector2, side: float) -> void:
	var arc := _add("arc", ARC, at, 0.55)
	arc.mirrored = side < 0
	arc.size = 0.80
	arc.color = Color(0.62, 0.85, 1.0, 0.9)


## Flowers open around `feet`, more of them the more was healed, and let their petals go.
func bloom(feet: Vector2, wide: float, amount: float, stay := 0.75, delay := 0.0) -> void:
	var many := clampi(3 + roundi(amount * 6), 3, 9)
	for i in many:
		var t := (i + 0.5) / many * 2.0 - 1.0
		var spot := feet + Vector2(t * wide + randf_range(-6, 6), randf_range(-3, 7))
		# From the middle outwards.
		_flower(spot, t, 0.4 + 0.6 * amount, stay + randf() * 0.25, delay + absf(t) * 0.16 + randf() * 0.05)


func _flower(root: Vector2, out: float, vigour: float, stay: float, delay: float) -> void:
	var grass := _add("flower", cell("tuft"), root + Vector2(randf_range(-9, 9), 1), stay, delay)
	grass.size = randf_range(0.20, 0.30)
	grass.color = Actor.air
	var m := _add("flower", cell("marigold" if randf() < 0.72 else "daisy"), root, stay, delay + 0.03)
	m.tall = randf_range(14, 34) * (0.7 + 0.5 * vigour)
	m.size = randf_range(0.17, 0.25) * (0.8 + 0.4 * vigour)
	m.lean = out * randf_range(5, 14)
	m.turn = randf_range(-0.3, 0.3)
	m.color = Actor.air # they grow in the same light as everybody
	if Settings.still:
		return
	for i in 2:
		petal(root + Vector2(m.lean, -m.tall), delay + stay * randf_range(0.55, 0.9))


## One petal, let go to float up and away.
func petal(at: Vector2, delay := 0.0) -> void:
	if Settings.still:
		return
	var p := _add("drift", cell("petal"), at + Vector2(randf_range(-8, 8), randf_range(-6, 6)), randf_range(0.9, 1.5), delay)
	p.speed = Vector2(randf_range(-26, 34), randf_range(-95, -45))
	p.size = randf_range(0.09, 0.16)
	p.color = Actor.air
	p.turn = randf() * TAU
	p.spin = randf_range(-3.5, 3.5)


## A ring of paint that opens out and is gone.
func ripple(at: Vector2, color: Color, size_to: float, life := 0.5) -> void:
	var m := _add("ring", RING, at, life)
	m.size = size_to
	m.color = color
	m.lean = 1.0
	m.turn = randf() * TAU


# ------------------------------------------------------------------ moving and drawing

func _process(delta: float) -> void:
	delta *= Settings.SPEEDS[Settings.speed]
	for m in _marks:
		m.age += delta
		if m.age < 0.0:
			continue
		match m.kind:
			"fly":
				m.speed.y += GRAVITY * delta
				m.at += m.speed * delta
				m.turn = m.turn + m.spin * delta if m.spin != 0.0 else m.speed.angle()
				if m.at.y >= m.ground:
					_land(m)
			"drift":
				m.speed = m.speed.lerp(Vector2(20, -22), 1.0 - exp(-delta * 1.6))
				m.at += m.speed * delta
				m.turn += m.spin * delta
			"arc":
				if not Settings.still:
					m.at += m.speed * delta * maxf(0.0, 1.0 - m.age / m.life)
	_marks = _marks.filter(func(m): return m.age < m.life)
	if _marks.is_empty():
		set_process(false)
	queue_redraw()


## A drop spreads where it falls. A chip just lies there.
func _land(m: Mark) -> void:
	m.at.y = m.ground
	m.kind = "lie"
	m.age = 0.0
	m.life = 0.55
	if m.spin == 0.0:
		m.piece = cell("splat")
		m.size *= 1.5
		m.turn = 0.0


func _draw() -> void:
	for m in _marks:
		if m.age < 0.0:
			continue
		var t := m.age / m.life
		match m.kind:
			"stroke":
				# Out in a snap, then its tail catches up with its tip.
				var out := 1.0 if Settings.still else 1.0 - pow(1.0 - minf(t * 2.2, 1.0), 3)
				var gone := smoothstep(0.35, 1.0, t)
				var way := Vector2.from_angle(m.turn)
				var root := m.at + way * CELL * m.size * (0.18 + (0.0 if Settings.still else 0.75 * gone))
				var shape := Vector2(m.size * out * (1.0 - 0.6 * gone), m.size * (1.0 - 0.75 * gone) * (0.7 + 0.3 * out))
				_stamp(m, root, m.turn, shape, 1.0 - smoothstep(0.75, 1.0, t), Vector2(-8, -64))
			"fly": _stamp(m, m.at, m.turn, Vector2.ONE * m.size, 1.0 - smoothstep(0.7, 1.0, t))
			"lie":
				var flat := 1.0 - pow(1.0 - minf(t * 6.0, 1.0), 2)
				_stamp(m, m.at, m.turn if m.spin != 0.0 else 0.0, Vector2(m.size * (0.7 + 0.5 * flat), m.size * (0.8 - 0.4 * flat)), 0.9 * (1.0 - smoothstep(0.4, 1.0, t)))
			"drift": _stamp(m, m.at, m.turn, Vector2(m.size, m.size * (0.45 + 0.55 * absf(cos(m.age * 4.0)))), smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.6, 1.0, t)))
			"arc": _draw_arc(m, t)
			"ring":
				var open := 0.8 if Settings.still else 0.35 + 0.65 * (1.0 - pow(1.0 - t, 3))
				_stamp(m, m.at, m.turn, Vector2(m.size * open * m.lean, m.size * open), 0.9 * (1.0 - smoothstep(0.25, 1.0, t)), Vector2(-128, -128))
			"flower": _draw_flower(m, t)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## The sweep is painted from the top down, and then thins out.
func _draw_arc(m: Mark, t: float) -> void:
	var done := 1.0 if Settings.still else clampf(t * 5.0, 0.0, 1.0)
	var piece := Rect2(m.piece.position, Vector2(m.piece.size.x, m.piece.size.y * done))
	var thump := 1.0 if Settings.still else 1.0 + 0.14 * (1.0 - smoothstep(0.0, 0.35, t))
	draw_set_transform(m.at, 0.0, Vector2(-m.size if m.mirrored else m.size, m.size * thump) * 0.72)
	# The middle of its back is at 200, 128 on the sheet.
	draw_texture_rect_region(SHEET, Rect2(Vector2(-140, -128), piece.size), piece, Color(m.color, m.color.a * (1.0 - smoothstep(0.45, 1.0, t))))


## Up with a spring, held, and then folded away.
func _draw_flower(m: Mark, t: float) -> void:
	var up := 1.0
	var seen := 1.0
	if Settings.still:
		seen = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.75, 1.0, t))
	else:
		var s := m.age / 0.34
		up = 1.0 - exp(-4.2 * s) * cos(5.2 * s)
		up *= 1.0 - smoothstep(m.life - 0.22, m.life, m.age)
	if m.tall == 0.0: # grass, standing on the bottom of its cell
		_stamp(m, m.at, 0.0, Vector2(m.size, m.size * up), seen, Vector2(-64, -124))
		return
	var head := m.at + Vector2(m.lean, -m.tall) * up
	var bend := m.at + Vector2(m.lean * 0.15, -m.tall * 0.55) * up
	var line := PackedVector2Array()
	for i in 7:
		var k := i / 6.0
		line.append(m.at.lerp(bend, k).lerp(bend.lerp(head, k), k))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if up > 0.05:
		draw_polyline(line, Color(STEM_EDGE, seen), 4.6, true)
		draw_polyline(line, Color(STEM, seen), 2.6, true)
	_stamp(m, head, m.turn, Vector2.ONE * m.size * up, seen)


func _stamp(m: Mark, at: Vector2, turn: float, shape: Vector2, seen: float, from := Vector2(-64, -64)) -> void:
	if seen <= 0.0 or absf(shape.x) < 0.001 or absf(shape.y) < 0.001:
		return
	draw_set_transform(at, turn, shape)
	draw_texture_rect_region(SHEET, Rect2(from, m.piece.size), m.piece, Color(m.color, m.color.a * seen))
