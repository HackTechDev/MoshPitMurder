class_name AcidBarrel
extends Interactable
## Bidon de produit pour piscine, très mal étiqueté. Le verser se voit.

enum Look { FULL, EMPTY }

@export var pool: Pool
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 90.0

var _cooldown_left: float = 0.0


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_sprite.frame = Look.FULL if is_ready() else Look.EMPTY


func is_ready() -> bool:
	return _cooldown_left <= 0.0


func use(player: Player) -> void:
	_cooldown_left = cooldown
	player.expose()
	pool.pour_acid()
