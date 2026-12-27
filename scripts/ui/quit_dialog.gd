class_name QuitDialog
extends CanvasLayer
## Demande confirmation avant de quitter : croix de la fenêtre ou touche Échap.
## La partie est en pause tant que la fenêtre est ouverte.

## Vrai si le jeu était déjà en pause à l'ouverture (fin de partie).
var _was_paused: bool = false

@onready var _continue_button: Button = $Panel/Continue
@onready var _quit_button: Button = $Panel/Quit


func _ready() -> void:
	_continue_button.pressed.connect(_close)
	_quit_button.pressed.connect(_quit)
	# Un seul bouton en évidence à la fois, à la souris comme au clavier.
	for button: Button in [_continue_button, _quit_button]:
		button.mouse_entered.connect(button.grab_focus)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_open()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if visible:
			_close()
		elif not OS.has_feature("web"):
			# Dans un navigateur, c'est l'onglet que l'on ferme.
			_open()
	elif visible and event.is_action("restart"):
		# Pas de relance derrière la fenêtre.
		get_viewport().set_input_as_handled()


func _open() -> void:
	if visible:
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	show()
	_continue_button.grab_focus()


func _close() -> void:
	hide()
	get_tree().paused = _was_paused


func _quit() -> void:
	await AudioManager.shut_down()
	get_tree().quit()
