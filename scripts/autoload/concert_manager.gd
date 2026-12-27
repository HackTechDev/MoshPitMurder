extends Node
## Autoload « ConcertManager » : alternance entre morceaux et silences.

signal song_started
signal song_ended

const SETTINGS: ConcertSettings = preload("res://resources/concert_settings.tres")

var _song_playing: bool = true
var _time_left: float = SETTINGS.song_duration


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if _time_left > 0.0:
		return
	_song_playing = not _song_playing
	_time_left += get_phase_duration()
	if _song_playing:
		song_started.emit()
	else:
		song_ended.emit()


## Relance le concert au début d'un morceau.
func restart() -> void:
	_song_playing = true
	_time_left = SETTINGS.song_duration
	song_started.emit()


func is_song_playing() -> bool:
	return _song_playing


func get_time_left() -> float:
	return _time_left


## Durée totale de la phase en cours (morceau ou silence).
func get_phase_duration() -> float:
	return SETTINGS.song_duration if _song_playing else SETTINGS.silence_duration


## Distance à laquelle un meurtre s'entend en ce moment.
func get_hearing_radius() -> float:
	return SETTINGS.song_hearing_radius if _song_playing else SETTINGS.silence_hearing_radius
