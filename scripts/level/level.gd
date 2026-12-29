class_name Level
extends Node2D
## Racine d'un niveau : règles de la partie, victoire et défaite.

## Nombre de cibles à éliminer pour gagner.
@export_range(1, 100) var target_count: int = 10

## Portée de vue dans ce niveau : la nuit, on voit moins loin.
@export_range(0.1, 2.0, 0.05) var vision_factor: float = 1.0

## Cibles encore en vie, dans l'ordre des indices.
var _targets: Array[Npc] = []
var _targets_killed: int = 0
## Temps de headbang accumulé pour obtenir un rappel.
var _encore_time: float = 0.0
var _game_over: bool = false

@onready var _navigation_region: NavigationRegion2D = $NavigationRegion2D
@onready var _npc_spawner: NpcSpawner = $NpcSpawner
@onready var _police_dispatcher: PoliceDispatcher = $PoliceDispatcher
@onready var _hud: Hud = $Hud
@onready var _impact: Impact = $Impact
@onready var _player: Player = $Entities/Player


func _ready() -> void:
	GameSession.begin_run(scene_file_path)
	_police_dispatcher.stats = GameSession.get_difficulty().scale_police_stats(
		_police_dispatcher.stats, vision_factor
	)
	ConcertManager.restart()
	_npc_spawner.crowd_spawned.connect(_on_crowd_spawned)
	_police_dispatcher.player_arrested.connect(_end_game.bind(false))
	_hud.restart_requested.connect(_restart)
	_player.struck.connect(_impact.hit)
	_player.burned.connect(_end_game.bind(false, "Grillé !"))
	for trap: Node in get_tree().get_nodes_in_group(&"interactables"):
		if trap.has_signal(&"fell"):
			trap.fell.connect(_impact.hit)
		if trap is CableTrap:
			trap.player_electrocuted.connect(_end_game.bind(false, "Électrocuté !"))
	for hazard: Hazard in get_tree().get_nodes_in_group(&"hazards"):
		hazard.received.connect(_impact.hit)
	_hud.show_targets(_targets_killed, target_count)
	# Calcul au chargement : la navigation suit toujours les tuiles posées dans l'éditeur.
	_navigation_region.bake_navigation_polygon(false)


func _physics_process(delta: float) -> void:
	GameSession.run.duration += delta
	_update_encore(delta)


## Dernier silence : headbanger dans la fosse fait revenir le groupe, s'il reste peu de cibles.
func _update_encore(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var settings: ConcertSettings = ConcertManager.SETTINGS
	var asking: bool = (
		can_ask_encore()
		and player.is_headbanging()
		and CrowdZone.contains(get_tree(), CrowdZone.Kind.PIT, player.global_position)
	)
	_encore_time = _encore_time + delta if asking else 0.0
	if _encore_time >= settings.encore_headbang_duration:
		_encore_time = 0.0
		ConcertManager.play_encore()


func can_ask_encore() -> bool:
	var targets_left: int = target_count - _targets_killed
	return (
		ConcertManager.can_play_encore()
		and targets_left <= ConcertManager.SETTINGS.encore_max_targets
	)


func _on_crowd_spawned(npcs: Array[Npc]) -> void:
	# Impossible de marquer plus de cibles qu'il n'y a de PNJ.
	target_count = mini(target_count, npcs.size())
	_hud.show_targets(_targets_killed, target_count)
	_targets = npcs.slice(0, target_count)
	for npc: Npc in npcs:
		npc.died.connect(_on_npc_died.bind(npc))
	_assign_routes()
	if GameSession.uses_clues():
		_give_clues(npcs)
	# Les PNJ sont placés au hasard : les premiers suffisent.
	for npc: Npc in npcs.slice(0, target_count):
		npc.mark_as_target(not GameSession.uses_clues())
		npc.left.connect(_on_target_left)


## Répartit les rondes du niveau entre les cibles. Celles qui partagent une ronde partent d'arrêts
## éloignés, pour ne pas se suivre. Sans ronde, elles se comportent comme les autres.
func _assign_routes() -> void:
	var routes: Array[Node] = get_tree().get_nodes_in_group(&"target_routes")
	if routes.is_empty():
		return
	var walkers: int = ceili(float(_targets.size()) / routes.size())
	for i: int in _targets.size():
		var route: TargetRoute = routes[i % routes.size()]
		var rank: int = floori(float(i) / routes.size())
		_targets[i].assign_route(route, floori(float(rank * route.get_stop_count()) / walkers))


## Donne une habitude à chacun, sans qu'un innocent corresponde à l'indice d'une cible.
func _give_clues(npcs: Array[Npc]) -> void:
	var habits: Array[Npc.Habit] = [Npc.Habit.BEER, Npc.Habit.PIT, Npc.Habit.LONER]
	var clues: Array[String] = []
	for npc: Npc in npcs:
		npc.habit = habits.pick_random()
		if npc in _targets:
			clues.append(npc.get_clue())
			continue
		if npc.role != Npc.Role.NORMAL:
			# Une tenue à part suffit à les distinguer.
			npc.habit = Npc.Habit.NONE
			continue
		habits.shuffle()
		for habit: Npc.Habit in habits:
			npc.habit = habit
			if npc.get_clue() not in clues:
				break
		while npc.get_clue() in clues:
			npc.set_look(randi() % npc.stats.looks.size())


## Indice de la prochaine cible, vide si les cibles sont marquées.
func get_clue() -> String:
	if not GameSession.uses_clues() or _targets.is_empty():
		return ""
	return _targets[0].get_clue()


func _on_npc_died(npc: Npc) -> void:
	GameSession.run.add_kill(npc)
	if npc.is_target:
		_targets.erase(npc)
		_on_target_died()


func _on_target_died() -> void:
	_targets_killed += 1
	AudioManager.play(&"target_down")
	_hud.show_targets(_targets_killed, target_count)
	if _targets_killed >= target_count:
		_end_game(true)


## Une cible est rentrée chez elle : il est trop tard pour gagner.
func _on_target_left() -> void:
	_end_game(false, "Trop tard !")


func _end_game(victory: bool, title: String = "") -> void:
	if _game_over:
		return
	_game_over = true
	get_tree().paused = true
	_hud.show_result(victory, title)
	AudioManager.play(&"victory" if victory else &"defeat")


func _restart() -> void:
	get_tree().paused = false
	AudioManager.stop_all()
	get_tree().reload_current_scene()
