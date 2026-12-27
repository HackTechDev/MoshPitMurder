class_name NpcStateMachine
extends Node
## Machine à états d'un PNJ : chaque enfant est un état.

signal state_changed(state: NpcState)

@export var initial_state: NpcState

var current_state: NpcState


func start(npc: Npc) -> void:
	for child: Node in get_children():
		(child as NpcState).npc = npc
	_enter_state(initial_state)


func transition_to(state_name: NodePath) -> void:
	var next_state: NpcState = get_node(state_name)
	current_state.exit()
	_enter_state(next_state)


func physics_update(delta: float) -> void:
	current_state.physics_update(delta)


func _enter_state(state: NpcState) -> void:
	current_state = state
	current_state.enter()
	state_changed.emit(state)
