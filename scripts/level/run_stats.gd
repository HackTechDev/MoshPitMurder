class_name RunStats
extends RefCounted
## Ce qui s'est passé pendant la partie, pour le score, les défis et l'affiche de fin.

const CHALLENGES: Dictionary[StringName, String] = {
	&"ghost": "Fantôme",
	&"no_hiding": "Sans cachette",
	&"silence_only": "En silence",
}

var duration: float = 0.0
var witnesses: int = 0
var bodies_hidden: int = 0
var targets_killed: int = 0
var innocents_killed: int = 0
## Meurtres commis pendant un morceau.
var kills_in_song: int = 0
## Vrai si un policier a vu le joueur sur le fait.
var seen_by_police: bool = false
## Planches des cibles éliminées, pour l'affiche.
var victim_sheets: Array[Texture2D] = []


func add_kill(npc: Npc) -> void:
	if npc.is_target:
		targets_killed += 1
		victim_sheets.append(npc.get_sheet())
	else:
		innocents_killed += 1
	if ConcertManager.is_song_playing():
		kills_in_song += 1


## Défis réussis : gagner sans être vu, sans cachette, ou uniquement pendant les silences.
func get_challenges(victory: bool) -> Array[StringName]:
	var done: Array[StringName] = []
	if not victory:
		return done
	if witnesses == 0 and not seen_by_police:
		done.append(&"ghost")
	if bodies_hidden == 0:
		done.append(&"no_hiding")
	if kills_in_song == 0:
		done.append(&"silence_only")
	return done


func get_score(settings: ScoreSettings, victory: bool, factor: float) -> int:
	var score: float = (
		bodies_hidden * settings.hidden_body_points
		- witnesses * settings.witness_penalty
		- innocents_killed * settings.innocent_penalty
	)
	if victory:
		score += settings.victory_points
		score += maxf(settings.reference_duration - duration, 0.0) * settings.second_points
		score += get_challenges(true).size() * settings.challenge_points
	return maxi(roundi(score * factor), 0)
