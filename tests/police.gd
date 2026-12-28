extends "kill.gd"
func officers() -> Array: return get_tree().get_nodes_in_group("officers")
func load_level() -> void:
	await wait(20)
	ents = current_scene.get_node("Entities"); p = ents.get_node("Player")
	root.get_node("ConcertManager")._time_left = 1e9
	load("res://resources/police_stats.tres").fan_chance = 0.0 # testé à part, dans patrol.gd
	load("res://resources/police_stats.tres").max_patrols = 0
func fresh() -> void:
	get_tree().paused=false
	get_tree().reload_current_scene(); await load_level()
	for n in ents.get_children(): if n is Npc: n.free()
	await wait(2)
func key(k: int) -> void:
	for pr in [true,false]:
		var e := InputEventKey.new(); e.physical_keycode=k; e.pressed=pr; Input.parse_input_event(e)
		await process_frame; await process_frame
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var o := Vector2(320,200)
	ok("10 cibles", ents.get_children().filter(func(n): return n is Npc and n._target_marker.visible).size()==10)
	# identifié : appel, arrivée, poursuite, arrestation
	await fresh(); var d = current_scene.get_node("PoliceDispatcher")
	p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); var w := mk(o+Vector2(60,0),Vector2.LEFT)
	await wait(3); await press(); var t := 0
	while st(w)!="CallPolice" and t<600: await physics_frame; t+=1
	ok("panique ~6 s", t>330 and t<390, t/60.0)
	t=0
	while st(w)=="CallPolice" and t<600: await physics_frame; t+=1
	ok("appel ~4 s", absf(t-240)<5, t/60.0); ok("tueur identifié", d.is_killer_identified())
	w.free(); t=0
	while officers().is_empty() and t<900: await physics_frame; t+=1
	ok("arrivée ~10 s", absf(t-600)<5, t/60.0)
	ok("arrive par la sortie en poursuite", officers()[0].position.distance_to(Vector2(320,340))<5 and officers()[0].mode==0)
	t=0
	while not get_tree().paused and t<900: await physics_frame; t+=1
	ok("arrestation au contact", get_tree().paused and officers()[0].position.distance_to(p.position)<=14.0, t/60.0)
	ok("écran de défaite", current_scene.get_node("Hud/Result").visible and current_scene.get_node("Hud/Result/Panel/Title").text=="Arrêté !")
	var old := current_scene
	await key(KEY_R); await wait(20)
	ok("relance avec R", is_instance_valid(current_scene) and not get_tree().paused and not is_instance_valid(old) and get_tree().get_nodes_in_group("npcs").size()==30, get_tree().get_nodes_in_group("npcs").size())
	for i in 6: get_tree().reload_current_scene(); await wait(i%3+1)
	await wait(20); ok("relances très rapides", get_tree().get_nodes_in_group("npcs").size()==30)
	# appel annulé
	await load_level(); await fresh(); d=current_scene.get_node("PoliceDispatcher")
	p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w=mk(o+Vector2(60,0),Vector2.LEFT)
	await wait(3); await press(); t=0
	while st(w)!="CallPolice" and t<600: await physics_frame; t+=1
	await wait(100); p.position=w.position; await wait(3); await press(); await wait(300)
	ok("témoin tué -> appel annulé", w.is_dead() and not d.is_killer_identified() and d.get_next_arrival()<0)
	# corps trouvé : pas identifié, ramassage, départ
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=o
	var v := mk(o+Vector2(8,0),Vector2.DOWN); await wait(3); await press(); await wait(40); p.position=Vector2(60,320)
	w=mk(o+Vector2(60,0),Vector2.LEFT); await wait(5); t=0
	while d.get_next_arrival()<0 and t<900: await physics_frame; t+=1
	ok("corps signalé, tueur non identifié", d.get_next_arrival()>0 and not d.is_killer_identified(), t/60.0)
	w.free(); await wait(605)
	ok("policier en ramassage", officers().size()==1 and officers()[0].mode==1); t=0
	while is_instance_valid(v) and t<900: await physics_frame; t+=1
	ok("corps ramassé", not is_instance_valid(v), t/60.0); t=0
	while not officers().is_empty() and t<900: await physics_frame; t+=1
	ok("policier reparti", officers().is_empty(), t/60.0); ok("joueur libre", not get_tree().paused)
	# plafond de poursuivants
	for i in 6: d.report_killer(p.position)
	await wait(620); ok("3 poursuivants au maximum", d.count_chasers()==3, d.count_chasers())
	# victoire
	get_tree().reload_current_scene(); await load_level()
	var tg := ents.get_children().filter(func(n): return n is Npc and n._target_marker.visible)
	for n in tg.slice(0,9): n.die()
	await wait(2); ok("9 cibles : pas encore gagné", not get_tree().paused)
	tg[9].die(); await wait(2)
	ok("victoire", get_tree().paused and current_scene.get_node("Hud/Result/Panel/Title").text=="Victoire", current_scene.get_node("Hud/Targets/Label").text)
	if DisplayServer.get_name()!="headless":
		await process_frame; await process_frame
		root.get_texture().get_image().save_png(output_path("shot5b.png"))
	quit()
