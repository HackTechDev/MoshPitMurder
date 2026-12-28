class_name WatchShowState
extends NpcState
## WATCH_SHOW : le PNJ rejoint la fosse et regarde la scène jusqu'à la fin du morceau.


var _mosh_time_left: float = 0.0


func enter() -> void:
	npc.move_to_zone(CrowdZone.Kind.PIT)


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moshing():
		_mosh(delta)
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
