extends "quit_dialog.gd"
# Choix de la partie, score, défis, records, indices, partie du jour et affiche.
func crowd() -> Array: return get_tree().get_nodes_in_group("npcs").map(func(n): return [n.position.round(),n.look_index,n.role,n.is_target])
func _initialize() -> void:
	var gs = root.get_node("GameSession"); change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	# score et défis
	var r := RunStats.new(); r.duration=300.0; r.bodies_hidden=3; r.kills_in_song=2; var S: ScoreSettings = gs.SCORE
	ok("score", r.get_score(S,true,1.0)==5000+300+600+1000, r.get_score(S,true,1.0)); ok("défi fantôme seul", r.get_challenges(true)==[&"ghost"]); ok("rangs", [S.get_rank(0,true),S.get_rank(4000,true),S.get_rank(9000,true),S.get_rank(9000,false)]==["Spectateur","Roadie","Légende","Viré du festival"])
	r.witnesses=1; r.bodies_hidden=0; r.kills_in_song=0; ok("autres défis", r.get_challenges(true)==[&"no_hiding",&"silence_only"]); ok("aucun défi en cas de défaite", r.get_challenges(false).is_empty()); r.witnesses=99; ok("jamais négatif", r.get_score(S,false,1.0)==0)
	# bilan d'une vraie partie
	await fresh(); p.position=Vector2(320,264); var v := mk(p.position+Vector2(8,0),Vector2.DOWN); v.died.connect(current_scene._on_npc_died.bind(v)); mk(p.position+Vector2(60,0),Vector2.LEFT); await wait(3); await press(); await wait(20); ok("bilan : innocent et témoin", gs.run.innocents_killed==1 and gs.run.witnesses==1 and gs.run.kills_in_song==1, [gs.run.innocents_killed,gs.run.witnesses]); ok("durée", gs.run.duration>0.3)
	# records, dans un fichier à part
	gs.save_path=output_path("records_test.cfg"); DirAccess.remove_absolute(gs.save_path)
	ok("premier score", gs.submit_score(100,true)==-1); ok("record gardé", gs.submit_score(50,true)==100 and gs.submit_score(300,true)==100 and gs.submit_score(0,true)==300); gs._records.clear(); gs._records.load(gs.save_path); ok("record enregistré", gs.submit_score(0,false)==300); gs.save_path=""
	# affiche
	get_tree().reload_current_scene(); await load_level(); var h = current_scene.get_node("Hud"); var cibles := get_tree().get_nodes_in_group("npcs").filter(func(n): return n.is_target); for n in cibles: n.die()
	await wait(3); var P = h.get_node("Result/Panel"); ok("victoire", h.get_node("Result").visible and P._title.text=="Victoire" and gs.run.targets_killed==10 and P._victims.get_child_count()==10)
	for l in P.get_children():
		if l is Label:
			var f: Font = l.get_theme_font("font"); var manque := ""
			for c in l.text: if c!="\n" and not f.has_char(c.unicode_at(0)): manque+=c
			ok("affiche : "+l.text.replace("\n"," | "), manque=="" and l.get_minimum_size().x<=l.size.x+0.1, manque)
	await snap("poster")
	if DisplayServer.get_name()!="headless":
		P.folder=output_path("affiche"); DirAccess.make_dir_recursive_absolute(P.folder); for x in DirAccess.get_files_at(P.folder): DirAccess.remove_absolute(P.folder.path_join(x))
		await key(KEY_P); await wait(20); var fs := DirAccess.get_files_at(P.folder); ok("affiche enregistrée", fs.size()==1 and Image.load_from_file(P.folder.path_join(fs[0])).get_width()==840 and h._announcement.text=="Affiche enregistrée", h._announcement.text)
	# autre partie : la fenêtre revient, avec les choix
	await key(KEY_N); await wait(20); var d = current_scene.get_node("IntroDialog"); ok("N : retour au choix", d.visible and get_tree().paused); var o = d.get_node("Panel/Options")
	for i in 2: await click(o._difficulty)
	await click(o._targets); await click(o._level); ok("choix", gs.difficulty_index==0 and gs.clue_mode and gs.level_index==1, o._level.text); await click(o._difficulty); await click(o._difficulty); ok("difficulté brutale", gs.get_difficulty().display_name=="Brutal")
	var large := []
	for i in root.get_node("GameSession").LEVELS.size():
		await click(o._level)
		for b in o.get_children(): if b.get_minimum_size().x>192: large.append(b.text)
	ok("textes dans les boutons", large.is_empty(), large); await snap("options")
	await click(d._start_button); await wait(30); var ns := get_tree().get_nodes_in_group("npcs"); ok("camping, brutal", current_scene.scene_file_path.ends_with("camping.tscn") and ns.size()==39 and not get_tree().paused and not current_scene.get_node("IntroDialog").visible, ns.size())
	var st0: NpcStats = load("res://resources/npc_stats.tres"); ok("vue adaptée, réglages d'origine intacts", is_equal_approx(ns[0].stats.vision_distance,st0.vision_distance*1.25*0.75) and ns[0].stats==ns[1].stats and current_scene.get_node("PoliceDispatcher").stats.arrival_delay==6.0)
	# indices
	var ts := ns.filter(func(n): return n.is_target); var indices := ts.map(func(n): return n.get_clue()); h=current_scene.get_node("Hud"); await wait(2)
	ok("cibles sans marqueur", ts.size()==10 and ts.all(func(n): return not n._target_marker.visible)); ok("aucun innocent ne correspond", ns.all(func(n): return n.is_target or n.role!=0 or n.get_clue() not in indices)); ok("indice affiché", h._clue.visible and h._clue_label.text==current_scene.get_clue(), h._clue_label.text)
	var f2: Font = h._clue_label.get_theme_font("font"); var pire := 0.0; var absent := ""
	for a in st0.look_names: for b in range(1,4):
		var x: String = "%s, %s" % [a,st0.habit_names[b]]; pire=maxf(pire,f2.get_string_size(x,0,-1,11).x)
		for c in x: if not f2.has_char(c.unicode_at(0)): absent+=c
	ok("tous les indices tiennent", pire<=200 and absent=="", [pire,absent]); await snap("clue"); var avant: String = current_scene.get_clue(); current_scene._targets[0].die(); await wait(3); ok("indice suivant", current_scene._targets.size()==9 and h._clue_label.text==current_scene.get_clue(), [avant,h._clue_label.text])
	# partie du jour : même foule à chaque fois
	gs.daily=true; get_tree().paused=false; change_scene_to_file(gs.get_level_path()); await load_level(); var a1 := crowd(); randomize(); get_tree().reload_current_scene(); await load_level(); var a2 := crowd()
	var same := 0
	for i in a1.size(): if a1[i][1]==a2[i][1] and a1[i][2]==a2[i][2] and a1[i][3]==a2[i][3] and a1[i][0].distance_to(a2[i][0])<45: same+=1
	ok("partie du jour identique", a1.size()==30 and same==30, same); ok("ni indice ni difficulté", not gs.uses_clues() and gs.get_difficulty().display_name=="Normal")
	gs.daily=false; get_tree().reload_current_scene(); await load_level(); var b1 := crowd(); get_tree().reload_current_scene(); await load_level(); ok("sinon, tout change", crowd()!=b1)
	quit()
