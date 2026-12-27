class_name DeadState
extends NpcState
## DEAD : le PNJ devient un corps, visible par les autres. État définitif.


func enter() -> void:
	npc.become_body()


func on_murder_seen() -> void:
	pass


func on_body_seen(_body: Npc) -> void:
	pass


func on_noise_heard(_source: Vector2) -> void:
	pass
