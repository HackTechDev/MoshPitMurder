class_name InvestigateState
extends NpcState
## INVESTIGATE : le PNJ va voir un corps, ou l'origine d'un bruit, et observe.

var _looking: bool = false
var _reaction_time_left: float = 0.0
var _look_time_left: float = 0.0


func enter() -> void:
	AudioManager.play(&"huh")
	if not _has_body():
		npc.say(&"noise")
	_looking = false
	_look_time_left = npc.stats.investigate_duration
	# Un bruit surprend : le PNJ met un instant à se retourner.
	_reaction_time_left = 0.0 if _has_body() else npc.stats.noise_reaction_time
	if _reaction_time_left <= 0.0:
		npc.move_to(npc.investigate_position)


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if _reaction_time_left > 0.0:
		_reaction_time_left -= delta
		if _reaction_time_left <= 0.0:
			npc.move_to(npc.investigate_position)
		return
	if not _looking:
		_approach()
		return
	_look_time_left -= delta
	if _look_time_left <= 0.0:
		_finish()


## Un premier corps occupe déjà le PNJ. Sinon, il a trouvé l'origine du bruit.
func on_body_seen(body: Npc) -> void:
	if not _has_body():
		super(body)


func on_noise_heard(source: Vector2) -> void:
	if not _has_body():
		super(source)


func _has_body() -> bool:
	return is_instance_valid(npc.inspected_body)


func _approach() -> void:
	var close_enough: bool = (
		npc.global_position.distance_to(npc.investigate_position)
		<= npc.stats.investigate_distance
	)
	# Si la foule bloque le passage, le PNJ observe de là où il se trouve.
	if close_enough or npc.is_stuck() or not npc.is_moving():
		npc.stop()
		npc.face_towards(npc.investigate_position)
		_looking = true


func _finish() -> void:
	if _has_body():
		npc.known_bodies.append(npc.inspected_body)
		npc.change_state(^"CallPolice")
	else:
		npc.resume_routine()
