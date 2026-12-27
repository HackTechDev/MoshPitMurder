class_name Officer
extends CharacterBody2D
## Policier. Il poursuit le tueur identifié, ou ramasse les corps signalés puis repart.
## S'il voit le joueur tuer ou porter un corps, il se lance à sa poursuite.

signal player_reached

enum Mode { CHASE, COLLECT, LEAVE }

## Écart à partir duquel le chemin est recalculé vers une cible mobile, en pixels.
const REPATH_DISTANCE: float = 4.0

@export var stats: PoliceStats
## Couches physiques qui bloquent la vue.
@export_flags_2d_physics var blocking_mask: int = 8
## Décalage du visage selon la direction du regard, en pixels.
@export var face_reach: Vector2 = Vector2(5.0, 1.0)

var mode: Mode = Mode.COLLECT
var dispatcher: PoliceDispatcher
## Endroit par lequel le policier repart.
var exit_position: Vector2
## Direction du regard (normalisée). Le policier arrive par le bas de l'écran.
var facing: Vector2 = Vector2.UP

var _collect_time: float = 0.0
var _searching: bool = false
var _search_position: Vector2

@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _face: Node2D = $Face


func _ready() -> void:
	_agent.target_position = global_position


func _physics_process(delta: float) -> void:
	if mode != Mode.CHASE and _sees_killer():
		mode = Mode.CHASE
	match mode:
		Mode.CHASE:
			_chase()
		Mode.COLLECT:
			_collect(delta)
		Mode.LEAVE:
			_leave()
	_face.position = (facing * face_reach).round()


## Bord du champ de vision, pour l'affichage de debug.
func get_vision_edge(ray_count: int) -> PackedVector2Array:
	return VisionUtils.get_edge(
		self, facing, stats.vision_distance, stats.vision_angle, blocking_mask, ray_count
	)


## Vrai si le joueur est pris sur le fait, dans le champ de vision du policier.
func _sees_killer() -> bool:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	return player.is_incriminated() and VisionUtils.can_see(
		self,
		facing,
		player.global_position,
		stats.vision_distance,
		stats.vision_angle,
		blocking_mask
	)


func _chase() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var distance: float = global_position.distance_to(player.global_position)
	if distance <= stats.arrest_distance:
		player_reached.emit()
	elif player.is_headbanging() and distance > stats.recognition_distance:
		_search()
	else:
		_searching = false
		_walk_towards(player.global_position, stats.chase_speed)


## Le tueur se fond dans la foule : le policier le cherche au hasard.
func _search() -> void:
	if not _searching or global_position.distance_to(_search_position) <= stats.collect_distance:
		_searching = true
		_search_position = NavigationUtils.random_reachable_point(
			_agent.get_navigation_map(), global_position
		)
	_walk_towards(_search_position, stats.walk_speed)


func _collect(delta: float) -> void:
	var body: Npc = dispatcher.get_next_body()
	if body == null:
		mode = Mode.LEAVE
		return
	if global_position.distance_to(body.global_position) > stats.collect_distance:
		_collect_time = 0.0
		_walk_towards(body.global_position, stats.walk_speed)
		return
	if body.is_carried:
		# Pris sur le fait : quelqu'un se promène avec le corps.
		mode = Mode.CHASE
		return
	_collect_time += delta
	if _collect_time >= stats.collect_duration:
		_collect_time = 0.0
		dispatcher.remove_body(body)


func _leave() -> void:
	# Un nouveau corps vient d'être signalé : demi-tour.
	if dispatcher.get_next_body() != null:
		mode = Mode.COLLECT
		return
	if global_position.distance_to(exit_position) <= stats.collect_distance:
		queue_free()
		return
	_walk_towards(exit_position, stats.walk_speed)


func _walk_towards(target: Vector2, speed: float) -> void:
	if _agent.target_position.distance_to(target) > REPATH_DISTANCE:
		_agent.target_position = target
	var direction: Vector2 = global_position.direction_to(_agent.get_next_path_position())
	if direction != Vector2.ZERO:
		facing = direction
	velocity = direction * speed
	move_and_slide()
