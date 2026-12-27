class_name NpcVision
extends Node2D
## Vision d'un PNJ : distance, puis angle, puis raycast contre les murs.
## Les vérifications sont espacées et décalées d'un PNJ à l'autre.

## Le joueur est vu en train de tuer ou de porter un corps.
signal killer_seen(killer: Player)
signal body_seen(body: Npc)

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
	var offset: Vector2 = target - _npc.global_position
	if offset.length_squared() > _npc.stats.vision_distance ** 2:
		return false
	if absf(_npc.facing.angle_to(offset)) > deg_to_rad(_npc.stats.vision_angle) / 2.0:
		return false
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		_npc.global_position, target, blocking_mask
	)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


## Bord du champ de vision, arrêté par les murs. Sert à l'affichage de debug.
func get_edge(ray_count: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var origin: Vector2 = _npc.global_position
	var angle: float = deg_to_rad(_npc.stats.vision_angle)
	for i: int in ray_count + 1:
		var direction: Vector2 = _npc.facing.rotated(angle * (float(i) / ray_count - 0.5))
		var target: Vector2 = origin + direction * _npc.stats.vision_distance
		var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(origin, target, blocking_mask)
		)
		points.append(hit.get("position", target))
	return points


func _check() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player != null and player.is_incriminated() and can_see(player.global_position):
		killer_seen.emit(player)
		return
	for body: Npc in get_tree().get_nodes_in_group(&"bodies"):
		if body not in _npc.known_bodies and can_see(body.global_position):
			body_seen.emit(body)
			return
