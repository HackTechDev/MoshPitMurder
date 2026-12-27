class_name PoliceDispatcher
extends Node
## Reçoit les appels des témoins et envoie les policiers par la sortie.

signal player_arrested

@export var stats: PoliceStats
@export var officer_scene: PackedScene
## Parent des policiers, trié en Y.
@export var entities: Node2D
@export var exit_point: Marker2D

## Temps restant avant l'arrivée de chaque policier attendu.
var _pending_chasers: Array[float] = []
## Temps restant avant l'arrivée du policier chargé des corps, négatif si aucun.
var _pending_collector: float = -1.0
var _reported_bodies: Array[Npc] = []


func _physics_process(delta: float) -> void:
	for i: int in range(_pending_chasers.size() - 1, -1, -1):
		_pending_chasers[i] -= delta
		if _pending_chasers[i] <= 0.0:
			_pending_chasers.remove_at(i)
			_spawn_officer(Officer.Mode.CHASE)
	if _pending_collector >= 0.0:
		_pending_collector -= delta
		if _pending_collector < 0.0:
			_spawn_officer(Officer.Mode.COLLECT)


## Un témoin a identifié le tueur.
func report_killer() -> void:
	if _pending_chasers.size() + count_chasers() < stats.max_chasers:
		_pending_chasers.append(stats.arrival_delay)
		AudioManager.play(&"siren")


## Quelqu'un a trouvé un corps, sans savoir qui est le tueur.
func report_body(body: Npc) -> void:
	if body not in _reported_bodies:
		_reported_bodies.append(body)
	# Même pour un corps déjà signalé : le policier précédent a pu partir en poursuite.
	if _pending_collector < 0.0 and not _has_collector():
		_pending_collector = stats.arrival_delay
		AudioManager.play(&"siren")


## Prochain corps à ramasser, ou null.
func get_next_body() -> Npc:
	return null if _reported_bodies.is_empty() else _reported_bodies[0]


func remove_body(body: Npc) -> void:
	_reported_bodies.erase(body)
	body.queue_free()


func count_chasers() -> int:
	return _get_officers().filter(
		func(officer: Officer) -> bool: return officer.mode == Officer.Mode.CHASE
	).size()


## Temps avant la prochaine arrivée, négatif si aucun policier n'est attendu.
func get_next_arrival() -> float:
	var next: float = _pending_collector
	for time: float in _pending_chasers:
		next = time if next < 0.0 else minf(next, time)
	return next


func is_killer_identified() -> bool:
	return not _pending_chasers.is_empty() or count_chasers() > 0


func _has_collector() -> bool:
	return _get_officers().size() > count_chasers()


func _get_officers() -> Array[Node]:
	return get_tree().get_nodes_in_group(&"officers")


func _spawn_officer(mode: Officer.Mode) -> void:
	var officer: Officer = officer_scene.instantiate()
	officer.stats = stats
	officer.mode = mode
	officer.dispatcher = self
	officer.position = exit_point.global_position
	officer.exit_position = exit_point.global_position
	officer.player_reached.connect(player_arrested.emit)
	entities.add_child(officer)
