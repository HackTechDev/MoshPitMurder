class_name IntroDialog
extends CanvasLayer
## Présente le contexte, le but et les touches avant la première partie.
## Une relance reste immédiate : la fenêtre ne s'affiche qu'une fois par lancement du jeu.

static var already_shown: bool = false

var _closing: bool = false

@onready var _start_button: Button = $Panel/Start


func _ready() -> void:
	_start_button.pressed.connect(_close)
	if already_shown:
		hide()
		return
	show()
	get_tree().paused = true
	_start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept"):
		# Le bouton a pu perdre le focus, par exemple après la fenêtre de sortie.
		get_viewport().set_input_as_handled()
		_close()
	elif event.is_action("restart"):
		# Rien à relancer : la partie n'a pas commencé.
		get_viewport().set_input_as_handled()


func _close() -> void:
	if _closing:
		return
	_closing = true
	# La touche Espace sert aussi à tuer : on laisse passer l'appui avant de lancer la partie.
	for i: int in 2:
		await get_tree().physics_frame
	already_shown = true
	hide()
	get_tree().paused = false
	if GameSession.needs_reload():
		get_tree().change_scene_to_file(GameSession.get_level_path())
