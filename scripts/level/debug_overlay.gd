class_name DebugOverlay
extends Node2D
## Affichage de debug (F1) : cônes de vision, états, rondes des cibles et rayon d'audition d'un meurtre.

## Nombre de rayons par cône : plus il y en a, plus l'ombre des murs est précise.
@export_range(2, 64) var rays_per_cone: int = 12
@export_range(4, 32) var font_size: int = 8
@export var cone_color: Color = Color(1.0, 1.0, 0.4, 0.06)
@export var hearing_color: Color = Color(0.4, 0.8, 1.0, 0.9)
@export var route_color: Color = Color(1.0, 0.5, 0.2, 0.8)
@export var text_color: Color = Color.WHITE
## Position du texte par rapport aux pieds du personnage.
@export var text_offset: Vector2 = Vector2(0.0, 9.0)


func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug"):
		visible = not visible


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var npcs: Array[Node] = get_tree().get_nodes_in_group(&"npcs")
	for npc: Npc in npcs:
		if npc.is_vision_enabled():
			_draw_cone(npc.global_position, npc.get_vision_edge(rays_per_cone))
	var officers: Array[Node] = get_tree().get_nodes_in_group(&"officers")
	for officer: Officer in officers:
		_draw_cone(officer.global_position, officer.get_vision_edge(rays_per_cone))
	_draw_hearing_radius()
	for route: TargetRoute in get_tree().get_nodes_in_group(&"target_routes"):
		_draw_route(route)
	# Textes en dernier, pour rester lisibles par-dessus les cônes.
	for npc: Npc in npcs:
		_draw_text(npc.global_position, npc.get_state_name())
	for officer: Officer in officers:
		_draw_text(officer.global_position, Officer.Mode.keys()[officer.mode])


func _draw_cone(origin: Vector2, edge: PackedVector2Array) -> void:
	for i: int in edge.size() - 1:
		draw_primitive(
			PackedVector2Array([origin, edge[i], edge[i + 1]]),
			PackedColorArray([cone_color, cone_color, cone_color]),
			PackedVector2Array()
		)


## Un meurtre commis maintenant s'entendrait dans ce cercle. Rien pendant un morceau.
func _draw_hearing_radius() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var radius: float = ConcertManager.get_hearing_radius()
	if player != null and radius > 0.0:
		draw_arc(player.global_position, radius, 0.0, TAU, 64, hearing_color, 1.0)


## Arrêts d'une ronde, reliés en ligne droite.
func _draw_route(route: TargetRoute) -> void:
	for i: int in route.get_stop_count():
		draw_line(route.get_stop(i), route.get_stop(i + 1), route_color, 1.0)
		draw_circle(route.get_stop(i), 2.0, route_color)


func _draw_text(feet: Vector2, text: String) -> void:
	var font: Font = ThemeDB.fallback_font
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin: Vector2 = (feet + text_offset - Vector2(width / 2.0, 0.0)).round()
	draw_string_outline(
		font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, Color.BLACK
	)
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
