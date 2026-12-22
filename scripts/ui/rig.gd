class_name Rig
extends MeshInstance2D
## A jointed figure painted by tools/paint. Poses are targets: every joint is a spring that chases its
## target, so nothing ever snaps or stops dead, and cloth and hair arrive late.
##
## Units are the painter's own: feet at (0, 0), y down. Poses are written for someone facing right and
## are mirrored for foes, who are drawn facing left.

const SHADER := preload("res://shaders/figure.gdshader")
## How far a pose can reach outside the resting outline. The figure is only drawn inside it.
const REACH := 95.0
const STEP := 1.0 / 60.0

## Seconds are the same for everybody, so figures sharing a scene share the wind.
static var _models := {}

## 1 if drawn facing right, -1 if facing left.
var facing := 1.0
## How fast the whole figure is being carried along, in units a second. Cloth and hair lag behind it.
var drift := Vector2.ZERO
var face := {"eyes": "open", "mouth": "calm", "crow": "perch"}

var _parts: Array = []
var _index := {}
var _order: Array[int] = []
var _pose := {}
var _loop := {}
var _speed := 12.0
var _damp := 0.8
var _state := PackedFloat32Array() # per part: turn, its speed, bend, its speed, x, its speed, y, its speed
var _root := PackedFloat32Array([0, 0, 0, 0, 0, 0]) # turn, its speed, x, its speed, y, its speed
var _loose := PackedFloat32Array() # per swaying part: lag, its speed
var _was: Array[Vector2] = []
var _frames: Array[Transform2D] = []
var _bends := PackedFloat32Array()
var _turns := PackedVector4Array()
var _places := PackedVector4Array()
var _time := 0.0
var _seed := 0.0
var _left_over := 0.0


func setup(id: String, p_facing: float) -> Rig:
	facing = p_facing
	if not _models.has(id):
		_models[id] = _load_model(id)
	var model: Dictionary = _models[id]
	_parts = model["parts"]
	_index = model["index"]
	_order = model["order"]
	mesh = model["mesh"]
	texture = load("res://assets/rigs/%s.png" % id)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("bone", model["bones"])
	material = mat
	_state.resize(_parts.size() * 8)
	_loose.resize(_parts.size() * 2)
	_bends.resize(_parts.size())
	_was.resize(_parts.size())
	_frames.resize(_parts.size())
	_turns.resize(32)
	_places.resize(32)
	_seed = randf() * 20.0
	_time = _seed
	return self


## Reads the parts and builds one mesh for all of them. Shared by every figure of the same kind.
static func _load_model(id: String) -> Dictionary:
	var data: Dictionary = load("res://assets/rigs/%s.json" % id).data
	var parts: Array = []
	var index := {}
	for d in data["parts"]:
		index[d["name"]] = parts.size()
		var pivot := Vector2(d["pivot"][0], d["pivot"][1])
		var tip := Vector2(d["tip"][0], d["tip"][1]) if d.has("tip") else pivot
		parts.append({"name": d["name"], "parent": d["parent"], "pivot": pivot, "bone": tip - pivot,
			"sway": float(d.get("sway", 0.0)), "wind": float(d.get("wind", 1.0)), "face": d.get("face", "")})
	for p in parts:
		p["parent"] = index.get(p["parent"], -1)
	# Parents first, whatever order they are painted in.
	var order: Array[int] = []
	while order.size() < parts.size():
		for i in parts.size():
			if not i in order and (parts[i]["parent"] < 0 or parts[i]["parent"] in order):
				order.append(i)
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var triangles := PackedInt32Array()
	var sheet := Vector2(data["size"][0], data["size"][1])
	var bones := PackedVector4Array()
	bones.resize(32)
	for i in parts.size():
		var p: Dictionary = parts[i]
		var uv: Array = data["parts"][i]["uv"]
		var at := Vector2(data["parts"][i]["at"][0], data["parts"][i]["at"][1])
		var px := Vector2(uv[2], uv[3])
		var bone: Vector2 = p["bone"]
		bones[i] = Vector4(p["pivot"].x, p["pivot"].y, bone.x, bone.y)
		var nx := 1
		var ny := 1
		if bone != Vector2.ZERO:
			var u := bone.normalized().abs()
			nx = 10 if u.x > 0.35 else 3
			ny = 10 if u.y > 0.35 else 3
		var first := points.size()
		for y in ny + 1:
			for x in nx + 1:
				var t := Vector2(float(x) / nx, float(y) / ny)
				points.append(at + px * t / data["scale"])
				uvs.append((Vector2(uv[0], uv[1]) + px * t) / sheet)
				colors.append(Color8(i, 0, 0))
		for y in ny:
			for x in nx:
				var a := first + y * (nx + 1) + x
				triangles.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = triangles
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	m.custom_aabb = m.get_aabb().grow(REACH) # room for limbs that leave the resting outline
	return {"parts": parts, "index": index, "order": order, "mesh": m, "bones": bones}


## Heads for a pose. `speed` is how quickly (about 10 is easy, 35 is a blow), and `damp` how much it
## settles: 1 stops dead on the mark, 0.5 swings past and back.
func pose(target: Dictionary, speed: float, damp: float) -> void:
	# After a full spin a part is back where it began, and needn't unwind.
	for i in _parts.size():
		if absf(_state[i * 8]) > PI and absf(target.get(_parts[i]["name"], Poses.ZERO)[0]) < PI:
			_state[i * 8] -= TAU * signf(_state[i * 8])
	_pose = target
	_speed = speed
	_damp = damp


## Movement laid over the pose for this frame, in the same terms. Set by Actor every frame.
func overlay(extra: Dictionary) -> void:
	_loop = extra


