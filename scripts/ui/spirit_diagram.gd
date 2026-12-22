class_name SpiritDiagram
extends PanelContainer
## Shows what releasing or binding a spirit does, in pictures: the spirit goes somewhere, and then what you
## get for it. Used in the opening and in How to play.

const WIDE := 474.0
const TALL := 176.0
const CARD_BIG := 0.72
const DAY := 3.6 # seconds for the spirit to make its trip
const GHOST := Color(0.80, 0.95, 1.25, 0.85)

var _binds := false
var _stage: Control
var _spirit: Actor
var _home := Vector2.ZERO
var _card: Control
var _light: Actor
var _time := 0.0
var _landed := false


func setup(binds: bool) -> SpiritDiagram:
	_binds = binds
	add_theme_stylebox_override("panel", Kit.panel_box(Kit.PAPER, 12))
	var v := Kit.vbox(8)
	add_child(v)
	var name_label := Kit.title("Bind" if binds else "Release", 30, true)
	name_label.add_theme_color_override("font_color", Kit.ARCANE if binds else Kit.BLUE)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_label)
	_stage = Control.new()
	_stage.custom_minimum_size = Vector2(WIDE, TALL)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_arrow)
	v.add_child(_stage)

	# Where the spirit ends up: in a card you keep, or in the little light's care.
	if binds:
		_card = CardView.new().setup(CardLibrary.make("echo_scarecrow"))
		_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_card.scale = Vector2.ONE * CARD_BIG
		_card.position = Vector2(WIDE - 136, 0)
		_stage.add_child(_card)
	else:
		_light = Actor.new().setup("princess", 5.6).indoors()
		_light.position = Vector2(WIDE - 180, TALL - _light.size.y - 8)
		_stage.add_child(_light)
	_spirit = Actor.new().setup("scarecrow", 3.0).indoors()
	_home = Vector2(8, TALL - _spirit.size.y - 6)
	_spirit.position = _home
	_spirit.face_other_way()
	_stage.add_child(_spirit)

	var gains := [["cards", "Keep 1 of 3 Echoes. Anybody can play an Echo."], ["flame", "The spell grows stronger, and so does the last fight."]] if binds else \
		[["heart", "Everyone heals %d, and you choose a card for one of your heroes." % RunState.RELEASE_HEAL], ["star", "The little light shines brighter, and the last fight is easier."]]
	for g in gains:
		var row := Kit.hbox(10)
		v.add_child(row)
		row.add_child(Kit.picture("icons/%s" % g[0], 34))
		var words := Kit.prose(g[1], 18, int(WIDE) - 48)
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(words)
	return self


func _process(delta: float) -> void:
	_time += delta
	var k := fmod(_time, DAY) / DAY
	var go := smoothstep(0.22, 0.62, k)
	var back := smoothstep(0.90, 1.0, k)
	var seen := smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(0.50, 0.64, k))
	# Bound, it is drawn along the arrow and into the card. Released, it rises and is gone.
	if _binds:
		_spirit.position = _home + Vector2(236.0 * go, -26.0 * sin(go * PI))
		_spirit.scale = Vector2.ONE * (1.0 - 0.55 * go)
	else:
		_spirit.position = _home + Vector2(150.0 * go, -30.0 * go)
	_spirit.pivot_offset = _spirit.size / 2
	_spirit.tint(Color(GHOST, GHOST.a * seen))
	if k > 0.60 and not _landed:
		_landed = true
		if _binds:
			var tw := _card.create_tween()
			_card.pivot_offset = _card.size / 2
			_card.scale = Vector2.ONE * CARD_BIG * 1.13
			tw.tween_property(_card, "scale", Vector2.ONE * CARD_BIG, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			_light.set_pose("cast")
			_light.lit_by(Color(1.0, 0.85, 0.5), 0.9, 0.9)
	elif back > 0.0 and _landed:
		_landed = false
		if not _binds:
			_light.set_pose("idle")


## One stroke of the brush, with a head on it.
func _draw_arrow() -> void:
	var from := Vector2(168, TALL * 0.60)
	var to := Vector2(WIDE - (166 if _binds else 176), TALL * 0.52)
	var color := Color(Kit.ARCANE if _binds else Kit.BLUE, 0.85)
	var line := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		line.append(from.lerp(to, t) - Vector2(0, 16.0 * sin(t * PI)))
	for i in 16:
		_stage.draw_line(line[i], line[i + 1], color, 3.0 + 4.0 * i / 16.0, true)
	var way := (line[16] - line[14]).normalized()
	var side := way.orthogonal() * 11.0
	_stage.draw_colored_polygon(PackedVector2Array([to + way * 16.0, to + side, to - side]), color)
