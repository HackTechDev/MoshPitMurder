class_name FuelSpot
extends Node2D
## Flaque d'essence. Une fois allumée, elle met le feu aux flaques voisines, puis s'éteint.

enum State { WET, CATCHING, BURNING, BURNT }

## Temps avant que la première flaque ne prenne : de quoi s'éloigner.
@export_range(0.0, 20.0, 0.1, "suffix:s") var light_delay: float = 1.0
@export_range(0.0, 5.0, 0.01, "suffix:s") var spread_delay: float = 0.05
@export_range(1.0, 100.0, 1.0, "suffix:px") var spread_distance: float = 14.0
@export_range(0.1, 120.0, 0.1, "suffix:s") var burn_duration: float = 5.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var burn_radius: float = 9.0
## Rayon où les flammes font fuir le public.
@export_range(0.0, 640.0, 1.0, "suffix:px") var fear_radius: float = 28.0
@export var burnt_color: Color = Color(0.32, 0.28, 0.3)
@export_range(1.0, 30.0, 0.5) var frames_per_second: float = 8.0

var _state: State = State.WET
var _time_left: float = 0.0

@onready var _puddle: Sprite2D = $Puddle
@onready var _flame: Sprite2D = $Flame


func _physics_process(delta: float) -> void:
	if _state != State.CATCHING and _state != State.BURNING:
		return
	_time_left -= delta
	if _state == State.CATCHING:
		if _time_left <= 0.0:
			_burst()
		return
	_flame.frame = int(_time_left * frames_per_second) % _flame.hframes
	_burn_people()
	if _time_left <= 0.0:
		_state = State.BURNT
		_flame.hide()


func is_wet() -> bool:
	return _state == State.WET


func is_burning() -> bool:
	return _state == State.BURNING


func light(delay: float = light_delay) -> void:
	if is_wet():
		_state = State.CATCHING
		_time_left = delay


func _burst() -> void:
	_state = State.BURNING
	_time_left = burn_duration
	_flame.show()
	_puddle.modulate = burnt_color
	AudioManager.play(&"burn")
	for spot: FuelSpot in get_tree().get_nodes_in_group(&"fuel_spots"):
		if spot.global_position.distance_to(global_position) <= spread_distance:
			spot.light(spread_delay)
	for generator: Generator in get_tree().get_nodes_in_group(&"generators"):
		generator.feel_fire(global_position)
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if npc.global_position.distance_to(global_position) <= fear_radius and not _is_in_fuel(npc):
			npc.catch_panic(global_position)


## Qui a les pieds dans l'essence est trop surpris pour fuir.
func _is_in_fuel(npc: Npc) -> bool:
	return get_tree().get_nodes_in_group(&"fuel_spots").any(func(spot: FuelSpot) -> bool:
		return (
			(spot.is_wet() or spot.is_burning() or spot == self)
			and spot.global_position.distance_to(npc.global_position) <= spot.burn_radius
		)
	)


func _burn_people() -> void:
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if npc.is_reachable() and npc.global_position.distance_to(global_position) <= burn_radius:
			npc.die()
			npc.modulate = burnt_color
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player.global_position.distance_to(global_position) <= burn_radius:
		player.burn()
