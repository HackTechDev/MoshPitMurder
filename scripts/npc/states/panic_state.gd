class_name PanicState
extends NpcState
## PANIC : le PNJ a démasqué le tueur, il court loin du danger.

var _time_left: float = 0.0


func enter() -> void:
	npc.killer_identified = not npc.is_following_panic
	npc.say(&"contagion" if npc.is_following_panic else &"panic")
	if npc.killer_identified and not ConcertManager.is_song_playing():
		_spread()
	_time_left = npc.stats.panic_duration
	AudioManager.play_random([&"scream_1", &"scream_2", &"scream_3"])
	_flee()


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		# Entraîné par les autres, il n'a rien à raconter.
		if npc.killer_identified:
			npc.change_state(^"CallPolice")
		else:
			npc.resume_routine()
	elif not npc.is_moving() or npc.is_stuck():
		_flee()


## Déjà en fuite : ne pas relancer le délai, sinon il n'appellerait jamais.
func on_killer_seen() -> void:
	npc.killer_identified = true


## Un PNJ en fuite ne s'arrête pas pour regarder un corps.
func on_body_seen(_body: Npc) -> void:
	pass


## Pendant un silence, les voisins entendent le cri et fuient aussi.
func _spread() -> void:
	for other: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if (
			other != npc
			and other.global_position.distance_to(npc.global_position) <= npc.stats.contagion_radius
		):
			other.catch_panic(npc.threat_position)


## Court vers le plus éloigné de quelques points accessibles tirés au hasard.
func _flee() -> void:
	var best_point: Vector2 = npc.global_position
	var best_distance: float = -1.0
	for i: int in npc.stats.flee_candidates:
		var point: Vector2 = NavigationUtils.random_reachable_point(
			npc.get_navigation_map(), npc.global_position
		)
		var distance: float = point.distance_to(npc.threat_position)
		if distance > best_distance:
			best_distance = distance
			best_point = point
	npc.move_to(best_point, true)


func on_noise_heard(_source: Vector2) -> void:
	pass
