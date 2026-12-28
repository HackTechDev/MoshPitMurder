class_name NpcVision
extends Node2D
## Vision d'un PNJ : distance, puis angle, puis raycast contre les murs.
## Les vérifications sont espacées et décalées d'un PNJ à l'autre.

## Le joueur est vu en train de tuer ou de porter un corps.
signal killer_seen(killer: Player)
## Le joueur est visible sans rien faire d'accablant. « elapsed » : temps depuis le dernier regard.
signal player_watched(player: Player, elapsed: float)
signal body_seen(body: Npc)
signal blood_seen(drop: BloodDrop)

## Couches physiques qui bloquent la vue.
@export_flags_2d_physics var blocking_mask: int = 8

var _npc: Npc
var _time_to_next_check: float = 0.0


func setup(npc: Npc) -> void:
	_npc = npc
	# Décalage aléatoire : tous les PNJ ne vérifient pas sur la même frame.
	_time_to_next_check = randf() * npc.stats.vision_interval


func _physics_process(delta: float) -> void:
	_time_to_next_check -= delta
	if _time_to_next_check > 0.0:
		return
	_time_to_next_check += _npc.stats.vision_interval
	_check()


func can_see(target: Vector2) -> bool:
	return VisionUtils.can_see(
		_npc, _npc.facing, target, _npc.stats.vision_distance, _npc.stats.vision_angle, blocking_mask
	)


## Bord du champ de vision, pour l'affichage de debug.
func get_edge(ray_count: int) -> PackedVector2Array:
	return VisionUtils.get_edge(
		_npc,
		_npc.facing,
		_npc.stats.vision_distance,
		_npc.stats.vision_angle,
		blocking_mask,
		ray_count
	)


func _check() -> void:
	if _npc.is_moshing():
		return
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player != null and player.is_incriminated() and can_see(player.global_position):
		killer_seen.emit(player)
		return
	if (
		player != null
		and player.get_suspicion_rate(_npc) > 0.0
		and can_see(player.global_position)
	):
		player_watched.emit(player, _npc.stats.vision_interval)
	for body: Npc in get_tree().get_nodes_in_group(&"bodies"):
		# Un corps porté se voit avec son porteur ; au-dessus de la fosse, personne n'y croit.
		if body.is_carried or body in _npc.known_bodies or not can_see(body.global_position):
			continue
		if body.is_disguised and (
			_npc.global_position.distance_to(body.global_position)
			> _npc.stats.disguised_body_distance
		):
			continue
		body_seen.emit(body)
		return
	for drop: BloodDrop in get_tree().get_nodes_in_group(&"blood_drops"):
		if drop.trail not in _npc.known_trails and can_see(drop.global_position):
			blood_seen.emit(drop)
			return
