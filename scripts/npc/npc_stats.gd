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

## Probabilité d'aller voir une curiosité (feu de camp…) plutôt que de flâner au hasard.
@export_range(0.0, 1.0, 0.05) var attraction_chance: float = 0.35
@export_range(0.0, 60.0, 0.1, "suffix:s") var min_visit: float = 6.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var max_visit: float = 12.0

@export_group("Baignade")
## Probabilité de plonger après avoir regardé la piscine.
@export_range(0.0, 1.0, 0.05) var swim_chance: float = 0.7
@export_range(0.0, 120.0, 0.5, "suffix:s") var min_swim: float = 10.0
@export_range(0.0, 120.0, 0.5, "suffix:s") var max_swim: float = 18.0
@export_range(1.0, 400.0, 1.0, "suffix:px/s") var swim_speed: float = 45.0

@export_group("Foule")
## Part des PNJ qui rejoignent la fosse pendant un morceau.
@export_range(0.0, 1.0, 0.05) var pit_ratio: float = 0.75
## Effet de l'énergie du morceau sur cette part : pour une ballade, puis pour un morceau déchaîné.
@export var pit_energy_factor: Vector2 = Vector2(0.5, 1.2)
## Temps entre deux bousculades pendant un pogo, et longueur de chacune.
@export_range(0.1, 5.0, 0.05, "suffix:s") var mosh_interval: float = 0.45
@export_range(1.0, 200.0, 1.0, "suffix:px") var mosh_distance: float = 30.0
## Durée de la charge d'un wall of death, avant que le pogo ne devienne désordonné.
@export_range(0.0, 20.0, 0.1, "suffix:s") var charge_duration: float = 3.0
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

## Temps passé à réparer la sono.
@export_range(0.0, 60.0, 0.1, "suffix:s") var repair_duration: float = 3.0
## Distance de la sortie à laquelle un PNJ quitte le festival.
@export_range(1.0, 100.0, 1.0, "suffix:px") var leave_distance: float = 20.0

@export_group("Vision")
@export_range(0.0, 640.0, 1.0, "suffix:px") var vision_distance: float = 110.0
## Ouverture totale du cône de vision.
@export_range(0.0, 360.0, 1.0, "suffix:°") var vision_angle: float = 100.0
## Temps entre deux vérifications. Doit rester inférieur à la durée visible d'un meurtre.
@export_range(0.05, 2.0, 0.05, "suffix:s") var vision_interval: float = 0.2

## Distance à laquelle un corps assis au bar cesse de passer pour un ivrogne.
@export_range(0.0, 200.0, 1.0, "suffix:px") var disguised_body_distance: float = 26.0

@export_group("Toilettes")
## Probabilité d'entrer dans une cabine plutôt que de flâner devant.
@export_range(0.0, 1.0, 0.05) var toilet_chance: float = 0.5
@export_range(0.0, 60.0, 0.5, "suffix:s") var toilet_duration: float = 4.0
## Distance à laquelle le PNJ peut ouvrir une cabine.
@export_range(1.0, 100.0, 1.0, "suffix:px") var toilet_reach: float = 16.0

## Nombre de personnes qui font la queue devant une même cabine.
@export_range(0, 20) var max_queue: int = 3
@export_range(1.0, 60.0, 1.0, "suffix:px") var queue_spacing: float = 14.0
## Attente maximale avant d'abandonner.
@export_range(0.0, 120.0, 0.5, "suffix:s") var queue_patience: float = 12.0

@export_group("Traces de sang")
## Probabilité qu'un PNJ qui voit une trace décide de la suivre.
@export_range(0.0, 1.0, 0.05) var trail_chance: float = 0.35
## Distance entre la dernière goutte et une cachette que le PNJ ira ouvrir.
@export_range(1.0, 200.0, 1.0, "suffix:px") var trail_end_distance: float = 40.0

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

@export_group("Soupçon")
## Soupçon par seconde quand le joueur traîne près d'un corps au sol. À 100, il est démasqué.
@export_range(0.0, 200.0, 1.0) var body_suspicion: float = 28.0
## Soupçon par seconde quand le joueur suit quelqu'un de près.
@export_range(0.0, 200.0, 1.0) var follow_suspicion: float = 14.0
## Soupçon oublié par seconde.
@export_range(0.0, 200.0, 1.0) var suspicion_decay: float = 7.0
## À partir de ce soupçon, le PNJ surveille le joueur et le montre.
@export_range(0.0, 100.0, 1.0) var suspicion_warning: float = 40.0

@export_group("Panique contagieuse")
## Pendant un silence, un témoin qui crie fait fuir ses voisins dans ce rayon.
@export_range(0.0, 640.0, 1.0, "suffix:px") var contagion_radius: float = 60.0

@export_group("Amis")
## Temps avant de s'inquiéter d'un ami disparu.
@export_range(0.0, 300.0, 1.0, "suffix:s") var friend_worry_delay: float = 18.0
## Probabilité de rejoindre son ami plutôt que de flâner au hasard.
@export_range(0.0, 1.0, 0.05) var friend_follow_chance: float = 0.6
@export_range(1.0, 200.0, 1.0, "suffix:px") var friend_distance: float = 24.0

@export_group("Videur")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var tackle_speed: float = 82.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var tackle_distance: float = 13.0
## Durée de poursuite après avoir perdu le tueur de vue.
@export_range(0.0, 60.0, 0.5, "suffix:s") var tackle_memory: float = 4.0

@export_group("Photo avec la mascotte")
@export_range(0.0, 60.0, 0.5, "suffix:s") var photo_duration: float = 6.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var photo_distance: float = 20.0

@export_group("Influenceur")
## Durée de l'appel par rapport aux autres : il est déjà en direct.
@export_range(0.05, 2.0, 0.05) var influencer_call_factor: float = 0.5

@export_group("Apparence")
@export var lines: NpcLines
## Description de chaque apparence, dans le même ordre que « looks », pour les indices.
@export var look_names: PackedStringArray = PackedStringArray()
## Description de chaque habitude (énumération Npc.Habit), pour les indices.
@export var habit_names: PackedStringArray = PackedStringArray()
@export var bouncer_look: Texture2D
@export var influencer_look: Texture2D
@export var drunk_look: Texture2D
## Planches de personnages, tirées au hasard. Voir CharacterSprite pour leur disposition.
@export var looks: Array[Texture2D] = []
