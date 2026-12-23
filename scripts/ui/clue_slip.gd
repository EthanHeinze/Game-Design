class_name ClueSlip
extends PanelContainer
## "What you have seen": a slip of paper in the sky between the party and the foe's next move. It never says
## what any of it means. It lies behind the fighters, so whoever jumps past goes in front of it.

const TOP := 6.0
const RIGHT := 936.0
## With four heroes and the princess in the field there is less sky to spare.
const WIDE := 330
const NARROW := 276

var _rows: VBoxContainer
var _width := WIDE


func setup(narrow: bool) -> ClueSlip:
	_width = NARROW if narrow else WIDE
	top_level = true
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Kit.panel_box(Kit.PAPER, 6))
	_rows = Kit.vbox(3)
	add_child(_rows)
	_rows.add_child(Kit.label("What you have seen", 14, Kit.GOLD, true))
	custom_minimum_size.x = _width
	position = Vector2(RIGHT - _width, TOP)
	return self


## Writes one more line on it, `delay` seconds from now.
func add(clue: Dictionary, delay: float) -> void:
	var line := _line(clue)
	line.visible = false
	_rows.add_child(line)
	var tw := line.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(func():
		line.visible = true
		reset_size()
		Motion.enter(line, 0.0, Vector2(0, 8))
		if not get_meta("out", false):
			set_meta("out", true)
			visible = not get_meta("away", false)
			Motion.enter(self, 0.0, Vector2(0, -20)))


## Out of the way while the player is being asked something else.
func put_away(on: bool) -> void:
	set_meta("away", on)
	visible = get_meta("out", false) and not on


func _line(clue: Dictionary) -> Control:
	var l := RichTextLabel.new()
	l.bbcode_enabled = false
	l.fit_content = true
	l.scroll_active = false
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.custom_minimum_size.x = _width - 22
	l.add_theme_font_size_override("normal_font_size", 14 if _width == NARROW else 16)
	l.add_theme_color_override("default_color", Kit.TEXT)
	l.add_theme_constant_override("line_separation", -2)
	if clue["by"] != "":
		l.push_color(ink(clue["by"]))
		l.add_text("%s:  " % ClueFace.saw(clue["by"]))
		l.pop()
		# It hangs over the edge of the paper, where it takes no room from the words.
		var face := ClueFace.new().setup(clue["by"], 28)
		face.position = Vector2(-35, -3)
		l.clip_contents = false
		l.add_child(face)
	l.add_text(clue["line"])
	return l


## A hero's colour, dark enough to read on paper.
static func ink(id: String) -> Color:
	var c: Color = PartyLibrary.MEMBERS[id]["color"]
	return Color.from_hsv(c.h, minf(c.s + 0.25, 1.0), 0.55)
