class_name Actor
extends Control
## A living figure. When idle it holds still, blinks, and now and then does something from Habits. It moves
## through poses when told to.
## Takes up the character's own box in a layout; weapons, hats and lunges draw outside it.
## The drawing and joints come from tools/paint; what the poses look like is in Poses.

const LIGHT := preload("res://shaders/figure_light.gdshader")
const GLOW := preload("res://assets/ui/glow.png")
## A hero is about 150 units tall and a foe about 240.
const HERO_TALL := 150.0
const FOE_TALL := 240.0
## A blow is let land for this long before anybody is held still in it.
const SINK_IN := 0.045

## How each pose is reached: speed, then damping. Windups gather slowly; blows arrive fast and overshoot.
const PACE := {
	"idle": [10.0, 0.62], "windup": [19.0, 0.72], "strike": [38.0, 0.52], "hurt": [34.0, 0.45], "cast": [15.0, 0.55], "down": [8.0, 0.80],
}
const FACES := {
	"idle": ["open", "calm"], "windup": ["open", "grit"], "strike": ["open", "shout"], "hurt": ["hurt", "grit"], "cast": ["open", "shout"], "down": ["shut", "calm"],
}

## The light every new figure stands in. Place sets it when the scenery changes.
static var air := Color.WHITE
static var sun := Color(1.0, 0.95, 0.82)
static var sun_from := Vector2(-0.6, -0.8)

var id := ""
var is_foe := false
var pose := "idle"
var _unit := 1.0 # screen pixels for each of the painter's units
var _group: CanvasGroup
var _rig: Rig
var _light: ShaderMaterial
var _shadow: TextureRect
var _at := Vector2.ZERO # lunge
var _was := Vector2.ZERO
var _lift := 0.0 # how much of the lunge is height off the ground
var _time := 0.0
var _calm := 1.0
var _run := 0.0
var _stride := 0.0
var _blink_at := 0.0
# The habit being acted out: its keys, which one is held, and for how much longer. Empty when still.
var _habit := []
var _key := 0
var _held := 0.0
var _last_habit := -1
var _habit_in := 0.0
## Nobody starts a habit before this, so that the figures on a screen take turns. Counted in seconds.
static var _stage_free := 0.0
var _squash := Vector2.ONE
var _squash_speed := Vector2.ZERO
var _spell: Tween
# In the middle of a jump(): how far down in the knees, how far off the ground, and which way it's going.
var _crouch := 0.0
var _air := 0.0
var _rising := 0.0
var _rest_shape := Vector2.ONE # what the squash springs back to
var _halo: TextureRect
# A blow: how far it has pushed them, how far they lean from it, and how long they are held still in it.
var _knock := 0.0
var _tip := 0.0
var _knocking: Tween
var _hold_in := 0.0
var _hold := 0.0
var _climb: Tween


## `scale_factor` 4 makes a hero about 150 pixels tall and a foe about 190.
func setup(p_id: String, scale_factor: float) -> Actor:
	id = p_id
	is_foe = FoeLibrary.FOES.has(id)
	_unit = scale_factor * (0.2 if is_foe else 0.25)
	custom_minimum_size = Vector2(48, 48) * scale_factor if is_foe else Vector2(32, 36) * scale_factor
	size = custom_minimum_size
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_shadow = TextureRect.new()
	_shadow.texture = GLOW
	_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.size = Vector2(190, 40) * _unit if is_foe else Vector2(112, 26) * _unit
	add_child(_shadow)
	if id == "princess":
		_add_halo()

	_group = CanvasGroup.new()
	_group.fit_margin = 14.0
	_group.clear_margin = 14.0
	_light = ShaderMaterial.new()
	_light.shader = LIGHT
	_group.material = _light
	add_child(_group)
	_rig = Rig.new().setup(id, -1.0 if is_foe else 1.0)
	_group.add_child(_rig)
	stand_in(air, sun, sun_from)

	# Nobody breathes in step.
	_time = randf() * 30.0
	_blink_at = randf_range(0.6, 4.0)
	_wait_a_while(0.4)
	_rig.pose(Poses.of(id, "idle"), PACE["idle"][0], PACE["idle"][1])
	_rig.overlay(Poses.living(id, _time, 1.0, 0.0, 0.0))
	_rig.settle()
	_arrange()
	resized.connect(_arrange)
	return self


## For pictures in books and on cards: plain daylight, whatever is outside.
func indoors() -> Actor:
	stand_in(Color.WHITE, Color(1.0, 0.95, 0.85), Vector2(-0.6, -0.8))
	return self


