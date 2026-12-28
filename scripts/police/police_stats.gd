class_name PoliceStats
extends Resource
## Valeurs d'équilibrage de la police.

## Temps entre la fin d'un appel et l'arrivée d'un policier.
@export_range(0.0, 120.0, 0.5, "suffix:s") var arrival_delay: float = 10.0
## Nombre maximal de policiers lancés à la poursuite du tueur.
@export_range(1, 20) var max_chasers: int = 3

@export_group("Déplacement")
## Distance à laquelle le policier considère qu'il est arrivé à destination.
@export_range(1.0, 100.0, 1.0, "suffix:px") var arrival_distance: float = 16.0
## Durée sans progrès au bout de laquelle le policier renonce à sa destination.
@export_range(0.1, 10.0, 0.1, "suffix:s") var stuck_timeout: float = 1.5
## Distance à parcourir pour considérer que le policier progresse.
@export_range(1.0, 64.0, 1.0, "suffix:px") var stuck_distance: float = 8.0

@export_group("Vision")
@export_range(0.0, 640.0, 1.0, "suffix:px") var vision_distance: float = 130.0
## Ouverture totale du cône de vision.
@export_range(0.0, 360.0, 1.0, "suffix:°") var vision_angle: float = 120.0

## Temps entre deux recherches de corps du regard.
@export_range(0.05, 2.0, 0.05, "suffix:s") var vision_interval: float = 0.2

@export_group("Audition")
## Temps avant de se retourner vers un bruit. Doit dépasser la durée visible d'un meurtre,
## sinon entendre un meurtre suffirait à identifier le tueur.
@export_range(0.0, 5.0, 0.05, "suffix:s") var noise_reaction_time: float = 0.6
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var investigate_speed: float = 75.0
## Temps passé à observer l'endroit d'où venait le bruit, ou d'où un corps a disparu.
@export_range(0.0, 60.0, 0.1, "suffix:s") var investigate_duration: float = 2.0
## Rayon dans lequel il trouve les corps autour de l'origine du bruit ou du signalement.
@export_range(1.0, 200.0, 1.0, "suffix:px") var body_search_radius: float = 40.0

@export_group("Poursuite")
## Légèrement inférieure à la vitesse du joueur : la fuite reste possible.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var chase_speed: float = 85.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var arrest_distance: float = 14.0

## Un joueur qui headbangue passe pour un spectateur au-delà de cette distance.
## En deçà, un poursuivant repère aussi le joueur dans son dos.
@export_range(1.0, 640.0, 1.0, "suffix:px") var recognition_distance: float = 48.0
## Durée des recherches avant d'abandonner la poursuite, une fois la trace perdue.
@export_range(0.0, 120.0, 0.5, "suffix:s") var search_duration: float = 10.0

## Temps entre deux messages radio d'un policier qui voit le tueur, et portée du message.
@export_range(0.1, 30.0, 0.1, "suffix:s") var radio_interval: float = 1.0
@export_range(0.0, 1000.0, 1.0, "suffix:px") var radio_range: float = 400.0

@export_group("Patrouilles")
## Chaque corps trouvé ajoute une patrouille permanente, jusqu'à ce nombre.
@export_range(0, 20) var max_patrols: int = 2
## Pause entre deux trajets.
@export_range(0.0, 60.0, 0.5, "suffix:s") var patrol_pause: float = 2.0

@export_group("Policier fan")
## Probabilité, à chaque morceau, qu'un policier sans rien à faire aille headbanguer.
@export_range(0.0, 1.0, 0.05) var fan_chance: float = 0.35
@export_range(0.0, 60.0, 0.5, "suffix:s") var fan_duration: float = 8.0

@export_group("Ramassage")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var walk_speed: float = 60.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var collect_distance: float = 16.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var collect_duration: float = 2.0

@export_group("Fouille")
## Si le corps signalé a disparu, le policier fouille la cachette la plus proche dans ce rayon.
@export_range(0.0, 640.0, 1.0, "suffix:px") var spot_search_radius: float = 170.0
## Distance à laquelle il peut ouvrir une cachette.
@export_range(1.0, 100.0, 1.0, "suffix:px") var spot_reach: float = 18.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var spot_search_duration: float = 2.0
