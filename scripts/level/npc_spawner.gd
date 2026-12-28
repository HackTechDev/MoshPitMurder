class_name NpcSpawner
extends Node
## Fait apparaître les festivaliers dans les zones accessibles depuis la sortie.

signal crowd_spawned(npcs: Array[Npc])

@export var npc_scene: PackedScene
@export_range(0, 200) var npc_count: int = 30
## Parent des PNJ, trié en Y.
@export var entities: Node2D
## Point de référence : les PNJ apparaissent là d'où l'on peut le rejoindre.
@export var exit_point: Marker2D


func _ready() -> void:
	var map: RID = exit_point.get_world_2d().navigation_map
	# Au moins une frame d'attente : après une relance, le serveur connaît encore l'ancien niveau.
	await get_tree().physics_frame
	# Niveau déjà relancé : il n'est plus dans l'arbre, il n'y a plus rien à peupler.
	if not is_inside_tree():
		return
	while not _is_navigation_ready(map):
		await get_tree().physics_frame
		if not is_inside_tree():
			return
	var npcs: Array[Npc] = []
	for i: int in npc_count:
		var npc: Npc = npc_scene.instantiate()
		npc.position = NavigationUtils.random_reachable_point(map, exit_point.global_position)
		entities.add_child(npc)
		npcs.append(npc)
	crowd_spawned.emit(npcs)


## Le serveur de navigation ne prend le niveau en compte qu'après quelques frames.
func _is_navigation_ready(map: RID) -> bool:
	return (
		NavigationServer2D.map_get_iteration_id(map) > 0
		and NavigationServer2D.map_get_closest_point_owner(map, exit_point.global_position).is_valid()
	)
