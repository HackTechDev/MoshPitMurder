class_name Player
extends CharacterBody2D
## Le tueur contrôlé par le joueur. L'origine du nœud est placée aux pieds.

## Vitesse de déplacement, en pixels par seconde.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var move_speed: float = 90.0

@export_group("Meurtre")
## Délai de récupération entre deux meurtres.
@export_range(0.0, 10.0, 0.1, "suffix:s") var kill_cooldown: float = 1.0
## Durée pendant laquelle un meurtre peut être vu.
## Doit dépasser l'intervalle de vision des PNJ, sinon des témoins le manqueraient.
@export_range(0.1, 5.0, 0.05, "suffix:s") var murder_visible_duration: float = 0.4

@export_group("Soupçon")
## Distance à laquelle le joueur paraît suivre quelqu'un, et durée avant que cela se remarque.
@export_range(0.0, 200.0, 1.0, "suffix:px") var follow_distance: float = 26.0
@export_range(0.0, 60.0, 0.5, "suffix:s") var follow_delay: float = 2.5

@export_group("Pogo")
## Vitesse ajoutée par les bousculades dans la fosse.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var shove_speed: float = 50.0
@export_range(0.05, 5.0, 0.05, "suffix:s") var shove_interval: float = 0.4

@export_group("Porter un corps")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var carry_speed: float = 45.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var pick_up_distance: float = 20.0
## Position du corps porté par rapport aux pieds. Un y positif le dessine par-dessus le joueur.
@export var carry_offset: Vector2 = Vector2(0.0, 1.0)

## Distance parcourue entre deux gouttes de sang.
@export_range(1.0, 200.0, 1.0, "suffix:px") var blood_spacing: float = 26.0
@export var blood_drop_scene: PackedScene

@export_group("Slam")
## Nombre de festivaliers dans la fosse pour porter un corps.
@export_range(1, 100) var slam_min_crowd: int = 5
@export_range(1.0, 400.0, 1.0, "suffix:px/s") var slam_speed: float = 45.0
## Distance minimale parcourue au-dessus de la foule.
@export_range(0.0, 400.0, 1.0, "suffix:px") var slam_min_distance: float = 90.0

## Direction du regard (normalisée).
var _facing: Vector2 = Vector2.DOWN
var _headbanging: bool = false
var _last_victim: Npc
var _carried_body: Npc
var _cooldown_left: float = 0.0
var _murder_time_left: float = 0.0
var _trail: BloodTrail
var _followed: Npc
var _follow_time: float = 0.0
var _shove: Vector2 = Vector2.ZERO
var _shove_time_left: float = 0.0

@onready var _kill_area: Area2D = $KillArea
@onready var _sprite: CharacterSprite = $Sprite
@onready var _key_hint: Sprite2D = $KeyHint


func _physics_process(delta: float) -> void:
	# get_vector limite la longueur à 1 : les diagonales ne sont pas plus rapides.
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * (carry_speed if is_carrying() else move_speed)
	velocity += _get_shove(delta)
	move_and_slide()
	if direction != Vector2.ZERO:
		_facing = direction.normalized()

	_update_follow(delta)
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_murder_time_left = maxf(_murder_time_left - delta, 0.0)
	if Input.is_action_just_pressed("carry"):
		if is_carrying():
			_release_body()
		else:
			_interact()
	if Input.is_action_just_pressed("kill") and _cooldown_left <= 0.0 and not is_carrying():
		_try_kill()
	if is_carrying():
		_carried_body.global_position = global_position + carry_offset
		_bleed()
	_key_hint.visible = not is_carrying() and _find_body_in_reach() != null

	# Uniquement à l'arrêt, les mains libres, et pas pendant un meurtre.
	_headbanging = (
		Input.is_action_pressed("headbang") and direction == Vector2.ZERO and not is_incriminated()
	)
	_sprite.play_action(_get_action(), _facing, velocity.length())


## Vrai si voir le joueur en ce moment suffit à l'identifier comme le tueur.
func is_incriminated() -> bool:
	# Dans la mêlée d'un pogo, un coup de couteau passe inaperçu.
	return is_carrying() or (_is_murdering() and not is_moshing())


