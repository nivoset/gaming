extends GridContainer

const Bindings := preload("res://scripts/input_bindings.gd")
const Paper := preload("res://scripts/den_paper.gd")
const GUIDE := "Select a binding, then press its replacement. Occupied inputs swap."
var _bindings: Bindings
var _cells := {}
var _message: Label
var _listening: Button


func build(ui) -> void:
	_bindings = ui.bindings
	columns = 3
	add_theme_constant_override("h_separation", 20)
	add_theme_constant_override("v_separation", 2)
	for title in ["ACTION", "KEYBOARD / MOUSE", "CONTROLLER"]:
		var header: Label = ui._add_label(self, title, 16, Paper.RED, Paper.TYPE)
		header.custom_minimum_size.x = 245 if title == "ACTION" else 222
		if title != "ACTION":
			header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui._add_label(self, "Look around", 18, Paper.INK, Paper.ROMAN)
	_fixed(ui, self, "Mouse")
	_fixed(ui, self, "Right stick")
	for action in Bindings.ACTIONS:
		var title: String = Bindings.ACTIONS[action]
		if action in ["focus_view", "inventory", "throw_coin"]:
			title += "  ·  hold"
		elif action in ["run", "crouch"]:
			var setting := "toggle_sprint" if action == "run" else "toggle_crouch"
			title += "  ·  tap" if ui.preferences.values[setting] else "  ·  hold"
		ui._add_label(self, title, 18, Paper.INK, Paper.ROMAN)
		var keyboard := HBoxContainer.new()
		keyboard.size_flags_horizontal = SIZE_EXPAND_FILL
		add_child(keyboard)
		for i in _bindings.slots(action):
			var pad := i == _bindings.slots(action) - 1
			if not _bindings.editable(action, i):
				_fixed(ui, self, _bindings.label(action, i))
				continue
			var button := Button.new()
			button.name = "%s_%s" % [action, "pad" if pad else str(i)]
			button.size_flags_horizontal = SIZE_EXPAND_FILL
			button.clip_text = true
			ui._button_ink(button, 17)
			for state in ["normal", "hover", "pressed", "focus"]:
				button.get_theme_stylebox(state).set_content_margin_all(2)
			(self if pad else keyboard).add_child(button)
			_cells[button] = [action, i, pad]
			button.pressed.connect(_listen.bind(button))
	ui._rule(ui._body, 1)
	_message = ui._add_label(ui._body, GUIDE, 17, Paper.RED, Paper.TYPE)
	var footer: HBoxContainer = ui._actions(ui._body)
	ui._button("Restore defaults", _restore, footer)
	ui._button("Back", ui.cancel_requested.emit, footer).grab_focus()
	_refresh(GUIDE)


func _fixed(ui, parent: Control, text: String) -> void:
	var label: Label = ui._add_label(parent, text, 16, ui.FOREST, Paper.TYPE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _listen(button: Button) -> void:
	_listening = button
	var pad: bool = _cells[button][2]
	button.text = "Press button…" if pad else "Press key…"
	_message.text = ("Press a controller button or trigger." if pad else "Press a key or mouse button.") + "  Esc or Start cancels."


# Capture before menu navigation, including arrows, Tab, Accept and Pause.
func capture(event: InputEvent) -> bool:
	if not _listening:
		return false
	if event.is_echo() or not event.is_pressed():
		return true
	var escape: bool = event is InputEventKey and KEY_ESCAPE in [event.keycode, event.physical_keycode]
	if escape or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START):
		_refresh(GUIDE)
		return true
	var cell: Array = _cells[_listening]
	var input := _bindings.binding_event(event, cell[2])
	if input:
		_refresh(_bindings.bind_input(cell[0], cell[1], input))
	return true


func _refresh(message: String) -> void:
	_message.text = message
	for button: Button in _cells:
		var cell: Array = _cells[button]
		button.text = _bindings.label(cell[0], cell[1])
		button.tooltip_text = Bindings.ACTIONS[cell[0]] + "  /  " + button.text
		button.accessibility_name = button.tooltip_text
	if _listening:
		_listening.grab_focus()
		_listening = null


func _restore() -> void:
	_refresh(_bindings.reset())
