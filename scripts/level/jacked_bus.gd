class_name JackedBus
extends Interactable
## Bus en réparation, soulevé par un cric que l'on peut faire sauter. Ne sert qu'une fois.

signal fell(point: Vector2)

enum Step { JACKED, SLIPPING, FALLEN }

## Position du cric, par rapport à l'origine : c'est de là que l'on s'en sert.
@export var jack_offset: Vector2 = Vector2(44.0, 0.0)
@export_range(0.0, 20.0, 0.1, "suffix:s") var fall_delay: float = 0.6
## Zone mortelle devant le bus, par rapport à l'origine. Le cric reste en dehors.
@export var crush_area: Rect2 = Rect2(-42.0, 0.0, 66.0, 18.0)
@export var line: StringName = &"bus_crash"
@export_range(0.0, 640.0, 1.0, "suffix:px") var line_distance: float = 90.0

var _step: Step = Step.JACKED
var _time_left: float = 0.0


func _physics_process(delta: float) -> void:
	if _step != Step.SLIPPING:
		return
	_time_left -= delta
	_sprite.position.x = 1.0 if fmod(_time_left, 0.1) < 0.05 else 0.0
	if _time_left <= 0.0:
		_fall()


func is_ready() -> bool:
	return _step == Step.JACKED


func get_distance_to(point: Vector2) -> float:
	return point.distance_to(global_position + jack_offset)


func use(_player: Player) -> void:
	_step = Step.SLIPPING
	_time_left = fall_delay
	AudioManager.play(&"desk")


func _fall() -> void:
	_step = Step.FALLEN
	_sprite.position.x = 0.0
	_sprite.frame = 1
	# Plus rien à voir : on ne s'attarde plus dessous.
	$Attraction.close()
	AudioManager.play(&"amp_crash")
	var area: Rect2 = Rect2(global_position + crush_area.position, crush_area.size)
	fell.emit(area.get_center())
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if npc.is_dead():
			continue
		if area.has_point(npc.global_position):
			npc.die()
		elif npc.is_available() and npc.global_position.distance_to(global_position) <= line_distance:
			npc.say(line)
