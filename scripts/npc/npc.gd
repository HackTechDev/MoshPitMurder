class_name Npc
extends CharacterBody2D
## Festivalier. L'origine du nœud est placée aux pieds.
## Les états décident quoi faire, ce script s'occupe du déplacement et de l'apparence.

signal died
## Le PNJ est rentré chez lui.
signal left

@export var stats: NpcStats
## Hauteur à laquelle le corps est porté, à bout de bras.
@export var carried_sprite_offset: Vector2 = Vector2(0.0, -22.0)

## Direction du regard (normalisée).
var facing: Vector2 = Vector2.DOWN
## Dernier endroit où le PNJ a vu le tueur.
var threat_position: Vector2
## Vrai si le PNJ sait qui est le tueur et ne l'a pas encore dénoncé.
var killer_identified: bool = false
## Vrai si le joueur porte ce corps.
var is_carried: bool = false:
	set(value):
		is_carried = value
		if is_carried and is_disguised:
			_set_disguised(false)
		_sprite.position = carried_sprite_offset if is_carried else Vector2.ZERO
		_blood.visible = not is_carried
## Animation jouée à l'arrêt, choisie par l'état en cours.
var idle_action: StringName = &"idle"
## Corps que le PNJ va regarder (null s'il a seulement entendu un bruit).
var inspected_body: Npc
## Endroit que le PNJ va inspecter.
var investigate_position: Vector2
## Vrai si le PNJ flâne aux toilettes plutôt que dans tout le niveau.
var wander_in_toilets: bool = false
## Vrai si ce corps, assis au bar, passe de loin pour un ivrogne.
var is_disguised: bool = false
## Cabine vers laquelle le PNJ se dirige.
var toilet: HidingSpot
## Trace de sang suivie, et rang de la première goutte vue.
var trail: BloodTrail
var trail_index: int = 0
## Traces auxquelles le PNJ ne réagit plus.
var known_trails: Array[BloodTrail] = []
## Corps auxquels le PNJ ne réagit plus.
var known_bodies: Array[Npc] = []

## Zone où le PNJ s'est rendu en dernier.
var _zone: CrowdZone
var _walk_speed: float = 0.0
var _current_speed: float = 0.0
var _moving: bool = false
var _running: bool = false
## Temps avant de changer d'activité, négatif si aucun changement n'est prévu.
var _activity_delay: float = -1.0
var _stuck_time: float = 0.0
var _last_progress_position: Vector2

@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _state_machine: NpcStateMachine = $StateMachine
@onready var _vision: NpcVision = $Vision
@onready var _sprite: CharacterSprite = $Sprite
@onready var _blood: Sprite2D = $Blood
@onready var _target_marker: Sprite2D = $TargetMarker
@onready var _status_icon: Sprite2D = $StatusIcon


func _ready() -> void:
	_walk_speed = randf_range(stats.min_speed, stats.max_speed)
	facing = Vector2.from_angle(randf() * TAU)
	_sprite.sheet = stats.looks.pick_random()
	_agent.velocity_computed.connect(_on_velocity_computed)
	_vision.killer_seen.connect(_on_killer_seen)
	_vision.body_seen.connect(_on_body_seen)
	_vision.blood_seen.connect(_on_blood_seen)
	_vision.setup(self)
	_state_machine.state_changed.connect(_on_state_changed)
	_state_machine.start(self)
	ConcertManager.song_started.connect(_on_concert_phase_changed)
	ConcertManager.song_ended.connect(_on_concert_phase_changed)
	ConcertManager.concert_ended.connect(_on_concert_phase_changed)
	_on_concert_phase_changed()


func _physics_process(delta: float) -> void:
	_update_activity(delta)
	_state_machine.physics_update(delta)
	if _moving and _agent.is_navigation_finished():
		_moving = false
	var desired_velocity: Vector2 = Vector2.ZERO
	if _moving:
		var direction: Vector2 = global_position.direction_to(_agent.get_next_path_position())
		if direction != Vector2.ZERO:
			facing = direction
		desired_velocity = direction * _current_speed
		_update_stuck_time(delta)
	if _moving:
		_sprite.play_action(&"panic" if _running else &"walk", facing, _current_speed)
	else:
		_sprite.play_action(idle_action, facing)
	# L'évitement renvoie la vitesse corrigée par le signal velocity_computed.
	_agent.velocity = desired_velocity