func has_part(part: String) -> bool:
	return _index.has(part)


func advance(delta: float) -> void:
	_left_over = minf(_left_over + delta, 0.1)
	while _left_over >= STEP:
		_left_over -= STEP
		_time += STEP
		_tick()
	_push()


## Skips straight to the pose, for a figure that has only just appeared.
func settle() -> void:
	for i in 90:
		_time += STEP
		_tick()
	_push()


func _spring(s: PackedFloat32Array, at: int, target: float) -> void:
	var v := s[at + 1] + ((target - s[at]) * _speed * _speed - s[at + 1] * 2.0 * _damp * _speed) * STEP
	s[at + 1] = v
	s[at] += v * STEP


func _tick() -> void:
	var r: Array = _pose.get("root", Poses.ZERO)
	var ro: Array = _loop.get("root", Poses.ZERO)
	_spring(_root, 0, r[0])
	_spring(_root, 2, r[1])
	_spring(_root, 4, r[2])
	var base := Transform2D((_root[0] + ro[0]) * facing, Vector2((_root[2] + ro[1]) * facing, _root[4] + ro[2]))
	for i in _order:
		var p: Dictionary = _parts[i]
		var key: String = p["name"]
		var turn := 0.0
		var bend := 0.0
		var shift := Vector2.ZERO
		if _pose.has(key) or _state[i * 8] != 0.0 or _state[i * 8 + 2] != 0.0 or _state[i * 8 + 4] != 0.0 or _state[i * 8 + 6] != 0.0:
			var t: Array = _pose.get(key, Poses.ZERO)
			_spring(_state, i * 8, t[0])
			_spring(_state, i * 8 + 2, t[1])
			_spring(_state, i * 8 + 4, t[2] if t.size() > 2 else 0.0)
			_spring(_state, i * 8 + 6, t[3] if t.size() > 3 else 0.0)
			turn = _state[i * 8]
			bend = _state[i * 8 + 2]
			shift = Vector2(_state[i * 8 + 4], _state[i * 8 + 6])
		if _loop.has(key):
			var o: Array = _loop[key]
			turn += o[0]
			bend += o[1]
			if o.size() > 2:
				shift += Vector2(o[2], o[3])
		turn *= facing
		bend *= facing
		shift.x *= facing

		var parent: int = p["parent"]
		var pivot: Vector2 = p["pivot"]
		var frame := base if parent < 0 else _frames[parent] * _curl(parent, pivot)
		var joint := frame * pivot
		if p["sway"] > 0.0:
			var lag := _trail(i, p, joint, frame.get_rotation() + turn)
			turn += lag * 0.40
			bend += lag * 0.85 + sin(_time * 4.2 + pivot.x * 0.05 - 0.9) * 0.10 * p["sway"] * p["wind"] * Place.gust
		_frames[i] = frame * Transform2D(turn, pivot + shift - pivot.rotated(turn))
		_bends[i] = bend


## How far a loose part is swung out behind by movement and wind.
func _trail(i: int, p: Dictionary, joint: Vector2, angle: float) -> float:
	var speed := (joint - _was[i]) / STEP + drift
	_was[i] = joint
	if speed.length_squared() > 4000000.0: # it has only just been put there
		speed = Vector2.ZERO
	var along: Vector2 = p["bone"].normalized().rotated(angle)
	var across := Vector2(-along.y, along.x)
	# Cloth hangs still until a gust comes, and the same gust reaches everybody.
	var breeze: float = (0.75 + sin(_time * 4.7 + joint.y * 0.02) * 0.35) * 0.17 * p["wind"] * Place.gust
	var want: float = clampf(-speed.dot(across) * 0.0042 * p["sway"], -1.3, 1.3) - breeze * p["sway"] * signf(across.x) * facing
	var k: float = 9.5 - 3.0 * minf(p["sway"], 1.0)
	var v: float = _loose[i * 2 + 1] + ((want - _loose[i * 2]) * k * k - _loose[i * 2 + 1] * 2.0 * 0.38 * k) * STEP
	_loose[i * 2 + 1] = v
	_loose[i * 2] += v * STEP
	return _loose[i * 2]


## Where something fixed to a bent part ends up. The same arc as in figure.gdshader.
func _curl(i: int, at: Vector2) -> Transform2D:
	var bone: Vector2 = _parts[i]["bone"]
	var bend := _bends[i]
	if bone == Vector2.ZERO or absf(bend) < 0.001:
		return Transform2D.IDENTITY
	var length := bone.length()
	var u := bone / length
	var n := Vector2(-u.y, u.x)
	var d: Vector2 = at - _parts[i]["pivot"]
	var s := d.dot(u) / length
	var side := d.dot(n)
	var k := clampf(s, 0.0, 1.0)
	var a := bend * k
	var c := length * Vector2(sin(a) / bend, (1.0 - cos(a)) / bend)
	c += Vector2(cos(a), sin(a)) * (s - k) * length + Vector2(-sin(a), cos(a)) * side
	var to: Vector2 = _parts[i]["pivot"] + u * c.x + n * c.y
	return Transform2D(a, to - at.rotated(a))


func _push() -> void:
	for i in _parts.size():
		var f := _frames[i]
		var on: String = _parts[i]["face"]
		var shown := 1.0
		if on != "":
			var kind := on.get_slice(":", 0)
			shown = 1.0 if face[kind] == on.get_slice(":", 1) else 0.0
		_turns[i] = Vector4(f.x.x, f.x.y, f.y.x, f.y.y)
		_places[i] = Vector4(f.origin.x, f.origin.y, _bends[i], shown)
	material.set_shader_parameter("turn", _turns)
	material.set_shader_parameter("place", _places)
