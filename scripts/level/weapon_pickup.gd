class_name WeaponPickup
extends Interactable
## Arme improvisée posée par terre. Le joueur n'en porte qu'une à la fois.

@export var weapon: WeaponData

var _taken: bool = false


func _ready() -> void:
	_sprite.texture = weapon.texture
	_sprite.offset = Vector2(-weapon.texture.get_width() / 2.0, -weapon.texture.get_height()).round()
	super()


func is_ready() -> bool:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	return not _taken and not player.has_weapon()


func use(player: Player) -> void:
	_taken = true
	_sprite.hide()
	player.take_weapon(weapon)
	AudioManager.play(&"pick_up")