func move_to(target: Vector2, running: bool = false) -> void:
	_running = running
	_current_speed = stats.panic_speed if running else _walk_speed
	_agent.max_speed = _current_speed
	_agent.target_position = target
	_moving = true
	_stuck_time = 0.0
	_last_progress_position = global_position


func move_to_zone(kind: CrowdZone.Kind) -> void:
	var zones: Array[Node] = get_tree().get_nodes_in_group(CrowdZone.group_name(kind))
	if zones.is_empty():
		# Carte sans zone de ce type : le PNJ va n'importe où.
		_zone = null
		move_to(NavigationUtils.random_reachable_point(get_navigation_map(), global_position))
		return
	_zone = zones.pick_random()
	move_to(
		NavigationUtils.random_reachable_point_in(
			get_navigation_map(), global_position, _zone.get_global_rect()
		)
	)


## Regarde dans la direction prévue par la zone (scène, comptoir…).
func face_zone_direction() -> void:
	if _zone != null and _zone.facing != Vector2.ZERO:
		facing = _zone.facing.normalized()


func stop() -> void:
	_moving = false


func is_moving() -> bool:
	return _moving


## Vrai si le PNJ essaie d'avancer sans y arriver.
func is_stuck() -> bool:
	return _moving and _stuck_time >= stats.stuck_timeout


func face_towards(target: Vector2) -> void:
	if not target.is_equal_approx(global_position):
		facing = global_position.direction_to(target)


func change_state(state_name: NodePath) -> void:
	idle_action = &"idle"
	_state_machine.transition_to(state_name)


## Reprend une activité normale, selon la phase du concert.
func resume_routine() -> void:
	_activity_delay = -1.0
	wander_in_toilets = false
	var roll: float = randf()
	if ConcertManager.is_over():
		change_state(^"Leave")
	elif ConcertManager.is_song_playing():
		change_state(^"WatchShow" if roll < _get_pit_ratio() else ^"Wander")
	elif roll < stats.bar_ratio:
		change_state(^"Drink")
	else:
		wander_in_toilets = roll < stats.bar_ratio + stats.toilets_ratio
		change_state(^"Wander")


func set_vision_enabled(enabled: bool) -> void:
	_vision.set_physics_process(enabled)


func is_vision_enabled() -> bool:
	return _vision.is_physics_processing()


func get_vision_edge(ray_count: int) -> PackedVector2Array:
	return _vision.get_edge(ray_count)


## Nom de l'état en cours, par exemple « WATCH_SHOW ».
func get_state_name() -> String:
	return String(_state_machine.current_state.name).to_snake_case().to_upper()


## Appelée quand un meurtre bruyant a lieu à portée d'oreille.
func hear_murder(source: Vector2) -> void:
	_state_machine.current_state.on_noise_heard(source)


func is_dead() -> bool:
	return is_in_group(&"bodies")


## Désigne ce PNJ comme une cible à éliminer.
func mark_as_target() -> void:
	_target_marker.show()
	# La bulle se place au-dessus du marqueur.
	_status_icon.position.y -= _target_marker.texture.get_height()


## Vrai si le PNJ mène une activité normale, que l'on peut interrompre.
func is_available() -> bool:
	return not is_dead() and _state_machine.current_state.follows_concert


## Vrai si le PNJ est pris dans un pogo : il ne remarque plus rien.
func is_moshing() -> bool:
	return ConcertManager.is_pogo() and CrowdZone.contains(
		get_tree(), CrowdZone.Kind.PIT, global_position
	)


## Quitte le festival.
func leave() -> void:
	left.emit()
	queue_free()


## Appelée par le tueur.
func die() -> void:
	change_state(^"Dead")
	died.emit()


