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

@export_group("Foule")
## Part des PNJ qui rejoignent la fosse pendant un morceau.
@export_range(0.0, 1.0, 0.05) var pit_ratio: float = 0.75
## Part des PNJ qui vont au bar pendant un silence.
@export_range(0.0, 1.0, 0.05) var bar_ratio: float = 0.5
## Part des PNJ qui vont aux toilettes pendant un silence.
@export_range(0.0, 1.0, 0.05) var toilets_ratio: float = 0.3
## Délai maximal avant de réagir au début ou à la fin d'un morceau.
@export_range(0.0, 30.0, 0.1, "suffix:s") var max_activity_delay: float = 3.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var min_drink_duration: float = 3.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var max_drink_duration: float = 6.0
## Probabilité de s'endormir après avoir bu.
@export_range(0.0, 1.0, 0.05) var sleep_chance: float = 0.15
@export_range(0.0, 120.0, 0.5, "suffix:s") var sleep_duration: float = 12.0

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
## Temps avant de se retourner vers un bruit. Doit dépasser la durée visible d'un meurtre,
## sinon entendre un meurtre suffirait à identifier le tueur.
@export_range(0.0, 5.0, 0.05, "suffix:s") var noise_reaction_time: float = 0.6
@export_range(0.0, 60.0, 0.1, "suffix:s") var investigate_duration: float = 2.0

@export_group("Appel à la police")
@export_range(0.0, 60.0, 0.1, "suffix:s") var call_duration: float = 4.0

@export_group("Apparence provisoire")
# Constructeur explicite obligatoire : avec un simple [Color.GRAY], les couleurs du .tres
# sont perdues à l'export.
@export var placeholder_colors: PackedColorArray = PackedColorArray([Color.GRAY])
