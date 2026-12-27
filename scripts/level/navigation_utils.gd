class_name NavigationUtils
extends RefCounted
## Fonctions d'aide pour interroger la navigation.

## Nombre de tirages avant d'abandonner.
const MAX_ATTEMPTS: int = 10
## Écart toléré entre la fin du chemin et le point visé, en pixels.
const REACH_TOLERANCE: float = 1.0


## Renvoie un point au hasard accessible à pied depuis « from ».
static func random_reachable_point(map: RID, from: Vector2) -> Vector2:
	for attempt: int in MAX_ATTEMPTS:
		var point: Vector2 = NavigationServer2D.map_get_random_point(map, 1, true)
		if is_reachable(map, from, point):
			return point
	return from


## Renvoie un point au hasard de « area » accessible à pied depuis « from ».
static func random_reachable_point_in(map: RID, from: Vector2, area: Rect2) -> Vector2:
	for attempt: int in MAX_ATTEMPTS:
		var point: Vector2 = area.position + area.size * Vector2(randf(), randf())
		if is_reachable(map, from, point):
			return point
	return from


## Certaines zones sont fermées (derrière le comptoir) : on vérifie donc le chemin.
static func is_reachable(map: RID, from: Vector2, point: Vector2) -> bool:
	var path: PackedVector2Array = NavigationServer2D.map_get_path(map, from, point, true)
	return not path.is_empty() and path[-1].distance_to(point) <= REACH_TOLERANCE
