extends "test_base.gd"
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn")
	for i in 60: await physics_frame
	var am = root.get_node("AudioManager")
	for e in ["stab","siren","phone","whistle","huh"]: am.play(StringName(e))
	for i in 20: await physics_frame
	print("OK sons en cours : ", am._voices.filter(func(v): return v.playing).size())
	# Fermeture réelle : croix, puis Quitter.
	root.propagate_notification(1006); await process_frame
	var d = current_scene.get_node("QuitDialog"); print("OK fenêtre ouverte " if d.visible else "KO fenêtre")
	d._quit_button.pressed.emit()
	for i in 120: await process_frame
	print("KO le jeu ne quitte pas")
