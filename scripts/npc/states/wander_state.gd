class_name WanderState
extends NpcState
## WANDER : le PNJ marche vers un point au hasard, fait une pause, puis recommence.

var _pause_left: float = 0.0
var _stuck_time: float = 0.0
var _last_progress_position: Vector2


func enter() -> void:
	# Pause initiale aléatoire, pour que les PNJ ne partent pas tous en même temps.
	_start_pause()


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moving():
		_check_progress(delta)
		return
	_pause_left -= delta
	if _pause_left <= 0.0:
		_pick_destination()
		_start_pause()


func _start_pause() -> void:
	_pause_left = randf_range(npc.stats.min_pause, npc.stats.max_pause)


func _pick_destination() -> void:
	npc.move_to(NavigationUtils.random_reachable_point(npc.get_navigation_map(), npc.global_position))
	_stuck_time = 0.0
	_last_progress_position = npc.global_position


## Change de destination si la foule bloque le passage.
func _check_progress(delta: float) -> void:
	if npc.global_position.distance_to(_last_progress_position) >= npc.stats.stuck_distance:
		_last_progress_position = npc.global_position
		_stuck_time = 0.0
		return
	_stuck_time += delta
	if _stuck_time >= npc.stats.stuck_timeout:
		_pick_destination()
