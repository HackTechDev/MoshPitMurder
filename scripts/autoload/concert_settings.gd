class_name ConcertSettings
extends Resource
## Réglages du concert.

@export_range(1.0, 300.0, 1.0, "suffix:s") var song_duration: float = 40.0
@export_range(1.0, 300.0, 1.0, "suffix:s") var silence_duration: float = 15.0
## Rayon d'audition d'un meurtre pendant un morceau.
@export_range(0.0, 640.0, 1.0, "suffix:px") var song_hearing_radius: float = 0.0
## Rayon d'audition d'un meurtre pendant un silence.
@export_range(0.0, 640.0, 1.0, "suffix:px") var silence_hearing_radius: float = 120.0
