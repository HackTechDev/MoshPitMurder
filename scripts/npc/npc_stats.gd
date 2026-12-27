class_name NpcStats
extends Resource
## Valeurs d'équilibrage partagées par les PNJ.

@export_group("Déplacement")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var min_speed: float = 35.0
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var max_speed: float = 55.0
## Durée sans progrès au bout de laquelle le PNJ se considère bloqué.
@export_range(0.1, 10.0, 0.1, "suffix:s") var stuck_timeout: float = 1.5
## Distance à parcourir pour considérer que le PNJ progresse.
@export_range(1.0, 64.0, 1.0, "suffix:px") var stuck_distance: float = 8.0

@export_group("Flânerie")
@export_range(0.0, 60.0, 0.1, "suffix:s") var min_pause: float = 0.5
@export_range(0.0, 60.0, 0.1, "suffix:s") var max_pause: float = 4.0

@export_group("Vision")
@export_range(0.0, 640.0, 1.0, "suffix:px") var vision_distance: float = 110.0
## Ouverture totale du cône de vision.
@export_range(0.0, 360.0, 1.0, "suffix:°") var vision_angle: float = 100.0
## Temps entre deux vérifications. Doit rester inférieur à la durée visible d'un meurtre.
@export_range(0.05, 2.0, 0.05, "suffix:s") var vision_interval: float = 0.2

@export_group("Panique")
## Inférieure à la vitesse du joueur, pour qu'un témoin puisse être rattrapé.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var panic_speed: float = 75.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var panic_duration: float = 6.0
## Nombre de points tirés au hasard : le PNJ fuit vers le plus éloigné du danger.
@export_range(1, 30) var flee_candidates: int = 6

@export_group("Enquête")
## Distance à laquelle le PNJ s'arrête pour regarder un corps.
@export_range(1.0, 100.0, 1.0, "suffix:px") var investigate_distance: float = 24.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var investigate_duration: float = 2.0

@export_group("Apparence provisoire")
# Constructeur explicite obligatoire : avec un simple [Color.GRAY], les couleurs du .tres
# sont perdues à l'export.
@export var placeholder_colors: PackedColorArray = PackedColorArray([Color.GRAY])
