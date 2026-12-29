class_name Player
extends CharacterBody2D
## Le tueur contrôlé par le joueur. L'origine du nœud est placée aux pieds.

## Coup porté à une victime, pour les effets.
signal struck(point: Vector2)
## Le joueur est pris dans les flammes ou dans une explosion.
signal burned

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

## Soupçon par seconde quand le joueur est couvert de sang.
@export_range(0.0, 200.0, 1.0) var stain_suspicion: float = 18.0

@export_group("Essence")
@export var fuel_spot_scene: PackedScene
@export var fuel_can_texture: Texture2D
## Nombre de flaques dans un bidon, et distance entre deux.
@export_range(1, 200) var fuel_amount: int = 34
@export_range(1.0, 50.0, 1.0, "suffix:px") var fuel_spacing: float = 8.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var light_distance: float = 14.0
## Soupçon par seconde quand le joueur verse l'essence.
@export_range(0.0, 200.0, 1.0) var pour_suspicion: float = 25.0

@export_group("Pogo")
## Vitesse ajoutée par les bousculades dans la fosse.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var shove_speed: float = 50.0
@export_range(0.05, 5.0, 0.05, "suffix:s") var shove_interval: float = 0.4

@export_group("Étrangler")
## Durée d'un meurtre silencieux, pendant laquelle le joueur est très visible.
@export_range(0.1, 20.0, 0.1, "suffix:s") var strangle_duration: float = 1.6
## Ouverture de l'angle, dans le dos de la victime.
@export_range(0.0, 360.0, 1.0, "suffix:°") var back_angle: float = 150.0

@export_group("Noyer")
## Temps passé dans la cabine avec la victime : le joueur y est invisible, mais bloqué.
@export_range(0.1, 20.0, 0.1, "suffix:s") var drown_duration: float = 2.4

@export_group("Pousser")
## Écart toléré entre la direction de la poussée et celle du danger.
@export_range(0.0, 360.0, 1.0, "suffix:°") var push_angle: float = 120.0

@export_group("Canettes")
@export var can_scene: PackedScene
@export_range(0, 100) var can_count: int = 5
@export_range(1.0, 400.0, 1.0, "suffix:px") var throw_distance: float = 90.0
@export_range(0.0, 60.0, 0.1, "suffix:s") var throw_cooldown: float = 1.5
## Couches physiques qui arrêtent une canette.
@export_flags_2d_physics var throw_blocking_mask: int = 1

@export_group("Faux témoignage")
@export_range(0, 20) var false_call_count: int = 1
## Durée de l'appel, à l'arrêt. Bouger l'annule sans le perdre.
@export_range(0.0, 20.0, 0.1, "suffix:s") var false_call_duration: float = 2.5

@export_group("Déguisements")
@export var outfit_sheet: Texture2D
@export var mascot_sheet: Texture2D
@export_range(0.1, 2.0, 0.05) var costume_speed_factor: float = 0.8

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
var _strangled: Npc
var _strangle_time_left: float = 0.0
## Personne que le joueur peut pousser en ce moment, et danger où elle tomberait. Null sinon.
var _push_victim: Npc
var _push_hazard: Hazard
## Cabine où le joueur noie quelqu'un, ou null.
var _drowning_spot: HidingSpot
var _drown_time_left: float = 0.0
## Cachette où le joueur est tapi, ou null.
var _shelter: HidingSpot
## Arme improvisée en main, ou null : le couteau.
var _weapon: WeaponData
var _stain_time_left: float = 0.0
## Flaques restantes dans le bidon, zéro si le joueur n'en a pas.
var _fuel_left: int = 0
var _pouring: bool = false
var _last_fuel_position: Vector2
var _cans_left: int = 0
var _throw_cooldown_left: float = 0.0
var _calls_left: int = 0
## Temps restant à téléphoner, négatif si le joueur ne téléphone pas.
var _call_time_left: float = -1.0
var _outfit_changed: bool = false
var _costumed: bool = false
var _followed: Npc
var _follow_time: float = 0.0
var _shove: Vector2 = Vector2.ZERO
var _shove_time_left: float = 0.0

