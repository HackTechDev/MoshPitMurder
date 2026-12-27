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
@export var murder_color: Color = Color(1.0, 0.85, 0.2)

## Dernière personne tuée.
var last_victim: Npc

var _cooldown_left: float = 0.0
var _murder_time_left: float = 0.0

@onready var _kill_area: Area2D = $KillArea
@onready var _placeholder: ColorRect = $Placeholder
@onready var _normal_color: Color = _placeholder.color


func _physics_process(delta: float) -> void:
	# get_vector limite la longueur à 1 : les diagonales ne sont pas plus rapides.
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()

	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_murder_time_left = maxf(_murder_time_left - delta, 0.0)
	if Input.is_action_just_pressed("kill") and _cooldown_left <= 0.0:
		_try_kill()
	_placeholder.color = murder_color if is_murdering() else _normal_color


## Vrai pendant le court instant où un témoin peut voir le meurtre.
func is_murdering() -> bool:
	return _murder_time_left > 0.0


## Tue le PNJ vivant le plus proche, s'il y en a un au contact.
func _try_kill() -> void:
	var victim: Npc = _find_nearest_victim()
	if victim == null:
		return
	last_victim = victim
	_cooldown_left = kill_cooldown
	_murder_time_left = murder_visible_duration
	victim.die()
	_alert_nearby_npcs()


## Prévient les PNJ qui entendent le meurtre : aucun pendant un morceau.
func _alert_nearby_npcs() -> void:
	var radius: float = ConcertManager.get_hearing_radius()
	if radius <= 0.0:
		return
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if npc.global_position.distance_to(global_position) <= radius:
			npc.hear_murder(global_position)


func _find_nearest_victim() -> Npc:
	var nearest: Npc = null
	var nearest_distance: float = INF
	for body: Node2D in _kill_area.get_overlapping_bodies():
		var npc: Npc = body as Npc
		if npc == null or npc.is_dead():
			continue
		var distance: float = global_position.distance_squared_to(npc.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = npc
	return nearest
