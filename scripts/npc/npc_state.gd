class_name NpcState
extends Node
## Classe de base des états d'un PNJ. Un script par état, le nom du nœud sert d'identifiant.

var npc: Npc


## Appelée à l'entrée dans l'état.
func enter() -> void:
	pass


## Appelée à la sortie de l'état.
func exit() -> void:
	pass


## Appelée à chaque frame physique tant que l'état est actif.
func physics_update(_delta: float) -> void:
	pass
