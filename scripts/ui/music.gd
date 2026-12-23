class_name Music
extends Node
## Plays the score. Call Music.play("road") from anywhere. Main adds the one instance; without it nothing plays.
##
## A song is several layers of equal length, in assets/music, which all start together and loop together. Only
## how loud each one is ever changes, so a fight can heat up without a seam. The songs come from tools/gen_music.py.
##
## In a browser every layer is handed whole to the browser's own mixer. Mixing them in the game instead, as
## AudioStreamSynchronized does, leaves gaps in the sound whenever a frame takes long.

const FOLDER := "res://assets/music/%s_%s.ogg"
const SONGS := {
	"title": ["quiet", "full"],
	"road": ["all"],
	"town": ["asleep", "stirring", "awake"],
	"fight": ["pulse", "tune", "drive", "peril"],
	"boss": ["pulse", "tune", "fury"],
}
## Kept ready, because the player goes back and forth between them. Any other song is let go once it has faded out.
const KEPT := ["road", "fight"]
## Carry on from where they were left. The others start again from the top.
const RESUMES := ["road", "title"]
const SILENT := -80.0
const HEADROOM := -3.0 # decibels, to sit under the effects
const FADE_OUT := 1.1 # seconds from full to nothing
const FADE_IN := 0.7
const SWELL := 2.4 # seconds for a layer to come or go while its song plays

static var _me: Music

## The song that should be playing, or "" for silence, and how loud each of its layers should be, from 0 to 1.
var _song := ""
var _want := {}
## By song: its layers' streams, once they have been asked for.
var _streams := {}
## By song, for those that can be heard: {"voices": {layer: AudioStreamPlayer}, "levels": {layer: 0 to 1}, "level": 0 to 1}.
var _sounding := {}
var _left_at := {}
var _browser: JavaScriptObject


func _ready() -> void:
	_me = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):
		_browser = JavaScriptBridge.get_interface("gameMusic") # see tools/patch_web_html.py


func _exit_tree() -> void:
	if _me == self:
		_me = null
	for song in _streams.keys():
		_let_go(song)


## Moves to a song, or if it is playing already, only changes its layers. `layers` says how loud each is, from
## 0 to 1; one that isn't named is silent. With none named, they all play.
static func play(song: String, layers := {}) -> void:
	if _me == null:
		return
	_me._song = song
	_me._want = {}
	for layer in SONGS.get(song, []):
		_me._want[layer] = clampf(layers.get(layer, 0.0), 0.0, 1.0) if not layers.is_empty() else 1.0


static func hush() -> void:
	play("")


## The song that is playing, or about to.
static func song() -> String:
	return _me._song if _me != null else ""


## How loud each layer of the current song should be.
static func layers() -> Dictionary:
	return _me._want.duplicate() if _me != null else {}


## Which layers a fight calls for. `lost` is how much of the enemy's HP is gone and `worst` how much the hero
## in most danger has left, both from 0 to 1. `down` is whether anybody has fallen.
static func fight_layers(boss: bool, turn: int, lost: float, worst: float, down: bool, enraged: bool) -> Dictionary:
	var peril := 1.0 if down else smoothstep(0.45, 0.2, worst)
	if boss:
		return {"pulse": 1.0, "tune": 1.0, "fury": maxf(maxf(1.0 if enraged else 0.0, peril), smoothstep(0.3, 0.6, lost))}
	return {
		"pulse": 1.0,
		"tune": 1.0 if turn >= 2 or lost > 0.15 else 0.0,
		"drive": maxf(1.0 if enraged else 0.0, maxf(smoothstep(0.25, 0.55, lost), smoothstep(2.0, 5.0, turn))),
		"peril": peril,
	}


## Rosemere, by how much of it is awake, from 0 to 1.
static func town_layers(awake: float) -> Dictionary:
	return {"asleep": 1.0, "stirring": smoothstep(0.0, 0.2, awake), "awake": smoothstep(0.2, 0.65, awake)}


func _process(delta: float) -> void:
	if _song != "" and not _sounding.has(_song) and _is_ready(_song):
		_start(_song)
	for each in _sounding.keys():
		_mix(each, delta)
	if _song == "road":
		_is_ready("fight") # so that the next fight can start at once


## Whether a song could start this moment. Asking is also what gets it ready.
func _is_ready(which: String) -> bool:
	if not _streams.has(which):
		_streams[which] = {}
		for layer in SONGS[which]:
			var data := FileAccess.get_file_as_bytes(FOLDER % [which, layer])
			var stream := AudioStreamOggVorbis.load_from_buffer(data)
			stream.loop = true
			_streams[which][layer] = stream
			if _browser != null:
				_browser.decode(str(stream.get_instance_id()), Marshalls.raw_to_base64(data))
	if not OS.has_feature("web"):
		return true
	for stream in _streams[which].values():
		if AudioServer.is_stream_registered_as_sample(stream):
			continue
		# The browser unpacks a layer in the background. If it can't, the game does it, one layer a frame.
		if _browser == null or _browser.failed(str(stream.get_instance_id())):
			AudioServer.register_stream_as_sample(stream)
		return false
	return true


func _start(which: String) -> void:
	var from: float = _left_at.get(which, 0.0) if which in RESUMES else 0.0
	var voices := {}
	for layer in _streams[which]:
		var voice := AudioStreamPlayer.new()
		voice.stream = _streams[which][layer]
		voice.volume_db = SILENT
		add_child(voice)
		voices[layer] = voice
	_sounding[which] = {"voices": voices, "levels": _want.duplicate(), "level": 0.0}
	# All in one go, so that they are together to the sample.
	for voice in voices.values():
		voice.play(from)


func _mix(which: String, delta: float) -> void:
	var s: Dictionary = _sounding[which]
	var on := which == _song
	s["level"] = move_toward(s["level"], 1.0 if on else 0.0, delta / (FADE_IN if on else FADE_OUT))
	for layer in s["voices"]:
		if on:
			s["levels"][layer] = move_toward(s["levels"][layer], _want[layer], delta / SWELL)
		var loud: float = s["level"] * s["levels"][layer] * Settings.volume * Settings.volume_music
		s["voices"][layer].volume_db = maxf(SILENT, HEADROOM + linear_to_db(maxf(loud, 0.00001)))
	if s["level"] <= 0.0 and not on:
		_stop(which)


func _stop(which: String) -> void:
	var voices: Array = _sounding[which]["voices"].values()
	_left_at[which] = fposmod(voices[0].get_playback_position(), voices[0].stream.get_length())
	for voice in voices:
		voice.stop()
		voice.queue_free()
	_sounding.erase(which)
	if which not in KEPT:
		_let_go(which)


## Frees a song's layers. Unpacked, a song takes tens of megabytes, which a phone can't spare.
func _let_go(which: String) -> void:
	if _browser != null:
		for stream in _streams[which].values():
			_browser.forget(str(stream.get_instance_id()))
	_streams.erase(which)
