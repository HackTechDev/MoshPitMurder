class_name MascotCostume
extends Interactable
## Costume de la mascotte du festival : méconnaissable, mais tout le monde veut une photo.

@export_range(1.0, 300.0, 1.0, "suffix:s") var duration: float = 25.0
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 40.0
## Temps entre deux admirateurs, et distance à laquelle ils remarquent la mascotte.
@export_range(0.1, 60.0, 0.1, "suffix:s") var fan_interval: float = 3.0
@export_range(1.0, 640.0, 1.0, "suffix:px") var fan_distance: float = 120.0

var _wearer: Player
var _time_left: float = 0.0
var _fan_time_left: float = 0.0


func _physics_process(delta: float) -> void:
	_time_left = maxf(_time_left - delta, 0.0)
	_sprite.visible = is_ready()
	if _wearer == null:
		return
	if _time_left <= 0.0:
		_wearer.set_costumed(false)
		_wearer = null
		_time_left = cooldown
		return
	_fan_time_left -= delta
	if _fan_time_left <= 0.0:
		_fan_time_left = fan_interval
		_attract_fan()


func is_ready() -> bool:
	return _wearer == null and _time_left <= 0.0


func use(player: Player) -> void:
	_wearer = player
	_sprite.hide()
	_time_left = duration
	_fan_time_left = fan_interval
	player.set_costumed(true)
	AudioManager.play(&"pick_up")


func _attract_fan() -> void:
	var nearest: Npc = null
	var nearest_distance: float = fan_distance
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		var distance: float = npc.global_position.distance_to(_wearer.global_position)
		if npc.is_available() and distance <= nearest_distance:
			nearest = npc
			nearest_distance = distance
	if nearest != null:
		nearest.change_state(^"Photo")
