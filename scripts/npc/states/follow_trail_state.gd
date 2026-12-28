class_name FollowTrailState
extends NpcState
## FOLLOW_TRAIL : le PNJ suit des gouttes de sang jusqu'au bout.
## Si elles mènent à une cachette occupée, il l'ouvre et découvre le corps.

var _index: int = 0


func enter() -> void:
	_index = npc.trail_index
	AudioManager.play(&"huh")
	npc.move_to(npc.trail.points[_index])


func exit() -> void:
	npc.stop()


func physics_update(_delta: float) -> void:
	if npc.is_moving() and not npc.is_stuck():
		return
	_index += 1
	if _index < npc.trail.points.size():
		npc.move_to(npc.trail.points[_index])
		return
	npc.stop()
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		if spot.has_body() and spot.get_distance_to(npc.global_position) <= npc.stats.trail_end_distance:
			npc.discover_hidden_body(spot)
			return
	npc.resume_routine()
