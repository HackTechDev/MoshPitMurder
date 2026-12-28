class_name AmpTrap
extends Interactable
## Ampli mal calé : une poussée, et il s'écrase sur la fosse. Ne sert qu'une fois.

signal fell(point: Vector2)

enum Step { STANDING, SHAKING, FALLEN }

## Temps entre la poussée et la chute : de quoi s'éloigner.
@export_range(0.0, 20.0, 0.1, "suffix:s") var fall_delay: float = 2.0
## Endroit où l'ampli s'écrase, par rapport à l'origine, et rayon mortel.
@export var impact_offset: Vector2 = Vector2(-26.0, 4.0)
@export_range(1.0, 200.0, 1.0, "suffix:px") var impact_radius: float = 24.0

var _step: Step = Step.STANDING
var _time_left: float = 0.0


func _physics_process(delta: float) -> void:
	if _step != Step.SHAKING:
		return
	_time_left -= delta
	_sprite.position.x = 1.0 if fmod(_time_left, 0.2) < 0.1 else 0.0
	if _time_left <= 0.0:
		_fall()


func is_ready() -> bool:
	return _step == Step.STANDING


func use(_player: Player) -> void:
	_step = Step.SHAKING
	_time_left = fall_delay
	AudioManager.play(&"desk")


func _fall() -> void:
	_step = Step.FALLEN
	_sprite.position.x = 0.0
	_sprite.frame = 1
	AudioManager.play(&"amp_crash")
	var impact: Vector2 = global_position + impact_offset
	fell.emit(impact)
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if not npc.is_dead() and npc.global_position.distance_to(impact) <= impact_radius:
			npc.die()
