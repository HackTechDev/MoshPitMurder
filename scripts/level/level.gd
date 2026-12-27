class_name Level
extends Node2D
## Racine d'un niveau : règles de la partie, victoire et défaite.

## Nombre de cibles à éliminer pour gagner.
@export_range(1, 100) var target_count: int = 10

var _targets_killed: int = 0
var _game_over: bool = false

@onready var _navigation_region: NavigationRegion2D = $NavigationRegion2D
@onready var _npc_spawner: NpcSpawner = $NpcSpawner
@onready var _police_dispatcher: PoliceDispatcher = $PoliceDispatcher
@onready var _hud: Hud = $Hud


func _ready() -> void:
	ConcertManager.restart()
	_npc_spawner.crowd_spawned.connect(_on_crowd_spawned)
	_police_dispatcher.player_arrested.connect(_end_game.bind(false))
	_hud.restart_requested.connect(_restart)
	_hud.show_targets(_targets_killed, target_count)
	# Calcul au chargement : la navigation suit toujours les tuiles posées dans l'éditeur.
	_navigation_region.bake_navigation_polygon(false)


func _on_crowd_spawned(npcs: Array[Npc]) -> void:
	# Impossible de marquer plus de cibles qu'il n'y a de PNJ.
	target_count = mini(target_count, npcs.size())
	_hud.show_targets(_targets_killed, target_count)
	# Les PNJ sont placés au hasard : les premiers suffisent.
	for npc: Npc in npcs.slice(0, target_count):
		npc.mark_as_target()
		npc.died.connect(_on_target_died)


func _on_target_died() -> void:
	_targets_killed += 1
	AudioManager.play(&"target_down")
	_hud.show_targets(_targets_killed, target_count)
	if _targets_killed >= target_count:
		_end_game(true)


func _end_game(victory: bool) -> void:
	if _game_over:
		return
	_game_over = true
	get_tree().paused = true
	_hud.show_result(victory)
	AudioManager.play(&"victory" if victory else &"defeat")


func _restart() -> void:
	get_tree().paused = false
	AudioManager.stop_all()
	get_tree().reload_current_scene()