func stand_in(p_air: Color, p_sun: Color, from: Vector2) -> void:
	_light.set_shader_parameter("air", p_air)
	_light.set_shader_parameter("sun", p_sun)
	_light.set_shader_parameter("sun_from", from)


func _process(delta: float) -> void:
	if _hold > 0.0:
		_hold_in -= delta
		if _hold_in <= 0.0:
			_hold -= delta
			return
	_time += delta
	var moved := (_at - _was) / maxf(delta, 0.001)
	_was = _at
	_rig.drift = _rig.drift.lerp(moved / _unit * Vector2(_group.scale.x / _unit, 1.0), 1.0 - exp(-delta * 18.0))
	var going := absf(moved.x) if pose in ["idle", "windup"] else 0.0
	_run = lerpf(_run, clampf(going / 420.0, 0.0, 1.0), 1.0 - exp(-delta * 16.0))
	_stride += delta * (10.0 + 12.0 * _run) if _run > 0.05 else 0.0
	_calm = lerpf(_calm, 1.0 if pose == "idle" else (0.6 if pose == "down" else 0.3), 1.0 - exp(-delta * 7.0))

	_blink_at -= delta
	if _blink_at < -0.13:
		_blink_at = randf_range(1.6, 5.0) if randf() < 0.8 else 0.12 # now and then, twice
	if pose == "idle":
		_fidget(delta)
	var f: Array = FACES[pose].duplicate()
	if _habit.size() > 0:
		for i in 2:
			f[i] = _habit[_key][3 + i] if _habit[_key].size() > 3 + i else f[i]
	_rig.face["eyes"] = "shut" if f[0] == "open" and _blink_at < 0.0 else f[0]
	_rig.face["mouth"] = f[1]
	var life := Poses.living(id, _time, _calm, _run, _stride)
	if _crouch > 0.01 or _air > 0.01:
		Poses.jumping(id, life, _crouch, _air, _rising)
	_rig.face["crow"] = "fly" if life.has("flying") else "perch"
	_rig.overlay(life)
	_rig.advance(delta)

	# The whole body gives a little, like something with weight, and springs back.
	_squash_speed += ((_rest_shape - _squash) * 420.0 - _squash_speed * 17.0) * minf(delta, 0.033)
	_squash += _squash_speed * minf(delta, 0.033)
	_arrange()


## Waits, then acts out a habit: each key pose is reached quickly and held.
func _fidget(delta: float) -> void:
	if _habit.is_empty():
		_habit_in -= delta
		if _habit_in > 0.0 or _run > 0.05:
			return
		var now := Time.get_ticks_msec() / 1000.0
		if now < _stage_free or Settings.still:
			_habit_in = randf_range(0.2, 1.2)
			return
		var known: Array = Habits.LIST[id]
		var pick := randi() % known.size()
		if pick == _last_habit:
			pick = (pick + 1) % known.size()
		_last_habit = pick
		_habit = Habits.keys(known[pick])
		_key = -1
		_held = 0.0
		var length := 0.0
		for k in _habit:
			length += k[0]
		_stage_free = now + length * 0.7 + 0.4
	_held -= delta
	if _held > 0.0:
		return
	_key += 1
	if _key >= _habit.size():
		_stand()
		return
	var k: Array = _habit[_key]
	_held = k[0]
	_rig.pose(Habits.over(id, k[1]), k[2], 0.72)


## Back to standing still.
func _stand() -> void:
	_habit = []
	_wait_a_while(1.0)
	_rig.pose(Poses.of(id, "idle"), PACE["idle"][0], PACE["idle"][1])


func _wait_a_while(times: float) -> void:
	var span: Array = Habits.RESTLESS.get(id, Habits.WAIT)
	_habit_in = randf_range(span[0], span[1]) * times


func _arrange() -> void:
	var feet := Vector2(size.x / 2, size.y)
	_group.position = feet + _at + Vector2(_knock, 0)
	_group.rotation = _tip
	_group.scale = Vector2(_unit * signf(_group.scale.x), _unit) * _squash
	var high := clampf(_lift / 90.0, 0.0, 1.0) + (0.25 if Poses.FLOATS.has(id) else 0.0)
	if _halo != null:
		_halo.position = feet + _at - Vector2(0, 82 * _unit) - _halo.size / 2
		_shadow.visible = false # nothing that shines has one
	_shadow.pivot_offset = _shadow.size / 2
	_shadow.scale = Vector2.ONE * (1.0 - 0.35 * high)
	_shadow.position = feet + Vector2(_at.x + _knock, _at.y + _lift) - _shadow.size / 2 + Vector2(6, 0) * _unit
	_shadow.modulate = Color(0.16, 0.12, 0.26, 0.62 * (1.0 - 0.55 * high) * _group.self_modulate.a)


