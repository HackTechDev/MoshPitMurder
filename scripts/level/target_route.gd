class_name TargetRoute
extends Path2D
## Ronde d'une cible : elle va d'un point de la courbe au suivant, s'y arrête, puis recommence.
## Pour la modifier, déplacer les points dans l'éditeur. Les PNJ contournent les obstacles.

## Vitesse de marche, la même pour toutes les cibles de la ronde : elles ne se rattrapent pas.
@export_range(1.0, 400.0, 1.0, "suffix:px/s") var walk_speed: float = 45.0
## Durée de chaque arrêt. L'écart entre les deux rend la ronde un peu moins mécanique.
@export_range(0.0, 60.0, 0.5, "suffix:s") var min_stop: float = 4.0
@export_range(0.0, 60.0, 0.5, "suffix:s") var max_stop: float = 6.0
## Description de la ronde, pour les indices.
@export var clue: String = ""


func get_stop_count() -> int:
	return curve.point_count


func get_stop(index: int) -> Vector2:
	return to_global(curve.get_point_position(index % curve.point_count))
