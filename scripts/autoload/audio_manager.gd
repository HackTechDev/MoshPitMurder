extends Node
## Autoload « AudioManager » : musique pendant les morceaux, foule pendant les silences,
## et bruitages.

const BANK: SoundBank = preload("res://resources/sound_bank.tres")
const SILENT_DB: float = -60.0
const QUIT_DELAY: float = 0.15

var _music: AudioStreamPlayer
var _crowd: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
## Chansons du dossier « bands », sinon celles de la banque.
var _songs: Array[SongInfo] = []
var _playlist: Array[SongInfo] = []
var _song: SongInfo
## Endroit où la chanson en cours s'est arrêtée, en secondes.
var _song_position: float = 0.0
var _last_played: Dictionary[StringName, int] = {}
var _crowd_tween: Tween


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	# Musique et foule s'arrêtent avec la partie, les bruitages de fin restent audibles.
	_music = _create_player(&"Music", BANK.song_volume, PROCESS_MODE_PAUSABLE)
	_crowd = _create_player(&"Music", BANK.crowd_volume, PROCESS_MODE_PAUSABLE)
	_crowd.stream = BANK.crowd
	_load_songs(BandLibrary.get_default_folder())
	for i: int in BANK.max_voices:
		_voices.append(_create_player(&"SFX", BANK.effects_volume, PROCESS_MODE_ALWAYS))
	ConcertManager.song_provider = _choose_song
	ConcertManager.solo_started.connect(play.bind(&"drum_solo"))
	ConcertManager.song_started.connect(_on_song_started)
	ConcertManager.song_ended.connect(_on_song_ended)


## À appeler avant de quitter : laisse au moteur audio le temps de libérer les sons.
func shut_down() -> void:
	stop_all()
	await get_tree().create_timer(QUIT_DELAY, true, false, true).timeout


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
	_stop_music()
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


func _load_songs(folder: String) -> void:
	var library: BandLibrary = BandLibrary.read(folder)
	for problem: String in library.problems:
		push_warning("Dossier « %s » : %s" % [BandLibrary.FOLDER_NAME, problem])
	_songs = library.songs
	if _songs.is_empty():
		_use_bank_songs()
	_playlist.clear()


func _use_bank_songs() -> void:
	_playlist.clear()
	_songs = []
	for stream: AudioStream in BANK.songs:
		var song: SongInfo = SongInfo.new()
		song.stream = stream
		song.title = BANK.song_title
		song.band = BANK.song_band
		_songs.append(song)


func _stop_music() -> void:
	if _music.playing:
		_song_position = _music.get_playback_position()
	_music.stop()


## Chanson du prochain morceau. Une longue chanson continue tant qu'il en reste assez.
func _choose_song() -> SongInfo:
	if _songs.is_empty():
		return SongInfo.new()
	var needed: float = ConcertManager.SETTINGS.song_duration
	if _song != null and _song.duration > 0.0:
		needed = _song.duration
	if _song == null or _song.stream.get_length() - _song_position < needed:
		_song = _next_song()
		_song_position = 0.0
	return _song


func _next_song() -> SongInfo:
	if _playlist.is_empty():
		_playlist = _songs.duplicate()
		_playlist.shuffle()
		# Pas deux fois le même morceau de suite.
		if _playlist.size() > 1 and _playlist[0] == _song:
			_playlist.append(_playlist.pop_front())
	return _playlist.pop_front()


func _on_song_started() -> void:
	_stop_crowd()
	if _song == null:
		return
	_music.stream = _song.stream
	_music.play(_song_position)
	play(&"cheer")


func _on_song_ended() -> void:
	_stop_music()
	play(&"song_end")
	_crowd.volume_db = SILENT_DB
	_crowd.play()
	_crowd_tween = _crowd.create_tween()
	_crowd_tween.tween_property(_crowd, "volume_db", BANK.crowd_volume, BANK.crowd_fade)


func _stop_crowd() -> void:
	if _crowd_tween != null:
		_crowd_tween.kill()
	_crowd.stop()
