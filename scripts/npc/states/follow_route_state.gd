class_name FollowRouteState
extends NpcState
## FOLLOW_ROUTE : la cible fait sa ronde, toujours dans le même ordre, quelle que soit la musique.
## Interrompue, elle reprend là où elle en était.

var _time_left: float = 0.0


func enter() -> void:
	_go_to_stop()


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moving():
		# La place est prise : elle s'arrête à côté.
		if npc.is_stuck():
			npc.stop()
		return
	_act()
	_time_left -= delta
	if _time_left <= 0.0:
		_finish_stop()


func _go_to_stop() -> void:
	npc.idle_action = &"idle"
	_time_left = randf_range(npc.route.min_stop, npc.route.max_stop)
	npc.move_to(npc.route.get_stop(npc.route_index), false, npc.route.walk_speed)


## À l'arrêt, elle fait comme tout le monde : boire au bar, secouer la tête devant la scène.
func _act() -> void:
	npc.idle_action = &"idle"
	if _is_in(CrowdZone.Kind.BAR):
		npc.idle_action = &"drink"
	elif _is_in(CrowdZone.Kind.PIT) and ConcertManager.is_song_playing():
		npc.facing = Vector2.UP
		npc.idle_action = &"headbang"


func _finish_stop() -> void:
	npc.route_index = (npc.route_index + 1) % npc.route.get_stop_count()
	if _is_in(CrowdZone.Kind.BAR) and npc.drink_poison():
		return
	if _is_in(CrowdZone.Kind.TOILETS) and npc.pick_toilet():
		npc.change_state(^"UseToilet")
		return
	_go_to_stop()


func _is_in(kind: CrowdZone.Kind) -> bool:
	return CrowdZone.contains(get_tree(), kind, npc.global_position)
