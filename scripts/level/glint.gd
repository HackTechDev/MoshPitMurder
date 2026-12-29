class_name Glint
extends Node2D
## Petit éclat qui passe de temps en temps sur un objet utilisable, pour le faire remarquer de loin.

## Temps entre deux éclats, et durée de chacun.
@export_range(0.1, 60.0, 0.1, "suffix:s") var interval: float = 3.5
@export_range(0.05, 5.0, 0.05, "suffix:s") var duration: float = 0.5
@export_range(1, 10) var size: int = 3
@export var color: Color = Color(1.0, 1.0, 0.85)

var _time: float = 0.0


func _ready() -> void:
	# Décalage aléatoire : les objets ne brillent pas tous ensemble.
	_time = randf() * interval


func _process(delta: float) -> void:
	_time = fmod(_time + delta, interval)
	queue_redraw()


## Étoile à quatre branches qui grandit puis rétrécit.
func _draw() -> void:
	if _time >= duration:
		return
	var reach: int = roundi(size * sin(PI * _time / duration))
	draw_rect(Rect2(-reach, 0, reach * 2 + 1, 1), color)
	draw_rect(Rect2(0, -reach, 1, reach * 2 + 1), color)