## "idle" goes back to standing still.
func set_pose(p: String) -> void:
	if p == "down" and is_foe:
		p = "hurt"
	if p != pose:
		match p:
			"strike": stretch(Vector2(1.10, 0.93))
			"windup": stretch(Vector2(1.05, 0.95))
			"hurt": stretch(Vector2(0.92, 1.06))
			"cast": stretch(Vector2(0.94, 1.07))
			"down": stretch(Vector2(1.08, 0.88))
	pose = p
	_habit = []
	_wait_a_while(1.0)
	_rig.pose(Poses.of(id, p), PACE[p][0], PACE[p][1])
	var from: float = _light.get_shader_parameter("grey") if _light.get_shader_parameter("grey") != null else 0.0
	var grey := 0.55 if p == "down" else 0.0
	if from != grey:
		create_tween().tween_method(func(v: float): _light.set_shader_parameter("grey", v), from, grey, 0.4)


func stretch(to: Vector2) -> void:
	_squash = to
	_squash_speed = Vector2.ZERO


func face_other_way() -> Actor:
	_group.scale.x = -absf(_group.scale.x)
	return self


func tint(c: Color) -> void:
	_group.self_modulate = c


## Where the body is right now, lunges included.
func body_center() -> Vector2:
	return global_position + size * 0.5 + _at


## Where they stand, lunges included.
func feet() -> Vector2:
	return global_position + Vector2(size.x / 2, size.y) + Vector2(_at.x, _at.y + _lift)


## Light from a spell falls on them, then dies away.
func lit_by(c: Color, amount := 0.8, time := 0.45) -> void:
	if _spell != null:
		_spell.kill()
	_spell = create_tween()
	_spell.tween_method(func(a: float): _light.set_shader_parameter("spell", Color(c.r, c.g, c.b, a)), amount, 0.0, time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func lunge() -> Vector2:
	return _at


func set_lunge(v: Vector2, lift := 0.0) -> void:
	_at = v
	_lift = lift


## Moves to `to` (relative to home) along the ground.
func travel(to: Vector2, time: float) -> Tween:
	var from := lunge()
	var tw := create_tween()
	tw.tween_method(func(t: float): set_lunge(from.lerp(to, t)), 0.0, 1.0, time) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tw


## A jump with some spring in it: down in the knees, off the ground in one push, over the top, and a landing
## that is felt. `time` is all of it. The tween ends as the feet touch down.
func jump(to: Vector2, time: float, height: float) -> Tween:
	var from := lunge()
	var down := clampf(time * 0.26, 0.05, 0.12)
	var tw := create_tween()
	_rest_shape = Vector2(1.09, 0.88)
	tw.tween_method(func(t: float): _crouch = t, 0.0, 1.0, down).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		stretch(Vector2(0.90, 1.13))
		_rest_shape = Vector2(0.97, 1.04)
		puff(0.6))
	tw.tween_method(func(t: float):
		# Real falling: fast off the ground, slow at the top, fast into the landing.
		var up := 4.0 * t * (1.0 - t) * height
		_rising = 1.0 - 2.0 * t
		_air = minf(1.0, minf(t, 1.0 - t) * 7.0) * clampf(height / 40.0, 0.35, 1.0)
		_crouch = maxf(0.0, 1.0 - t * 6.0)
		set_lunge(from.lerp(to, t) - Vector2(0, up), up), 0.0, 1.0, maxf(time - down, 0.08))
	tw.tween_callback(func():
		_air = 0.0
		_rest_shape = Vector2.ONE
		stretch(Vector2(1.16, 0.82) if height > 40.0 else Vector2(1.10, 0.90))
		puff(1.0 if height > 40.0 else 0.5)
		create_tween().tween_method(func(t: float): _crouch = t, 0.7, 0.0, 0.16))
	return tw


