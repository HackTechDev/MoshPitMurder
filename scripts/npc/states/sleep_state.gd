class_name SleepState
extends NpcState
## SLEEP : le PNJ cuve sur place. Il ne voit rien, mais un bruit le réveille.

var _time_left: float = 0.0


func enter() -> void:
	_time_left = npc.stats.sleep_duration
	npc.set_vision_enabled(false)
	npc.idle_action = &"sleep"
	AudioManager.play(&"snore")


func exit() -> void:
	npc.set_vision_enabled(true)


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		npc.resume_routine()
