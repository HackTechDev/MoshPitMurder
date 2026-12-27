class_name Level
extends Node2D
## Racine d'un niveau.

@onready var _navigation_region: NavigationRegion2D = $NavigationRegion2D


func _ready() -> void:
	ConcertManager.restart()
	# Calcul au chargement : la navigation suit toujours les tuiles posées dans l'éditeur.
	_navigation_region.bake_navigation_polygon(false)
