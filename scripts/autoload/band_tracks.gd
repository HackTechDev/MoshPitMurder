class_name BandTracks
extends Resource
## Groupe fourni avec le jeu : ses extraits remplacent le dossier « bands » quand il est vide,
## et toujours dans la version web.

@export var band: String = ""
## Affiché avec le titre ; choisit aussi les musiciens (voir BandLook).
@export var style: String = ""
@export var title: String = ""
## De 0 (ballade) à 1 (déchaîné), comme dans « bands.json ».
@export_range(0.0, 1.0, 0.05) var energy: float = 0.7
## Extraits d'une même chanson, joués à tour de rôle.
@export var clips: Array[AudioStream] = []
