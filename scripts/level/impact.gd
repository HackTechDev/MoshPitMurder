class_name Impact
extends Node2D
## Effets d'un meurtre : arrêt sur image très bref, secousse et éclaboussure.
## La secousse et l'arrêt se désactivent dans les réglages.


## Goutte projetée ; sa hauteur retombe jusqu'au sol.
class Drop:
	var position: Vector2
	var velocity: Vector2
	var height: float = 0.0
	var rise: float
	var size: float


@export_group("Arrêt sur image")
@export_range(0.0, 0.5, 0.01, "suffix:s") var stop_duration: float = 0.06
@export_range(0.0, 1.0, 0.01) var stop_time_scale: float = 0.05

@export_group("Secousse")
@export_range(0.0, 20.0, 0.5, "suffix:px") var shake_strength: float = 2.0
@export_range(0.0, 2.0, 0.01, "suffix:s") var shake_duration: float = 0.18

@export_group("Éclaboussure")
@export_range(0, 100) var drop_count: int = 14
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var drop_speed: float = 55.0
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var drop_rise: float = 75.0
@export_range(1.0, 1000.0, 1.0, "suffix:px/s²") var gravity: float = 320.0
## Hauteur du coup, au-dessus des pieds.
@export_range(0.0, 40.0, 1.0, "suffix:px") var hit_height: float = 11.0
@export var drop_color: Color = Color(0.69, 0.11, 0.17)

var _drops: Array[Drop] = []
var _shake_left: float = 0.0


func _process(delta: float) -> void:
	_update_shake(delta)
	if _drops.is_empty():
		return
	for drop: Drop in _drops:
		drop.position += drop.velocity * delta
		drop.rise -= gravity * delta
		drop.height += drop.rise * delta
	_drops = _drops.filter(func(drop: Drop) -> bool: return drop.height > -hit_height)
	queue_redraw()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	get_viewport().canvas_transform = Transform2D.IDENTITY


func _draw() -> void:
	for drop: Drop in _drops:
		var point: Vector2 = drop.position - Vector2(0.0, drop.height + hit_height)
		draw_rect(Rect2(point.round(), Vector2.ONE * drop.size), drop_color)


func hit(point: Vector2) -> void:
	for i: int in drop_count:
		var drop: Drop = Drop.new()
		drop.position = point
		drop.velocity = Vector2.from_angle(randf() * TAU) * drop_speed * randf_range(0.3, 1.0)
		drop.rise = drop_rise * randf_range(0.3, 1.0)
		drop.size = float(randi_range(1, 2))
		_drops.append(drop)
	queue_redraw()
	if not UserSettings.shake:
		return
	_shake_left = shake_duration
	if Engine.time_scale == 1.0 and stop_duration > 0.0:
		_stop_time()


func _stop_time() -> void:
	Engine.time_scale = stop_time_scale
	await get_tree().create_timer(stop_duration, true, false, true).timeout
	Engine.time_scale = 1.0


## Déplace toute la scène de quelques pixels entiers ; l'interface ne bouge pas.
func _update_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left -= delta
	var offset: Vector2 = Vector2.ZERO
	if _shake_left > 0.0:
		var strength: float = shake_strength * _shake_left / shake_duration
		offset = (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength).round()
	get_viewport().canvas_transform = Transform2D(0.0, offset)
