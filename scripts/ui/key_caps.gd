class_name KeyCaps
extends RefCounted
## Dessin de la touche d'une action, à jour si le joueur l'a changée.

const SHEET: Texture2D = preload("res://assets/ui/key_caps.png")
## Ordre des touches dans la planche ; la dernière sert à toutes les autres.
const CHARACTERS: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789?"


static func get_texture(action: StringName) -> Texture2D:
	var index: int = CHARACTERS.find(UserSettings.get_key_name(action))
	if index < 0:
		index = CHARACTERS.length() - 1
	var size: Vector2 = Vector2(SHEET.get_width() / float(CHARACTERS.length()), SHEET.get_height())
	var cap: AtlasTexture = AtlasTexture.new()
	cap.atlas = SHEET
	cap.region = Rect2(Vector2(size.x * index, 0.0), size)
	return cap


## Met à jour une aide « flèche / touche » de deux images, seulement si la touche a changé.
static func show_hint(sprite: Sprite2D, sheet: Texture2D, frame: int, key_frame: int) -> void:
	if frame == key_frame and not UserSettings.is_default_key(&"carry"):
		sprite.frame = 0
		sprite.hframes = 1
		sprite.texture = get_texture(&"carry")
		return
	sprite.texture = sheet
	sprite.hframes = 2
	sprite.frame = frame
