extends AudioStreamPlayer

const TRACK_NAMES = ["Pocket Relay", "Midnight Grid", "Signal Stack"]
const TRACK_PATHS = [
	"res://assets/music/pocket-relay.wav",
	"res://assets/music/midnight-grid.wav",
	"res://assets/music/signal-stack.wav",
]
const BASE_DB = -10.0
const RELEASE_SECONDS = 0.18

var track_index := -1
var gain := 0.7
var duck_db := 0.0
var hold_seconds := 0.0
var enabled := true

func _ready() -> void:
	set_process(false)

func configure(music_enabled: bool, volume: float, selected: int) -> void:
	enabled = music_enabled
	gain = clampf(volume, 0.0, 1.0)
	_update_volume()
	selected = clampi(selected, 0, TRACK_PATHS.size() - 1)
	if track_index != selected:
		stop()
		stream = null
		track_index = selected
	if enabled and stream == null:
		var loop: AudioStreamWAV = load(TRACK_PATHS[track_index])
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
		stream = loop
		play()
	stream_paused = not enabled

func duck(amount_db: float, duration: float) -> void:
	if not enabled or gain == 0.0:
		return
	duck_db = maxf(duck_db, amount_db)
	hold_seconds = maxf(hold_seconds, duration)
	_update_volume()
	set_process(true)

func release_duck() -> void:
	hold_seconds = 0.0

func _process(delta: float) -> void:
	if hold_seconds > 0.0:
		hold_seconds = maxf(0.0, hold_seconds - delta)
	else:
		duck_db = move_toward(duck_db, 0.0, delta * 6.0 / RELEASE_SECONDS)
		_update_volume()
		if duck_db == 0.0:
			set_process(false)

func _update_volume() -> void:
	volume_db = BASE_DB + linear_to_db(maxf(gain, 0.0001)) - duck_db
