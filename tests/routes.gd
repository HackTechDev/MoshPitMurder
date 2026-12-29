extends "police.gd"
# Rondes des cibles de la fosse, et buissons où le joueur se cache.
func snap(n: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(output_path("%s.png" % n))
func tap(a: String) -> void:
	Input.action_press(a); await wait(2); Input.action_release(a); await wait(1)
func _initialize() -> void:
	var cm = root.get_node("ConcertManager"); var gs = root.get_node("GameSession")
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await wait(5)
	var map: RID = p.get_world_2d().navigation_map; var routes := get_tree().get_nodes_in_group("target_routes"); var bad := []
	for r in routes:
		for i in r.get_stop_count(): if not NavigationUtils.is_reachable(map,Vector2(320,340),r.get_stop(i)): bad.append([r.name,i])
	ok("5 rondes, arrêts accessibles", routes.size()==5 and bad.is_empty(), bad)
	var ns := get_tree().get_nodes_in_group("npcs"); var ts := ns.filter(func(n): return n.is_target)
	ok("chaque cible a sa ronde, pas les autres", ts.size()==10 and ns.all(func(n): return (n.route!=null)==n.is_target) and ts.all(func(n): return st(n)=="FollowRoute"))
	ok("deux cibles par ronde, départs éloignés", routes.all(func(r): var g := ts.filter(func(n): return n.route==r); return g.size()==2 and g[0].route_index!=g[1].route_index))
	# une ronde entière, malgré un changement de morceau
	var v := mk(Vector2(320,300),Vector2.DOWN); v.assign_route(routes[1],0); var vus := []; var t := 0; p.position=Vector2(320,340)
	while vus.size()<5 and t<5400:
		await wait(1); t+=1
		if t==600: cm._end_song(); cm._time_left=1e9
		if st(v)=="FollowRoute" and not v.is_moving() and (vus.is_empty() or vus[-1]!=v.route_index): vus.append(v.route_index)
	ok("arrêts dans l'ordre", vus==[0,1,2,3,0], [vus,t/60.0])
	v.route_index=2; v.investigate_position=v.position; v.inspected_body=null; v.change_state(^"Investigate"); await wait(200); ok("reprend sa ronde après une enquête", st(v)=="FollowRoute" and v.route_index==2, [st(v),v.route_index])
	# au bar, elle boit : le poison marche encore
	await fresh(); routes=get_tree().get_nodes_in_group("target_routes"); var b = ents.get_node("PoisonTrap"); b._poisoned=true; b.serve_distance=200.0; p.position=Vector2(320,340)
	v=mk(routes[0].get_stop(0),Vector2.LEFT); v.assign_route(routes[0],0); await wait(60); ok("boit au bar", v.idle_action==&"drink"); await wait(330); ok("empoisonnée", v.is_dead())
	# fin du concert
	v=mk(Vector2(320,200),Vector2.DOWN); v.assign_route(routes[2],0); await wait(5); v.stats=v.stats.duplicate(); v.stats.max_activity_delay=0.1; cm._song_number=cm.SETTINGS.song_count; cm._end_song(); cm._time_left=0.0; await wait(30); ok("rentre à la fin", st(v)=="Leave", [st(v),cm.is_over()])
	# buisson
	await fresh(); var hs = ents.get_node("HidingSpots"); var c = hs.get_node("BushSouth"); var d = current_scene.get_node("PoliceDispatcher"); var o: Vector2 = c.position+Vector2(0,10)
	p.position=o; await wait(3); ok("touche affichée", p._key_hint.visible); await tap("carry")
	ok("caché", p.get_shelter()==c and not p._sprite.visible and c._sprite.frame==3 and not p.is_recognizable()); await snap("shelter")
	var w := mk(o+Vector2(50,6),Vector2.LEFT); p._start_trail(); p._stain_time_left=5.0; await wait(120); ok("aucun soupçon", w.suspicion==0.0 and calm(w)); p._stain_time_left=0.0; w.free()
	d._killer_position=o; d._spawn_officer(0); officers()[0].position=o+Vector2(60,6); await wait(240); ok("le policier passe à côté", not get_tree().paused and p.get_shelter()==c); officers()[0].free()
	await tap("carry"); ok("sort avec E", p.get_shelter()==null and p._sprite.visible and c._sprite.frame==0); await tap("carry"); await tap("move_right"); ok("sort en bougeant", p.get_shelter()==null)
	# embuscade
	p.position=o; await wait(2); await tap("carry"); await tap("kill"); ok("personne à portée : reste caché", p.get_shelter()==c)
	v=mk(o+Vector2(10,2),Vector2.RIGHT); await wait(3); await tap("kill"); ok("embuscade", v.is_dead() and p.get_shelter()==null); await wait(40)
	await tap("carry"); ok("corps porté d'abord", p.is_carrying()); await tap("carry"); ok("corps dans le buisson", c.has_body() and c._sprite.frame==1 and not p.is_carrying())
	await tap("carry"); ok("caché avec un corps", p.get_shelter()==c and c._sprite.frame==3); await tap("carry"); ok("le corps y est encore", p.get_shelter()==null and c._sprite.frame==1)
	v=mk(o,Vector2.DOWN); v.die(); await wait(2); await tap("carry"); await tap("carry"); ok("deuxième corps", c._body_count==2 and c._sprite.frame==2 and not p.is_carrying()); await tap("carry"); ok("buisson plein : pas d'abri", p.get_shelter()==null and not p._key_hint.visible)
	# étrangler depuis le buisson
	c=hs.get_node("BushSouthWest"); o=c.position+Vector2(0,10); p.position=o; await wait(70); await tap("carry"); v=mk(o+Vector2(10,2),Vector2.RIGHT); await wait(3); Input.action_press("silent_kill"); await wait(110); Input.action_release("silent_kill"); ok("étranglé depuis le buisson", v.is_dead() and p.get_shelter()==null)
	# sous les yeux d'un poursuivant
	await fresh(); hs=ents.get_node("HidingSpots"); d=current_scene.get_node("PoliceDispatcher"); c=hs.get_node("BushSouth"); o=c.position+Vector2(0,10); p.position=o; d._killer_position=o; d._spawn_officer(0); officers()[0].position=o+Vector2(80,6); officers()[0].facing=Vector2.LEFT; await wait(3)
	ok("pas sous les yeux de la police", d.is_player_watched() and p.find_shelter()==null); officers()[0].free(); await wait(2)
	w=mk(o+Vector2(80,6),Vector2.LEFT); w.threat_position=o; w.change_state(^"Tackle"); await wait(3); ok("ni d'un videur", p.find_shelter()==null); w.free(); await wait(2)
	var ben = hs.get_node("DumpsterSouth"); p.position=ben.position+Vector2(0,-20); await wait(3); ok("pas dans une benne", p.find_hiding_spot()==ben and p.find_shelter()==null)
	# fouille du buisson
	p.position=o; await wait(2); await tap("carry"); d.report_body(null,o+Vector2(20,4)); d._pending_collector=0.01; t=0
	while not get_tree().paused and t<1800: await wait(1); t+=1
	ok("découvert pendant une fouille", get_tree().paused and officers().size()==1, t/60.0); get_tree().paused=false
	# indices, et lieu sans ronde
	gs.clue_mode=true; get_tree().reload_current_scene(); await load_level(); await wait(5); ns=get_tree().get_nodes_in_group("npcs"); ts=ns.filter(func(n): return n.is_target); var clues := ts.map(func(n): return n.get_clue()); var l: Label = current_scene.get_node("Hud")._clue_label; var f := l.get_theme_font("font"); var pire := 0.0; var absent := ""
	for r in get_tree().get_nodes_in_group("target_routes"):
		for i in (r.clue as String): if not f.has_char(i.unicode_at(0)): absent+=i
		for n in ts[0].stats.look_names: pire=maxf(pire,f.get_string_size("%s, %s" % [n,r.clue],0,-1,l.get_theme_font_size("font_size")).x)
	ok("indices des rondes", pire<=200 and absent=="" and ts.all(func(n): return n.route!=null and n.get_clue().ends_with(n.route.clue)) and ns.all(func(n): return n.is_target or n.get_clue() not in clues), [pire,absent])
	gs.clue_mode=false; change_scene_to_file("res://scenes/level/parking.tscn"); await load_level(); await wait(5); ok("ailleurs : pas de ronde", get_tree().get_nodes_in_group("npcs").all(func(n): return n.route==null))
	quit()
