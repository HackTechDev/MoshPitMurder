class_name Attraction
extends Marker2D
## Curiosité que les flâneurs viennent regarder, chacun à sa place : ils tournent le dos au reste.

## Places, par rapport à l'origine. Une seule personne par place.
@export var spots: PackedVector2Array = PackedVector2Array()

## Piscine où l'on peut plonger après l'avoir regardée, ou null.
@export var pool: Pool

var _visitors: Dictionary[int, Npc] = {}


## Réserve une place au hasard et renvoie sa position, ou Vector2.INF si tout est pris.
func reserve(npc: Npc) -> Vector2:
	var free: Array = range(spots.size()).filter(
		func(index: int) -> bool: return not _visitors.has(index)
	)
	if free.is_empty():
		return Vector2.INF
	var spot: int = free.pick_random()
	_visitors[spot] = npc
	return global_position + spots[spot]


func release(npc: Npc) -> void:
	var spot: Variant = _visitors.find_key(npc)
	if spot != null:
		_visitors.erase(spot)


## Il n'y a plus rien à voir : personne ne vient plus.
func close() -> void:
	remove_from_group(&"attractions")
