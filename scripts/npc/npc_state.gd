class_name NpcState
extends Node
## Classe de base des états d'un PNJ. Un script par état, le nom du nœud sert d'identifiant.

## Signe affiché au-dessus du PNJ (vide = rien).
@export var status_text: String = ""
@export var status_color: Color = Color.WHITE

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


## Le PNJ voit le joueur tuer quelqu'un. Par défaut, il panique.
func on_murder_seen() -> void:
	npc.change_state(^"Panic")


## Le PNJ voit un corps qu'il ne connaît pas encore. Par défaut, il va regarder.
func on_body_seen(body: Npc) -> void:
	npc.inspected_body = body
	npc.change_state(^"Investigate")
