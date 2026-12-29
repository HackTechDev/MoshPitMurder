class_name Hud
extends CanvasLayer
## Interface de jeu : concert, cibles, alerte de police et fin de partie.
## Reste active pendant la pause pour permettre de relancer la partie.

signal restart_requested

@export var police_dispatcher: PoliceDispatcher
@export var level: Level

@export_group("Jauge du concert")
@export var song_fill: Texture2D
@export var silence_fill: Texture2D
@export var song_icon: Texture2D
@export var silence_icon: Texture2D

## Durée d'affichage du groupe et du titre au début d'un morceau.
@export_range(0.0, 30.0, 0.5, "suffix:s") var title_duration: float = 5.0
## Clignotements par seconde à la fin d'un morceau.
@export_range(0.5, 10.0, 0.5) var blink_speed: float = 2.0
@export var blink_color: Color = Color(1.6, 1.5, 1.0)

## Largeur maximale du texte « Groupe - Titre » : au-delà, il est coupé et ne couvre pas la sortie.
@export_range(50.0, 600.0, 1.0, "suffix:px") var song_text_width: float = 255.0

@export_group("Alerte de police")
## Nombre de changements par seconde du gyrophare.
@export_range(0.5, 20.0, 0.5) var siren_speed: float = 4.0

var _siren_time: float = 0.0

@onready var _concert_gauge: TextureProgressBar = $ConcertGauge
@onready var _concert_label: Label = $ConcertGauge/Label
@onready var _concert_icon: TextureRect = $ConcertIcon
@onready var _announcement: Label = $Announcement
@onready var _song: Control = $Song
@onready var _song_label: Label = $Song/Label
@onready var _targets_label: Label = $Targets/Label
@onready var _tools_label: Label = $Tools/Label
@onready var _police: Control = $Police
@onready var _police_label: Label = $Police/Label
@onready var _siren: Sprite2D = $Police/Siren
@onready var _result: Control = $Result
@onready var _poster: EndPoster = $Result/Panel
@onready var _result_label: Label = $Result/Panel/Title
@onready var _clue: Control = $Clue
@onready var _clue_label: Label = $Clue/Label


func _ready() -> void:
	$Result/Panel/Key.texture = KeyCaps.get_texture(&"restart")
	UserSettings.changed.connect(func() -> void:
		$Result/Panel/Key.texture = KeyCaps.get_texture(&"restart")
	)
	_poster.saved.connect(func(message: String) -> void: _announcement.text = message)


func _process(delta: float) -> void:
	var playing: bool = ConcertManager.is_song_playing()
	var time_left: float = ConcertManager.get_time_left()
	_concert_gauge.max_value = ConcertManager.get_phase_duration()
	_concert_gauge.value = time_left
	_concert_gauge.texture_progress = song_fill if playing else silence_fill
	_concert_icon.texture = song_icon if playing else silence_icon
	_concert_label.text = _get_concert_text(ceili(time_left))
	# L'écran de fin affiche ses propres messages.
	if not _result.visible:
		_update_announcement(playing)
	_update_song(playing)
	_clue_label.text = level.get_clue()
	_clue.visible = not _clue_label.text.is_empty()
	_update_police(delta)
	_update_tools()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		restart_requested.emit()
	elif _result.visible and event.is_action_pressed("new_game"):
		# La fenêtre de départ permet de choisir une autre partie.
		get_viewport().set_input_as_handled()
		IntroDialog.already_shown = false
		restart_requested.emit()
	elif _result.visible and event.is_action_pressed("save_poster"):
		get_viewport().set_input_as_handled()
		_poster.save_image()


func show_targets(killed: int, total: int) -> void:
	_targets_label.text = "%d / %d" % [killed, total]


func show_result(victory: bool, title: String = "") -> void:
	_announcement.text = ""
	_poster.fill(victory, title)
	_result.show()


func _get_concert_text(seconds: int) -> String:
	if ConcertManager.is_over():
		return "Fin du concert"
	if ConcertManager.is_pogo():
		return "Pogo !  %d s" % seconds
	if ConcertManager.is_wall_of_death():
		return "Wall of death !"
	if ConcertManager.is_solo():
		return "Solo de batterie !"
	if ConcertManager.is_last_silence():
		return "Dernier silence  %d s" % seconds
	if ConcertManager.is_song_playing():
		return "Morceau %d/%d  %d s" % [
			ConcertManager.get_song_number(), ConcertManager.get_song_count(), seconds
		]
	return "Silence  %d s" % seconds


## Titre au début d'un morceau, jauge clignotante à la fin, et indication pour le rappel.
func _update_announcement(playing: bool) -> void:
	var song: SongInfo = ConcertManager.get_song()
	var elapsed: float = ConcertManager.get_elapsed_time()
	if level.can_ask_encore():
		_announcement.text = "Headbang dans la fosse pour un rappel !"
	elif playing and elapsed >= 0.0 and elapsed <= title_duration and not song.title.is_empty():
		_announcement.text = song.get_announcement()
	else:
		_announcement.text = ""
	var blink: bool = ConcertManager.is_song_ending() and fmod(elapsed * blink_speed, 1.0) < 0.5
	_concert_gauge.modulate = blink_color if blink else Color.WHITE


## Groupe et titre, visibles pendant tout le morceau. Le cadre suit la longueur du texte.
func _update_song(playing: bool) -> void:
	var song: SongInfo = ConcertManager.get_song()
	_song.visible = playing and song != null and not song.title.is_empty()
	if not _song.visible or _song_label.text == song.get_full_title():
		return
	_song_label.text = song.get_full_title()
	var font: Font = _song_label.get_theme_font(&"font")
	var font_size: int = _song_label.get_theme_font_size(&"font_size")
	var width: float = font.get_string_size(
		_song_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size
	).x
	_song_label.size.x = ceilf(minf(width + 1.0, song_text_width))
	# Même marge à droite que dans les autres cadres.
	_song.size.x = _song_label.position.x + _song_label.size.x + 5.0


## Ce qu'il reste au joueur, avec la touche correspondante.
func _update_tools() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_tools_label.text = "%s canettes %d  %s tenue %d  %s appel %d" % [
		UserSettings.get_key_name(&"throw"), player.get_cans_left(),
		UserSettings.get_key_name(&"change_outfit"), int(player.has_spare_outfit()),
		UserSettings.get_key_name(&"false_call"), player.get_calls_left(),
	]


func _update_police(delta: float) -> void:
	_police_label.text = _get_police_text()
	_police.visible = not _police_label.text.is_empty()
	_siren_time += delta
	_siren.frame = int(_siren_time * siren_speed) % _siren.hframes


func _get_police_text() -> String:
	var parts: PackedStringArray = PackedStringArray()
	if police_dispatcher.is_killer_identified():
		parts.append("Identifié !")
	var arrival: float = police_dispatcher.get_next_arrival()
	if arrival >= 0.0:
		parts.append("Police : %d s" % ceili(arrival))
	return "  ".join(parts)
