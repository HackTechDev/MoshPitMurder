class_name TackleState
extends NpcState
## TACKLE : le videur poursuit le tueur qu'il a vu. S'il l'attrape, la partie est perdue.
## S'il le perd de vue trop longtemps, il appelle la police.

var _lost_time: float = 0.0


func enter() -> void:
	_lost_time = 0.0
	npc.killer_identified = true
	npc.say(&"tackle")
	AudioManager.play(&"whistle")


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var distance: float = npc.global_position.distance_to(player.global_position)
	if player.is_recognizable() and distance <= npc.stats.tackle_distance:
		var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
		dispatcher.player_arrested.emit()
		return
	if player.is_recognizable() and npc.can_see(player.global_position):
		_lost_time = 0.0
		npc.threat_position = player.global_position
	else:
		_lost_time += delta
	if _lost_time >= npc.stats.tackle_memory:
		npc.change_state(^"CallPolice")
	else:
		npc.move_to(npc.threat_position, true, npc.stats.tackle_speed)


func on_killer_seen() -> void:
	pass


func on_body_seen(_body: Npc) -> void:
	pass


func on_noise_heard(_source: Vector2) -> void:
	pass