## Assoit ce corps au bar, comme s'il cuvait.
func pose_as_drunk() -> void:
	_set_disguised(true)


## La foule porte ce corps à bout de bras, puis le repose plus loin.
func crowd_surf(target: Vector2, speed: float) -> void:
	is_carried = true
	var duration: float = global_position.distance_to(target) / maxf(speed, 1.0)
	var tween: Tween = create_tween()
	tween.tween_property(self, "global_position", target, duration)
	tween.tween_callback(func() -> void: is_carried = false)


## Trouve un corps dans une cachette : il appelle la police.
func discover_hidden_body(spot: HidingSpot) -> void:
	inspected_body = null
	investigate_position = spot.get_front_position()
	AudioManager.play_random([&"scream_1", &"scream_2", &"scream_3"])
	change_state(^"CallPolice")


## Entre dans une cabine ou en sort : à l'intérieur, il ne voit rien et on ne peut pas l'atteindre.
func set_inside(inside: bool) -> void:
	visible = not inside
	set_vision_enabled(not inside)
	set_collision_layer_value(3, not inside)


## Transforme le PNJ en corps : plus de déplacement, de vision ni de collision.
func become_body() -> void:
	stop()
	add_to_group(&"bodies")
	collision_layer = 0
	collision_mask = 0
	_agent.avoidance_enabled = false
	set_physics_process(false)
	set_vision_enabled(false)
	_sprite.play_dead()
	_target_marker.hide()
	_blood.show()


func get_navigation_map() -> RID:
	return _agent.get_navigation_map()


func _update_activity(delta: float) -> void:
	if _activity_delay < 0.0:
		return
	_activity_delay -= delta
	if _activity_delay < 0.0 and _state_machine.current_state.follows_concert:
		resume_routine()


## Un morceau énergique attire plus de monde qu'une ballade.
func _get_pit_ratio() -> float:
	var factor: float = lerpf(
		stats.pit_energy_factor.x, stats.pit_energy_factor.y, ConcertManager.get_song().energy
	)
	return stats.pit_ratio * factor


func _update_stuck_time(delta: float) -> void:
	if global_position.distance_to(_last_progress_position) >= stats.stuck_distance:
		_last_progress_position = global_position
		_stuck_time = 0.0
	else:
		_stuck_time += delta


func _on_velocity_computed(safe_velocity: Vector2) -> void:
	# Un PNJ à l'arrêt ne se laisse pas pousser, sinon il tremblerait sur place.
	if not _moving:
		return
	velocity = safe_velocity
	move_and_slide()


func _on_concert_phase_changed() -> void:
	# Délai aléatoire : la foule ne bouge pas d'un seul bloc.
	_activity_delay = randf() * stats.max_activity_delay


func _on_killer_seen(killer: Player) -> void:
	threat_position = killer.global_position
	# Le témoin sait déjà que la victime est morte : il ne la « découvrira » pas ensuite.
	var body: Npc = killer.get_incriminating_body()
	# Aucun corps si le tueur vient tout juste de le cacher.
	if body != null and body not in known_bodies:
		known_bodies.append(body)
	_state_machine.current_state.on_killer_seen()


func _on_body_seen(body: Npc) -> void:
	_state_machine.current_state.on_body_seen(body)


func _on_state_changed(state: NpcState) -> void:
	_status_icon.visible = state.status_icon != NpcState.StatusIcon.NONE
	if _status_icon.visible:
		_status_icon.frame = state.status_icon


func _on_blood_seen(drop: BloodDrop) -> void:
	known_trails.append(drop.trail)
	if is_available() and randf() < stats.trail_chance:
		trail = drop.trail
		trail_index = drop.index
		change_state(^"FollowTrail")


func _set_disguised(disguised: bool) -> void:
	is_disguised = disguised
	_blood.visible = not disguised
	_status_icon.visible = disguised
	if disguised:
		_status_icon.frame = NpcState.StatusIcon.SLEEP
		_sprite.offset = _sprite.standing_offset
		_sprite.play_action(&"sleep", Vector2.LEFT)
	else:
		_sprite.play_dead()
