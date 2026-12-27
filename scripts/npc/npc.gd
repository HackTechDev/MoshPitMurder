class_name Npc
extends CharacterBody2D
## Festivalier. L'origine du nœud est placée aux pieds.
## Les états décident quoi faire, ce script s'occupe du déplacement et de l'apparence.

@export var stats: NpcStats

@export_group("Apparence provisoire")
## Décalage du visage selon la direction du regard, en pixels.
@export var face_reach: Vector2 = Vector2(5.0, 3.0)
@export var body_rect: Rect2 = Rect2(-12.0, -11.0, 24.0, 12.0)
@export_range(0.0, 1.0, 0.05) var body_darkening: float = 0.45

## Direction du regard (normalisée).
var facing: Vector2 = Vector2.DOWN
## Dernier endroit où le PNJ a vu le tueur.
var threat_position: Vector2
## Corps que le PNJ va regarder.
var inspected_body: Npc
## Corps auxquels le PNJ ne réagit plus.
var known_bodies: Array[Npc] = []

var _walk_speed: float = 0.0
var _current_speed: float = 0.0
var _moving: bool = false
var _stuck_time: float = 0.0
var _last_progress_position: Vector2

@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _state_machine: NpcStateMachine = $StateMachine
@onready var _vision: NpcVision = $Vision
@onready var _placeholder: ColorRect = $Placeholder
@onready var _face: Node2D = $Face
@onready var _blood: ColorRect = $Blood
@onready var _status_label: Label = $StatusLabel


func _ready() -> void:
	_walk_speed = randf_range(stats.min_speed, stats.max_speed)
	facing = Vector2.from_angle(randf() * TAU)
	_placeholder.color = stats.placeholder_colors[randi() % stats.placeholder_colors.size()]
	_agent.velocity_computed.connect(_on_velocity_computed)
	_vision.murder_seen.connect(_on_murder_seen)
	_vision.body_seen.connect(_on_body_seen)
	_vision.setup(self)
	_state_machine.state_changed.connect(_on_state_changed)
	_state_machine.start(self)


func _physics_process(delta: float) -> void:
	_state_machine.physics_update(delta)
	if _moving and _agent.is_navigation_finished():
		_moving = false
	var desired_velocity: Vector2 = Vector2.ZERO
	if _moving:
		var direction: Vector2 = global_position.direction_to(_agent.get_next_path_position())
		if direction != Vector2.ZERO:
			facing = direction
		desired_velocity = direction * _current_speed
		_update_stuck_time(delta)
	# Le visage provisoire indique la direction du regard.
	_face.position = (facing * face_reach).round()
	# L'évitement renvoie la vitesse corrigée par le signal velocity_computed.
	_agent.velocity = desired_velocity


func move_to(target: Vector2, running: bool = false) -> void:
	_current_speed = stats.panic_speed if running else _walk_speed
	_agent.max_speed = _current_speed
	_agent.target_position = target
	_moving = true
	_stuck_time = 0.0
	_last_progress_position = global_position


func stop() -> void:
	_moving = false


func is_moving() -> bool:
	return _moving


## Vrai si le PNJ essaie d'avancer sans y arriver.
func is_stuck() -> bool:
	return _moving and _stuck_time >= stats.stuck_timeout


func face_towards(target: Vector2) -> void:
	if not target.is_equal_approx(global_position):
		facing = global_position.direction_to(target)


func change_state(state_name: NodePath) -> void:
	_state_machine.transition_to(state_name)


func is_dead() -> bool:
	return is_in_group(&"bodies")


## Appelée par le tueur.
func die() -> void:
	change_state(^"Dead")


## Transforme le PNJ en corps : plus de déplacement, de vision ni de collision.
func become_body() -> void:
	stop()
	add_to_group(&"bodies")
	collision_layer = 0
	collision_mask = 0
	_agent.avoidance_enabled = false
	set_physics_process(false)
	_vision.set_physics_process(false)
	_placeholder.position = body_rect.position
	_placeholder.size = body_rect.size
	_placeholder.color = _placeholder.color.darkened(body_darkening)
	_face.hide()
	_blood.show()


func get_navigation_map() -> RID:
	return _agent.get_navigation_map()


func _update_stuck_time(delta: float) -> void:
	if global_position.distance_to(_last_progress_position) >= stats.stuck_distance:
		_last_progress_position = global_position
		_stuck_time = 0.0
	else:
		_stuck_time += delta


func _on_velocity_computed(safe_velocity: Vector2) -> void:
	# Un PNJ à l'arrêt ne se laisse pas pousser, sinon il tremblerait sur place.
	if not _moving:
		return
	velocity = safe_velocity
	move_and_slide()


func _on_murder_seen(murderer: Player) -> void:
	threat_position = murderer.global_position
	# Le témoin sait déjà que la victime est morte : il ne la « découvrira » pas ensuite.
	if murderer.last_victim not in known_bodies:
		known_bodies.append(murderer.last_victim)
	_state_machine.current_state.on_murder_seen()


func _on_body_seen(body: Npc) -> void:
	_state_machine.current_state.on_body_seen(body)


func _on_state_changed(state: NpcState) -> void:
	_status_label.text = state.status_text
	_status_label.modulate = state.status_color
