class_name Campfire
extends StaticBody2D
## Feu de camp : un obstacle bas, qui ne cache rien.

@export_range(1.0, 30.0, 0.5) var frames_per_second: float = 6.0

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite


func _process(delta: float) -> void:
	_time += delta
	_sprite.frame = int(_time * frames_per_second) % _sprite.hframes
