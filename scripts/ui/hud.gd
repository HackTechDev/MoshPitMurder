class_name Hud
extends CanvasLayer
## Interface de jeu : jauge du morceau ou du silence en cours.

@export var song_color: Color = Color(0.85, 0.2, 0.25)
@export var silence_color: Color = Color(0.35, 0.65, 0.9)

@onready var _concert_gauge: ProgressBar = $ConcertGauge
@onready var _concert_label: Label = $ConcertGauge/Label


func _process(_delta: float) -> void:
	var playing: bool = ConcertManager.is_song_playing()
	var time_left: float = ConcertManager.get_time_left()
	_concert_gauge.max_value = ConcertManager.get_phase_duration()
	_concert_gauge.value = time_left
	_concert_gauge.self_modulate = song_color if playing else silence_color
	_concert_label.text = "%s  %d s" % ["MORCEAU" if playing else "SILENCE", ceili(time_left)]
