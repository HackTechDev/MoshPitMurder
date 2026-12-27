class_name Player
extends CharacterBody2D
## Le tueur contrôlé par le joueur. L'origine du nœud est placée aux pieds.

## Vitesse de déplacement, en pixels par seconde.
@export_range(0.0, 400.0, 1.0, "suffix:px/s") var move_speed: float = 90.0


func _physics_process(_delta: float) -> void:
	# get_vector limite la longueur à 1 : les diagonales ne sont pas plus rapides.
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()
