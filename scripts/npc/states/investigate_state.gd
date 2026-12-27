class_name InvestigateState
extends NpcState
## INVESTIGATE : le PNJ s'approche d'un corps et l'observe.

var _looking: bool = false
var _look_time_left: float = 0.0


func enter() -> void:
	_looking = false
	_look_time_left = npc.stats.investigate_duration
	npc.move_to(npc.inspected_body.global_position)


func exit() -> void:
	npc.stop()


func physics_update(delta: float) -> void:
	if not _looking:
		_approach()
		return
	_look_time_left -= delta
	if _look_time_left <= 0.0:
		npc.known_bodies.append(npc.inspected_body)
		# Provisoire : passera à CALL_POLICE à l'étape 5.
		npc.change_state(^"Wander")


## Déjà occupé par un premier corps.
func on_body_seen(_body: Npc) -> void:
	pass


func _approach() -> void:
	var body_position: Vector2 = npc.inspected_body.global_position
	var close_enough: bool = (
		npc.global_position.distance_to(body_position) <= npc.stats.investigate_distance
	)
	# Si la foule bloque le passage, le PNJ observe de là où il se trouve.
	if close_enough or npc.is_stuck() or not npc.is_moving():
		npc.stop()
		npc.face_towards(body_position)
		_looking = true
