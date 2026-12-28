class_name CrowdZone
extends ReferenceRect
## Zone du niveau où la foule se rend (fosse, bar, toilettes).
## À déplacer et redimensionner dans l'éditeur, où son cadre est visible.
## Plusieurs zones du même type peuvent coexister.

enum Kind { PIT, BAR, TOILETS }

@export var kind: Kind = Kind.PIT
## Direction du regard des PNJ une fois arrivés (vers la scène, le comptoir…).
@export var facing: Vector2 = Vector2.UP


func _ready() -> void:
	add_to_group(group_name(kind))


## Vrai si le point se trouve dans une zone de ce type.
static func contains(tree: SceneTree, zone_kind: Kind, point: Vector2) -> bool:
	return tree.get_nodes_in_group(group_name(zone_kind)).any(
		func(zone: CrowdZone) -> bool: return zone.get_global_rect().has_point(point)
	)


static func group_name(zone_kind: Kind) -> StringName:
	return StringName("crowd_zone_%d" % zone_kind)
