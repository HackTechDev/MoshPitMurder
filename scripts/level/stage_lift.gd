class_name StageLift
extends StaticBody2D
## Monte-charge ouvert : qui y tombe disparaît. Le plateau remonte ensuite pour un moment.

enum Step { OPEN, UP }

@onready var _sprite: Sprite2D = $Sprite
@onready var _hazard: Hazard = $Hazard


func _process(_delta: float) -> void:
	_sprite.frame = Step.OPEN if _hazard.is_ready() else Step.UP
