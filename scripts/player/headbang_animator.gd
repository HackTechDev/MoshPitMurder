class_name HeadbangAnimator
extends Node
## Fait hocher des éléments de haut en bas, par pixels entiers. Commun au joueur et aux PNJ.

## Éléments à animer (Control ou Node2D).
@export var targets: Array[Node] = []
@export_range(0, 10, 1, "suffix:px") var amplitude: int = 3
## Durée d'une demi-oscillation.
@export_range(0.05, 2.0, 0.05, "suffix:s") var interval: float = 0.2

var _active: bool = false
var _time: float = 0.0
var _current_offset: int = 0


func set_active(active: bool) -> void:
	if active == _active:
		return
	_active = active
	# Départ décalé : la foule ne hoche pas la tête d'un seul bloc.
	_time = randf() * interval
	if not active:
		_apply_offset(0)


func is_active() -> bool:
	return _active


func _process(delta: float) -> void:
	if not _active:
		return
	_time = fmod(_time + delta, interval * 2.0)
	_apply_offset(amplitude if _time >= interval else 0)


func _apply_offset(offset: int) -> void:
	for target: Node in targets:
		var position: Vector2 = target.get(&"position")
		position.y += offset - _current_offset
		target.set(&"position", position)
	_current_offset = offset
