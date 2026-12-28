class_name NpcSpawner
extends Node
## Fait apparaître les festivaliers dans les zones accessibles depuis la sortie.

signal crowd_spawned(npcs: Array[Npc])

@export var npc_scene: PackedScene
@export_range(0, 200) var npc_count: int = 30
@export_group("Personnalités")
@export_range(0, 200) var drunk_count: int = 2
@export_range(0, 200) var bouncer_count: int = 1
@export_range(0, 200) var influencer_count: int = 1
## Nombre de paires d'amis.
@export_range(0, 100) var friend_pairs: int = 6
@export_group("")

## Parent des PNJ, trié en Y.
@export var entities: Node2D
## Point de référence : les PNJ apparaissent là d'où l'on peut le rejoindre.
@export var exit_point: Marker2D
@export var navigation_region: NavigationRegion2D


## Réglages adaptés à la difficulté, partagés par toute la foule.
var _npc_stats: NpcStats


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
	# Partie du jour : tout le monde a la même foule, aux mêmes places.
	if GameSession.daily:
		seed(GameSession.get_daily_seed())
	var npcs: Array[Npc] = []
	for i: int in roundi(npc_count * GameSession.get_difficulty().crowd_factor):
		var npc: Npc = npc_scene.instantiate()
		npc.stats = _get_npc_stats(npc.stats)
		npc.position = NavigationUtils.random_reachable_point_in(
			map, exit_point.global_position, entities.get_viewport_rect()
		)
		entities.add_child(npc)
		npcs.append(npc)
	_assign_roles(npcs)
	crowd_spawned.emit(npcs)
	randomize()


func _get_npc_stats(base: NpcStats) -> NpcStats:
	if _npc_stats == null:
		var level: Level = get_parent()
		_npc_stats = GameSession.get_difficulty().scale_npc_stats(base, level.vision_factor)
	return _npc_stats


## Les personnalités sont données à partir de la fin : les cibles sont au début de la liste.
func _assign_roles(npcs: Array[Npc]) -> void:
	var index: int = npcs.size() - 1
	var counts: Dictionary[Npc.Role, int] = {
		Npc.Role.DRUNK: drunk_count,
		Npc.Role.BOUNCER: bouncer_count,
		Npc.Role.INFLUENCER: influencer_count,
	}
	for role: Npc.Role in counts:
		for i: int in counts[role]:
			if index >= 0:
				npcs[index].set_role(role)
				index -= 1
	# Un ami sur deux est une cible, tant qu'il y en a.
	for i: int in friend_pairs:
		if index > i:
			npcs[i].befriend(npcs[index])
			index -= 1


## Le serveur de navigation ne prend le niveau en compte qu'après quelques frames. Jusque-là,
## il connaît encore le niveau précédent, qui peut être différent.
func _is_navigation_ready(map: RID) -> bool:
	return (
		NavigationServer2D.map_get_iteration_id(map) > 0
		and NavigationServer2D.map_get_closest_point_owner(map, exit_point.global_position)
		== navigation_region.get_rid()
	)
