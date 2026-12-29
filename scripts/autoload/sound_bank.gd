class_name SoundBank
extends Resource
## Sons du jeu. Pour remplacer un son, glisser un autre fichier dans l'inspecteur.

@export_group("Musique et ambiance")
## Morceaux joués à tour de rôle, dans un ordre aléatoire, si le dossier « bands » est vide.
@export var songs: Array[AudioStream] = []
## Nom du groupe et titre affichés pour ces morceaux.
@export var song_band: String = "Mosh Pit Murder"
@export var song_style: String = "Thrash metal"
@export var song_title: String = "Mosh Pit Murder"
@export var crowd: AudioStream
@export_range(-60.0, 12.0, 0.5, "suffix:dB") var song_volume: float = -9.0
@export_range(-60.0, 12.0, 0.5, "suffix:dB") var crowd_volume: float = -14.0
## Durée d'apparition du brouhaha au début d'un silence.
@export_range(0.0, 10.0, 0.1, "suffix:s") var crowd_fade: float = 2.0

@export_group("Bruitages")
@export var effects: Dictionary[StringName, AudioStream] = {}
@export_range(-60.0, 12.0, 0.5, "suffix:dB") var effects_volume: float = -4.0
## Un même bruitage ne se répète pas avant ce délai (dix témoins qui crient ensemble).
@export_range(0.0, 2.0, 0.01, "suffix:s") var min_repeat_delay: float = 0.12
## Nombre de bruitages simultanés.
@export_range(1, 64) var max_voices: int = 16
