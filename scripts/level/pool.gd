class_name Pool
extends StaticBody2D
## Piscine où les festivaliers se baignent. L'acide y dissout tout le monde pendant un moment.

## Images de la planche pour chaque eau : deux par type, jouées en boucle.
enum Water { CLEAN = 0, ACID = 2 }

@export_range(0.0, 300.0, 1.0, "suffix:s") var acid_duration: float = 20.0
## Temps entre le versement et la mort des baigneurs : de quoi s'éloigner.
@export_range(0.0, 20.0, 0.1, "suffix:s") var dissolve_delay: float = 1.5
## Demi-dimensions de la zone de baignade, autour du nœud Hazard.
@export var swim_extents: Vector2 = Vector2(48.0, 16.0)
@export var bones_texture: Texture2D
@export_range(0.1, 10.0, 0.1) var frames_per_second: float = 1.5

var _time: float = 0.0
var _acid_time_left: float = 0.0
## Temps avant que l'acide n'agisse, négatif s'il n'y a rien à dissoudre.
var _dissolve_left: float = -1.0
var _swimmers: Array[Npc] = []
var _bones: Array[Sprite2D] = []

@onready var _sprite: Sprite2D = $Sprite
@onready var _hazard: Hazard = $Hazard


func _ready() -> void:
	_hazard.active = false
	_hazard.received.connect(_add_bones)


func _physics_process(delta: float) -> void:
	_time += delta
	var water: Water = Water.ACID if is_acid() else Water.CLEAN
	_sprite.frame = water + int(_time * frames_per_second) % 2
	if _dissolve_left >= 0.0:
		_dissolve_left -= delta
		if _dissolve_left < 0.0:
			_dissolve()
	if not is_acid():
		return
	_acid_time_left -= delta
	if not is_acid():
		_hazard.active = false
		for bones: Sprite2D in _bones:
			bones.queue_free()
		_bones.clear()


func is_acid() -> bool:
	return _acid_time_left > 0.0


func pour_acid() -> void:
	_acid_time_left = acid_duration
	_dissolve_left = dissolve_delay
	_hazard.active = true
	AudioManager.play(&"acid")


## Un baigneur entre dans l'eau. Renvoie l'endroit où il va flotter.
func enter_water(npc: Npc) -> Vector2:
	_swimmers.append(npc)
	var offset: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	return _hazard.global_position + offset * swim_extents


## Vrai si ce point est assez loin du bord pour que l'eau couvre le baigneur.
func is_deep_at(point: Vector2) -> bool:
	return Rect2(_hazard.global_position - swim_extents, swim_extents * 2.0).grow(1.0).has_point(point)


func leave_water(npc: Npc) -> void:
	_swimmers.erase(npc)


func _dissolve() -> void:
	# Copie : mourir fait sortir le baigneur de la liste.
	for npc: Npc in _swimmers.duplicate():
		var point: Vector2 = npc.global_position
		npc.die()
		npc.vanish()
		_hazard.received.emit(point)
		AudioManager.play_random([&"scream_1", &"scream_2", &"scream_3"])
	_hazard.speak()


## Il ne reste que les os, le temps que l'acide se dilue.
func _add_bones(point: Vector2) -> void:
	var bones: Sprite2D = Sprite2D.new()
	bones.texture = bones_texture
	bones.flip_h = randf() < 0.5
	add_child(bones)
	bones.global_position = point.round()
	_bones.append(bones)
