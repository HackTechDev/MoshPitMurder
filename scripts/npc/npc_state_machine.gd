class_name NpcStateMachine
extends Node
## Machine à états d'un PNJ : chaque enfant est un état.

@export var initial_state: NpcState

var current_state: NpcState


func start(npc: Npc) -> void:
	for child: Node in get_children():
		(child as NpcState).npc = npc
	current_state = initial_state
	current_state.enter()


func transition_to(state_name: NodePath) -> void:
	var next_state: NpcState = get_node(state_name)
	current_state.exit()
	current_state = next_state
	current_state.enter()


func physics_update(delta: float) -> void:
	current_state.physics_update(delta)