## Soupçon par seconde que le joueur inspire à ce témoin, sans preuve. Nul s'il headbangue.
func get_suspicion_rate(witness: Npc) -> float:
	if _headbanging:
		return 0.0
	var body: Npc = _find_body_in_reach()
	if body != null and not body.is_disguised:
		return witness.stats.body_suspicion
	if _follow_time >= follow_delay and _followed != witness:
		return witness.stats.follow_suspicion
	return 0.0


## Corps qui accuse le joueur : celui qu'il porte, sinon sa dernière victime.
func get_incriminating_body() -> Npc:
	return _carried_body if is_carrying() else _last_victim


## Vrai si le joueur est pris dans un pogo.
func is_moshing() -> bool:
	return ConcertManager.is_pogo() and _is_in_zone(CrowdZone.Kind.PIT)


func is_carrying() -> bool:
	return _carried_body != null


## Cachette la plus proche à portée où il reste de la place, ou null.
func find_hiding_spot() -> HidingSpot:
	var nearest: HidingSpot = null
	var nearest_distance: float = INF
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance: float = spot.get_distance_to(global_position)
		if spot.has_room() and distance <= spot.use_distance and distance < nearest_distance:
			nearest_distance = distance
			nearest = spot
	return nearest


## Console à portée, si le joueur a les mains libres et n'est pas près d'un corps. Sinon null.
func find_sound_desk() -> SoundDesk:
	if is_carrying() or _find_body_in_reach() != null:
		return null
	for desk: SoundDesk in get_tree().get_nodes_in_group(&"sound_desks"):
		if desk.can_use(global_position):
			return desk
	return null


## Vrai si le joueur se fond dans le public.
func is_headbanging() -> bool:
	return _headbanging


## Vrai pendant le court instant où un témoin peut voir le meurtre.
func _is_murdering() -> bool:
	return _murder_time_left > 0.0


func _get_action() -> StringName:
	var moving: bool = velocity != Vector2.ZERO
	if _is_murdering():
		return &"kill"
	if is_carrying():
		return &"carry_walk" if moving else &"carry"
	if _headbanging:
		return &"headbang"
	return &"walk" if moving else &"idle"


## Tue le PNJ vivant le plus proche, s'il y en a un au contact.
func _try_kill() -> void:
	var victim: Npc = _find_nearest_victim()
	if victim == null:
		return
	_last_victim = victim
	if not victim.global_position.is_equal_approx(global_position):
		_facing = global_position.direction_to(victim.global_position)
	_cooldown_left = kill_cooldown
	_murder_time_left = murder_visible_duration
	victim.die()
	AudioManager.play(&"stab")
	# Pendant un morceau, le cri est couvert par la musique.
	if not ConcertManager.is_song_playing():
		AudioManager.play(&"death")
	_alert_listeners()


## Prévient les PNJ et les policiers qui entendent le meurtre : aucun pendant un morceau.
func _alert_listeners() -> void:
	var radius: float = ConcertManager.get_hearing_radius()
	if radius <= 0.0:
		return
	for listener: Node2D in get_tree().get_nodes_in_group(&"murder_listeners"):
		if listener.global_position.distance_to(global_position) <= radius:
			listener.call(&"hear_murder", global_position)


func _find_nearest_victim() -> Npc:
	return _find_nearest(
		_kill_area.get_overlapping_bodies().filter(
			func(body: Node2D) -> bool: return body is Npc and not body.is_dead()
		)
	)


func _find_body_in_reach() -> Npc:
	var body: Npc = _find_nearest(
		get_tree().get_nodes_in_group(&"bodies").filter(
			func(candidate: Npc) -> bool: return not candidate.is_carried
		)
	)
	if body == null or global_position.distance_to(body.global_position) > pick_up_distance:
		return null
	return body


## Touche d'action, les mains libres : soulève un corps, sinon se sert de la console.
func _interact() -> void:
	var desk: SoundDesk = find_sound_desk()
	if desk != null:
		desk.use()
	else:
		_try_pick_up()


