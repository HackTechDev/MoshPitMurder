class_name ThrownCan
extends Sprite2D
## Canette lancée par le joueur : en tombant, elle attire ceux qui l'entendent.

@export_range(0.05, 5.0, 0.05, "suffix:s") var flight_duration: float = 0.5
@export_range(0.0, 100.0, 1.0, "suffix:px") var arc_height: float = 24.0
## Rayon dans lequel on l'entend tomber, pendant un silence puis pendant un morceau.
@export_range(0.0, 640.0, 1.0, "suffix:px") var silence_radius: float = 90.0
@export_range(0.0, 640.0, 1.0, "suffix:px") var song_radius: float = 45.0
## Durée pendant laquelle la canette reste au sol.
@export_range(0.0, 120.0, 1.0, "suffix:s") var lifetime: float = 15.0


func throw_to(target: Vector2) -> void:
	var start: Vector2 = global_position
	var fly: Callable = func(progress: float) -> void:
		global_position = start.lerp(target, progress)
		offset.y = -arc_height * sin(progress * PI) - 2.0
	var tween: Tween = create_tween()
	tween.tween_method(fly, 0.0, 1.0, flight_duration)
	tween.tween_callback(_land)
	tween.tween_interval(lifetime)
	tween.tween_callback(queue_free)


func _land() -> void:
	AudioManager.play(&"can")
	var radius: float = song_radius if ConcertManager.is_song_playing() else silence_radius
	for listener: Node2D in get_tree().get_nodes_in_group(&"murder_listeners"):
		if listener.global_position.distance_to(global_position) <= radius:
			listener.call(&"hear_murder", global_position)
