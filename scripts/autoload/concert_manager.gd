extends Node
## Autoload « ConcertManager » : alternance entre morceaux et silences, pogos et solos.
## Le concert compte un nombre fixe de morceaux, plus un rappel éventuel.

signal song_started
signal song_ended
## Dernier silence écoulé sans rappel : le public rentre chez lui.
signal concert_ended
signal solo_started

const SETTINGS: ConcertSettings = preload("res://resources/concert_settings.tres")

## Choisit la prochaine chanson (SongInfo). Fournie par AudioManager.
var song_provider: Callable

var _song: SongInfo = SongInfo.new()
var _song_playing: bool = true
var _time_left: float = SETTINGS.song_duration
var _song_number: int = 1
var _song_count: int = SETTINGS.song_count
var _encore_played: bool = false
var _over: bool = false
var _wall_planned: bool = false
var _solo_planned: bool = false
var _solo_active: bool = false


func _physics_process(delta: float) -> void:
	if _over:
		return
	_time_left -= delta
	_update_solo()
	if _time_left > 0.0:
		return
	if _song_playing:
		_end_song()
	elif is_last_silence():
		_over = true
		_time_left = 0.0
		concert_ended.emit()
	else:
		_start_song()


## Relance le concert au début d'un morceau.
func restart() -> void:
	_song_number = 0
	_song_count = SETTINGS.song_count
	_encore_played = false
	_over = false
	_start_song()


## Coupe le morceau en cours : le silence commence tout de suite.
func cut_song() -> void:
	if _song_playing:
		_end_song()


## Fait reprendre la musique avant la fin du silence.
func skip_silence() -> void:
	if not _song_playing and not is_last_silence():
		_start_song()


## Vrai si un dernier morceau peut encore être obtenu.
func can_play_encore() -> bool:
	return is_last_silence() and not _over and not _encore_played


func play_encore() -> void:
	if can_play_encore():
		_encore_played = true
		_song_count += 1
		_start_song()


func is_song_playing() -> bool:
	return _song_playing


func is_over() -> bool:
	return _over


func is_last_silence() -> bool:
	return not _song_playing and _song_number >= _song_count


## Vrai quand la fosse se déchaîne : un meurtre dans la mêlée passe inaperçu.
func is_pogo() -> bool:
	return (
		_song_playing
		and _song.energy >= SETTINGS.pogo_energy
		and _is_in_window(SETTINGS.pogo_start, SETTINGS.pogo_duration)
	)


## Vrai quand la fosse s'ouvre en deux, juste avant un pogo.
func is_wall_of_death() -> bool:
	var start: float = SETTINGS.pogo_start - SETTINGS.wall_duration / get_phase_duration()
	return (
		_song_playing
		and _wall_planned
		and _song.energy >= SETTINGS.pogo_energy
		and _is_in_window(start, SETTINGS.wall_duration)
	)


## Vrai pendant un solo de batterie, qui couvre le bruit au milieu d'un silence.
func is_solo() -> bool:
	return _solo_active


## Vrai pendant les dernières secondes d'un morceau.
func is_song_ending() -> bool:
	return _song_playing and _time_left <= SETTINGS.warning_duration


func get_song() -> SongInfo:
	return _song


func get_song_number() -> int:
	return _song_number


func get_song_count() -> int:
	return _song_count


func get_time_left() -> float:
	return _time_left


## Temps écoulé depuis le début de la phase en cours.
func get_elapsed_time() -> float:
	return get_phase_duration() - _time_left


## Durée totale de la phase en cours (morceau ou silence).
func get_phase_duration() -> float:
	if not _song_playing:
		return SETTINGS.silence_duration
	return _song.duration if _song.duration > 0.0 else SETTINGS.song_duration


## Distance à laquelle un meurtre s'entend en ce moment.
func get_hearing_radius() -> float:
	if not _song_playing:
		return 0.0 if _solo_active else SETTINGS.silence_hearing_radius
	if _song.energy < SETTINGS.ballad_energy:
		return SETTINGS.ballad_hearing_radius
	return SETTINGS.song_hearing_radius


func _start_song() -> void:
	_song_playing = true
	_solo_active = false
	_wall_planned = randf() < SETTINGS.wall_chance
	_song_number += 1
	_song = song_provider.call() if song_provider.is_valid() else SongInfo.new()
	_time_left = get_phase_duration()
	song_started.emit()


func _end_song() -> void:
	_song_playing = false
	_time_left = get_phase_duration()
	_solo_planned = randf() < SETTINGS.solo_chance and not is_last_silence()
	song_ended.emit()


func _update_solo() -> void:
	var active: bool = (
		not _song_playing
		and _solo_planned
		and _is_in_window(SETTINGS.solo_start, SETTINGS.solo_duration)
	)
	if active and not _solo_active:
		solo_started.emit()
	_solo_active = active


## Vrai si la phase en cours se trouve dans une fenêtre qui commence à « start » (de 0 à 1).
func _is_in_window(start: float, duration: float) -> bool:
	var elapsed: float = get_elapsed_time() - start * get_phase_duration()
	return elapsed >= 0.0 and elapsed < duration