@onready var _kill_area: Area2D = $KillArea
@onready var _sprite: CharacterSprite = $Sprite
@onready var _key_hint: Sprite2D = $KeyHint
@onready var _key_hint_sheet: Texture2D = _key_hint.texture
@onready var _outfit_hint: Sprite2D = $OutfitHint
@onready var _weapon_sprite: Sprite2D = $Weapon
@onready var _default_sheet: Texture2D = _sprite.sheet


func _ready() -> void:
	_cans_left = can_count
	_calls_left = false_call_count
	UserSettings.changed.connect(_update_hints)
	_update_hints()


func _physics_process(delta: float) -> void:
	# get_vector limite la longueur à 1 : les diagonales ne sont pas plus rapides.
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _shelter != null:
		_update_shelter()
	if _strangled != null or _drowning_spot != null or _shelter != null:
		direction = Vector2.ZERO
	velocity = direction * _get_speed()
	if _shelter == null:
		velocity += _get_shove(delta)
	move_and_slide()
	if direction != Vector2.ZERO:
		_facing = direction.normalized()

	_update_follow(delta)
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_murder_time_left = maxf(_murder_time_left - delta, 0.0)
	_throw_cooldown_left = maxf(_throw_cooldown_left - delta, 0.0)
	_update_strangling(delta)
	_update_drowning(delta)
	_update_push()
	if Input.is_action_just_pressed("carry") and _strangled == null and _drowning_spot == null:
		if is_carrying():
			_release_body()
		elif _shelter != null:
			_leave_shelter()
		else:
			_interact()
	if Input.is_action_just_pressed("kill") and _cooldown_left <= 0.0 and _has_free_hands():
		_try_kill()
	if Input.is_action_just_pressed("silent_kill") and _has_free_hands():
		_try_strangle()
	if Input.is_action_just_pressed("throw") and _has_free_hands():
		_throw_can()
	if Input.is_action_just_pressed("change_outfit") and can_change_outfit():
		_change_outfit()
	_update_false_call(delta, direction != Vector2.ZERO)
	if is_carrying():
		_carried_body.global_position = global_position + carry_offset
		_bleed()
	_update_pouring()
	_update_stain(delta)
	_update_weapon_sprite()
	_outfit_hint.visible = can_change_outfit()
	_key_hint.visible = _has_contextual_action()

	# Uniquement à l'arrêt, les mains libres, et pas pendant un meurtre.
	_headbanging = (
		Input.is_action_pressed("headbang")
		and direction == Vector2.ZERO
		and _shelter == null
		and not is_incriminated()
	)
	_sprite.play_action(_get_action(), _facing, velocity.length())


## Vrai si voir le joueur en ce moment suffit à l'identifier comme le tueur.
func is_incriminated() -> bool:
	# Dans la mêlée d'un pogo, un coup de couteau passe inaperçu.
	return is_carrying() or _strangled != null or (_is_murdering() and not is_moshing())


## Soupçon par seconde que le joueur inspire à ce témoin, sans preuve. Nul s'il headbangue.
func get_suspicion_rate(witness: Npc) -> float:
	if _headbanging or _costumed or _drowning_spot != null or _shelter != null:
		return 0.0
	var body: Npc = _find_body_in_reach()
	if body != null and not body.is_disguised:
		return witness.stats.body_suspicion
	if _pouring:
		return pour_suspicion
	if _stain_time_left > 0.0:
		return stain_suspicion
	if _follow_time >= follow_delay and _followed != witness:
		return witness.stats.follow_suspicion
	return 0.0


## Corps qui accuse le joueur : celui qu'il porte, sinon sa dernière victime.
func get_incriminating_body() -> Npc:
	if _strangled != null:
		return null
	if is_carrying():
		return _carried_body
	# Un danger a pu faire disparaître la victime.
	return _last_victim if is_instance_valid(_last_victim) else null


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


## Objet du décor utilisable à portée, si le joueur a les mains libres et n'est pas près d'un
## corps ou de quelqu'un à pousser. Sinon null.
func find_interactable() -> Interactable:
	if not _has_free_hands() or can_push() or _costumed or _find_body_in_reach() != null:
		return null
	for interactable: Interactable in get_tree().get_nodes_in_group(&"interactables"):
		if interactable.can_use(global_position):
			return interactable
	return null


