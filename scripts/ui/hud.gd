class_name Hud
extends CanvasLayer
## Interface de jeu : concert, cibles, alerte de police et fin de partie.
## Reste active pendant la pause pour permettre de relancer la partie.

signal restart_requested

@export var police_dispatcher: PoliceDispatcher

@export_group("Jauge du concert")
@export var song_fill: Texture2D
@export var silence_fill: Texture2D
@export var song_icon: Texture2D
@export var silence_icon: Texture2D

@export_group("Alerte de police")
## Nombre de changements par seconde du gyrophare.
@export_range(0.5, 20.0, 0.5) var siren_speed: float = 4.0

@export_group("Fin de partie")
@export var victory_color: Color = Color(0.5, 1.0, 0.5)
@export var defeat_color: Color = Color(1.0, 0.35, 0.3)

var _siren_time: float = 0.0

@onready var _concert_gauge: TextureProgressBar = $ConcertGauge
@onready var _concert_label: Label = $ConcertGauge/Label
@onready var _concert_icon: TextureRect = $ConcertIcon
@onready var _targets_label: Label = $Targets/Label
@onready var _police: Control = $Police
@onready var _police_label: Label = $Police/Label
@onready var _siren: Sprite2D = $Police/Siren
@onready var _result: Control = $Result
@onready var _result_label: Label = $Result/Panel/Title


func _process(delta: float) -> void:
	var playing: bool = ConcertManager.is_song_playing()
	var time_left: float = ConcertManager.get_time_left()
	_concert_gauge.max_value = ConcertManager.get_phase_duration()
	_concert_gauge.value = time_left
	_concert_gauge.texture_progress = song_fill if playing else silence_fill
	_concert_icon.texture = song_icon if playing else silence_icon
	_concert_label.text = "%s  %d s" % ["Morceau" if playing else "Silence", ceili(time_left)]
	_update_police(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		restart_requested.emit()


func show_targets(killed: int, total: int) -> void:
	_targets_label.text = "%d / %d" % [killed, total]


func show_result(victory: bool) -> void:
	_result_label.text = "Victoire" if victory else "Arrêté !"
	_result_label.modulate = victory_color if victory else defeat_color
	_result.show()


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
