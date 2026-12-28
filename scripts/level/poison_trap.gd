class_name PoisonTrap
extends Interactable
## Pinte sur le comptoir. Empoisonnée, elle est servie au prochain buveur du coin :
## il s'effondre au bar, où l'on croit qu'il cuve.

enum Drink { CLEAN, POISONED }

## Distance jusqu'à laquelle un buveur prend cette pinte.
@export_range(1.0, 200.0, 1.0, "suffix:px") var serve_distance: float = 60.0
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 60.0

var _poisoned: bool = false
var _cooldown_left: float = 0.0


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


func is_ready() -> bool:
	return not _poisoned and _cooldown_left <= 0.0


func use(_player: Player) -> void:
	_poisoned = true
	_sprite.frame = Drink.POISONED
	AudioManager.play(&"pick_up")


## Appelée quand un PNJ finit son verre. Vrai s'il a bu la pinte empoisonnée.
func serve(npc: Npc) -> bool:
	if not _poisoned or get_distance_to(npc.global_position) > serve_distance:
		return false
	_poisoned = false
	_cooldown_left = cooldown
	_sprite.frame = Drink.CLEAN
	npc.die()
	npc.pose_as_drunk()
	return true
