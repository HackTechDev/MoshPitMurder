class_name KeysPanel
extends NinePatchRect
## Choix des touches : on presse un bouton, puis la nouvelle touche.

signal closed

## Action en attente d'une touche, ou vide.
var _waiting: StringName = &""
var _buttons: Dictionary[StringName, Button] = {}

@onready var _grid: GridContainer = $Grid
@onready var _message: Label = $Message
@onready var _reset: Button = $Reset
@onready var _back: Button = $Back


func _ready() -> void:
	for action: StringName in UserSettings.ACTIONS:
		var button: Button = Button.new()
		button.custom_minimum_size = Vector2(192.0, 19.0)
		button.pressed.connect(_wait_for_key.bind(action))
		_grid.add_child(button)
		_buttons[action] = button
	_reset.pressed.connect(UserSettings.reset_keys)
	_back.pressed.connect(close)
	UserSettings.changed.connect(_update)
	_update()


func _input(event: InputEvent) -> void:
	if not visible or _waiting.is_empty() or not (event is InputEventKey) or not event.pressed:
		return
	get_viewport().set_input_as_handled()
	var key: Key = event.physical_keycode
	var action: StringName = _waiting
	_waiting = &""
	if key == KEY_ESCAPE:
		_update()
	elif UserSettings.set_key(action, key):
		_message.text = ""
	else:
		_update()
		_message.text = "Cette touche est déjà réservée"


func open() -> void:
	_update()
	show()
	_back.grab_focus()


func close() -> void:
	_waiting = &""
	hide()
	closed.emit()


func _wait_for_key(action: StringName) -> void:
	_waiting = action
	_update()
	_message.text = "Appuyez sur la nouvelle touche"


func _update() -> void:
	_message.text = ""
	for action: StringName in _buttons:
		var key: String = "..." if action == _waiting else UserSettings.get_key_name(action)
		_buttons[action].text = "%s : %s" % [UserSettings.ACTIONS[action], key]
