extends Node
# Donne aux tests les mêmes raccourcis qu'un SceneTree.
var physics_frame: Signal:
	get: return get_tree().physics_frame
var process_frame: Signal:
	get: return get_tree().process_frame
var root: Window:
	get: return get_tree().root
var current_scene: Node:
	get: return get_tree().current_scene
func change_scene_to_file(p: String) -> void: get_tree().change_scene_to_file(p)
func quit() -> void:
	await root.get_node("AudioManager").shut_down()
	get_tree().quit()
# Dossier des captures, choisi par run_tests.sh.
func output_path(file: String) -> String: return OS.get_environment("TEST_OUTPUT").path_join(file)
