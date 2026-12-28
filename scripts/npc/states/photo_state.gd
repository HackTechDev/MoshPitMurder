class_name PhotoState
extends NpcState
## PHOTO : le PNJ rejoint la mascotte pour se faire photographier avec elle.

var _time_left: float = 0.0


func enter() -> void:
	_time_left = npc.stats.photo_duration
	npc.say(&"photo")


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_time_left -= delta
	if _time_left <= 0.0 or not player.is_costumed():
		npc.resume_routine()
		return
	if npc.global_position.distance_to(player.global_position) > npc.stats.photo_distance:
		npc.move_to(player.global_position)
		return
	npc.stop()
	npc.face_towards(player.global_position)
	npc.idle_action = &"phone"
