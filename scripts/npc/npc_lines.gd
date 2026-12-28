class_name NpcLines
extends Resource
## Répliques des festivaliers, tirées au hasard selon la situation.
## La police du jeu n'a ni « ç », ni « î », ni « œ ».

@export var lines: Dictionary[StringName, PackedStringArray] = {}
## Probabilité de dire quelque chose quand l'occasion se présente.
@export_range(0.0, 1.0, 0.05) var chance: float = 0.4
@export_range(0.5, 20.0, 0.5, "suffix:s") var duration: float = 2.5
## Nombre de répliques affichées en même temps, pour garder l'écran lisible.
@export_range(1, 50) var max_visible: int = 3


func pick(situation: StringName) -> String:
	var choices: PackedStringArray = lines.get(situation, PackedStringArray())
	return choices[randi() % choices.size()] if not choices.is_empty() else ""
