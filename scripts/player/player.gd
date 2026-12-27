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

@export_group("Porter un corps")
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var carry_speed: float = 45.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var pick_up_distance: float = 20.0
## Position du corps porté par rapport aux pieds. Un y positif le dessine par-dessus le joueur.
@export var carry_offset: Vector2 = Vector2(0.0, 1.0)

## Direction du regard (normalisée).
var _facing: Vector2 = Vector2.DOWN
var _headbanging: bool = false
var _last_victim: Npc
var _carried_body: Npc
var _cooldown_left: float = 0.0
var _murder_time_left: float = 0.0

@onready var _kill_area: Area2D = $KillArea
@onready var _sprite: CharacterSprite = $Sprite


func _physics_process(delta: float) -> void:
	# get_vector limite la longueur à 1 : les diagonales ne sont pas plus rapides.
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * (carry_speed if is_carrying() else move_speed)
	move_and_slide()
	if direction != Vector2.ZERO:
		_facing = direction.normalized()

	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_murder_time_left = maxf(_murder_time_left - delta, 0.0)
	if Input.is_action_just_pressed("carry"):
		if is_carrying():
			_release_body()
		else:
			_try_pick_up()
	if Input.is_action_just_pressed("kill") and _cooldown_left <= 0.0 and not is_carrying():
		_try_kill()
	if is_carrying():
		_carried_body.global_position = global_position + carry_offset

	# Uniquement à l'arrêt, les mains libres, et pas pendant un meurtre.
	_headbanging = (
		Input.is_action_pressed("headbang") and direction == Vector2.ZERO and not is_incriminated()
	)
	_sprite.play_action(_get_action(), _facing, velocity.length())


## Vrai si voir le joueur en ce moment suffit à l'identifier comme le tueur.
func is_incriminated() -> bool:
	return _is_murdering() or is_carrying()


## Corps qui accuse le joueur : celui qu'il porte, sinon sa dernière victime.
func get_incriminating_body() -> Npc:
	return _carried_body if is_carrying() else _last_victim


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


func _try_pick_up() -> void:
	var body: Npc = _find_nearest(get_tree().get_nodes_in_group(&"bodies"))
	if body == null or global_position.distance_to(body.global_position) > pick_up_distance:
		return
	_carried_body = body
	_carried_body.is_carried = true
	AudioManager.play(&"pick_up")


## Cache le corps porté s'il y a une cachette à portée, sinon le pose par terre.
func _release_body() -> void:
	var spot: HidingSpot = find_hiding_spot()
	if spot == null:
		_drop_body()
		return
	var body: Npc = _carried_body
	_carried_body = null
	if _last_victim == body:
		_last_victim = null
	spot.store(body)


func _drop_body() -> void:
	_carried_body.global_position = global_position
	_carried_body.is_carried = false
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
