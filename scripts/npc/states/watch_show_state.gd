class_name WatchShowState
extends NpcState
## WATCH_SHOW : le PNJ rejoint la fosse et regarde la scène jusqu'à la fin du morceau.


func enter() -> void:
	npc.move_to_zone(CrowdZone.Kind.PIT)


func exit() -> void:
	npc.stop()


func physics_update(_delta: float) -> void:
	if npc.is_moving():
		# Fosse bondée : on reste là où l'on est arrivé.
		if npc.is_stuck():
			npc.stop()
		return
	npc.face_zone_direction()
	# Sans musique, plus personne ne secoue la tête.
	npc.idle_action = &"headbang" if ConcertManager.is_song_playing() else &"idle"
