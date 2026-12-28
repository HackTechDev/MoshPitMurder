class_name ConcertSettings
extends Resource
## Réglages du concert.

@export_range(1.0, 300.0, 1.0, "suffix:s") var song_duration: float = 40.0
@export_range(1.0, 300.0, 1.0, "suffix:s") var silence_duration: float = 15.0
## Rayon d'audition d'un meurtre pendant un morceau.
@export_range(0.0, 640.0, 1.0, "suffix:px") var song_hearing_radius: float = 0.0
## Rayon d'audition d'un meurtre pendant un silence.
@export_range(0.0, 640.0, 1.0, "suffix:px") var silence_hearing_radius: float = 120.0
## Nombre de morceaux avant que le public ne rentre chez lui.
@export_range(1, 50) var song_count: int = 8
## Dernières secondes d'un morceau, annoncées à l'écran et par le batteur.
@export_range(0.0, 30.0, 0.5, "suffix:s") var warning_duration: float = 5.0

@export_group("Ballade")
## En dessous de cette énergie, un morceau est une ballade : il couvre mal le bruit.
@export_range(0.0, 1.0, 0.05) var ballad_energy: float = 0.4
@export_range(0.0, 640.0, 1.0, "suffix:px") var ballad_hearing_radius: float = 55.0

@export_group("Pogo")
## Énergie nécessaire pour déclencher un pogo.
@export_range(0.0, 1.0, 0.05) var pogo_energy: float = 0.6
## Moment du pogo, en part du morceau.
@export_range(0.0, 1.0, 0.05) var pogo_start: float = 0.45
@export_range(0.0, 60.0, 0.5, "suffix:s") var pogo_duration: float = 9.0

## Probabilité qu'un pogo commence par un wall of death.
@export_range(0.0, 1.0, 0.05) var wall_chance: float = 0.4
## Durée pendant laquelle la fosse s'ouvre en deux, juste avant le pogo.
@export_range(0.0, 30.0, 0.5, "suffix:s") var wall_duration: float = 5.0

@export_group("Solo de batterie")
## Probabilité d'un solo pendant un silence.
@export_range(0.0, 1.0, 0.05) var solo_chance: float = 0.5
@export_range(0.0, 1.0, 0.05) var solo_start: float = 0.45
## Doit correspondre à la durée du bruitage « drum_solo ».
@export_range(0.0, 60.0, 0.5, "suffix:s") var solo_duration: float = 3.5

@export_group("Rappel")
## Nombre maximal de cibles restantes pour obtenir un rappel.
@export_range(1, 100) var encore_max_targets: int = 2
## Durée de headbang dans la fosse qui fait revenir le groupe.
@export_range(0.1, 30.0, 0.1, "suffix:s") var encore_headbang_duration: float = 3.0
