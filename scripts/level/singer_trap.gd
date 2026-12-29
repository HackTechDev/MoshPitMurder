class_name SingerTrap
extends Interactable
## Touret du câble de micro : un coup sec, et le chanteur tombe de scène. Son pied de micro
## embroche la personne la plus proche. Seulement pendant un morceau : le public croit au spectacle.

signal fell(point: Vector2)

@export var singer: BandMember
@export_range(0.0, 300.0, 1.0, "suffix:s") var cooldown: float = 75.0
## Endroit où il tombe s'il n'y a personne, par rapport à sa place, et distance où il fait une victime.
@export var landing_offset: Vector2 = Vector2(0.0, 36.0)
@export_range(0.0, 200.0, 1.0, "suffix:px") var landing_reach: float = 44.0
@export var line: StringName = &"stage_dive"
@export_range(0.0, 640.0, 1.0, "suffix:px") var line_distance: float = 90.0

@export_group("Câble")
@export var cable_color: Color = Color(0.82, 0.47, 0.22)
## Hauteur du bord de la scène où passe le câble, par rapport à l'origine.
@export var stage_edge: float = -20.0

var _cooldown_left: float = 0.0
var _victim: Npc


func _process(delta: float) -> void:
	super(delta)
	_sprite.frame = 0 if _cooldown_left <= 0.0 else 1
	queue_redraw()


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


## Câble du touret au chanteur : mou au repos, tendu quand on tire dessus.
func _draw() -> void:
	var start: Vector2 = Vector2(4.0, -9.0)
	var end: Vector2 = to_local(singer.global_position) + Vector2(-4.0, 0.0)
	var points: PackedVector2Array = PackedVector2Array([start, end])
	if not singer.is_diving():
		points = PackedVector2Array([start, Vector2(start.x + 8.0, stage_edge), end])
	draw_polyline(points, cable_color, 1.0)


func is_ready() -> bool:
	return _cooldown_left <= 0.0 and ConcertManager.is_song_playing() and not singer.is_diving()


func use(_player: Player) -> void:
	_cooldown_left = cooldown
	AudioManager.play(&"desk")
	singer.dive(_pick_target, _land)


## Choisit la victime au moment du saut : elle est trop surprise pour bouger.
func _pick_target() -> Vector2:
	var landing: Vector2 = singer.global_position + landing_offset
	var nearest_distance: float = landing_reach
	_victim = null
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		var distance: float = npc.global_position.distance_to(landing)
		if not npc.is_dead() and distance <= nearest_distance:
			nearest_distance = distance
			_victim = npc
	if _victim == null:
		return landing
	_victim.set_grabbed(true)
	return _victim.global_position


func _land() -> void:
	AudioManager.play(&"stab")
	AudioManager.play(&"cheer")
	fell.emit(singer.global_position)
	if is_instance_valid(_victim) and not _victim.is_dead():
		_victim.die()
	for npc: Npc in get_tree().get_nodes_in_group(&"npcs"):
		if (
			npc.is_available()
			and npc.global_position.distance_to(singer.global_position) <= line_distance
		):
			npc.say(line)
