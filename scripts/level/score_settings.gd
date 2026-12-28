class_name ScoreSettings
extends Resource
## Barème du score de fin de partie. Le rang dépend du score, après une victoire seulement.

@export var victory_points: int = 5000
## Points par seconde de concert restante, comptée à partir de la durée de référence.
@export var second_points: int = 5
@export_range(0.0, 3600.0, 1.0, "suffix:s") var reference_duration: float = 420.0
@export var hidden_body_points: int = 100
@export var challenge_points: int = 1000
@export var witness_penalty: int = 200
@export var innocent_penalty: int = 300
## Rangs, du plus modeste au plus glorieux, et score nécessaire pour chacun.
@export var ranks: PackedStringArray = PackedStringArray(
	["Spectateur", "Roadie", "Tête d'affiche", "Légende"]
)
@export var rank_scores: PackedInt32Array = PackedInt32Array([0, 4000, 6000, 8000])
@export var defeat_rank: String = "Viré du festival"


func get_rank(score: int, victory: bool) -> String:
	if not victory:
		return defeat_rank
	var rank: String = ranks[0]
	for i: int in ranks.size():
		if score >= rank_scores[i]:
			rank = ranks[i]
	return rank
