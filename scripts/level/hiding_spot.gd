class_name HidingSpot
extends StaticBody2D
## Cachette : le joueur peut y jeter le corps qu'il porte. L'origine est au milieu du bord avant.
## Un corps caché peut être découvert : policier qui fouille, trace de sang, cabine utilisée.

enum Fill { EMPTY, PARTIAL, FULL, SHELTER }
enum Hint { ARROW, KEY }

## Nombre de corps que la cachette peut contenir.
@export_range(1, 20) var capacity: int = 1
## Distance maximale entre les pieds du joueur et le bord de la cachette.
@export_range(1.0, 100.0, 1.0, "suffix:px") var use_distance: float = 12.0

## Position de la touche par rapport aux pieds du joueur : au-dessus du corps porté.
@export var key_hint_offset: Vector2 = Vector2(0.0, -36.0)

## Vrai pour une cabine, dont les PNJ se servent.
@export var is_toilet: bool = false
## Vrai si le joueur peut s'y cacher lui-même. L'image compte alors une vue de plus, avec ses yeux.
@export var can_shelter: bool = false
## Où se placer pour l'ouvrir, par rapport à l'origine.
@export var front_offset: Vector2 = Vector2(0.0, 10.0)

## PNJ qui occupe la cabine, ou null.
var user: Npc
## PNJ qui font la queue, du premier au dernier.
var queue: Array[Npc] = []

var _body_count: int = 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _hint: Sprite2D = $Hint
@onready var _hint_sheet: Texture2D = _hint.texture
## Position de la flèche, au-dessus de la cachette.
@onready var _arrow_position: Vector2 = _hint.position


func _process(_delta: float) -> void:
	_update_hint()


func has_room() -> bool:
	return _body_count < capacity and user == null


func has_body() -> bool:
	return _body_count > 0


## Retire un corps, trouvé par la police.
func take_body() -> void:
	_body_count = maxi(_body_count - 1, 0)
	_update_fill()


func has_queue_room(max_queue: int) -> bool:
	return queue.size() <= max_queue


func get_front_position() -> Vector2:
	return global_position + front_offset


## Distance entre un point et le bord de la cachette, nulle à l'intérieur.
func get_distance_to(point: Vector2) -> float:
	var rect: Rect2 = _shape.global_transform * _shape.shape.get_rect()
	return point.distance_to(point.clamp(rect.position, rect.end))


## Fait disparaître le corps. Un signalement déjà fait reste valable : la police viendra voir.
func store(body: Npc) -> void:
	GameSession.run.bodies_hidden += 1
	_body_count += 1
	_update_fill()
	# Retiré tout de suite : le corps n'est libéré qu'à la fin de la frame.
	body.remove_from_group(&"bodies")
	body.queue_free()
	AudioManager.play(&"hide")


## Le joueur s'y cache, ou en sort.
func set_sheltering(sheltering: bool) -> void:
	if sheltering:
		_sprite.frame = Fill.SHELTER
	else:
		_update_fill()
	AudioManager.play(&"hide")


func _update_fill() -> void:
	if _body_count == 0:
		_sprite.frame = Fill.EMPTY
	else:
		_sprite.frame = Fill.PARTIAL if _body_count < capacity else Fill.FULL


## Quand le joueur porte un corps : une flèche de loin, la touche à presser de près.
func _update_hint() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_hint.visible = player.is_carrying() and has_room()
	if not _hint.visible:
		return
	if player.find_hiding_spot() == self:
		KeyCaps.show_hint(_hint, _hint_sheet, Hint.KEY, Hint.KEY)
		_hint.global_position = player.global_position + key_hint_offset
	else:
		KeyCaps.show_hint(_hint, _hint_sheet, Hint.ARROW, Hint.KEY)
		_hint.position = _arrow_position
