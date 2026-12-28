class_name LeaveState
extends NpcState
## LEAVE : le concert est fini, le PNJ rentre chez lui par la sortie.


func enter() -> void:
	npc.say(&"leave")
	npc.move_to(get_tree().get_first_node_in_group(&"exit").global_position)


func exit() -> void:
	npc.stop()


func physics_update(_delta: float) -> void:
	var exit_point: Node2D = get_tree().get_first_node_in_group(&"exit")
	if npc.global_position.distance_to(exit_point.global_position) <= npc.stats.leave_distance:
		npc.leave()
	elif npc.is_stuck() or not npc.is_moving():
		npc.move_to(exit_point.global_position)
