class_name KillerGhost
extends Node2D
## Silhouette là où la police croit trouver le joueur, avec le temps avant l'abandon.
## Invisible quand un poursuivant voit vraiment le joueur : il n'y a rien à deviner.

@export var dispatcher: PoliceDispatcher
@export var ghost_color: Color = Color(1.0, 0.45, 0.35, 0.5)
@export_group("Jauge")
@export var gauge_size: Vector2 = Vector2(20.0, 3.0)
@export var gauge_offset: Vector2 = Vector2(0.0, -31.0)
@export var gauge_color: Color = Color(1.0, 0.72, 0.4)
@export var gauge_background: Color = Color(0.1, 0.07, 0.13, 0.8)

var _ratio: float = 1.0

@onready var _sprite: CharacterSprite = $Sprite


func _ready() -> void:
	hide()
	_sprite.modulate = ghost_color


func _process(_delta: float) -> void:
	visible = dispatcher.is_killer_identified() and not dispatcher.is_player_watched()
	if not visible:
		return
	global_position = dispatcher.get_believed_position()
	_ratio = dispatcher.get_pursuit_ratio()
	_sprite.play_action(&"idle", Vector2.DOWN)
	queue_redraw()


func _draw() -> void:
	var rect: Rect2 = Rect2(gauge_offset - gauge_size / 2.0, gauge_size)
	draw_rect(rect.grow(1.0), gauge_background)
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * _ratio, rect.size.y)), gauge_color)
