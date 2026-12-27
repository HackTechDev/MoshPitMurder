class_name CrowdZone
extends ReferenceRect
## Zone du niveau où la foule se rend (fosse, bar, toilettes).
## Le cadre n'est visible que dans l'éditeur.

enum Kind { PIT, BAR, TOILETS }

@export var kind: Kind = Kind.PIT


func _ready() -> void:
	add_to_group(group_name(kind))


static func group_name(zone_kind: Kind) -> StringName:
	return StringName("crowd_zone_%d" % zone_kind)
