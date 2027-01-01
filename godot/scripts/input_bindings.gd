extends RefCounted

# Each action has a primary key or mouse button and a controller input.
# Walking also has a spare key between them. Stick axes are fixed.
const ACTIONS := {
	"move_forward": "Walk forward", "move_back": "Walk backward",
	"move_left": "Step left", "move_right": "Step right",
	"run": "Sprint", "crouch": "Crouch", "interact": "Interact or pocket",
	"focus_view": "Kit’s eye", "inventory": "Notes and markers",
	"cycle_item": "Cycle items", "place_item": "Place quietly",
	"throw_coin": "Aim or read", "cancel_aim": "Cancel throw", "pause_mission": "Pause or resume",
}
const BUTTONS := ["A", "B", "X", "Y", "View", "Guide", "Start", "L3", "R3",
	"LB", "RB", "D-pad up", "D-pad down", "D-pad left", "D-pad right"]
const MOUSE := {MOUSE_BUTTON_LEFT: "Left-click", MOUSE_BUTTON_RIGHT: "Right-click",
	MOUSE_BUTTON_MIDDLE: "Middle-click", MOUSE_BUTTON_XBUTTON1: "Mouse 4", MOUSE_BUTTON_XBUTTON2: "Mouse 5"}
var path := "user://controls.cfg"
var using_pad := false
var _events := {}
var _hints := {}


func load_from() -> void:
	_defaults()
	var file := ConfigFile.new()
	if file.load(path) == OK:
		for action in ACTIONS:
			var events: Array = _events[action]
			for i in events.size():
				if not editable(action, i):
					continue
				var saved = file.get_value(action, str(i), null)
				if saved is InputEvent:
					var input := binding_event(saved, i == events.size() - 1)
					if input:
						events[i] = input
	_apply()
	# Some Godot versions ship keyboard-only menu accept and cancel.
	for action in ["ui_accept", "ui_cancel"]:
		var input := InputEventJoypadButton.new()
		input.device = -1
		input.button_index = JOY_BUTTON_A if action == "ui_accept" else JOY_BUTTON_B
		if not InputMap.action_has_event(action, input):
			InputMap.action_add_event(action, input)


func _defaults() -> void:
	for action in ACTIONS:
		_events[action] = ProjectSettings.get_setting("input/" + action).events.duplicate()


func _apply() -> void:
	for action in _events:
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for event in _events[action]:
			InputMap.action_add_event(action, event)
		_hints[action] = [label(action, 0), label(action, -1)]


func _save(message: String) -> String:
	_apply()
	var file := ConfigFile.new()
	for action in _events:
		for i in _events[action].size():
			if editable(action, i):
				file.set_value(action, str(i), _events[action][i])
	return message if file.save(path) == OK else "Couldn’t save controls. Changes apply this session."


func reset() -> String:
	_defaults()
	return _save("Default controls restored.")


func slots(action: String) -> int:
	return _events[action].size()


func editable(action: String, index: int) -> bool:
	var event: InputEvent = _events[action][index]
	return not (event is InputEventJoypadMotion and event.axis < JOY_AXIS_TRIGGER_LEFT)


# Keep just the physical input. Discard echo, modifiers, device IDs and pressure.
func binding_event(event: InputEvent, pad: bool) -> InputEvent:
	if pad:
		if event is InputEventJoypadButton:
			var button := InputEventJoypadButton.new()
			button.device = -1
			button.button_index = event.button_index
			return button
		if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			var motion := InputEventJoypadMotion.new()
			motion.device = -1
			motion.axis = event.axis
			motion.axis_value = 1.0
			return motion
	elif event is InputEventKey:
		var key := InputEventKey.new()
		key.physical_keycode = event.physical_keycode if event.physical_keycode else event.keycode
		if key.physical_keycode != KEY_NONE:
			return key
	elif event is InputEventMouseButton and event.button_index in MOUSE:
		var mouse := InputEventMouseButton.new()
		mouse.device = -1
		mouse.button_index = event.button_index
		return mouse
	return null


func bind_input(action: String, index: int, input: InputEvent) -> String:
	var previous: InputEvent = _events[action][index]
	for other in _events:
		for i in _events[other].size():
			if input.is_match(_events[other][i], true):
				_events[other][i] = previous
				_events[action][index] = input
				if other == action:
					return _save("Saved %s." % ACTIONS[action])
				return _save("Swapped %s and %s." % [ACTIONS[action], ACTIONS[other]])
	_events[action][index] = input
	return _save("Saved %s." % ACTIONS[action])


func label(action: String, index: int) -> String:
	var input: InputEvent = _events[action][index]
	if input is InputEventKey:
		var code: Key = input.physical_keycode
		if DisplayServer.get_name() != "headless":
			code = DisplayServer.keyboard_get_keycode_from_physical(code)
		return "Esc" if code == KEY_ESCAPE else OS.get_keycode_string(code)
	if input is InputEventMouseButton:
		return MOUSE[input.button_index]
	if input is InputEventJoypadButton:
		var i: int = input.button_index
		return BUTTONS[i] if i < BUTTONS.size() else "Button %d" % i
	if input.axis == JOY_AXIS_LEFT_X:
		return "Left stick left" if input.axis_value < 0 else "Left stick right"
	if input.axis == JOY_AXIS_LEFT_Y:
		return "Left stick up" if input.axis_value < 0 else "Left stick down"
	return "LT" if input.axis == JOY_AXIS_TRIGGER_LEFT else "RT"


func hint(action: String) -> String:
	return _hints[action][int(using_pad)]


func prompt(text: String) -> String:
	# Replace only command phrases. Directions like the museum's E stair are prose.
	if text.is_empty():
		return text
	if text.begins_with("E   "):
		return hint("interact") + text.substr(1)
	text = text.replace("F + E", hint("focus_view") + " + " + hint("interact"))
	text = text.replace("  /  E   ", "  /  " + hint("interact") + "   ")
	text = text.replace("Press E ", "Press " + hint("interact") + " ")
	text = text.replace("Hold Q ", "Hold " + hint("throw_coin") + " ")
	text = text.replace("Release Q", "Release " + hint("throw_coin")).replace("hold F ", "hold " + hint("focus_view") + " ")
	text = text.replace("Right-click to cancel", hint("cancel_aim") + " to cancel")
	return text.replace("Hold Tab ", "Hold " + hint("inventory") + " ").replace("Tab  ·", hint("inventory") + "  ·")
