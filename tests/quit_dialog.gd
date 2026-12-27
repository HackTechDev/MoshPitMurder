extends "hide.gd"
func esc() -> void: await ui(KEY_ESCAPE)
func ui(k: int) -> void:
	for pr in [true,false]:
		var e := InputEventKey.new(); e.keycode=k; e.physical_keycode=k; e.pressed=pr; Input.parse_input_event(e)
		for i in 4: await process_frame
func click(b: Control) -> void:
	var c: Vector2 = root.get_final_transform()*b.get_global_rect().get_center()
	var m := InputEventMouseMotion.new(); m.position=c; m.global_position=c; Input.parse_input_event(m); await process_frame; await process_frame
	for pr in [true,false]:
		var e := InputEventMouseButton.new(); e.button_index=1; e.pressed=pr; e.position=c; e.global_position=c; Input.parse_input_event(e); await process_frame; await process_frame
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await fresh()
	ok("réglage du projet", ProjectSettings.get_setting("application/config/auto_accept_quit")==false and not get_tree().auto_accept_quit)
	var d = current_scene.get_node("QuitDialog"); var lvl = current_scene; var cm = root.get_node("ConcertManager")
	ok("fermée au départ", not d.visible)
	await ui(KEY_ESCAPE)
	if OS.has_feature("web"): ok("web : rien", not d.visible); quit(); return
	ok("Échap ouvre", d.visible and get_tree().paused); ok("Continuer par défaut", d._continue_button.has_focus())
	var t: float = cm._time_left; await wait(60); ok("concert en pause", cm._time_left==t)
	await snap("quit_dialog")
	await key(KEY_R); await wait(3); ok("R sans effet", current_scene==lvl and d.visible)
	await esc(); ok("Échap referme", not d.visible and not get_tree().paused)
	root.propagate_notification(1006); await wait(2); ok("la croix ouvre", d.visible and get_tree().paused)
	root.propagate_notification(1006); await wait(2); ok("deuxième clic sur la croix : reste ouverte", d.visible)
	# Espace valide Continuer sans tuer
	p.position=Vector2(320,200); var v := mk(Vector2(328,200),Vector2.DOWN); await wait(3)
	await ui(KEY_SPACE); await wait(5); ok("Espace continue", not d.visible and not get_tree().paused); ok("sans tuer", not v.is_dead())
	await wait(3); await press(); ok("on peut encore tuer", v.is_dead())
	await esc(); await ui(KEY_RIGHT); ok("flèche -> Quitter", d._quit_button.has_focus()); await ui(KEY_LEFT); ok("flèche -> Continuer", d._continue_button.has_focus())
	await click(d._continue_button); ok("clic Continuer", not d.visible and not get_tree().paused)
	# fin de partie : la pause reste
	lvl._end_game(false); await wait(2); await esc(); ok("ouverte sur l'écran de fin", d.visible); await esc(); ok("la partie reste finie", not d.visible and get_tree().paused)
	await key(KEY_R); await wait(20); ok("R relance ensuite", not get_tree().paused and current_scene.get_node("QuitDialog")!=d)
	d = current_scene.get_node("QuitDialog"); await esc()
	d.tree_exiting.connect(func(): print("OK  Quitter ferme le jeu"))
	await click(d._quit_button); await wait(200); ok("Quitter ferme le jeu", false)
