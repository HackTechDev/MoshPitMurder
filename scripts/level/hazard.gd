class_name Hazard
extends Node2D
## Danger où le joueur peut pousser quelqu'un. La victime finit à l'origine, ou au bord le plus proche
## si le danger est étendu.

## La victime vient de tomber dans le danger.
signal received(point: Vector2)

## Distance maximale entre la victime et le danger pour pouvoir l'y pousser.
@export_range(1.0, 100.0, 1.0, "suffix:px") var reach: float = 32.0
## Demi-dimensions d'un danger étendu, comme une piscine.
@export var extents: Vector2 = Vector2.ZERO
@export_range(1.0, 400.0, 1.0, "suffix:px/s") var slide_speed: float = 110.0
## Temps avant de pouvoir s'en servir à nouveau.
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 0.0
## Vrai si le corps disparaît. Sinon, il reste à « body_offset » de l'origine.
@export var swallows_body: bool = false
@export var body_offset: Vector2 = Vector2.ZERO
@export var body_color: Color = Color.WHITE
## Bruitage à l'arrivée, vide si le danger fait déjà son propre bruit.
@export var sound: StringName = &""
## Réplique des festivaliers autour, et distance à laquelle ils réagissent.
@export var line: StringName = &""
@export_range(0.0, 640.0, 1.0, "suffix:px") var line_distance: float = 90.0

## Faux quand le danger est inoffensif, par exemple une flaque sans courant.
var active: bool = true

var _cooldown_left: float = 0.0


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


func is_ready() -> bool:
	return active and _cooldown_left <= 0.0


## Endroit du danger le plus proche de ce point.
func get_entry(point: Vector2) -> Vector2:
	return global_position + (point - global_position).clamp(-extents, extents)


## Fait glisser la victime jusqu'au danger.
func take(victim: Npc) -> void:
	_cooldown_left = cooldown
	victim.shove_to(get_entry(victim.global_position), slide_speed, _receive.bind(victim))


func _receive(victim: Npc) -> void:
	var point: Vector2 = victim.global_position
	# Le courant de la flaque a pu la tuer avant la fin de sa course.
	if not victim.is_dead():
		victim.die()
	if swallows_body:
		victim.vanish()
	else:
		victim.global_position = point + body_offset
		victim.modulate = body_color
	if not sound.is_empty():
		AudioManager.play(sound)
	received.emit(point)
	speak()


## Fait parler les festivaliers des environs.
func speak() -> void:
	if line.is_empty():
		return
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if npc.is_available() and npc.global_position.distance_to(global_position) <= line_distance:
			npc.say(line)
