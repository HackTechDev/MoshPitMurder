class_name DrinkState
extends NpcState
## DRINK : le PNJ va boire un verre au bar. Certains ne tiennent pas l'alcool.

var _time_left: float = 0.0


func enter() -> void:
	_time_left = randf_range(npc.stats.min_drink_duration, npc.stats.max_drink_duration)
	npc.move_to_zone(CrowdZone.Kind.BAR)


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if npc.is_moving():
		if npc.is_stuck():
			npc.stop()
		return
	npc.face_zone_direction()
	npc.idle_action = &"drink"
	_time_left -= delta
	if _time_left <= 0.0:
		for trap: Node in get_tree().get_nodes_in_group(&"interactables"):
			if trap is PoisonTrap and trap.serve(npc):
				return
		if randf() < npc.stats.sleep_chance:
			npc.change_state(^"Sleep")
		elif npc.habit == Npc.Habit.BEER:
			npc.resume_routine()
		else:
			npc.change_state(^"Wander")
