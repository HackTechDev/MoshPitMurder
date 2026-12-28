class_name BandMember
extends Sprite2D
## Musicien sur scène : il joue pendant les morceaux et souffle pendant les silences.
## Purement décoratif : ni témoin, ni victime.

## Cases de la planche jouées en boucle pendant un morceau.
@export var play_frames: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
@export_range(0.1, 30.0, 0.1, "suffix:img/s") var play_fps: float = 5.0
## Cases jouées en boucle pendant un silence.
@export var rest_frames: PackedInt32Array = PackedInt32Array([4, 4, 5, 4])
@export_range(0.1, 30.0, 0.1, "suffix:img/s") var rest_fps: float = 0.8

## Cadence pendant les dernières secondes d'un morceau, par rapport à la normale.
@export_range(0.1, 10.0, 0.1) var warning_speed: float = 1.0
## Vrai si ce musicien joue les solos pendant les silences.
@export var plays_solo: bool = false

var _time: float = 0.0


func _ready() -> void:
	ConcertManager.song_started.connect(_on_phase_changed)
	ConcertManager.song_ended.connect(_on_phase_changed)


func _process(delta: float) -> void:
	_time += delta * (warning_speed if ConcertManager.is_song_ending() else 1.0)
	var playing: bool = (
		ConcertManager.is_song_playing() or (plays_solo and ConcertManager.is_solo())
	)
	var frames: PackedInt32Array = play_frames if playing else rest_frames
	var fps: float = play_fps if playing else rest_fps
	frame = frames[int(_time * fps) % frames.size()]


func _on_phase_changed() -> void:
	_time = 0.0
