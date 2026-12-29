class_name Officer
extends CharacterBody2D
## Policier. Il poursuit le tueur identifié, ou ramasse les corps signalés puis repart.
## Il ne sait que ce qu'il voit et ce qu'on lui a signalé.
## S'il voit le joueur tuer ou porter un corps, il se lance à sa poursuite.
## S'il entend un meurtre, il va voir et ramasse le corps qu'il trouve.

signal player_reached

enum Mode { CHASE, COLLECT, LEAVE, INVESTIGATE, SEARCH_SPOT, PATROL, ENJOY }

## Écart à partir duquel le chemin est recalculé vers une cible mobile, en pixels.
const REPATH_DISTANCE: float = 4.0

@export var stats: PoliceStats
## Couches physiques qui bloquent la vue.
@export_flags_2d_physics var blocking_mask: int = 8

var mode: Mode = Mode.COLLECT
var dispatcher: PoliceDispatcher
## Vrai s'il reste surveiller le festival au lieu de repartir.
var is_patrol: bool = false
## Endroit par lequel le policier repart.
var exit_position: Vector2
## Direction du regard (normalisée). Le policier arrive par le bas de l'écran.
var facing: Vector2 = Vector2.UP
## Dernier endroit connu du tueur.
var last_seen_position: Vector2

var _collect_time: float = 0.0
var _noise_position: Vector2
var _noise_reached: bool = false
var _reaction_time_left: float = 0.0
var _look_time_left: float = 0.0
var _searching: bool = false
var _search_position: Vector2
var _search_time_left: float = 0.0
## Cachette que le policier va fouiller.
var _spot: HidingSpot
## Temps restant à headbanguer, et dernier morceau pour lequel il s'est posé la question.
var _fan_time_left: float = 0.0
var _fan_song: int = 0
var _radio_time_left: float = 0.0
var _stuck_time: float = 0.0
var _time_to_next_look: float = 0.0
var _last_progress_position: Vector2

@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _sprite: CharacterSprite = $Sprite


func _ready() -> void:
	_agent.target_position = global_position
	_last_progress_position = global_position
	_search_position = global_position
	if mode == Mode.CHASE:
		_start_chase()


func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	_radio_time_left = maxf(_radio_time_left - delta, 0.0)
	# Devant la scène, il ne voit plus rien d'autre.
	if mode not in [Mode.CHASE, Mode.ENJOY] and _sees_killer():
		GameSession.run.seen_by_police = true
		last_seen_position = get_tree().get_first_node_in_group(&"player").global_position
		_start_chase()
	if mode not in [Mode.CHASE, Mode.ENJOY]:
		_look_for_bodies(delta)
	match mode:
		Mode.CHASE:
			_chase(delta)
		Mode.COLLECT:
			_collect(delta)
		Mode.LEAVE:
			_leave()
		Mode.INVESTIGATE:
			_investigate(delta)
		Mode.SEARCH_SPOT:
			_search_spot(delta)
		Mode.PATROL:
			_patrol(delta)
		Mode.ENJOY:
			_enjoy(delta)
	_sprite.play_action(_get_action(), facing, velocity.length())


## Appelée quand un meurtre bruyant a lieu à portée d'oreille.
func hear_murder(source: Vector2) -> void:
	# En poursuite, il sait déjà qui il cherche.
	if mode == Mode.CHASE:
		return
	mode = Mode.INVESTIGATE
	_noise_position = source
	_noise_reached = false
	_collect_time = 0.0
	_reaction_time_left = stats.noise_reaction_time
	_look_time_left = stats.investigate_duration


## Bord du champ de vision, pour l'affichage de debug.
func get_vision_edge(ray_count: int) -> PackedVector2Array:
	return VisionUtils.get_edge(
		self, facing, stats.vision_distance, stats.vision_angle, blocking_mask, ray_count
	)


func _get_action() -> StringName:
	if velocity != Vector2.ZERO:
		return &"walk"
	if mode == Mode.ENJOY and _fan_time_left < stats.fan_duration:
		return &"headbang"
	return &"collect" if _collect_time > 0.0 else &"idle"


## Vrai si le joueur est pris sur le fait, dans le champ de vision du policier.
func _sees_killer() -> bool:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	return player.is_incriminated() and VisionUtils.can_see(
		self,
		facing,
		player.global_position,
		stats.vision_distance,
		stats.vision_angle,
		blocking_mask
	)


## Ajoute à la liste de ramassage les corps au sol que personne n'a encore signalés.
func _look_for_bodies(delta: float) -> void:
	_time_to_next_look -= delta
	if _time_to_next_look > 0.0:
		return
	_time_to_next_look = stats.vision_interval
	for body: Npc in get_tree().get_nodes_in_group(&"bodies"):
		if body.is_carried or dispatcher.is_reported(body):
			continue
		if VisionUtils.can_see(
			self,
			facing,
			body.global_position,
			stats.vision_distance,
			stats.vision_angle,
			blocking_mask
		):
			dispatcher.report_body(body, body.global_position)


