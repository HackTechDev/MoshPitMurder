class_name UseToiletState
extends NpcState
## USE_TOILET : le PNJ fait la queue, entre dans une cabine (invisible et hors d'atteinte),
## puis ressort. Si un corps s'y trouve, il le découvre.

enum Step { QUEUE, INSIDE }

var _step: Step = Step.QUEUE
var _spot: HidingSpot
var _time_left: float = 0.0
var _target: Vector2


func enter() -> void:
	_step = Step.QUEUE
	_spot = npc.toilet
	_time_left = npc.stats.queue_patience
	_spot.queue.append(npc)
	_target = _get_queue_position()
	npc.move_to(_target)


func exit() -> void:
	npc.stop()
	npc.set_inside(false)
	_spot.queue.erase(npc)
	if _spot.user == npc:
		_spot.user = null


func physics_update(delta: float) -> void:
	if _step == Step.INSIDE:
		_time_left -= delta
		if _time_left <= 0.0:
			npc.resume_routine()
		return
	# La file avance quand quelqu'un entre ou s'en va.
	if not _target.is_equal_approx(_get_queue_position()):
		_target = _get_queue_position()
		npc.move_to(_target)
	if npc.is_moving() and not npc.is_stuck():
		_time_left -= delta / 2.0
		return
	npc.stop()
	npc.face_towards(_spot.global_position)
	if _spot.queue[0] == npc and _spot.user == null:
		if _spot.get_distance_to(npc.global_position) <= npc.stats.toilet_reach:
			_open()
			return
		# Quelqu'un gêne devant la porte : il réessaie.
		npc.move_to(_target)
	_time_left -= delta
	if _time_left <= 0.0:
		npc.say(&"queue")
		npc.resume_routine()


func _open() -> void:
	if _spot.has_body():
		npc.discover_hidden_body(_spot)
	else:
		_step = Step.INSIDE
		_time_left = npc.stats.toilet_duration
		_spot.queue.erase(npc)
		_spot.user = npc
		npc.set_inside(true)


## La file s'étire devant la cabine, à l'opposé de sa porte.
func _get_queue_position() -> Vector2:
	var direction: Vector2 = Vector2(signf(_spot.front_offset.x), 0.0)
	var rank: int = _spot.queue.find(npc)
	return _spot.get_front_position() + direction * npc.stats.queue_spacing * rank
