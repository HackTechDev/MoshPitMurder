class_name HidingSpot
extends StaticBody2D
## Cachette : le joueur peut y jeter le corps qu'il porte. L'origine est au milieu du bord avant.
## Un corps caché disparaît pour de bon : plus personne ne peut le trouver.

enum Fill { EMPTY, PARTIAL, FULL }
enum Hint { ARROW, KEY }

## Nombre de corps que la cachette peut contenir.
@export_range(1, 20) var capacity: int = 1
## Distance maximale entre les pieds du joueur et le bord de la cachette.
@export_range(1.0, 100.0, 1.0, "suffix:px") var use_distance: float = 12.0

## Position de la touche par rapport aux pieds du joueur : au-dessus du corps porté.
@export var key_hint_offset: Vector2 = Vector2(0.0, -36.0)

var _body_count: int = 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _hint: Sprite2D = $Hint
## Position de la flèche, au-dessus de la cachette.
@onready var _arrow_position: Vector2 = _hint.position


func _process(_delta: float) -> void:
	_update_hint()


func has_room() -> bool:
	return _body_count < capacity


## Distance entre un point et le bord de la cachette, nulle à l'intérieur.
func get_distance_to(point: Vector2) -> float:
	var rect: Rect2 = _shape.global_transform * _shape.shape.get_rect()
	return point.distance_to(point.clamp(rect.position, rect.end))


## Fait disparaître le corps, y compris de la liste de la police.
func store(body: Npc) -> void:
	_body_count += 1
	_sprite.frame = Fill.PARTIAL if has_room() else Fill.FULL
	# Retiré tout de suite : le corps n'est libéré qu'à la fin de la frame.
	body.remove_from_group(&"bodies")
	var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
	dispatcher.remove_body(body)
	AudioManager.play(&"hide")


## Quand le joueur porte un corps : une flèche de loin, la touche à presser de près.
func _update_hint() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_hint.visible = player.is_carrying() and has_room()
	if not _hint.visible:
		return
	if player.find_hiding_spot() == self:
		_hint.frame = Hint.KEY
		_hint.global_position = player.global_position + key_hint_offset
	else:
		_hint.frame = Hint.ARROW
		_hint.position = _arrow_position
