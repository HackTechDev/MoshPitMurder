extends Node
## Autoload « GameSession » : choix de la partie (niveau, difficulté, mode), bilan et records.

const LEVELS: Array[String] = [
	"res://scenes/level/level.tscn",
	"res://scenes/level/camping.tscn",
	"res://scenes/level/backstage.tscn",
	"res://scenes/level/parking.tscn",
	"res://scenes/level/hotel.tscn",
]
const LEVEL_NAMES: Array[String] = ["La fosse", "Camping", "Coulisses", "Parking", "Hôtel"]
const DIFFICULTIES: Array[DifficultySettings] = [
	preload("res://resources/difficulty_easy.tres"),
	preload("res://resources/difficulty_normal.tres"),
	preload("res://resources/difficulty_hard.tres"),
]
const NORMAL: int = 1
const SCORE: ScoreSettings = preload("res://resources/score_settings.tres")
const RECORDS_SECTION: String = "records"
const CHALLENGES_SECTION: String = "challenges"

## Fichier des records. Vide : rien n'est enregistré (tests).
var save_path: String = "user://records.cfg"

var level_index: int = 0
var difficulty_index: int = NORMAL
## Les cibles ne sont pas marquées : un indice décrit la prochaine.
var clue_mode: bool = false
## Partie du jour : niveau, places et cibles tirés de la date, identiques pour tous.
var daily: bool = false

var run: RunStats = RunStats.new()

## Choix avec lesquels le niveau affiché a été chargé.
var _applied_choice: String = ""
var _records: ConfigFile = ConfigFile.new()


func _ready() -> void:
	_records.load(save_path)


## Appelée au chargement d'un niveau : nouveau bilan.
func begin_run(level_path: String) -> void:
	run = RunStats.new()
	# Une scène lancée directement depuis l'éditeur impose son niveau.
	if get_level_path() != level_path and level_path in LEVELS:
		level_index = LEVELS.find(level_path)
		daily = false
	_applied_choice = get_choice()


## Vrai si les choix ont changé depuis le chargement du niveau : il faut le recharger.
func needs_reload() -> bool:
	return _applied_choice != get_choice()


## Identifie la partie choisie ; sert aussi de clé pour les records.
func get_choice() -> String:
	if daily:
		return "daily_%s" % get_today()
	return "%s_%d_%s" % [
		LEVELS[level_index].get_file().get_basename(),
		difficulty_index,
		"clues" if clue_mode else "marked",
	]


func get_level_path() -> String:
	return LEVELS[_get_level()]


func get_level_name() -> String:
	return LEVEL_NAMES[_get_level()]


func get_difficulty() -> DifficultySettings:
	return DIFFICULTIES[NORMAL if daily else difficulty_index]


func uses_clues() -> bool:
	return clue_mode and not daily


## Date universelle : la partie du jour change au même moment partout.
func get_today() -> String:
	return Time.get_date_string_from_system(true)


func get_daily_seed() -> int:
	return get_today().hash()


## Enregistre le score s'il bat le record. Renvoie le record précédent, ou -1.
func submit_score(score: int, victory: bool) -> int:
	var previous: int = _records.get_value(RECORDS_SECTION, get_choice(), -1)
	if not victory:
		return previous
	for challenge: StringName in run.get_challenges(true):
		_records.set_value(CHALLENGES_SECTION, challenge, true)
	if score > previous:
		_records.set_value(RECORDS_SECTION, get_choice(), score)
	if not save_path.is_empty():
		_records.save(save_path)
	return previous


func is_challenge_done(challenge: StringName) -> bool:
	return _records.get_value(CHALLENGES_SECTION, challenge, false)


func _get_level() -> int:
	return get_daily_seed() % LEVELS.size() if daily else level_index
