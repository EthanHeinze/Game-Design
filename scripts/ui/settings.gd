class_name Settings
extends RefCounted
## What the player has chosen, kept between visits. SettingsPanel is where they choose it.

const PATH := "user://settings.cfg"
const SPEEDS := {"Normal": 1.0, "Fast": 1.6, "Fastest": 2.5}

## Sound, from 0 to 1: everything, and then each kind.
static var volume := 1.0
static var volume_fights := 1.0
static var volume_menus := 1.0
static var volume_music := 0.8
## How fast fights play out: a key of SPEEDS.
static var speed := "Normal"
static var shake := true
## Reduced motion: no wind, no idle habits, no flying paint, and the scenery doesn't follow the pointer.
static var still := false
## Ask before ending a turn with Energy left and something to spend it on.
static var ask := false
## Remembered for the desktop game only. A browser won't let a page start in full screen.
static var fullscreen := false


static func read() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) != OK:
		return
	volume = clampf(file.get_value("sound", "volume", 0.0 if file.get_value("sound", "muted", false) else 1.0), 0.0, 1.0)
	volume_fights = clampf(file.get_value("sound", "fights", 1.0), 0.0, 1.0)
	volume_menus = clampf(file.get_value("sound", "menus", 1.0), 0.0, 1.0)
	volume_music = clampf(file.get_value("sound", "music", 0.8), 0.0, 1.0)
	speed = file.get_value("play", "speed", "Normal")
	if not SPEEDS.has(speed):
		speed = "Normal"
	shake = file.get_value("play", "shake", true)
	still = file.get_value("play", "still", false)
	ask = file.get_value("play", "ask", false)
	fullscreen = file.get_value("screen", "full", false)


static func write() -> void:
	var file := ConfigFile.new()
	file.set_value("sound", "volume", volume)
	file.set_value("sound", "fights", volume_fights)
	file.set_value("sound", "menus", volume_menus)
	file.set_value("sound", "music", volume_music)
	file.set_value("play", "speed", speed)
	file.set_value("play", "shake", shake)
	file.set_value("play", "still", still)
	file.set_value("play", "ask", ask)
	file.set_value("screen", "full", fullscreen)
	file.save(PATH)


## Everything back as it was, except full screen, which would be a surprise.
static func reset() -> void:
	volume = 1.0
	volume_fights = 1.0
	volume_menus = 1.0
	volume_music = 0.8
	speed = "Normal"
	shake = true
	still = false
	ask = false
	write()


static func is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]


static func set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	fullscreen = on
	write()


## False where the browser, or the page the game is shown in, doesn't allow it. An iPhone never does.
static func can_fullscreen() -> bool:
	if not OS.has_feature("web"):
		return DisplayServer.get_name() != "headless"
	var page := JavaScriptBridge.get_interface("document")
	return page != null and (page.fullscreenEnabled == true or page.webkitFullscreenEnabled == true)
