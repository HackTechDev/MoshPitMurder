class_name DifficultySettings
extends Resource
## Niveau de difficulté : multiplie les réglages habituels.

@export var display_name: String = "Normal"
## Plus de monde, donc plus de témoins.
@export_range(0.1, 3.0, 0.05) var crowd_factor: float = 1.0
@export_range(0.1, 3.0, 0.05) var vision_factor: float = 1.0
## Délai avant l'arrivée de la police.
@export_range(0.1, 5.0, 0.05) var arrival_factor: float = 1.0
## Durée des recherches avant l'abandon.
@export_range(0.1, 5.0, 0.05) var search_factor: float = 1.0
@export_range(0.1, 5.0, 0.05) var score_factor: float = 1.0


## Réglages des PNJ pour cette partie. « level_vision » dépend du niveau, la nuit par exemple.
func scale_npc_stats(stats: NpcStats, level_vision: float) -> NpcStats:
	if is_equal_approx(vision_factor * level_vision, 1.0):
		return stats
	var scaled: NpcStats = stats.duplicate()
	scaled.vision_distance *= vision_factor * level_vision
	return scaled


func scale_police_stats(stats: PoliceStats, level_vision: float) -> PoliceStats:
	var factors: Array[float] = [vision_factor * level_vision, arrival_factor, search_factor]
	if factors.all(func(factor: float) -> bool: return is_equal_approx(factor, 1.0)):
		return stats
	var scaled: PoliceStats = stats.duplicate()
	scaled.vision_distance *= vision_factor * level_vision
	scaled.arrival_delay *= arrival_factor
	scaled.search_duration *= search_factor
	return scaled
