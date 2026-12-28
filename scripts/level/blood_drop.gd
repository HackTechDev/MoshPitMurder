class_name BloodDrop
extends Sprite2D
## Goutte de sang au sol. Un témoin curieux peut suivre la trace jusqu'au corps.

## Durée avant que la goutte ne sèche et disparaisse.
@export_range(1.0, 300.0, 1.0, "suffix:s") var lifetime: float = 30.0
@export_range(0.0, 60.0, 0.5, "suffix:s") var fade_duration: float = 5.0

var trail: BloodTrail
## Rang de la goutte dans la trace.
var index: int = 0


func _process(delta: float) -> void:
	lifetime -= delta
	modulate.a = clampf(lifetime / maxf(fade_duration, 0.01), 0.0, 1.0)
	if lifetime <= 0.0:
		queue_free()