## Cachette où le joueur peut se tapir, les mains libres. Null si un poursuivant le regarde : il
## verrait où il entre.
func find_shelter() -> HidingSpot:
	if not _has_free_hands() or _costumed or is_incriminated():
		return null
	var spot: HidingSpot = find_hiding_spot()
	return spot if spot != null and spot.can_shelter and not _is_watched_by_pursuer() else null


## Cachette où le joueur est tapi, ou null.
func get_shelter() -> HidingSpot:
	return _shelter


## Faux si le joueur est tapi dans une cachette, ou si le costume de mascotte le cache, sauf s'il se
## trahit.
func is_recognizable() -> bool:
	if _shelter != null:
		return false
	return not _costumed or is_incriminated()


func is_costumed() -> bool:
	return _costumed


func set_costumed(costumed: bool) -> void:
	_costumed = costumed
	_update_sheet()


## Vrai si quelqu'un est à portée, de dos, avec un danger juste derrière lui.
func can_push() -> bool:
	return _push_victim != null


## Le joueur vient de faire un geste qui l'accuse, sans victime à ses pieds.
func expose() -> void:
	_last_victim = null
	_murder_time_left = murder_visible_duration


func take_fuel() -> void:
	_fuel_left = fuel_amount


func has_fuel() -> bool:
	return _fuel_left > 0


func is_pouring() -> bool:
	return _pouring


func burn() -> void:
	burned.emit()


func has_weapon() -> bool:
	return _weapon != null


func take_weapon(weapon: WeaponData) -> void:
	_weapon = weapon


## Vrai si le joueur est couvert du sang de sa victime.
func is_stained() -> bool:
	return _stain_time_left > 0.0


func get_cans_left() -> int:
	return _cans_left


func get_calls_left() -> int:
	return _calls_left


func has_spare_outfit() -> bool:
	return not _outfit_changed


## Vrai si le joueur peut prendre les vêtements du corps à ses pieds, sans être vu de la police.
func can_change_outfit() -> bool:
	if _outfit_changed or _costumed or _shelter != null or is_carrying() or _find_body_in_reach() == null:
		return false
	var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
	return not dispatcher.is_player_watched()


## Vrai si le joueur se fond dans le public.
func is_headbanging() -> bool:
	return _headbanging


## Vrai pendant le court instant où un témoin peut voir le meurtre.
func _is_murdering() -> bool:
	return _murder_time_left > 0.0


func _get_action() -> StringName:
	var moving: bool = velocity != Vector2.ZERO
	if _is_murdering() or _strangled != null:
		return &"kill"
	if is_carrying():
		return &"carry_walk" if moving else &"carry"
	if _headbanging:
		return &"headbang"
	if _call_time_left >= 0.0:
		return &"phone"
	return &"walk" if moving else &"idle"


## Tue le PNJ vivant le plus proche, s'il y en a un au contact.
func _try_kill() -> void:
	if has_weapon():
		_swing_weapon()
		return
	var victim: Npc = _find_nearest_victim()
	if victim == null:
		return
	_last_victim = victim
	if not victim.global_position.is_equal_approx(global_position):
		_facing = global_position.direction_to(victim.global_position)
	_cooldown_left = kill_cooldown
	_murder_time_left = murder_visible_duration
	victim.die()
	struck.emit(victim.global_position)
	AudioManager.play(&"stab")
	# Pendant un morceau, le cri est couvert par la musique.
	if not ConcertManager.is_song_playing():
		AudioManager.play(&"death")
	_alert_listeners()


## Frappe tous ceux qui sont à portée de l'arme, devant le joueur. Elle ne résiste pas au choc.
func _swing_weapon() -> void:
	var weapon: WeaponData = _weapon
	var victims: Array[Npc] = _find_weapon_victims(weapon)
	if victims.is_empty():
		return
	_weapon = null
	_last_victim = victims[0]
	_facing = global_position.direction_to(_last_victim.global_position)
	_cooldown_left = kill_cooldown
	_murder_time_left = murder_visible_duration
	for victim: Npc in victims:
		victim.die()
		struck.emit(victim.global_position)
	if weapon.stain_duration > 0.0:
		_stain_time_left = weapon.stain_duration
		_start_trail()
	AudioManager.play(weapon.sound)
	var radius: float = ConcertManager.get_hearing_radius() * weapon.silence_noise_factor
	if radius > 0.0:
		AudioManager.play(&"death")
	_alert_listeners(weapon.song_noise if ConcertManager.is_song_playing() else radius)


