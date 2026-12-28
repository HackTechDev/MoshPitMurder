class_name SoundDesk
extends StaticBody2D
## Console de sonorisation : le joueur peut couper le morceau, ou relancer la musique
## pendant un silence. Un festivalier un peu technicien vient réparer après une coupure.

enum Lamp { ON, OFF }
enum Hint { ARROW, KEY }

@export_range(1.0, 100.0, 1.0, "suffix:px") var use_distance: float = 12.0
## Temps avant de pouvoir s'en servir à nouveau.
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 45.0
## Position de la touche par rapport aux pieds du joueur.
@export var key_hint_offset: Vector2 = Vector2(0.0, -30.0)

var _cooldown_left: float = 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _hint: Sprite2D = $Hint


func _process(_delta: float) -> void:
	_sprite.frame = Lamp.ON if ConcertManager.is_song_playing() else Lamp.OFF
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_hint.visible = player.find_sound_desk() == self
	if _hint.visible:
		_hint.frame = Hint.KEY
		_hint.global_position = player.global_position + key_hint_offset


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


func can_use(point: Vector2) -> bool:
	var rect: Rect2 = _shape.global_transform * _shape.shape.get_rect()
	return (
		_cooldown_left <= 0.0
		and not ConcertManager.is_last_silence()
		and point.distance_to(point.clamp(rect.position, rect.end)) <= use_distance
	)


func use() -> void:
	_cooldown_left = cooldown
	AudioManager.play(&"desk")
	if ConcertManager.is_song_playing():
		ConcertManager.cut_song()
		_call_technician()
	else:
		ConcertManager.skip_silence()


## Le festivalier disponible le plus proche vient réparer.
func _call_technician() -> void:
	var nearest: Npc = null
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if not npc.is_available():
			continue
		if nearest == null or (
			global_position.distance_squared_to(npc.global_position)
			< global_position.distance_squared_to(nearest.global_position)
		):
			nearest = npc
	if nearest != null:
		nearest.investigate_position = global_position
		nearest.change_state(^"Repair")