## Dust from under the feet.
func puff(amount: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = GLOW
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = int(5 + 7 * amount)
	p.lifetime = 0.45
	p.position = Vector2(size.x / 2, size.y - 2) + Vector2(_at.x, _at.y + _lift)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(size.x * 0.22, 2)
	p.direction = Vector2(0, -1)
	p.spread = 82.0
	p.gravity = Vector2(0, -20)
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 95.0 * (0.5 + 0.5 * amount)
	p.damping_min = 120.0
	p.damping_max = 180.0
	p.scale_amount_min = 0.10
	p.scale_amount_max = 0.26 * (0.6 + 0.4 * amount)
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(0.93, 0.86, 0.72, 0.62), Color(0.93, 0.88, 0.78, 0.0)])
	p.color_ramp = fade
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## The princess is a light as much as a girl.
func _add_halo() -> void:
	_halo = TextureRect.new()
	_halo.texture = GLOW
	_halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halo.size = Vector2.ONE * 250 * _unit
	_halo.pivot_offset = _halo.size / 2
	_halo.modulate = Color(1.0, 0.80, 0.42, 0.42)
	_halo.material = CanvasItemMaterial.new()
	_halo.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_child(_halo)


## Takes a hit: a flash, knocked back and off balance, then settles. `held` is how long they are held still
## in it first. Without `lit` there is no flash.
func recoil(strength: float, time := 0.34, held := 0.0, lit := true) -> void:
	hold(held)
	var wait := held + SINK_IN if held > 0.0 else 0.0
	if lit:
		var flash := create_tween()
		flash.tween_method(func(v: float): _light.set_shader_parameter("flash", v), 0.75, 0.30, maxf(wait, 0.02))
		flash.tween_method(func(v: float): _light.set_shader_parameter("flash", v), 0.30, 0.0, 0.14)
	var away := strength if is_foe else -strength
	var from := _knock
	var tipped := _tip
	if _knocking != null:
		_knocking.kill()
	_knocking = create_tween()
	if wait > 0.0:
		_knocking.tween_interval(wait)
	_knocking.tween_method(func(t: float):
		var out := sin(minf(1.0, t * 3.6) * PI / 2)
		var back := 1.0 - smoothstep(0.28, 1.0, t)
		_knock = lerpf(from, away, out) * back
		_tip = lerpf(tipped, 0.0 if Settings.still else away * 0.0032, out) * back, 0.0, 1.0, time)


## Stops them where they are for a moment, just after a blow has landed. That moment is what makes it heavy.
func hold(time: float) -> void:
	if time > 0.0:
		_hold_in = SINK_IN
		_hold = time


## Light comes up out of the ground and climbs them, from their feet to over their head.
func light_climbs(c: Color, amount := 0.9, time := 0.7) -> void:
	if _climb != null:
		_climb.kill()
	var tall := FOE_TALL if is_foe else HERO_TALL
	_climb = create_tween()
	_climb.tween_method(func(t: float):
		_light.set_shader_parameter("risen", -10.0 + (tall + 90.0) * t)
		_light.set_shader_parameter("rising", Color(c, amount * (1.0 - smoothstep(0.6, 1.0, t)))), 0.0, 1.0, time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Leaves a fading copy behind, for fast moves.
func afterimage(layer: Control) -> void:
	var ghost := CanvasGroup.new()
	ghost.fit_margin = _group.fit_margin
	ghost.clear_margin = _group.clear_margin
	ghost.self_modulate = Color(1.0, 0.92, 0.75, 0.42)
	var m := MeshInstance2D.new()
	m.mesh = _rig.mesh
	m.texture = _rig.texture
	m.texture_filter = _rig.texture_filter
	m.material = _rig.material.duplicate()
	ghost.add_child(m)
	layer.add_child(ghost)
	layer.move_child(ghost, 0)
	ghost.global_transform = _group.global_transform
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "self_modulate:a", 0.0, 0.22)
	tw.tween_callback(ghost.queue_free)


func shiver(time: float, amount := 2.0) -> void:
	var at := lunge()
	var tw := create_tween()
	tw.tween_method(func(t: float): set_lunge(at + Vector2(sin(t * 40.0) * amount * sin(t * PI), 0)), 0.0, 1.0, time)
	tw.tween_callback(func(): set_lunge(at))


## The spirit goes up and out, crumbling into light.
func fade_away(time: float) -> Tween:
	set_pose("hurt")
	lit_by(Color(0.85, 0.7, 1.0), 0.9, time)
	var tw := create_tween()
	tw.tween_interval(time * 0.25)
	tw.tween_method(func(v: float):
		_light.set_shader_parameter("dissolve", v)
		_shadow.self_modulate.a = 1.0 - v, 0.0, 1.0, time * 0.75)
	tw.parallel().tween_property(self, "_at", _at - Vector2(0, 40), time * 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	return tw
