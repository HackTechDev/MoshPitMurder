class_name CableTrap
extends Interactable
## Coffret électrique à côté d'une flaque. Branché, il foudroie tous ceux qui marchent dedans,
## y compris le joueur.

signal player_electrocuted

@export_range(0.0, 20.0, 0.1, "suffix:s") var arm_delay: float = 1.5
@export_range(0.1, 60.0, 0.5, "suffix:s") var live_duration: float = 5.0
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 60.0
## Demi-axes de la flaque.
@export var puddle_radii: Vector2 = Vector2(24.0, 10.0)

## Temps écoulé depuis le branchement, négatif si le piège n'a pas servi.
var _elapsed: float = -1.0

@onready var _puddle: Sprite2D = $Puddle
@onready var _hazard: Hazard = $Hazard


func _ready() -> void:
	super()
	_hazard.active = false
	_hazard.global_position = get_puddle_center()


func _physics_process(delta: float) -> void:
	if _elapsed < 0.0:
		return
	_elapsed += delta
	var live: bool = is_live()
	_hazard.active = live
	_sprite.frame = 1 if _elapsed < arm_delay + live_duration else 0
	_puddle.frame = 1 + int(_elapsed * 12.0) % 2 if live else 0
	if live:
		_electrocute()
	elif _elapsed >= arm_delay + live_duration + cooldown:
		_elapsed = -1.0


func is_ready() -> bool:
	return _elapsed < 0.0


func is_live() -> bool:
	return _elapsed >= arm_delay and _elapsed < arm_delay + live_duration


## La flaque est triée par son bord arrière, pour rester sous les personnages.
func get_puddle_center() -> Vector2:
	return _puddle.global_position + _puddle.offset


func use(_player: Player) -> void:
	_elapsed = 0.0
	AudioManager.play(&"desk")


func _electrocute() -> void:
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if not npc.is_dead() and _is_in_puddle(npc.global_position):
			AudioManager.play(&"zap")
			npc.die()
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if _is_in_puddle(player.global_position):
		AudioManager.play(&"zap")
		player_electrocuted.emit()


func _is_in_puddle(point: Vector2) -> bool:
	return ((point - get_puddle_center()) / puddle_radii).length_squared() <= 1.0
