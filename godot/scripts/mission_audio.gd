extends Node

const AIR := preload("res://assets/foley/gallery_air.ogg")
const STEPS := [
	preload("res://assets/foley/step1.wav"),
	preload("res://assets/foley/step2.wav"),
	preload("res://assets/foley/step3.wav")
]
const BOARDS := [preload("res://assets/foley/board1.wav"), preload("res://assets/foley/board2.wav")]
const MORNING := preload("res://assets/foley/morning.ogg")
const NIGHT := preload("res://assets/foley/night.ogg")
const WATCH := preload("res://assets/foley/watch.wav")
const ALARM := preload("res://assets/foley/alarm.wav")
const LATCH := preload("res://assets/foley/latch.wav")
const POCKET := preload("res://assets/foley/pocket.wav")

var alerts := true
var _street: AudioStreamPlayer
var _inside := false
var _running := false
var _watched := false
var _warning_delay := 0.0
var _alarm_delay := 0.0
var _stride := 0
var _patrol_distance := {}
var _patrol_step := {}


# Fixed-step simulations can exit before the dummy driver mixes its first
# buffer. Keep the cues and timing, but only allocate voices for an output.
static func playback_enabled() -> bool:
	return DisplayServer.get_name() != "headless" or not Engine.get_write_movie_path().is_empty()


func _near(clip: AudioStream, db: float, pitch := 1.0, finish_on_exit := false) -> void:
	if not playback_enabled():
		return
	var voice := AudioStreamPlayer.new()
	voice.stream = clip
	voice.volume_db = db
	voice.pitch_scale = pitch
	if finish_on_exit:
		# Extraction pauses the mission as soon as the bar is pushed.
		voice.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()


func _at(clip: AudioStream, point: Vector3, db: float, pitch: float) -> void:
	if not playback_enabled():
		return
	var camera := get_viewport().get_camera_3d()
	if camera and camera.global_position.distance_squared_to(point) >= 16.0 * 16.0:
		return
	var voice := AudioStreamPlayer3D.new()
	voice.stream = clip
	voice.volume_db = db
	voice.pitch_scale = pitch
	voice.unit_size = 3.2
	voice.max_distance = 16.0
	voice.max_db = db
	add_child(voice)
	voice.global_position = point
	voice.finished.connect(voice.queue_free)
	voice.play()


func gallery_air() -> void:
	_near(AIR, -22)


func street(night: bool) -> void:
	_street = AudioStreamPlayer.new()
	_street.stream = NIGHT if night else MORNING
	_street.volume_db = -21
	add_child(_street)
	if playback_enabled():
		_street.play()


func update(delta: float, running: bool, indoors: bool) -> void:
	_inside = indoors
	_running = running
	_warning_delay -= delta
	_alarm_delay -= delta
	if _street:
		_street.volume_db = move_toward(_street.volume_db, -34 if indoors else -21, delta * 16)


func watch(seen: bool) -> void:
	if alerts and seen and not _watched and _warning_delay <= 0:
		_near(WATCH, -13)
		_warning_delay = 3.5
	_watched = seen


func alarm() -> void:
	if alerts and _alarm_delay <= 0:
		_near(ALARM, -10)
		_alarm_delay = 1.5
		_warning_delay = 3.5


func footstep(_point: Vector3, crouched: bool) -> void:
	var samples := BOARDS if _inside else STEPS
	var i := _stride % samples.size()
	var pitch := 0.97 if _stride % 2 else 1.04
	var db := -8.0 if i == 0 and not _inside else -13.0
	_near(samples[i], db + (-15 if crouched else (3 if _running else 0)), pitch * (0.88 if crouched else 1.0))
	_stride += 1


func patrol(guard: CharacterBody3D, travel: Vector3, indoors := false) -> void:
	# Count actual floor travel. Turning at a waypoint makes no footfall.
	var distance := float(_patrol_distance.get(guard, 0.0)) + Vector2(travel.x, travel.z).length()
	var spacing := 0.69 if guard.velocity.length() < 3 else 1.1
	if distance >= spacing:
		var i := int(_patrol_step.get(guard, 0))
		var sample: AudioStream = BOARDS[i % 2] if indoors else STEPS[i]
		_at(sample, guard.global_position, -6 if i == 0 else -10, 0.83 + 0.045 * i)
		_patrol_step[guard] = (i + 1) % STEPS.size()
		distance = fmod(distance, spacing)
	_patrol_distance[guard] = distance


func door_moved(door: StaticBody3D) -> void:
	_at(LATCH, door.global_position, -7, 1.06 if door.visible else 0.93)


func gate(unlocked: bool) -> void:
	_near(LATCH, -6, 0.96 if unlocked else 1.19, unlocked)


func found(at: Vector3) -> void:
	_at(POCKET, at, -7, 0.91)


func pocket() -> void:
	_near(POCKET, -7)


func toss() -> void:
	_near(POCKET, -17, 1.33)
