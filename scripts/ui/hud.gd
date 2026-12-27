class_name Hud
extends CanvasLayer
## Interface de jeu : concert, cibles, alerte de police et fin de partie.
## Reste active pendant la pause pour permettre de relancer la partie.

signal restart_requested

@export var police_dispatcher: PoliceDispatcher

@export_group("Couleurs")
@export var song_color: Color = Color(0.85, 0.2, 0.25)
@export var silence_color: Color = Color(0.35, 0.65, 0.9)
@export var victory_color: Color = Color(0.4, 0.9, 0.45)
@export var defeat_color: Color = Color(1.0, 0.35, 0.3)

@onready var _concert_gauge: ProgressBar = $ConcertGauge
@onready var _concert_label: Label = $ConcertGauge/Label
@onready var _targets_label: Label = $TargetsLabel
@onready var _police_label: Label = $PoliceLabel
@onready var _result_panel: Control = $ResultPanel
@onready var _result_label: Label = $ResultPanel/ResultLabel


func _process(_delta: float) -> void:
	var playing: bool = ConcertManager.is_song_playing()
	var time_left: float = ConcertManager.get_time_left()
	_concert_gauge.max_value = ConcertManager.get_phase_duration()
	_concert_gauge.value = time_left
	_concert_gauge.self_modulate = song_color if playing else silence_color
	_concert_label.text = "%s  %d s" % ["MORCEAU" if playing else "SILENCE", ceili(time_left)]
	_police_label.text = _get_police_text()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		restart_requested.emit()


func show_targets(killed: int, total: int) -> void:
	_targets_label.text = "Cibles  %d / %d" % [killed, total]


func show_result(victory: bool) -> void:
	_result_label.text = "VICTOIRE" if victory else "ARRÊTÉ !"
	_result_label.modulate = victory_color if victory else defeat_color
	_result_panel.show()


func _get_police_text() -> String:
	var parts: PackedStringArray = PackedStringArray()
	if police_dispatcher.is_killer_identified():
		parts.append("IDENTIFIÉ !")
	var arrival: float = police_dispatcher.get_next_arrival()
	if arrival >= 0.0:
		parts.append("Police dans %d s" % ceili(arrival))
	return "  ".join(parts)
