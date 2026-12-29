class_name BandLook
extends Resource
## Apparence d'un groupe sur scène, choisie d'après le style de musique de la chanson.

enum Role { DRUMMER, GUITARIST, BASSIST, SINGER }

## Mots cherchés dans le style, sans tenir compte des majuscules : « doom » pour « Funeral doom ».
@export var keywords: PackedStringArray = PackedStringArray()
@export var drummer: Texture2D
@export var guitarist: Texture2D
@export var bassist: Texture2D
@export var singer: Texture2D
## Chanteur qui tombe : en l'air, puis à terre.
@export var singer_dive: Texture2D
## Vitesse des musiciens pendant un morceau, par rapport à la normale.
@export_range(0.1, 5.0, 0.05) var tempo: float = 1.0


func matches(style: String) -> bool:
	for keyword: String in keywords:
		if style.containsn(keyword):
			return true
	return false


func get_sheet(role: Role) -> Texture2D:
	match role:
		Role.DRUMMER:
			return drummer
		Role.GUITARIST:
			return guitarist
		Role.BASSIST:
			return bassist
	return singer
