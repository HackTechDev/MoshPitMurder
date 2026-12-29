extends "quit_dialog.gd"
func intro() -> void:
	IntroDialog.already_shown=false; get_tree().paused=false; get_tree().reload_current_scene(); await wait(20)
	ents=current_scene.get_node("Entities"); p=ents.get_node("Player")
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await intro()
	var d = current_scene.get_node("IntroDialog"); var q = current_scene.get_node("QuitDialog"); var cm = root.get_node("ConcertManager")
	ok("affichée avant la partie", d.visible and get_tree().paused); ok("Commencer par défaut", d._start_button.has_focus())
	var attente := 0
	while get_tree().get_nodes_in_group("npcs").size()<30 and attente<300: await physics_frame; attente+=1
	ok("foule déjà en place", get_tree().get_nodes_in_group("npcs").size()==30, attente)
	var t: float = cm._time_left; await wait(60); ok("concert en attente", cm._time_left==t)
	await snap("intro")
	for l in d.get_node("Panel").get_children():
		if l is Label:
			var f: Font = l.get_theme_font("font"); var manque := ""
			for c in l.text:
				if c!="\n" and not f.has_char(c.unicode_at(0)): manque+=c
			ok("caractères et place : "+l.name, manque=="" and l.get_minimum_size().x<=l.size.x+0.1 and l.get_line_count()==l.get_visible_line_count() and l.position.y+l.get_line_count()*14-3<=l.position.y+l.size.y, "%s %d lignes" % [manque, l.get_line_count()])
	var lvl := current_scene; await key(KEY_R); await wait(3); ok("R sans effet", current_scene==lvl and d.visible)
	if not OS.has_feature("web"):
		await esc(); ok("Échap propose de quitter", q.visible); await esc(); ok("retour à la fenêtre, toujours en pause", not q.visible and d.visible and get_tree().paused)
	# Espace commence sans tuer le voisin
	var v := mk(p.position+Vector2(8,0),Vector2.DOWN); await wait(3)
	await ui(KEY_SPACE); await wait(5); ok("Espace commence", not d.visible and not get_tree().paused); ok("sans tuer", not v.is_dead())
	t=cm._time_left; await wait(10); ok("concert lancé", cm._time_left<t)
	await key(KEY_R); await wait(20); ok("relance immédiate, sans la fenêtre", not current_scene.get_node("IntroDialog").visible and not get_tree().paused)
	await intro(); d=current_scene.get_node("IntroDialog"); await click(d._start_button); await wait(5); ok("clic Commencer", not d.visible and not get_tree().paused)
	quit()
