class_name RosemereGate
extends MarginContainer
## The gate of Rosemere, before a campaign. Up to five neighbours each offer a gift, and there may be an Echo
## to be had for a price. The player takes up to two of them.

## What was taken: gift ids, in the order they were picked, and ECHO for the Echo.
signal set_out(taken: Array)

const MOST := 2
const ECHO := "echo"

var _taken: Array = []
var _cards := {}
var _view: CardView
var _echo := ""
var _go: Button


## `neighbours` is from Kingdom.at_the_gate(), and `echo` from Kingdom.echo_offer().
func setup(neighbours: Array, echo: String) -> RosemereGate:
	_echo = echo
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		add_theme_constant_override("margin_" + side, 20)
	var v := Kit.vbox(8, true)
	add_child(v)
	v.add_child(Kit.title(Story.GATE_TITLE, 42))
	v.get_child(-1).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(Kit.painted([Story.GATE_ECHO_ONLY, Story.GATE_ONE, Story.GATE_TEXT][mini(neighbours.size(), 2)], 20))
	var row := Kit.hbox(30, true)
	v.add_child(row)
	if not neighbours.is_empty():
		var gifts := Kit.vbox(12, true)
		row.add_child(gifts)
		# Three to a row, except that four look better as two and two.
		var wide := 2 if neighbours.size() == 4 else 3
		for i in range(0, neighbours.size(), wide):
			var line := Kit.hbox(12, true)
			gifts.add_child(line)
			for n in neighbours.slice(i, i + wide):
				line.add_child(_gift(n["person"]))
	if echo != "":
		row.add_child(_bargain(Story.GATE_ECHO_ALONE if neighbours.is_empty() else Story.GATE_ECHO_TITLE))
	_go = Kit.button("", func(): set_out.emit(_taken), 270, "confirm")
	v.add_child(_go)
	_refresh()
	var each := [v.get_child(0), v.get_child(1)]
	each.append_array(_cards.values())
	if _view != null:
		each.append(_view.get_parent())
	Motion.enter_each(each, 0.04)
	return self


func _gift(person: Dictionary) -> Button:
	var gift: Dictionary = Kingdom.GIFTS[person["gift"]]
	var b := Button.new()
	b.custom_minimum_size = Vector2(296, 176)
	Motion.liven(b, "card_select", 1.02)
	b.pressed.connect(_toggle.bind(person["gift"]))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := Kit.vbox(6)
	v.position = Vector2(16, 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var top := Kit.hbox(12)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)
	top.add_child(Painting.new().setup("faces/" + person["id"], 66, 4.0))
	var names := Kit.vbox(0)
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(names)
	names.add_child(Kit.label(person["name"], 17, Kit.DIM))
	names.add_child(Kit.label(gift["name"], 21, Kit.GOLD))
	v.add_child(Kit.prose(gift["text"], 17, 264))
	_add_star(b, Vector2(296 - 40, -12))
	_cards[person["gift"]] = b
	return b


## Marks what has been taken.
func _add_star(on: Control, at: Vector2) -> void:
	var star := Kit.picture("icons/star", 42)
	star.position = at
	star.size = Vector2(42, 42)
	star.name = "Star"
	on.add_child(star)


func _bargain(title: String) -> Control:
	var v := Kit.vbox(6, true)
	v.add_child(Kit.painted(title, 21, Kit.SUNNY))
	_view = CardView.new().setup(CardLibrary.make(_echo))
	_view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_view.picked.connect(func():
		Sfx.play("bind")
		_toggle(ECHO))
	_add_star(_view, Vector2(CardView.SIZE.x - 26, -10))
	v.add_child(_view)
	var p := Kit.panel(Kit.PAPER, 9)
	p.add_child(Kit.prose(Story.GATE_ECHO_COST, 17, 210, Kit.TEXT, true))
	v.add_child(p)
	return v


func _toggle(id: String) -> void:
	if id in _taken:
		_taken.erase(id)
	elif _taken.size() < MOST:
		_taken.append(id)
	_refresh()


func _refresh() -> void:
	var full := _taken.size() >= MOST
	for id in _cards:
		var b: Button = _cards[id]
		var on: bool = id in _taken
		b.disabled = full and not on
		for state in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(state, Kit.panel_box(Kit.PAPER_LIT if on or state in ["hover", "pressed"] else Kit.PAPER))
		b.get_node("Star").visible = on
		b.modulate = Color(0.74, 0.70, 0.76) if b.disabled else Color.WHITE
	if _view != null:
		var on := ECHO in _taken
		_view.update_state(CardLibrary.make(_echo), Story.GATE_FULL if full and not on else "", false, on)
		_view.get_node("Star").visible = on
	_go.text = ["Set out alone", "Set out with 1 gift", "Set out with both"][_taken.size()] if not ECHO in _taken or _taken.size() > 1 else "Set out with the Echo"
