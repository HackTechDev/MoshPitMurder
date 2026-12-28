class_name UseToiletState
extends NpcState
## USE_TOILET : le PNJ entre dans une cabine, invisible et hors d'atteinte, puis ressort.
## Si un corps s'y trouve, il le découvre.

enum Step { WALK, INSIDE }

var _step: Step = Step.WALK
var _spot: HidingSpot
var _time_left: float = 0.0


func enter() -> void:
	_step = Step.WALK
	_spot = npc.toilet
	npc.move_to(_spot.get_front_position())


func exit() -> void:
	npc.stop()
	npc.set_inside(false)
	if _spot.user == npc:
		_spot.user = null


func physics_update(delta: float) -> void:
	if _step == Step.INSIDE:
		_time_left -= delta
		if _time_left <= 0.0:
			npc.resume_routine()
		return
	if npc.is_moving() and not npc.is_stuck():
		return
	npc.stop()
	npc.face_towards(_spot.global_position)
	if _spot.get_distance_to(npc.global_position) > npc.stats.toilet_reach or _spot.user != null:
		npc.resume_routine()
	elif _spot.has_body():
		npc.discover_hidden_body(_spot)
	else:
		_step = Step.INSIDE
		_time_left = npc.stats.toilet_duration
		_spot.user = npc
		npc.set_inside(true)
