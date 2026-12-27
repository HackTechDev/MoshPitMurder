@tool
class_name CharacterSprite
extends AnimatedSprite2D
## Affiche un personnage à partir de sa planche PNG, sans rotation ni mise à l'échelle.
## Les animations sont construites depuis la planche : retoucher le PNG suffit.
## Script « tool » pour que les personnages soient visibles dans l'éditeur.

const CELL: Vector2i = Vector2i(16, 24)
## Corps allongé, sous les trois lignes de directions.
const DEAD_REGION: Rect2 = Rect2(0, 72, 24, 16)
const DIRECTIONS: Array[StringName] = [&"down", &"up", &"side"]
## Colonnes de la planche utilisées par chaque animation.
const COLUMNS: Dictionary[StringName, Array] = {
	&"idle": [0],
	&"walk": [1, 0, 2, 0],
	&"headbang": [3, 0],
	&"collect": [3, 0],
	&"panic": [4, 5],
	&"drink": [6, 6, 6, 7, 7],
	&"phone": [8],
	&"sleep": [9, 10],
	&"kill": [11, 12],
	&"carry": [13],
	&"carry_walk": [14, 13, 15, 13],
}
## Images par seconde.
const FPS: Dictionary[StringName, float] = {
	&"idle": 1.0,
	&"walk": 8.0,
	&"headbang": 5.0,
	&"collect": 3.0,
	&"panic": 9.0,
	&"drink": 2.5,
	&"phone": 1.0,
	&"sleep": 1.0,
	&"kill": 10.0,
	&"carry": 1.0,
	&"carry_walk": 8.0,
}
## Animations dont la cadence suit la vitesse de déplacement.
const MOVING: Array[StringName] = [&"walk", &"panic", &"carry_walk"]
## Marge avant de passer d'un profil à une vue de face ou de dos, pour éviter les oscillations.
const AXIS_MARGIN: float = 1.25

## Une planche déjà découpée est partagée entre tous les personnages identiques.
static var _frames_cache: Dictionary[Texture2D, SpriteFrames] = {}

@export var sheet: Texture2D:
	set(value):
		sheet = value
		_apply_sheet()
## Vitesse à laquelle la marche est jouée à sa cadence normale.
@export_range(1.0, 400.0, 1.0, "suffix:px/s") var reference_speed: float = 60.0
## Position de l'image par rapport aux pieds.
@export var standing_offset: Vector2 = Vector2(-8.0, -24.0)
@export var lying_offset: Vector2 = Vector2(-12.0, -14.0)

var _direction: StringName = &"down"


func _ready() -> void:
	centered = false
	offset = standing_offset


## Les images viennent de la planche : inutile de les enregistrer dans les scènes.
func _validate_property(property: Dictionary) -> void:
	if property.name in ["sprite_frames", "animation", "frame", "frame_progress"]:
		property.usage &= ~PROPERTY_USAGE_STORAGE


## Joue une animation dans la direction du regard.
func play_action(action: StringName, facing: Vector2, speed: float = 0.0) -> void:
	_update_direction(facing)
	flip_h = _direction == &"side" and facing.x < 0.0
	speed_scale = speed / reference_speed if action in MOVING else 1.0
	var animation_name: StringName = StringName("%s_%s" % [action, _direction])
	if animation == animation_name:
		return
	play(animation_name)
	if action == &"headbang":
		# Départ décalé : la foule ne hoche pas la tête d'un seul bloc.
		set_frame_and_progress(randi() % 2, randf())


func play_dead() -> void:
	flip_h = randf() < 0.5
	speed_scale = 1.0
	offset = lying_offset
	play(&"dead")


func _update_direction(facing: Vector2) -> void:
	var horizontal: float = absf(facing.x)
	var vertical: float = absf(facing.y)
	if _direction == &"side":
		horizontal *= AXIS_MARGIN
	else:
		vertical *= AXIS_MARGIN
	if horizontal > vertical:
		_direction = &"side"
	else:
		_direction = &"up" if facing.y < 0.0 else &"down"


func _apply_sheet() -> void:
	if sheet == null:
		sprite_frames = null
		return
	if not _frames_cache.has(sheet):
		_frames_cache[sheet] = _build_frames(sheet)
	sprite_frames = _frames_cache[sheet]
	animation = &"idle_down"


static func _build_frames(texture: Texture2D) -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	for action: StringName in COLUMNS:
		for row: int in DIRECTIONS.size():
			var animation_name: StringName = StringName("%s_%s" % [action, DIRECTIONS[row]])
			frames.add_animation(animation_name)
			frames.set_animation_speed(animation_name, FPS[action])
			# Le coup de couteau s'arrête sur sa dernière image.
			frames.set_animation_loop(animation_name, action != &"kill")
			for column: int in COLUMNS[action]:
				var region: Rect2 = Rect2(Vector2i(column, row) * CELL, CELL)
				frames.add_frame(animation_name, _slice(texture, region))
	frames.add_animation(&"dead")
	frames.add_frame(&"dead", _slice(texture, DEAD_REGION))
	frames.remove_animation(&"default")
	return frames


static func _slice(texture: Texture2D, region: Rect2) -> AtlasTexture:
	var slice: AtlasTexture = AtlasTexture.new()
	slice.atlas = texture
	slice.region = region
	return slice
