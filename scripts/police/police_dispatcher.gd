class_name PoliceDispatcher
extends Node
## Reçoit les appels des témoins et envoie les policiers par la sortie.

signal player_arrested


## Corps signalé, et endroit où il a été vu. Il a pu être déplacé ou caché depuis.
class BodyReport:
	var body: Npc
	var position: Vector2

	## Faux si le corps a disparu : caché, ou déjà ramassé.
	func has_body() -> bool:
		return is_instance_valid(body) and not body.is_queued_for_deletion()


@export var stats: PoliceStats
@export var officer_scene: PackedScene
## Parent des policiers, trié en Y.
@export var entities: Node2D
@export var exit_point: Marker2D

## Temps restant avant l'arrivée de chaque policier attendu.
var _pending_chasers: Array[float] = []
## Temps restant avant l'arrivée du policier chargé des corps, négatif si aucun.
var _pending_collector: float = -1.0
var _reports: Array[BodyReport] = []
## Dernier endroit où un témoin a vu le tueur.
var _killer_position: Vector2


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


## Un témoin a identifié le tueur, vu pour la dernière fois à « seen_at ».
func report_killer(seen_at: Vector2) -> void:
	_killer_position = seen_at
	if _pending_chasers.size() + count_chasers() < stats.max_chasers:
		_pending_chasers.append(stats.arrival_delay)
		AudioManager.play(&"siren")


## Quelqu'un a trouvé un corps à « seen_at », sans savoir qui est le tueur.
## « body » est null si le corps a disparu avant la fin de l'appel.
func report_body(body: Npc, seen_at: Vector2) -> void:
	var report: BodyReport = _find_report(body) if body != null else _find_report_near(seen_at)
	if report == null:
		report = BodyReport.new()
		report.body = body
		_reports.append(report)
	report.position = seen_at
	# Même pour un corps déjà signalé : le policier précédent a pu partir en poursuite.
	if _pending_collector < 0.0 and not _has_collector():
		_pending_collector = stats.arrival_delay
		AudioManager.play(&"siren")


## Prochain signalement à traiter, ou null.
func get_next_report() -> BodyReport:
	return null if _reports.is_empty() else _reports[0]


## Abandonne un signalement : le corps est introuvable ou hors d'atteinte.
func drop_report(report: BodyReport) -> void:
	_reports.erase(report)


func is_reported(body: Npc) -> bool:
	return _find_report(body) != null


func remove_body(body: Npc) -> void:
	_reports.erase(_find_report(body))
	body.queue_free()


## Le joueur a changé d'apparence : sa description ne vaut plus rien.
func forget_killer() -> void:
	_pending_chasers.clear()
	for officer: Officer in _get_officers():
		officer.give_up()


## Vrai si un poursuivant voit le joueur en ce moment.
func is_player_watched() -> bool:
	return _get_officers().any(func(officer: Officer) -> bool: return officer.is_watching_player())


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


func _find_report(body: Npc) -> BodyReport:
	for report: BodyReport in _reports:
		if report.body == body:
			return report
	return null


func _find_report_near(point: Vector2) -> BodyReport:
	for report: BodyReport in _reports:
		if report.position.distance_to(point) <= stats.body_search_radius:
			return report
	return null


func _has_collector() -> bool:
	return _get_officers().size() > count_chasers()


func _get_officers() -> Array[Node]:
	# Un policier qui vient de sortir n'est libéré qu'à la fin de la frame.
	return get_tree().get_nodes_in_group(&"officers").filter(
		func(officer: Officer) -> bool: return not officer.is_queued_for_deletion()
	)


func _spawn_officer(mode: Officer.Mode) -> void:
	var officer: Officer = officer_scene.instantiate()
	officer.stats = stats
	officer.mode = mode
	officer.dispatcher = self
	officer.position = exit_point.global_position
	officer.exit_position = exit_point.global_position
	officer.last_seen_position = _killer_position
	officer.player_reached.connect(player_arrested.emit)
	entities.add_child(officer)
