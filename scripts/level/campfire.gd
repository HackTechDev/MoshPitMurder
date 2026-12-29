class_name Campfire
extends StaticBody2D
## Feu de camp : un obstacle bas, qui ne cache rien. On vient s'y réchauffer, et on peut y tomber.

@export_range(1.0, 30.0, 0.5) var frames_per_second: float = 6.0

## Éclat des flammes quand quelqu'un y tombe, et temps pour se calmer.
@export var flare_color: Color = Color(3.0, 2.4, 1.6)
@export_range(0.0, 10.0, 0.1, "suffix:s") var flare_duration: float = 1.2

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _calm_color: Color = _sprite.modulate


func _ready() -> void:
	$Hazard.received.connect(_flare)


func _process(delta: float) -> void:
	_time += delta
	_sprite.frame = int(_time * frames_per_second) % _sprite.hframes


func _flare(_point: Vector2) -> void:
	_sprite.modulate = flare_color
	create_tween().tween_property(_sprite, "modulate", _calm_color, flare_duration)
