class_name Npc
extends CharacterBody2D
## Festivalier. L'origine du nœud est placée aux pieds.
## Les états décident où aller, ce script s'occupe du déplacement.

@export var stats: NpcStats

var _speed: float = 0.0
var _moving: bool = false

@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _state_machine: NpcStateMachine = $StateMachine
@onready var _placeholder: ColorRect = $Placeholder


func _ready() -> void:
	_speed = randf_range(stats.min_speed, stats.max_speed)
	_agent.max_speed = _speed
	_agent.velocity_computed.connect(_on_velocity_computed)
	_placeholder.color = stats.placeholder_colors[randi() % stats.placeholder_colors.size()]
	_state_machine.start(self)


func _physics_process(delta: float) -> void:
	_state_machine.physics_update(delta)
	if _moving and _agent.is_navigation_finished():
		_moving = false
	var desired_velocity: Vector2 = Vector2.ZERO
	if _moving:
		desired_velocity = global_position.direction_to(_agent.get_next_path_position()) * _speed
	# L'évitement renvoie la vitesse corrigée par le signal velocity_computed.
	_agent.velocity = desired_velocity


func move_to(target: Vector2) -> void:
	_agent.target_position = target
	_moving = true


func stop() -> void:
	_moving = false


func is_moving() -> bool:
	return _moving


func get_navigation_map() -> RID:
	return _agent.get_navigation_map()


func _on_velocity_computed(safe_velocity: Vector2) -> void:
	# Un PNJ à l'arrêt ne se laisse pas pousser, sinon il tremblerait sur place.
	if not _moving:
		return
	velocity = safe_velocity
	move_and_slide()
