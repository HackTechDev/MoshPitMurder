class_name SoundDesk
extends Interactable
## Console de sonorisation : le joueur peut couper le morceau, ou relancer la musique
## pendant un silence. Un festivalier un peu technicien vient réparer après une coupure.

enum Lamp { ON, OFF }

## Temps avant de pouvoir s'en servir à nouveau.
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 45.0

var _cooldown_left: float = 0.0


func _process(delta: float) -> void:
	super(delta)
	_sprite.frame = Lamp.ON if ConcertManager.is_song_playing() else Lamp.OFF


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


func is_ready() -> bool:
	return _cooldown_left <= 0.0 and not ConcertManager.is_last_silence()


func use(_player: Player) -> void:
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
