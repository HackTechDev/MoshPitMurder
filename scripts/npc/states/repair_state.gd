class_name RepairState
extends NpcState
## REPAIR : le PNJ va réparer la sono coupée par le joueur, puis la musique reprend.

var _time_left: float = 0.0


func enter() -> void:
	_time_left = npc.stats.repair_duration
	npc.move_to(npc.investigate_position)
	npc.say(&"repair")


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if ConcertManager.is_song_playing() or ConcertManager.is_last_silence():
		npc.resume_routine()
		return
	if npc.is_moving() and not npc.is_stuck():
		return
	npc.stop()
	npc.face_towards(npc.investigate_position)
	npc.idle_action = &"collect"
	_time_left -= delta
	if _time_left <= 0.0:
		ConcertManager.skip_silence()
		npc.resume_routine()
