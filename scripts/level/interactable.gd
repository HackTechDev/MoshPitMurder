class_name Interactable
extends StaticBody2D
## Objet du décor dont le joueur se sert avec la touche d'action, les mains libres.
## L'origine est au milieu du bord avant.

enum Hint { ARROW, KEY }

@export_range(1.0, 100.0, 1.0, "suffix:px") var use_distance: float = 12.0
## Position de la touche par rapport aux pieds du joueur.
@export var key_hint_offset: Vector2 = Vector2(0.0, -30.0)
## Endroit de l'image qui brille, de (0, 0) en haut à gauche à (1, 1).
@export var glint_position: Vector2 = Vector2(0.75, 0.25)

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _hint: Sprite2D = $Hint
@onready var _hint_sheet: Texture2D = _hint.texture
@onready var _glint: Glint = Glint.new()


func _ready() -> void:
	add_child(_glint)
	var area: Rect2 = _sprite.get_rect()
	_glint.position = _sprite.position + area.position + area.size * glint_position


func _process(_delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_hint.visible = player.find_interactable() == self
	_glint.visible = is_ready() and not _hint.visible
	if _hint.visible:
		KeyCaps.show_hint(_hint, _hint_sheet, Hint.KEY, Hint.KEY)
		_hint.global_position = player.global_position + key_hint_offset


## Vrai si l'objet peut servir en ce moment. À compléter dans les classes filles.
func is_ready() -> bool:
	return true


## Se sert de l'objet. À compléter dans les classes filles.
func use(_player: Player) -> void:
	pass


func get_distance_to(point: Vector2) -> float:
	var rect: Rect2 = _shape.global_transform * _shape.shape.get_rect()
	return point.distance_to(point.clamp(rect.position, rect.end))


func can_use(point: Vector2) -> bool:
	return is_ready() and get_distance_to(point) <= use_distance