## Du plus proche au plus éloigné, sans traverser les murs.
func _find_weapon_victims(weapon: WeaponData) -> Array[Npc]:
	var victims: Array[Npc] = []
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		var way: Vector2 = npc.global_position - global_position
		if (
			npc.is_reachable()
			and way.length() <= weapon.reach
			and absf(_facing.angle_to(way)) <= deg_to_rad(weapon.swing_angle) / 2.0
			and get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(
				global_position, npc.global_position, throw_blocking_mask
			)).is_empty()
		):
			victims.append(npc)
	victims.sort_custom(func(a: Npc, b: Npc) -> bool:
		return (
			global_position.distance_squared_to(a.global_position)
			< global_position.distance_squared_to(b.global_position)
		)
	)
	return victims.slice(0, weapon.max_victims)


## Prévient les PNJ et les policiers qui entendent le meurtre : aucun pendant un morceau, sauf
## pour une arme bruyante.
func _alert_listeners(radius: float = ConcertManager.get_hearing_radius()) -> void:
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


## Touche d'action, les mains libres : pousse quelqu'un, se sert de l'objet à portée, ou soulève un corps.
func _interact() -> void:
	if can_push():
		_push()
		return
	var interactable: Interactable = find_interactable()
	if interactable != null:
		interactable.use(self)
	elif find_occupied_toilet() != null:
		_start_drowning(find_occupied_toilet())
	elif has_fuel():
		_toggle_pouring()
	elif _find_body_in_reach() == null and find_fuel() != null:
		_light(find_fuel())
	elif _find_body_in_reach() == null and find_shelter() != null:
		_enter_shelter(find_shelter())
	else:
		_try_pick_up()


func _try_pick_up() -> void:
	var body: Npc = _find_body_in_reach()
	if body == null:
		return
	_carried_body = body
	_carried_body.is_carried = true
	_start_trail()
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


func _start_trail() -> void:
	_trail = BloodTrail.new()
	_trail.points.append(global_position)


## Couvert de sang, le joueur goutte même les mains vides.
func _update_stain(delta: float) -> void:
	if _stain_time_left <= 0.0:
		return
	_stain_time_left -= delta
	if not is_carrying():
		_bleed()


## L'arme se voit dans sa main, du côté où il regarde.
func _update_weapon_sprite() -> void:
	_weapon_sprite.visible = (
		(has_weapon() or has_fuel()) and _sprite.visible and not is_carrying()
	)
	if not _weapon_sprite.visible:
		return
	_weapon_sprite.texture = fuel_can_texture if has_fuel() else _weapon.texture
	_weapon_sprite.flip_h = _facing.x < 0.0
	_weapon_sprite.position.x = -absf(_weapon_sprite.position.x) if _facing.x < 0.0 else (
		absf(_weapon_sprite.position.x)
	)
	_weapon_sprite.show_behind_parent = _facing.y < -0.5


## Laisse des gouttes de sang derrière le corps porté, ou derrière le joueur s'il en est couvert.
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


func _get_speed() -> float:
	if is_carrying():
		return carry_speed
	var speed: float = move_speed * (_weapon.speed_factor if has_weapon() else 1.0)
	return speed * (costume_speed_factor if _costumed else 1.0)


func _has_free_hands() -> bool:
	return (
		not is_carrying() and _strangled == null and _drowning_spot == null and _shelter == null
	)


## Meurtre silencieux : dans le dos seulement, et il faut garder la touche appuyée.
func _try_strangle() -> void:
	var victim: Npc = _find_nearest_victim()
	if victim == null or _cooldown_left > 0.0:
		return
	if not _is_behind(victim):
		return
	_strangled = victim
	_strangle_time_left = strangle_duration
	_facing = global_position.direction_to(victim.global_position)
	victim.set_grabbed(true)
	AudioManager.play(&"choke")


## Cabine à portée où quelqu'un vient de s'enfermer, ou null.
func find_occupied_toilet() -> HidingSpot:
	if not _has_free_hands():
		return null
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		if spot.user != null and spot.get_distance_to(global_position) <= spot.use_distance:
			return spot
	return null