func _start_chase() -> void:
	mode = Mode.CHASE
	_searching = false
	AudioManager.play(&"whistle")


## Il court là où il a vu le joueur en dernier, fouille au hasard, puis abandonne.
func _chase(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var distance: float = global_position.distance_to(player.global_position)
	if distance <= stats.arrest_distance and player.is_recognizable():
		player_reached.emit()
		return
	if _can_spot(player, distance):
		if not player.is_headbanging() or distance <= stats.recognition_distance:
			_searching = false
			last_seen_position = player.global_position
			_share_sighting()
			_walk_towards(last_seen_position, stats.chase_speed)
			# Il garde le joueur à l'œil, même quand le chemin fait un détour.
			facing = global_position.direction_to(player.global_position)
			return
		# Le tueur se fond dans la foule sous ses yeux : il perd sa trace.
		if not _searching:
			_start_search()
	if _searching:
		_search(delta)
	elif _is_at(last_seen_position) or not _walk_towards(last_seen_position, stats.chase_speed):
		_start_search()


## Vrai si le joueur est dans le champ de vision, ou tout près sans mur entre les deux.
func _can_spot(player: Player, distance: float) -> bool:
	if not player.is_recognizable():
		return false
	var angle: float = 360.0 if distance <= stats.recognition_distance else stats.vision_angle
	return VisionUtils.can_see(
		self, facing, player.global_position, stats.vision_distance, angle, blocking_mask
	)


## Vrai si ce policier est en poursuite et voit le joueur en ce moment.
func is_watching_player() -> bool:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var distance: float = global_position.distance_to(player.global_position)
	return mode == Mode.CHASE and _can_spot(player, distance)


## Un collègue, un témoin ou un farceur dit où se trouve le tueur.
func hear_sighting(seen_at: Vector2) -> void:
	if mode == Mode.CHASE and not is_watching_player():
		_searching = false
		last_seen_position = seen_at


## Part du temps de recherche restant avant l'abandon, de 1 à 0.
func get_pursuit_ratio() -> float:
	return _search_time_left / maxf(stats.search_duration, 0.01) if _searching else 1.0


func _share_sighting() -> void:
	if _radio_time_left > 0.0:
		return
	_radio_time_left = stats.radio_interval
	for officer: Officer in get_tree().get_nodes_in_group(&"officers"):
		var distance: float = global_position.distance_to(officer.global_position)
		if officer != self and distance <= stats.radio_range:
			officer.hear_sighting(last_seen_position)


## Abandonne la poursuite.
func give_up() -> void:
	if mode == Mode.CHASE:
		_searching = false
		mode = Mode.COLLECT


func _start_search() -> void:
	_searching = true
	_search_time_left = stats.search_duration
	_pick_search_position()


func _search(delta: float) -> void:
	_search_time_left -= delta
	if _search_time_left <= 0.0:
		# Trace perdue : il s'occupe des corps signalés, ou repart.
		give_up()
	elif _is_at(_search_position) or not _walk_towards(_search_position, stats.walk_speed):
		_pick_search_position()


func _pick_search_position() -> void:
	_search_position = NavigationUtils.random_reachable_point(
		_agent.get_navigation_map(), global_position
	)


## Il va là où le corps a été signalé : s'il a été déplacé, il ne sait pas où.
func _collect(delta: float) -> void:
	var report: PoliceDispatcher.BodyReport = dispatcher.get_next_report()
	if report == null:
		_look_time_left = 0.0
		_pick_search_position()
		mode = Mode.PATROL if is_patrol else Mode.LEAVE
		return
	if global_position.distance_to(report.position) > stats.collect_distance:
		_collect_time = 0.0
		_look_time_left = stats.investigate_duration
		if not _walk_towards(report.position, stats.walk_speed):
			dispatcher.drop_report(report)
		return
	if not report.has_body():
		_look_around(delta, report)
		return
	var body: Npc = report.body
	if global_position.distance_to(body.global_position) <= stats.collect_distance:
		if body.is_carried:
			# Pris sur le fait : quelqu'un se promène avec le corps.
			last_seen_position = body.global_position
			_start_chase()
			return
		_collect_time += delta
		if _collect_time >= stats.collect_duration:
			_collect_time = 0.0
			dispatcher.remove_body(body)
		return
	_collect_time = 0.0
	if (
		not body.is_carried
		and report.position.distance_to(body.global_position) <= stats.body_search_radius
	):
		# Le corps a été déplacé, mais il est encore tout près.
		report.position = body.global_position
		return
	_look_around(delta, report)


## Le corps n'est plus là : il observe un moment, puis abandonne.
func _look_around(delta: float, report: PoliceDispatcher.BodyReport) -> void:
	_collect_time = 0.0
	_look_time_left -= delta
	if _look_time_left > 0.0:
		return
	dispatcher.drop_report(report)
	_spot = _find_spot_near(report.position)
	if _spot != null:
		_look_time_left = stats.spot_search_duration
		mode = Mode.SEARCH_SPOT


## Ouvre la cachette choisie, et emporte le corps qui s'y trouve.
func _search_spot(delta: float) -> void:
	if _spot.get_distance_to(global_position) > stats.spot_reach:
		if not _walk_towards(_spot.get_front_position(), stats.walk_speed):
			mode = Mode.COLLECT
		return
	facing = global_position.direction_to(_spot.global_position)
	_collect_time += delta
	_look_time_left -= delta
	if _look_time_left > 0.0:
		return
	_collect_time = 0.0
	mode = Mode.COLLECT
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player.get_shelter() == _spot:
		# Il cherchait un corps, il trouve le tueur.
		player_reached.emit()
		return
	if _spot.has_body():
		_spot.take_body()
		dispatcher.add_patrol()
		AudioManager.play(&"whistle")


func _find_spot_near(point: Vector2) -> HidingSpot:
	var nearest: HidingSpot = null
	var nearest_distance: float = stats.spot_search_radius
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance: float = spot.get_distance_to(point)
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = spot
	return nearest


func _investigate(delta: float) -> void:
	if _reaction_time_left > 0.0:
		_reaction_time_left -= delta
		return
	# S'il ne peut pas aller plus près, il observe de là où il se trouve.
	if not _noise_reached:
		_noise_reached = (
			_is_at(_noise_position)
			or not _walk_towards(_noise_position, stats.investigate_speed)
		)
		return
	_look_time_left -= delta
	if _look_time_left > 0.0:
		return
	_report_bodies_nearby()
	mode = Mode.COLLECT


## Ajoute à la liste de ramassage les corps trouvés à l'origine du bruit.
func _report_bodies_nearby() -> void:
	for body: Npc in get_tree().get_nodes_in_group(&"bodies"):
		var distance: float = _noise_position.distance_to(body.global_position)
		if not body.is_carried and distance <= stats.body_search_radius:
			dispatcher.report_body(body, body.global_position)


func _leave() -> void:
	# Un nouveau corps vient d'être signalé : demi-tour.
	if dispatcher.get_next_report() != null:
		mode = Mode.COLLECT
		return
	if _starts_enjoying():
		return
	if _is_at(exit_position):
		queue_free()
		return
	_walk_towards(exit_position, stats.walk_speed)


## Se promène au hasard et surveille, tant qu'aucun corps n'est signalé.
func _patrol(delta: float) -> void:
	if dispatcher.get_next_report() != null:
		mode = Mode.COLLECT
		return
	if _starts_enjoying():
		return
	_look_time_left -= delta
	if _look_time_left > 0.0:
		return
	if _is_at(_search_position) or not _walk_towards(_search_position, stats.walk_speed):
		_look_time_left = stats.patrol_pause
		_pick_search_position()


## Une fois par morceau, il peut craquer et rejoindre la fosse.
func _starts_enjoying() -> bool:
	if not ConcertManager.is_song_playing() or _fan_song == ConcertManager.get_song_number():
		return false
	_fan_song = ConcertManager.get_song_number()
	if randf() >= stats.fan_chance:
		return false
	var pit: CrowdZone = get_tree().get_first_node_in_group(
		CrowdZone.group_name(CrowdZone.Kind.PIT)
	)
	_search_position = NavigationUtils.random_reachable_point_in(
		_agent.get_navigation_map(), global_position, pit.get_global_rect()
	)
	_fan_time_left = stats.fan_duration
	mode = Mode.ENJOY
	return true


## Il rejoint la fosse et headbangue face à la scène, jusqu'à ce que son devoir le rattrape.
func _enjoy(delta: float) -> void:
	if not ConcertManager.is_song_playing():
		mode = Mode.COLLECT
		return
	if _fan_time_left == stats.fan_duration and not _is_at(_search_position):
		if _walk_towards(_search_position, stats.walk_speed):
			return
	facing = Vector2.UP
	_fan_time_left -= delta
	if _fan_time_left <= 0.0:
		mode = Mode.COLLECT


func _is_at(target: Vector2) -> bool:
	return global_position.distance_to(target) <= stats.arrival_distance


## Avance vers la cible. Renvoie faux si le policier n'arrive plus à progresser.
func _walk_towards(target: Vector2, speed: float) -> bool:
	if _agent.target_position.distance_to(target) > REPATH_DISTANCE:
		_agent.target_position = target
	var direction: Vector2 = global_position.direction_to(_agent.get_next_path_position())
	if direction != Vector2.ZERO:
		facing = direction
	velocity = direction * speed
	move_and_slide()
	# Au coin d'un obstacle, il le longe à sa vitesse normale au lieu de s'y frotter.
	if get_slide_collision_count() > 0 and get_real_velocity().length() < speed * 0.5:
		velocity = direction.slide(get_slide_collision(0).get_normal()).normalized() * speed
		move_and_slide()
	if global_position.distance_to(_last_progress_position) >= stats.stuck_distance:
		_last_progress_position = global_position
		_stuck_time = 0.0
		return true
	_stuck_time += get_physics_process_delta_time()
	if _stuck_time < stats.stuck_timeout:
		return true
	_stuck_time = 0.0
	return false
