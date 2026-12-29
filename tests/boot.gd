extends SceneTree
# Lance un test une fois les autoloads chargés : boot.gd -- <nom du test>
func _initialize() -> void:
	await process_frame
	# Les tests commencent directement la partie ; « intro » réactive la fenêtre de départ.
	load("res://scripts/ui/intro_dialog.gd").already_shown = true
	# Les records du joueur ne sont ni lus ni modifiés.
	root.get_node("GameSession").save_path = ""
	root.get_node("GameSession")._records.clear()
	root.get_node("UserSettings").save_path = ""
	var us = root.get_node("UserSettings"); us.shake = true; us.dark_scenery = false; us.music_volume = 100; us.effects_volume = 100; us.reset_keys()
	# Une ballade s'entend de plus près : les résultats ne doivent pas dépendre du groupe tiré.
	for song in root.get_node("AudioManager")._songs: song.energy = 0.7
	var s = load(get_script().resource_path.get_base_dir().path_join(OS.get_cmdline_user_args()[0] + ".gd"))
	if s == null or not s.can_instantiate(): print("KO chargement du test"); quit(1); return
	var n: Node = s.new()
	root.add_child(n)
	n._initialize()
