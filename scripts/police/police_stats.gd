class_name PoliceStats
extends Resource
## Valeurs d'équilibrage de la police.

## Temps entre la fin d'un appel et l'arrivée d'un policier.
@export_range(0.0, 120.0, 0.5, "suffix:s") var arrival_delay: float = 10.0
## Nombre maximal de policiers lancés à la poursuite du tueur.
@export_range(1, 20) var max_chasers: int = 3

@export_group("Vision")
@export_range(0.0, 640.0, 1.0, "suffix:px") var vision_distance: float = 130.0
## Ouverture totale du cône de vision.
@export_range(0.0, 360.0, 1.0, "suffix:°") var vision_angle: float = 120.0

@export_group("Audition")
## Temps avant de se retourner vers un bruit. Doit dépasser la durée visible d'un meurtre,
## sinon entendre un meurtre suffirait à identifier le tueur.
@export_range(0.0, 5.0, 0.05, "suffix:s") var noise_reaction_time: float = 0.6
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var investigate_speed: float = 75.0
## Temps passé à observer l'endroit d'où venait le bruit.
@export_range(0.0, 60.0, 0.1, "suffix:s") var investigate_duration: float = 2.0
## Rayon dans lequel il trouve les corps autour de l'origine du bruit.
@export_range(1.0, 200.0, 1.0, "suffix:px") var body_search_radius: float = 40.0

@export_group("Poursuite")
## Légèrement inférieure à la vitesse du joueur : la fuite reste possible.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var chase_speed: float = 85.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var arrest_distance: float = 14.0

## Un joueur qui headbangue passe pour un spectateur au-delà de cette distance.
@export_range(1.0, 640.0, 1.0, "suffix:px") var recognition_distance: float = 48.0

@export_group("Ramassage")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var walk_speed: float = 60.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var collect_distance: float = 16.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var collect_duration: float = 2.0
