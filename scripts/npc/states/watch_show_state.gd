class_name WatchShowState
extends NpcState
## WATCH_SHOW : le PNJ rejoint la fosse et regarde la scène jusqu'à la fin du morceau.


var _mosh_time_left: float = 0.0
## Côté de la fosse choisi pour un wall of death : -1 à gauche, 1 à droite, 0 sans.
var _side: float = 0.0


func enter() -> void:
	_side = 0.0
	npc.move_to_zone(CrowdZone.Kind.PIT)


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moshing():
		if _side != 0.0:
			# La charge : chacun fonce vers l'autre côté.
			npc.move_to(_get_side_position(-_side), true)
			_side = 0.0
			_mosh_time_left = npc.stats.charge_duration
		_mosh(delta)
		return
	if ConcertManager.is_wall_of_death():
		if _side == 0.0:
			_side = signf(npc.global_position.x - _get_pit().get_center().x + 0.01)
			npc.move_to(_get_side_position(_side))
		elif not npc.is_moving():
			npc.face_towards(Vector2(_get_pit().get_center().x, npc.global_position.y))
			npc.idle_action = &"idle"
		return
	if npc.is_moving():
		# Fosse bondée : on reste là où l'on est arrivé.
		if npc.is_stuck():
			npc.stop()
		return
	npc.face_zone_direction()
	# Sans musique, plus personne ne secoue la tête.
	npc.idle_action = &"headbang" if ConcertManager.is_song_playing() else &"idle"


## Pogo : le PNJ fonce dans une direction au hasard, sans sortir de la fosse.
func _mosh(delta: float) -> void:
	_mosh_time_left -= delta
	if _mosh_time_left > 0.0:
		return
	_mosh_time_left = npc.stats.mosh_interval * randf_range(0.7, 1.3)
	var target: Vector2 = (
		npc.global_position + Vector2.from_angle(randf() * TAU) * npc.stats.mosh_distance
	)
	if CrowdZone.contains(get_tree(), CrowdZone.Kind.PIT, target):
		npc.move_to(target, true)


func _get_pit() -> Rect2:
	var pit: CrowdZone = get_tree().get_first_node_in_group(
		CrowdZone.group_name(CrowdZone.Kind.PIT)
	)
	return pit.get_global_rect()


## Point au hasard sur un bord de la fosse, à la hauteur du PNJ.
func _get_side_position(side: float) -> Vector2:
	var pit: Rect2 = _get_pit()
	var depth: float = randf_range(0.6, 0.95) * pit.size.x / 2.0
	return Vector2(pit.get_center().x + side * depth, npc.global_position.y)