## Vrai si la touche d'action sert à autre chose qu'un objet du décor, qui affiche la sienne.
func _has_contextual_action() -> bool:
	if can_push() or _shelter != null:
		return true
	if not _has_free_hands() or find_interactable() != null:
		return false
	if has_fuel():
		return not _pouring
	return (
		find_occupied_toilet() != null
		or _find_body_in_reach() != null
		or find_fuel() != null
		or find_shelter() != null
	)


## Flaque d'essence à portée, que l'on peut allumer. Null tant que le joueur tient le bidon.
func find_fuel() -> FuelSpot:
	if has_fuel() or not _has_free_hands():
		return null
	for spot: FuelSpot in get_tree().get_nodes_in_group(&"fuel_spots"):
		if spot.is_wet() and spot.global_position.distance_to(global_position) <= light_distance:
			return spot
	return null


## Commence à verser en marchant, ou jette le bidon entamé.
func _toggle_pouring() -> void:
	if _pouring:
		_fuel_left = 0
		_pouring = false
		AudioManager.play(&"can")
		return
	_pouring = true
	_pour()


func _update_pouring() -> void:
	if not _pouring:
		return
	if global_position.distance_to(_last_fuel_position) >= fuel_spacing:
		_pour()


func _pour() -> void:
	var spot: Node2D = fuel_spot_scene.instantiate()
	spot.position = position
	get_parent().add_child(spot)
	_last_fuel_position = global_position
	_fuel_left -= 1
	if _fuel_left <= 0:
		_pouring = false
	if _fuel_left % 6 == 0:
		AudioManager.play(&"pour")


## Allume la traînée : le geste se voit, comme un meurtre.
func _light(spot: FuelSpot) -> void:
	spot.light()
	expose()
	AudioManager.play(&"desk")


## Entre dans la cabine derrière l'occupant : cela se voit, mais ne s'entend pas.
func _start_drowning(spot: HidingSpot) -> void:
	_drowning_spot = spot
	_drown_time_left = drown_duration
	_last_victim = null
	_murder_time_left = murder_visible_duration
	_facing = global_position.direction_to(spot.global_position)
	spot.user.set_grabbed(true)
	_sprite.hide()
	AudioManager.play(&"drown")


func _update_drowning(delta: float) -> void:
	if _drowning_spot == null:
		return
	_drown_time_left -= delta
	if _drown_time_left > 0.0:
		return
	var victim: Npc = _drowning_spot.user
	victim.die()
	_drowning_spot.store(victim)
	_drowning_spot = null
	_cooldown_left = kill_cooldown
	_sprite.show()


func _enter_shelter(spot: HidingSpot) -> void:
	_shelter = spot
	_sprite.hide()
	_facing = global_position.direction_to(spot.global_position)
	spot.set_sheltering(true)


func _leave_shelter() -> void:
	_shelter.set_sheltering(false)
	_shelter = null
	_sprite.show()


## Tapi, le joueur sort dès qu'il bouge, ou pour attaquer quelqu'un qui passe à sa portée.
func _update_shelter() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		if Input.is_action_just_pressed(action):
			_leave_shelter()
			return
	var victim: Npc = _find_nearest_victim()
	if victim == null or _cooldown_left > 0.0:
		return
	var strangles: bool = Input.is_action_just_pressed("silent_kill") and _is_behind(victim)
	if strangles or Input.is_action_just_pressed("kill"):
		_facing = global_position.direction_to(victim.global_position)
		_leave_shelter()


## Vrai si un policier ou un videur lancé à la poursuite du joueur le voit en ce moment.
func _is_watched_by_pursuer() -> bool:
	var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
	return dispatcher.is_player_watched() or get_tree().get_nodes_in_group(&"npcs").any(
		func(npc: Npc) -> bool: return npc.is_tackling() and npc.can_see(global_position)
	)


func _is_behind(victim: Npc) -> bool:
	var direction: Vector2 = global_position.direction_to(victim.global_position)
	return absf(victim.facing.angle_to(direction)) <= deg_to_rad(back_angle) / 2.0