func _try_pick_up() -> void:
	var body: Npc = _find_body_in_reach()
	if body == null:
		return
	_carried_body = body
	_carried_body.is_carried = true
	_trail = BloodTrail.new()
	_trail.points.append(global_position)
	AudioManager.play(&"pick_up")


## Cache le corps porté s'il y a une cachette à portée, sinon le pose par terre.
func _release_body() -> void:
	var spot: HidingSpot = find_hiding_spot()
	if spot == null:
		if _can_slam():
			_slam_body()
		else:
			_drop_body()
		return
	var body: Npc = _carried_body
	# La trace mène jusqu'à la cachette.
	_trail.points.append(global_position)
	_carried_body = null
	if _last_victim == body:
		_last_victim = null
	spot.store(body)


func _can_slam() -> bool:
	if not ConcertManager.is_song_playing() or not _is_in_zone(CrowdZone.Kind.PIT):
		return false
	var crowd: Array[Node] = get_tree().get_nodes_in_group(&"npcs").filter(
		func(npc: Npc) -> bool:
			return not npc.is_dead() and CrowdZone.contains(
				get_tree(), CrowdZone.Kind.PIT, npc.global_position
			)
	)
	return crowd.size() >= slam_min_crowd


## Jette le corps dans la fosse : la foule l'emporte vers un endroit que l'on ne choisit pas.
func _slam_body() -> void:
	var zone: CrowdZone = get_tree().get_first_node_in_group(
		CrowdZone.group_name(CrowdZone.Kind.PIT)
	)
	var target: Vector2 = global_position
	for i: int in NavigationUtils.MAX_ATTEMPTS:
		var point: Vector2 = NavigationUtils.random_reachable_point_in(
			get_world_2d().navigation_map, global_position, zone.get_global_rect()
		)
		if point.distance_to(global_position) > target.distance_to(global_position):
			target = point
		if target.distance_to(global_position) >= slam_min_distance:
			break
	_carried_body.global_position = global_position
	_carried_body.crowd_surf(target, slam_speed)
	_carried_body = null
	AudioManager.play(&"cheer")


## Laisse des gouttes de sang derrière le corps porté.
func _bleed() -> void:
	if global_position.distance_to(_trail.points[-1]) < blood_spacing:
		return
	var drop: BloodDrop = blood_drop_scene.instantiate()
	drop.trail = _trail
	drop.index = _trail.points.size()
	drop.position = position
	_trail.points.append(global_position)
	get_parent().add_child(drop)


func _is_in_zone(kind: CrowdZone.Kind) -> bool:
	return CrowdZone.contains(get_tree(), kind, global_position)


func _drop_body() -> void:
	_carried_body.global_position = global_position
	_carried_body.is_carried = false
	# Au bar, un corps assis passe de loin pour un ivrogne.
	if _is_in_zone(CrowdZone.Kind.BAR):
		_carried_body.pose_as_drunk()
	_carried_body = null
	AudioManager.play(&"drop")


func _find_nearest(candidates: Array) -> Npc:
	var nearest: Npc = null
	var nearest_distance: float = INF
	for npc: Npc in candidates:
		var distance: float = global_position.distance_squared_to(npc.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = npc
	return nearest


## Bousculade reçue pendant un pogo, nulle le reste du temps.
func _get_shove(delta: float) -> Vector2:
	if not is_moshing():
		return Vector2.ZERO
	_shove_time_left -= delta
	if _shove_time_left <= 0.0:
		_shove_time_left = shove_interval
		_shove = Vector2.from_angle(randf() * TAU) * shove_speed
	return _shove


## Mesure depuis combien de temps le joueur marche derrière la même personne.
func _update_follow(delta: float) -> void:
	var still_close: bool = (
		is_instance_valid(_followed)
		and not _followed.is_dead()
		and _followed.is_moving()
		and velocity != Vector2.ZERO
		and global_position.distance_to(_followed.global_position) <= follow_distance
	)
	if still_close:
		_follow_time += delta
		return
	_follow_time = 0.0
	_followed = null
	if velocity == Vector2.ZERO:
		return
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if (
			not npc.is_dead()
			and npc.is_moving()
			and global_position.distance_to(npc.global_position) <= follow_distance
		):
			_followed = npc
			return
