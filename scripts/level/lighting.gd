class_name Lighting
extends CanvasModulate
## Lumière du festival : vive pendant un morceau, terne pendant un silence.

## Teinte du lieu, multipliée par celle du concert : la nuit au camping, par exemple.
@export var base_color: Color = Color.WHITE
@export var song_color: Color = Color(1.0, 0.98, 1.0)
@export var silence_color: Color = Color(0.74, 0.76, 0.84)
@export_range(0.0, 10.0, 0.1, "suffix:s") var transition: float = 0.8

@export_group("Décor sombre")
## Assombri à la demande du joueur, pour faire ressortir les personnages.
@export var scenery: Array[CanvasItem] = []
@export var dark_color: Color = Color(0.5, 0.5, 0.55)


func _ready() -> void:
	color = _get_target()
	UserSettings.changed.connect(_update_scenery)
	_update_scenery()


func _process(delta: float) -> void:
	color = color.lerp(_get_target(), minf(delta * 3.0 / maxf(transition, 0.01), 1.0))


func _get_target() -> Color:
	return base_color * (song_color if ConcertManager.is_song_playing() else silence_color)


func _update_scenery() -> void:
	for item: CanvasItem in scenery:
		item.modulate = dark_color if UserSettings.dark_scenery else Color.WHITE
