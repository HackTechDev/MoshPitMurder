class_name WanderState
extends NpcState
## WANDER : le PNJ marche vers un point au hasard, fait une pause, puis recommence.
## Il reste aux toilettes si c'est là qu'il est allé pendant le silence.

var _pause_left: float = 0.0


func enter() -> void:
	# Pause initiale aléatoire, pour que les PNJ ne partent pas tous en même temps.
	_start_pause()


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moving():
		# La foule bloque le passage : on change de destination.
		if npc.is_stuck():
			_pick_destination()
		return
	_pause_left -= delta
	if _pause_left <= 0.0:
		_pick_destination()
		_start_pause()


func _start_pause() -> void:
	_pause_left = randf_range(npc.stats.min_pause, npc.stats.max_pause)


func _pick_destination() -> void:
	if npc.wander_in_toilets:
		npc.move_to_zone(CrowdZone.Kind.TOILETS)
	else:
		npc.move_to(
			NavigationUtils.random_reachable_point(npc.get_navigation_map(), npc.global_position)
		)
