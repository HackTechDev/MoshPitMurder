class_name QuitDialog
extends CanvasLayer
## Pause : réglages, touches, autre partie ou sortie. Croix de la fenêtre ou touche Échap.

## Vrai si le jeu était déjà en pause à l'ouverture (fin de partie).
var _was_paused: bool = false

@onready var _panel: Control = $Panel
@onready var _music_button: Button = $Panel/Settings/Music
@onready var _effects_button: Button = $Panel/Settings/Effects
@onready var _shake_button: Button = $Panel/Settings/Shake
@onready var _scenery_button: Button = $Panel/Settings/Scenery
@onready var _keys_button: Button = $Panel/Settings/Keys
@onready var _new_game_button: Button = $Panel/Settings/NewGame
@onready var _continue_button: Button = $Panel/Continue
@onready var _quit_button: Button = $Panel/Quit
@onready var _keys_panel: KeysPanel = $KeysPanel


func _ready() -> void:
	_continue_button.pressed.connect(_close)
	_quit_button.pressed.connect(_quit)
	# Dans un navigateur, c'est l'onglet que l'on ferme.
	if OS.has_feature("web"):
		_quit_button.hide()
		_continue_button.position.x = (_panel.size.x - _continue_button.size.x) / 2.0
	_music_button.pressed.connect(func() -> void:
		UserSettings.set_music_volume(_next_volume(UserSettings.music_volume))
	)
	_effects_button.pressed.connect(func() -> void:
		UserSettings.set_effects_volume(_next_volume(UserSettings.effects_volume))
		AudioManager.play(&"can")
	)
	_shake_button.pressed.connect(func() -> void: UserSettings.set_shake(not UserSettings.shake))
	_scenery_button.pressed.connect(func() -> void:
		UserSettings.set_dark_scenery(not UserSettings.dark_scenery)
	)
	_keys_button.pressed.connect(_open_keys)
	_new_game_button.pressed.connect(_start_new_game)
	_keys_panel.closed.connect(_on_keys_closed)
	UserSettings.changed.connect(_update)
	_update()
	# Un seul bouton en évidence à la fois, à la souris comme au clavier.
	for button: Button in [
		_music_button, _effects_button, _shake_button, _scenery_button, _keys_button,
		_new_game_button, _continue_button, _quit_button,
	]:
		button.mouse_entered.connect(button.grab_focus)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_open()


func _input(event: InputEvent) -> void:
	if _keys_panel.visible:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_keys_panel.close()
	elif event.is_action_pressed("pause") or (visible and event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if visible:
			_close()
		else:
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


## Volume suivant, par paliers ; après le silence complet, retour au maximum.
func _next_volume(volume: int) -> int:
	return 100 if volume <= 0 else maxi(volume - UserSettings.VOLUME_STEP, 0)


func _update() -> void:
	_music_button.text = "Musique : %d %%" % UserSettings.music_volume
	_effects_button.text = "Bruitages : %d %%" % UserSettings.effects_volume
	_shake_button.text = "Secousses : %s" % ("oui" if UserSettings.shake else "non")
	_scenery_button.text = "Décor sombre : %s" % ("oui" if UserSettings.dark_scenery else "non")


func _open_keys() -> void:
	_panel.hide()
	_keys_panel.open()


func _on_keys_closed() -> void:
	_panel.show()
	_keys_button.grab_focus()


## Retour à la fenêtre de départ, pour choisir une autre partie.
func _start_new_game() -> void:
	IntroDialog.already_shown = false
	get_tree().paused = false
	AudioManager.stop_all()
	get_tree().reload_current_scene()


func _quit() -> void:
	await AudioManager.shut_down()
	get_tree().quit()
