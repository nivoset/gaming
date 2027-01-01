extends Node

signal utterance(message: String)
signal tile_changed(message: String)

const Speech = preload("res://game/spoken_phrases.gd")
const REST_SECONDS := 0.12
const LOCATION_SECONDS := 0.55

var cell := Vector2i(-1, -1)
var tiles := {}
var selected_control: Button
var _group := -2
var _piece_title := ""
var _pending := ""
var _rest: Timer
var _location: Timer
var _voice := ""

func _ready() -> void:
	_rest = Timer.new()
	_rest.one_shot = true
	_rest.wait_time = REST_SECONDS
	add_child(_rest)
	_rest.timeout.connect(_read_pending)
	_location = Timer.new()
	_location.one_shot = true
	_location.wait_time = LOCATION_SECONDS
	add_child(_location)
	_location.timeout.connect(func(): say(_position_text()))

func update_board(pieces: Array) -> void:
	tiles.clear()
	for piece in pieces:
		for tile in piece.cells:
			tiles[tile] = piece
	end_contact()

func sample(point: Vector2, bounds: Rect2, side: int) -> void:
	if not bounds.has_point(point):
		end_contact()
		return
	selected_control = null
	var relative := (point - bounds.position) / bounds.size * side
	var next_cell := Vector2i(relative.floor())
	if cell == next_cell:
		return
	cell = next_cell
	var piece: Dictionary = tiles.get(cell, {})
	var group: int = piece.get("id", -1)
	if group == _group:
		if _pending.is_empty():
			_location.start()
		else:
			_pending = _piece_title + ". " + _position_text()
			_rest.start()
		return
	_location.stop()
	_group = group
	_piece_title = Speech.tile_label(piece)
	_pending = _piece_title + ". " + _position_text()
	_rest.start()
	tile_changed.emit(_pending)

func _position_text() -> String:
	return Speech.position(cell)

func end_contact(read_tap := false) -> void:
	if read_tap and not _pending.is_empty():
		_read_pending()
	_rest.stop()
	_location.stop()
	_pending = ""
	cell = Vector2i(-1, -1)
	_group = -2

func activate(button: Button) -> void:
	if is_instance_valid(selected_control) and button == selected_control:
		selected_control = null
		button.pressed.emit()
	else:
		selected_control = button
		read_control(button)

func read_control(button: Button) -> void:
	say(button.accessibility_name if not button.accessibility_name.is_empty() else button.text)

func say(message: String) -> void:
	if message.is_empty():
		return
	_pending = ""
	_rest.stop()
	_location.stop()
	utterance.emit(message)
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	if _voice.is_empty():
		var voices := DisplayServer.tts_get_voices_for_language("en")
		if not voices.is_empty():
			_voice = voices[0]
		else:
			var available := DisplayServer.tts_get_voices()
			if not available.is_empty():
				_voice = available[0].id
	if not _voice.is_empty():
		DisplayServer.tts_speak(message, _voice, 100, 1.0, 1.15, 0, true)

func quiet() -> void:
	end_contact()
	selected_control = null
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()

func _read_pending() -> void:
	say(_pending)
