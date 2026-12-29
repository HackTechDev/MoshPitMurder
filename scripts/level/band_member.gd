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

@export_group("Chute")
## Deux images : en l'air, puis à terre. Vide pour un musicien qui ne tombe jamais.
@export var dive_sheet: Texture2D
@export var dive_sprite_offset: Vector2 = Vector2(-20.0, -34.0)
@export_range(0.0, 10.0, 0.05, "suffix:s") var stumble_duration: float = 0.5
@export_range(0.05, 10.0, 0.05, "suffix:s") var dive_duration: float = 0.35
@export_range(0.0, 20.0, 0.1, "suffix:s") var lying_duration: float = 1.6
@export_range(0.05, 10.0, 0.05, "suffix:s") var climb_duration: float = 0.7

var _time: float = 0.0
## Vrai pendant une chute, jusqu'au retour sur scène.
var _is_diving: bool = false


func _ready() -> void:
	ConcertManager.song_started.connect(_on_phase_changed)
	ConcertManager.song_ended.connect(_on_phase_changed)


func _process(delta: float) -> void:
	if _is_diving:
		return
	_time += delta * (warning_speed if ConcertManager.is_song_ending() else 1.0)
	var playing: bool = (
		ConcertManager.is_song_playing() or (plays_solo and ConcertManager.is_solo())
	)
	var frames: PackedInt32Array = play_frames if playing else rest_frames
	var fps: float = play_fps if playing else rest_fps
	frame = frames[int(_time * fps) % frames.size()]


func _on_phase_changed() -> void:
	_time = 0.0


func is_diving() -> bool:
	return _is_diving


## Trébuche, puis tombe de scène. « pick_target » choisit le point de chute au moment du saut,
## « on_landed » est appelée à l'arrivée. Le musicien remonte ensuite et reprend sa place.
func dive(pick_target: Callable, on_landed: Callable) -> void:
	_is_diving = true
	var home: Vector2 = global_position
	var stage_sheet: Texture2D = texture
	var stage_frames: int = hframes
	var stage_offset: Vector2 = offset
	var stumble: Tween = create_tween()
	for i: int in 4:
		stumble.tween_property(self, "position:x", position.x + (3.0 if i % 2 == 0 else -3.0),
			stumble_duration / 4.0)
	await stumble.finished
	frame = 0
	texture = dive_sheet
	hframes = 2
	offset = dive_sprite_offset
	# Il tombe par-dessus le public.
	z_index = 1
	var fall: Tween = create_tween()
	fall.tween_property(self, "global_position", pick_target.call(), dive_duration)
	await fall.finished
	frame = 1
	on_landed.call()
	await get_tree().create_timer(lying_duration, false).timeout
	frame = 0
	texture = stage_sheet
	hframes = stage_frames
	offset = stage_offset
	var climb: Tween = create_tween()
	climb.tween_property(self, "global_position", home, climb_duration)
	await climb.finished
	z_index = 0
	_is_diving = false
