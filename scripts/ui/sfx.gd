class_name Sfx
extends Node
## Plays every sound effect. Call Sfx.play("name") from anywhere; names are the files in assets/sfx,
## which come from tools/gen_sfx.py. Main adds the one instance. Without it (rules tests), nothing plays.

const SETTINGS := "user://settings.cfg"
const VOICES := 14
## The same sound again within this many ms is dropped, so a blow on the whole party isn't four times as loud.
const REPEAT_GAP := 45
const NAMES: Array[String] = [
	"hover", "click", "confirm", "back", "denied", "whoosh", "page", "deck_open", "deck_close",
	"card_hover", "card_select", "card_cancel", "card_play", "card_deal", "card_discard",
	"card_gain", "card_upgrade", "card_remove",
	"footsteps", "coins", "rest", "release", "bind", "level_up", "recruit", "encounter",
	"fight_start", "boss_start", "victory", "defeat",
	"your_turn", "end_turn", "foe_windup", "rage", "windup", "dash", "hop", "cast", "throw", "summon",
	"hero_hurt", "hero_down", "foe_defeat",
	"fx_impact", "fx_heavy", "fx_slash", "fx_claw", "fx_fire", "fx_rune", "fx_arcane", "fx_ink",
	"fx_paper", "fx_shield", "fx_heal", "fx_buff", "fx_debuff", "fx_sparkle",
]

static var muted := false
static var _me: Sfx

var _streams := {}
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}
## On a touchscreen a finger "hovers" at the moment it taps, so hover sounds would double every tap.
var _touch := false


func _ready() -> void:
	_me = self
	var settings := ConfigFile.new()
	if settings.load(SETTINGS) == OK:
		muted = settings.get_value("sound", "muted", false)
	for n in NAMES:
		_streams[n] = load("res://assets/sfx/%s.wav" % n)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.volume_db = -2.0 # headroom for when several land together
		add_child(p)
		_voices.append(p)


func _exit_tree() -> void:
	if _me == self:
		_me = null


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event.device == InputEvent.DEVICE_ID_EMULATION:
		_touch = true
	elif event is InputEventMouse:
		_touch = false


## `pitch` 1.0 is as recorded. Fights vary it a little so repeated hits don't sound stamped out.
static func play(sound: String, pitch := 1.0) -> void:
	if _me != null and not muted:
		_me._play(sound, pitch)


static func play_varied(sound: String) -> void:
	play(sound, randf_range(0.93, 1.07))


static func hover(sound := "hover") -> void:
	if _me != null:
		_me._hover.call_deferred(sound)


## True while the player is using a finger rather than a mouse.
static func on_touch() -> bool:
	return _me != null and _me._touch


static func set_muted(on: bool) -> void:
	muted = on
	if _me != null and on:
		for p in _me._voices:
			p.stop()
	var settings := ConfigFile.new()
	settings.set_value("sound", "muted", on)
	settings.save(SETTINGS)


func _hover(sound: String) -> void:
	if not _touch:
		play(sound, randf_range(0.97, 1.03))


func _play(sound: String, pitch: float) -> void:
	var now := Time.get_ticks_msec()
	if now - _last.get(sound, -REPEAT_GAP) < REPEAT_GAP:
		return
	_last[sound] = now
	# A free voice if there is one, otherwise the one that has been going longest.
	var voice := _voices[_next]
	for i in VOICES:
		var p := _voices[(_next + i) % VOICES]
		if not p.playing:
			voice = p
			break
	_next = (_voices.find(voice) + 1) % VOICES
	voice.stream = _streams[sound]
	voice.pitch_scale = pitch
	voice.play()
