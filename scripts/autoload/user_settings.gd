extends Node
## Autoload « UserSettings » : volumes, confort et touches, enregistrés entre deux parties.

signal changed

const VOLUME_STEP: int = 20
const MUSIC_BUS: StringName = &"Music"
const EFFECTS_BUS: StringName = &"SFX"
## Actions dont la touche peut être choisie, et leur nom à l'écran.
const ACTIONS: Dictionary[StringName, String] = {
	&"move_up": "Haut",
	&"move_down": "Bas",
	&"move_left": "Gauche",
	&"move_right": "Droite",
	&"kill": "Tuer",
	&"silent_kill": "Étrangler",
	&"carry": "Porter, utiliser",
	&"headbang": "Headbang",
	&"throw": "Canette",
	&"change_outfit": "Tenue",
	&"false_call": "Faux appel",
	&"restart": "Recommencer",
}
## Noms français des touches que Godot nomme en anglais.
const KEY_NAMES: Dictionary[Key, String] = {
	KEY_SPACE: "Espace",
	KEY_ENTER: "Entrée",
	KEY_SHIFT: "Maj",
	KEY_BACKSPACE: "Retour",
	KEY_UP: "Haut",
	KEY_DOWN: "Bas",
	KEY_LEFT: "Gauche",
	KEY_RIGHT: "Droite",
}
## Un navigateur ne dit pas quel est le clavier : on suppose un AZERTY pour ces langues.
const AZERTY_LOCALES: Array[String] = ["fr", "fr_FR", "fr_BE"]
const AZERTY_KEYS: Dictionary[Key, Key] = {
	KEY_Q: KEY_A, KEY_A: KEY_Q, KEY_W: KEY_Z, KEY_Z: KEY_W, KEY_SEMICOLON: KEY_M,
}
## Touches réservées : fenêtres et fin de partie.
const RESERVED: Array[Key] = [KEY_ESCAPE, KEY_N, KEY_P, KEY_F1]

## Fichier des réglages. Vide : rien n'est enregistré (tests).
var save_path: String = "user://settings.cfg"

## Volumes, de 0 à 100.
var music_volume: int = 100
var effects_volume: int = 100
## Secousses et arrêt sur image lors d'un meurtre.
var shake: bool = true
## Décor assombri, pour mieux distinguer les personnages.
var dark_scenery: bool = false

var _default_keys: Dictionary[StringName, Key] = {}
## Noms déjà cherchés, vidés à chaque changement de touche.
var _key_names: Dictionary[StringName, String] = {}


func _ready() -> void:
	for action: StringName in ACTIONS:
		_default_keys[action] = get_key(action)
	_load()


func set_music_volume(volume: int) -> void:
	music_volume = volume
	_apply()


func set_effects_volume(volume: int) -> void:
	effects_volume = volume
	_apply()


func set_shake(enabled: bool) -> void:
	shake = enabled
	_apply()


func set_dark_scenery(enabled: bool) -> void:
	dark_scenery = enabled
	_apply()


## Touche physique de l'action : la même place sur tous les claviers.
func get_key(action: StringName) -> Key:
	var event: InputEventKey = _get_key_event(action)
	return event.physical_keycode if event != null else KEY_NONE


func is_default_key(action: StringName) -> bool:
	return get_key(action) == _default_keys[action]


## Change la touche d'une action. Si une autre l'utilisait, les deux sont échangées.
## Faux si la touche est réservée.
func set_key(action: StringName, key: Key) -> bool:
	if key in RESERVED or key == KEY_NONE:
		return false
	for other: StringName in ACTIONS:
		if other != action and get_key(other) == key:
			_bind(other, get_key(action))
	_bind(action, key)
	_apply()
	return true


func reset_keys() -> void:
	for action: StringName in ACTIONS:
		_bind(action, _default_keys[action])
	_apply()


## Nom de la touche, selon le clavier du joueur : « A » en AZERTY, « Q » en QWERTY.
func get_key_name(action: StringName) -> String:
	if not _key_names.has(action):
		_key_names[action] = _find_key_name(get_key(action))
	return _key_names[action]


func _find_key_name(physical: Key) -> String:
	var key: Key = KEY_NONE
	if OS.has_feature("web"):
		if OS.get_locale() in AZERTY_LOCALES:
			key = AZERTY_KEYS.get(physical, physical)
	# Sans affichage (tests), le clavier est inconnu.
	elif DisplayServer.get_name() != "headless":
		key = DisplayServer.keyboard_get_keycode_from_physical(physical)
	if key == KEY_NONE:
		key = physical
	return KEY_NAMES.get(key, OS.get_keycode_string(key))


func _get_key_event(action: StringName) -> InputEventKey:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return event
	return null


## Remplace la première touche de l'action : flèches et manette restent utilisables.
func _bind(action: StringName, key: Key) -> void:
	_key_names.clear()
	var events: Array[InputEvent] = InputMap.action_get_events(action)
	var old: InputEventKey = _get_key_event(action)
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.device = old.device
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)
	for other: InputEvent in events:
		if other != old:
			InputMap.action_add_event(action, other)


func _apply() -> void:
	_set_bus_volume(MUSIC_BUS, music_volume)
	_set_bus_volume(EFFECTS_BUS, effects_volume)
	_save()
	changed.emit()


func _set_bus_volume(bus: StringName, volume: int) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, volume == 0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume / 100.0, 0.001)))


func _load() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(save_path) != OK:
		return
	music_volume = clampi(int(file.get_value("audio", "music", 100)), 0, 100)
	effects_volume = clampi(int(file.get_value("audio", "effects", 100)), 0, 100)
	shake = bool(file.get_value("comfort", "shake", true))
	dark_scenery = bool(file.get_value("comfort", "dark_scenery", false))
	for action: StringName in ACTIONS:
		var key: int = int(file.get_value("keys", action, _default_keys[action]))
		if key != get_key(action):
			_bind(action, key as Key)
	_apply()


func _save() -> void:
	if save_path.is_empty():
		return
	var file: ConfigFile = ConfigFile.new()
	file.set_value("audio", "music", music_volume)
	file.set_value("audio", "effects", effects_volume)
	file.set_value("comfort", "shake", shake)
	file.set_value("comfort", "dark_scenery", dark_scenery)
	for action: StringName in ACTIONS:
		if not is_default_key(action):
			file.set_value("keys", action, int(get_key(action)))
	file.save(save_path)
