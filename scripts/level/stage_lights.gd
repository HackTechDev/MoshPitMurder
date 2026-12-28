class_name StageLights
extends Node2D
## Projecteurs au-dessus de la scène, pendant les morceaux. Un solo n'éclaire que le batteur.
## Balayage lent, sans clignotement. L'origine est au milieu de la scène, en haut.

@export var colors: Array[Color] = [
	Color(1.0, 0.25, 0.3), Color(0.4, 0.45, 1.0), Color(1.0, 0.7, 0.25), Color(0.75, 0.3, 1.0)
]
@export var solo_color: Color = Color(1.0, 0.95, 0.8)
@export_range(0.0, 1.0, 0.01) var opacity: float = 0.13
## Distance entre deux projecteurs.
@export_range(1.0, 200.0, 1.0, "suffix:px") var spacing: float = 40.0
@export_range(1.0, 400.0, 1.0, "suffix:px") var beam_length: float = 165.0
@export_range(1.0, 200.0, 1.0, "suffix:px") var beam_width: float = 34.0
## Amplitude du balayage, et cadence pour un morceau d'énergie moyenne.
@export_range(0.0, 90.0, 1.0, "suffix:°") var sweep: float = 26.0
@export_range(0.0, 10.0, 0.1) var sweep_speed: float = 0.9
@export_range(1.0, 200.0, 1.0, "suffix:px") var solo_length: float = 46.0

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta * (0.5 + ConcertManager.get_song().energy)
	visible = ConcertManager.is_song_playing() or ConcertManager.is_solo()
	if visible:
		queue_redraw()


func _draw() -> void:
	if ConcertManager.is_solo():
		_draw_beam(0.0, 0.0, solo_length, Color(solo_color, opacity * 2.0))
		return
	for i: int in colors.size():
		var x: float = (i - (colors.size() - 1) / 2.0) * spacing
		var angle: float = sin(_time * sweep_speed * TAU / 4.0 + i * 1.7) * deg_to_rad(sweep)
		_draw_beam(x, angle, beam_length, Color(colors[i], opacity))


func _draw_beam(x: float, angle: float, length: float, color: Color) -> void:
	var start: Vector2 = Vector2(x, 0.0)
	var direction: Vector2 = Vector2.DOWN.rotated(angle)
	var end: Vector2 = start + direction * length
	var side: Vector2 = Vector2.RIGHT * beam_width / 2.0
	draw_colored_polygon(
		PackedVector2Array([start - Vector2(2, 0), start + Vector2(2, 0), end + side, end - side]),
		color
	)
