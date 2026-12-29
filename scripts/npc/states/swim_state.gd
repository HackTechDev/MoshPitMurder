class_name SwimState
extends NpcState
## SWIM : le PNJ saute dans la piscine, flotte un moment, puis ressort là où il est entré.
## Dans l'eau, il ne voit rien et on ne peut pas l'atteindre.

enum Step { IN, FLOAT, OUT }

var _pool: Pool
var _step: Step = Step.IN
var _edge: Vector2
var _spot: Vector2
var _time_left: float = 0.0


func enter() -> void:
	_pool = get_tree().get_first_node_in_group(&"pools")
	_step = Step.IN
	_edge = npc.global_position
	_spot = _pool.enter_water(npc)
	_time_left = randf_range(npc.stats.min_swim, npc.stats.max_swim)
	npc.face_towards(_spot)
	npc.set_swimming(true)


func exit() -> void:
	_pool.leave_water(npc)
	npc.set_swimming(false)
	npc.global_position = _edge


func physics_update(delta: float) -> void:
	npc.show_water(_pool.is_deep_at(npc.global_position), _pool.is_acid())
	match _step:
		Step.IN:
			if _move_to(_spot, delta):
				_step = Step.FLOAT
				npc.facing = Vector2.DOWN
		Step.FLOAT:
			_time_left -= delta
			if _time_left <= 0.0:
				_step = Step.OUT
				npc.face_towards(_edge)
		Step.OUT:
			if _move_to(_edge, delta):
				npc.resume_routine()


## Avance en ligne droite : la navigation s'arrête au bord. Vrai à l'arrivée.
func _move_to(target: Vector2, delta: float) -> bool:
	npc.global_position = npc.global_position.move_toward(target, npc.stats.swim_speed * delta)
	return npc.global_position.is_equal_approx(target)


func on_killer_seen() -> void:
	pass


func on_body_seen(_body: Npc) -> void:
	pass


func on_noise_heard(_source: Vector2) -> void:
	pass