## Cherche quelqu'un à pousser : au contact, de dos, et le danger dans la direction de la poussée.
func _update_push() -> void:
	_push_victim = null
	_push_hazard = null
	var hazards: Array[Node] = get_tree().get_nodes_in_group(&"hazards")
	if hazards.is_empty() or _cooldown_left > 0.0 or not _has_free_hands():
		return
	var victim: Npc = _find_nearest_victim()
	if victim == null or not _is_behind(victim):
		return
	var direction: Vector2 = global_position.direction_to(victim.global_position)
	for hazard: Hazard in hazards:
		var way: Vector2 = hazard.get_entry(victim.global_position) - victim.global_position
		if (
			hazard.is_ready()
			and way.length() <= hazard.reach
			and absf(direction.angle_to(way)) <= deg_to_rad(push_angle) / 2.0
		):
			_push_victim = victim
			_push_hazard = hazard
			return


## Pousse la victime dans le danger : aussi visible et bruyant qu'un coup de couteau.
func _push() -> void:
	_last_victim = _push_victim
	_facing = global_position.direction_to(_push_victim.global_position)
	_cooldown_left = kill_cooldown
	_murder_time_left = murder_visible_duration
	_push_hazard.take(_push_victim)
	_push_victim = null
	_push_hazard = null
	AudioManager.play(&"drop")
	if not ConcertManager.is_song_playing():
		AudioManager.play(&"death")
	_alert_listeners()


func _update_strangling(delta: float) -> void:
	if _strangled == null:
		return
	# La victime a pu mourir autrement, dans un piège.
	if not is_instance_valid(_strangled) or _strangled.is_dead():
		_strangled = null
		return
	if not Input.is_action_pressed("silent_kill"):
		# Lâchée trop tôt : elle a tout compris.
		var survivor: Npc = _strangled
		_strangled = null
		survivor.set_grabbed(false)
		survivor.threat_position = global_position
		survivor.is_following_panic = false
		survivor.change_state(^"Panic")
		return
	_strangle_time_left -= delta
	if _strangle_time_left <= 0.0:
		_last_victim = _strangled
		_strangled = null
		_cooldown_left = kill_cooldown
		_last_victim.die()


## Lance une canette devant soi : le bruit attire les curieux.
func _throw_can() -> void:
	if _cans_left <= 0 or _throw_cooldown_left > 0.0:
		return
	_cans_left -= 1
	_throw_cooldown_left = throw_cooldown
	var target: Vector2 = global_position + _facing * throw_distance
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters2D.create(global_position, target, throw_blocking_mask)
	)
	target = hit.get("position", target)
	var can: ThrownCan = can_scene.instantiate()
	can.position = position
	get_parent().add_child(can)
	can.throw_to(target)


## Prend le t-shirt de la victime : la police cherche quelqu'un d'autre. Une fois par partie.
func _change_outfit() -> void:
	_outfit_changed = true
	# Des vêtements propres.
	_stain_time_left = 0.0
	_update_sheet()
	AudioManager.play(&"pick_up")
	var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
	dispatcher.forget_killer()


func _update_sheet() -> void:
	if _costumed:
		_sprite.sheet = mascot_sheet
	else:
		_sprite.sheet = outfit_sheet if _outfit_changed else _default_sheet


## Le joueur appelle lui-même la police, et l'envoie loin de lui.
func _update_false_call(delta: float, moving: bool) -> void:
	if _call_time_left < 0.0:
		var wants_to_call: bool = Input.is_action_just_pressed("false_call") and not moving
		if wants_to_call and _calls_left > 0 and _has_free_hands():
			_call_time_left = false_call_duration
			AudioManager.play(&"phone")
		return
	if moving or not _has_free_hands() or _is_murdering():
		_call_time_left = -1.0
		return
	_call_time_left -= delta
	if _call_time_left >= 0.0:
		return
	_calls_left -= 1
	var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
	dispatcher.report_decoy(_get_decoy_position())


## Centre de la zone la plus éloignée du joueur : fosse, bar ou toilettes.
func _get_decoy_position() -> Vector2:
	var decoy: Vector2 = global_position
	for kind: CrowdZone.Kind in CrowdZone.Kind.values():
		var zone: CrowdZone = get_tree().get_first_node_in_group(CrowdZone.group_name(kind))
		var center: Vector2 = zone.get_global_rect().get_center()
		if center.distance_to(global_position) > decoy.distance_to(global_position):
			decoy = center
	return decoy


## Les touches dessinées suivent les choix du joueur.
func _update_hints() -> void:
	KeyCaps.show_hint(_key_hint, _key_hint_sheet, 1, 1)
	_outfit_hint.texture = KeyCaps.get_texture(&"change_outfit")
