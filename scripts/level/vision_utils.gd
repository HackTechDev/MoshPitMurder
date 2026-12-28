class_name VisionUtils
extends RefCounted
## Calculs de vision communs aux PNJ et aux policiers.


## Vérifie la distance, puis l'angle, puis les murs. « angle » est l'ouverture totale, en degrés.
static func can_see(
	viewer: Node2D, facing: Vector2, target: Vector2, distance: float, angle: float, mask: int
) -> bool:
	var offset: Vector2 = target - viewer.global_position
	if offset.length_squared() > distance ** 2:
		return false
	# À 360°, pas de test : l'arrondi exclurait un point exactement dans le dos.
	if angle < 360.0 and absf(facing.angle_to(offset)) > deg_to_rad(angle) / 2.0:
		return false
	return _cast(viewer, target, mask).is_empty()


## Bord du champ de vision, arrêté par les murs. Sert à l'affichage de debug.
static func get_edge(
	viewer: Node2D, facing: Vector2, distance: float, angle: float, mask: int, ray_count: int
) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in ray_count + 1:
		var direction: Vector2 = facing.rotated(deg_to_rad(angle) * (float(i) / ray_count - 0.5))
		var target: Vector2 = viewer.global_position + direction * distance
		points.append(_cast(viewer, target, mask).get("position", target))
	return points


static func _cast(viewer: Node2D, target: Vector2, mask: int) -> Dictionary:
	return viewer.get_world_2d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters2D.create(viewer.global_position, target, mask)
	)
