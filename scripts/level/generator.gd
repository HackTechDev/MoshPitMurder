class_name Generator
extends Interactable
## Groupe électrogène : le bidon d'essence posé à côté se vide par terre, puis s'allume.
## Si le feu revient jusqu'ici, tout explose.

signal fell(point: Vector2)

enum Look { WITH_CAN, WITHOUT_CAN, BURNT }

@export_group("Explosion")
## Distance à laquelle une flamme fait exploser le groupe, et rayon mortel.
@export_range(1.0, 100.0, 1.0, "suffix:px") var fire_distance: float = 22.0
@export_range(1.0, 200.0, 1.0, "suffix:px") var blast_radius: float = 46.0
## Rayon où l'explosion s'entend, même pendant un morceau.
@export_range(0.0, 640.0, 1.0, "suffix:px") var blast_noise: float = 160.0
@export var burnt_color: Color = Color(0.32, 0.28, 0.3)

var _can_taken: bool = false
var _exploded: bool = false


func is_ready() -> bool:
	return not _can_taken and not _exploded


func use(player: Player) -> void:
	_can_taken = true
	_sprite.frame = Look.WITHOUT_CAN
	player.take_fuel()
	AudioManager.play(&"pick_up")


## Appelée par chaque flamme qui s'allume.
func feel_fire(point: Vector2) -> void:
	if not _exploded and get_distance_to(point) <= fire_distance:
		_explode()


func _explode() -> void:
	_exploded = true
	_sprite.frame = Look.BURNT
	AudioManager.play(&"explosion")
	fell.emit(global_position)
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if npc.is_reachable() and get_distance_to(npc.global_position) <= blast_radius:
			npc.die()
			npc.modulate = burnt_color
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if get_distance_to(player.global_position) <= blast_radius:
		player.burn()
	for listener: Node2D in get_tree().get_nodes_in_group(&"murder_listeners"):
		if listener.global_position.distance_to(global_position) <= blast_noise:
			listener.call(&"hear_murder", global_position)
