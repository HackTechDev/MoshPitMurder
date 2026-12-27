extends Node
## Autoload « AudioManager » : musique pendant les morceaux, foule pendant les silences,
## et bruitages.

const BANK: SoundBank = preload("res://resources/sound_bank.tres")
const SILENT_DB: float = -60.0
const QUIT_DELAY: float = 0.15

var _music: AudioStreamPlayer
var _crowd: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _playlist: Array[AudioStream] = []
var _last_played: Dictionary[StringName, int] = {}
var _crowd_tween: Tween


func _ready() -> void:
	get_tree().auto_accept_quit = false
	process_mode = PROCESS_MODE_ALWAYS
	# Musique et foule s'arrêtent avec la partie, les bruitages de fin restent audibles.
	_music = _create_player(&"Music", BANK.song_volume, PROCESS_MODE_PAUSABLE)
	_crowd = _create_player(&"Music", BANK.crowd_volume, PROCESS_MODE_PAUSABLE)
	_crowd.stream = BANK.crowd
	for i: int in BANK.max_voices:
		_voices.append(_create_player(&"SFX", BANK.effects_volume, PROCESS_MODE_ALWAYS))
	ConcertManager.song_started.connect(_on_song_started)
	ConcertManager.song_ended.connect(_on_song_ended)


## À la fermeture de la fenêtre, laisse au moteur audio le temps de libérer les sons.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_all()
		await get_tree().create_timer(QUIT_DELAY, true, false, true).timeout
		get_tree().quit()


## Joue un bruitage de la banque.
func play(effect: StringName) -> void:
	var stream: AudioStream = BANK.effects.get(effect)
	if stream == null:
		push_warning("Bruitage inconnu : %s" % effect)
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_played.get(effect, -1000000) < BANK.min_repeat_delay * 1000.0:
		return
	_last_played[effect] = now
	var voice: AudioStreamPlayer = _get_free_voice()
	voice.stream = stream
	voice.play()


## Joue l'un des bruitages au hasard.
func play_random(effects: Array[StringName]) -> void:
	play(effects.pick_random())


## Coupe tout, avant de relancer une partie.
func stop_all() -> void:
	_music.stop()
	_crowd.stop()
	for voice: AudioStreamPlayer in _voices:
		voice.stop()


func _create_player(bus: StringName, volume: float, mode: ProcessMode) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	player.volume_db = volume
	player.process_mode = mode
	add_child(player)
	return player


## Voix libre, sinon celle qui joue depuis le plus longtemps : un son important n'est
## jamais perdu dans la cohue.
func _get_free_voice() -> AudioStreamPlayer:
	var oldest: AudioStreamPlayer = _voices[0]
	for voice: AudioStreamPlayer in _voices:
		if not voice.playing:
			return voice
		if voice.get_playback_position() > oldest.get_playback_position():
			oldest = voice
	return oldest


func _next_song() -> AudioStream:
	if _playlist.is_empty():
		_playlist = BANK.songs.duplicate()
		_playlist.shuffle()
		# Pas deux fois le même morceau de suite.
		if _playlist.size() > 1 and _playlist[0] == _music.stream:
			_playlist.append(_playlist.pop_front())
	return _playlist.pop_front()


func _on_song_started() -> void:
	_stop_crowd()
	if BANK.songs.is_empty():
		return
	_music.stream = _next_song()
	_music.play()
	play(&"cheer")


func _on_song_ended() -> void:
	_music.stop()
	play(&"song_end")
	_crowd.volume_db = SILENT_DB
	_crowd.play()
	_crowd_tween = _crowd.create_tween()
	_crowd_tween.tween_property(_crowd, "volume_db", BANK.crowd_volume, BANK.crowd_fade)


func _stop_crowd() -> void:
	if _crowd_tween != null:
		_crowd_tween.kill()
	_crowd.stop()
