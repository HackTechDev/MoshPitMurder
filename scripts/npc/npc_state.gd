class_name NpcState
extends Node
## Classe de base des états d'un PNJ. Un script par état, le nom du nœud sert d'identifiant.

## Bulles de status_icons.png, dans l'ordre de l'image.
enum StatusIcon { NONE = -1, ALERT, QUESTION, PHONE, SLEEP }

## Bulle affichée au-dessus du PNJ.
@export var status_icon: StatusIcon = StatusIcon.NONE

## Vrai si un changement de phase du concert peut interrompre cet état.
@export var follows_concert: bool = false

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


## Le PNJ voit le joueur tuer ou porter un corps. Par défaut, il panique.
func on_killer_seen() -> void:
	npc.change_state(^"Panic")


## Le PNJ voit un corps qu'il ne connaît pas encore. Par défaut, il va regarder.
func on_body_seen(body: Npc) -> void:
	npc.inspected_body = body
	npc.investigate_position = body.global_position
	npc.change_state(^"Investigate")


## Le PNJ entend un meurtre. Par défaut, il va voir d'où vient le bruit.
func on_noise_heard(source: Vector2) -> void:
	npc.inspected_body = null
	npc.investigate_position = source
	npc.change_state(^"Investigate")
