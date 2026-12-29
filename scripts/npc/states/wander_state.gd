class_name WanderState
extends NpcState
## WANDER : le PNJ marche vers un point au hasard, fait une pause, puis recommence.
## Il reste aux toilettes si c'est là qu'il est allé pendant le silence.

var _pause_left: float = 0.0
## Curiosité que le PNJ regarde ou va regarder, ou null.
var _attraction: Attraction


func enter() -> void:
	# Pause initiale aléatoire, pour que les PNJ ne partent pas tous en même temps.
	_start_pause()


func exit() -> void:
	_leave_attraction()
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moving():
		# La foule bloque le passage : on change de destination.
		if npc.is_stuck():
			_pick_destination()
		return
	if _attraction != null:
		npc.face_towards(_attraction.global_position)
	_pause_left -= delta
	if _pause_left <= 0.0:
		if _wants_to_swim():
			npc.change_state(^"Swim")
			return
		_start_pause()
		_pick_destination()


func _start_pause() -> void:
	_pause_left = randf_range(npc.stats.min_pause, npc.stats.max_pause)


func _pick_destination() -> void:
	_leave_attraction()
	if npc.wander_in_toilets and _pick_toilet():
		npc.change_state(^"UseToilet")
	elif npc.wander_in_toilets:
		npc.move_to_zone(CrowdZone.Kind.TOILETS)
	elif randf() < npc.stats.attraction_chance and _visit_attraction():
		_pause_left = randf_range(npc.stats.min_visit, npc.stats.max_visit)
	elif _should_join_friend():
		var offset: Vector2 = Vector2.from_angle(randf() * TAU) * npc.stats.friend_distance
		npc.move_to(npc.friend.global_position + offset)
	else:
		npc.move_to(
			NavigationUtils.random_reachable_point(npc.get_navigation_map(), npc.global_position)
		)


## Au bord d'une piscine propre, l'envie de plonger peut le prendre.
func _wants_to_swim() -> bool:
	return (
		_attraction != null
		and _attraction.pool != null
		and not _attraction.pool.is_acid()
		and randf() < npc.stats.swim_chance
	)


## Se dirige vers une curiosité au hasard. Faux s'il n'y a plus de place.
func _visit_attraction() -> bool:
	var attractions: Array[Node] = get_tree().get_nodes_in_group(&"attractions")
	if attractions.is_empty():
		return false
	var attraction: Attraction = attractions.pick_random()
	var spot: Vector2 = attraction.reserve(npc)
	if not spot.is_finite():
		return false
	_attraction = attraction
	npc.move_to(spot)
	return true


func _leave_attraction() -> void:
	if _attraction != null:
		_attraction.release(npc)
		_attraction = null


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
