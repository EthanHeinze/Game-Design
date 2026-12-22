class_name Actor
extends Control
## A living sprite: breathes and blinks when idle, and holds a pose when told to.
## Takes up the character's own box in a layout; weapons and lunges draw outside it.
## Pose strips come from tools/gen_art.py, one frame per name in POSES.

const POSES := ["idle", "breathe", "blink", "windup", "strike", "hurt", "cast", "down"]
const HERO_FRAME := Vector2(60, 44)
const FOE_FRAME := Vector2(96, 62)
const HERO_BOX := 32
const FOE_BOX := 48
const BREATH := 0.55
## How far the body stretches as it snaps into a pose. It springs back at once.
const STRETCH := {
	"windup": Vector2(1.06, 0.93), "strike": Vector2(1.10, 0.94), "hurt": Vector2(0.92, 1.05),
	"cast": Vector2(0.94, 1.07), "down": Vector2(1.12, 0.86), "idle": Vector2(1.03, 0.97),
}

var is_foe := false
var pose := "idle"
var _sprite: TextureRect
var _atlas: AtlasTexture
var _frame: Vector2
var _home: Vector2
var _clock := 0.0
var _blink_at := 0.0
var _stretching: Tween


func setup(id: String, scale_factor: int) -> Actor:
	is_foe = not PartyLibrary.MEMBERS.has(id)
	_frame = FOE_FRAME if is_foe else HERO_FRAME
	var box := FOE_BOX if is_foe else HERO_BOX
	custom_minimum_size = Vector2.ONE * box * scale_factor
	size = custom_minimum_size
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_atlas = AtlasTexture.new()
	_atlas.atlas = load("res://assets/sprites/poses/%s.png" % id)
	_sprite = TextureRect.new()
	_sprite.texture = _atlas
	_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sprite.size = _frame * scale_factor
	_home = Vector2(-(_frame.x - box) / 2.0, box - _frame.y) * scale_factor
	_sprite.position = _home
	_sprite.pivot_offset = Vector2(_sprite.size.x / 2, _sprite.size.y) # feet stay planted
	add_child(_sprite)
	# Nobody breathes in step.
	_clock = randf() * BREATH * 2
	_blink_at = randf_range(1.0, 4.0)
	_show("idle")
	return self


func _process(delta: float) -> void:
	if pose != "idle":
		return
	_clock += delta
	_blink_at -= delta
	if _blink_at < -0.12:
		_blink_at = randf_range(1.5, 5.0)
	if _blink_at < 0.0:
		_show("blink")
	else:
		_show("breathe" if fmod(_clock, BREATH * 2) > BREATH else "idle")


## "idle" goes back to breathing.
func set_pose(p: String) -> void:
	# Foes have no cast or down pose.
	if is_foe and p in ["cast", "down"]:
		p = "windup" if p == "cast" else "hurt"
	if p != pose:
		stretch(STRETCH[p])
	pose = p
	_show(p)


func stretch(from: Vector2, time := 0.26) -> void:
	if _stretching != null:
		_stretching.kill()
	_sprite.scale = from
	_stretching = create_tween()
	_stretching.tween_property(_sprite, "scale", Vector2.ONE, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show(p: String) -> void:
	_atlas.region = Rect2(Vector2(POSES.find(p) * _frame.x, 0), _frame)


func face_other_way() -> void:
	_sprite.flip_h = true


func tint(c: Color) -> void:
	_sprite.modulate = c


## Where the sprite is right now, lunges included.
func body_center() -> Vector2:
	return global_position + size * 0.5 + lunge()


func lunge() -> Vector2:
	return _sprite.position - _home


func set_lunge(v: Vector2) -> void:
	_sprite.position = _home + v


## Moves to `to` (relative to home), hopping `arc` pixels high on the way.
func travel(to: Vector2, time: float, arc := 0.0) -> Tween:
	var from := lunge()
	var tw := create_tween()
	tw.tween_method(func(t: float): set_lunge(from.lerp(to, t) - Vector2(0, sin(t * PI) * arc)), 0.0, 1.0, time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT if arc == 0.0 else Tween.EASE_IN_OUT)
	return tw


## Takes a hit: white flash, knocked back, then settles.
func recoil(strength: float, time := 0.22) -> void:
	var at := lunge()
	var away := Vector2(strength if is_foe else -strength, 0)
	_sprite.modulate = Color(2.2, 1.7, 1.7)
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, time)
	var tw := create_tween()
	tw.tween_method(func(t: float): set_lunge(at + away * (1.0 - t) * cos(t * 14.0)), 0.0, 1.0, time)


func shiver(time: float, amount := 2.0) -> void:
	var at := lunge()
	var tw := create_tween()
	tw.tween_method(func(t: float): set_lunge(at + Vector2(sin(t * 40.0) * amount, 0)), 0.0, 1.0, time)
	tw.tween_callback(func(): set_lunge(at))


## Leaves a fading copy behind, for fast movers.
func afterimage(layer: Node) -> void:
	var ghost: TextureRect = _sprite.duplicate()
	ghost.texture = _atlas.duplicate()
	ghost.size = _sprite.size
	layer.add_child(ghost)
	ghost.global_position = _sprite.global_position
	ghost.modulate = Color(1, 0.6, 0.6, 0.45)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.25)
	tw.tween_callback(ghost.queue_free)


## The spirit goes up and out.
func fade_away(time: float) -> Tween:
	set_pose("hurt")
	var tw := create_tween()
	tw.tween_property(_sprite, "modulate", Color(1.2, 0.8, 2.0, 0.9), time * 0.3)
	tw.tween_property(_sprite, "modulate", Color(1.4, 1.0, 2.4, 0.0), time * 0.7)
	tw.parallel().tween_property(_sprite, "position:y", _home.y - 46, time * 0.7).set_ease(Tween.EASE_IN)
	return tw
