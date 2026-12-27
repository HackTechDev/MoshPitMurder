class_name NpcStats
extends Resource
## Valeurs d'équilibrage partagées par les PNJ.

@export_group("Déplacement")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var min_speed: float = 35.0
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var max_speed: float = 55.0

@export_group("Flânerie")
@export_range(0.0, 60.0, 0.1, "suffix:s") var min_pause: float = 0.5
@export_range(0.0, 60.0, 0.1, "suffix:s") var max_pause: float = 4.0
## Durée sans progrès au bout de laquelle le PNJ change de destination.
@export_range(0.1, 10.0, 0.1, "suffix:s") var stuck_timeout: float = 1.5
## Distance à parcourir pour considérer que le PNJ progresse.
@export_range(1.0, 64.0, 1.0, "suffix:px") var stuck_distance: float = 8.0

@export_group("Apparence provisoire")
# Constructeur explicite obligatoire : avec un simple [Color.GRAY], les couleurs du .tres
# sont perdues à l'export.
@export var placeholder_colors: PackedColorArray = PackedColorArray([Color.GRAY])
