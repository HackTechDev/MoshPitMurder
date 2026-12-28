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
		_start_pause()
		_pick_destination()


func _start_pause() -> void:
	_pause_left = randf_range(npc.stats.min_pause, npc.stats.max_pause)


func _pick_destination() -> void:
	if npc.wander_in_toilets and _pick_toilet():
		npc.change_state(^"UseToilet")
	elif npc.wander_in_toilets:
		npc.move_to_zone(CrowdZone.Kind.TOILETS)
	elif _should_join_friend():
		var offset: Vector2 = Vector2.from_angle(randf() * TAU) * npc.stats.friend_distance
		npc.move_to(npc.friend.global_position + offset)
	else:
		npc.move_to(
			NavigationUtils.random_reachable_point(npc.get_navigation_map(), npc.global_position)
		)


func _should_join_friend() -> bool:
	return is_instance_valid(npc.friend) and randf() < npc.stats.friend_follow_chance


## Choisit une cabine libre, ou une file d'attente. Faux si le PNJ n'en a pas envie, ou s'il n'y en a pas.
func _pick_toilet() -> bool:
	if randf() >= npc.stats.toilet_chance:
		return false
	var free_toilets: Array[Node] = get_tree().get_nodes_in_group(&"hiding_spots").filter(
		func(spot: HidingSpot) -> bool: return spot.is_toilet and spot.has_queue_room(npc.stats.max_queue)
	)
	if free_toilets.is_empty():
		return false
	npc.toilet = free_toilets.pick_random()
	return true
