extends RefCounted

const FILE := "user://indicators.cfg"
enum Style { ENAMEL, CASE_FILE, VIEWFINDER }
const STYLE_NAMES := ["Enamel", "Case file", "Viewfinder"]
enum Mode { ALL, ALERTS, OFF }
const SCALES := [0.75, 1.0, 1.25, 1.5, 2.0]
const LIMITS := [1, 3, 5, 8, 12]
const DEFAULTS := {
	"toggle_sprint": 0, "toggle_crouch": 0, "audio_alerts": 1,
	"mode": Mode.ALL, "size": 1, "distance": 1, "duration": 1,
	"limit": 2, "group": 1, "labels": 0, "names": 0, "debug_display": 0, "hud_style": Style.ENAMEL,
}
var values := DEFAULTS.duplicate()


func load_from(path := FILE) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	for key in DEFAULTS:
		var value = file.get_value("indicators", key, DEFAULTS[key])
		var count := 2
		match key:
			"mode": count = Mode.size()
			"hud_style": count = Style.size()
			"size", "distance", "duration": count = SCALES.size()
			"limit": count = LIMITS.size()
		values[key] = value if value is int and value >= 0 and value < count else DEFAULTS[key]


func save_to(path := FILE) -> Error:
	var file := ConfigFile.new()
	for key in DEFAULTS:
		file.set_value("indicators", key, values[key])
	return file.save(path)


func factor(key: String) -> float:
	return SCALES[values[key]]
