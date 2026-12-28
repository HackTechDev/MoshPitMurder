extends "carry.gd"
# Ce que croit la police : silhouette, radio, patrouilles, faux témoignage, policier fan.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await fresh()
	var stats: PoliceStats = load("res://resources/police_stats.tres"); var t := 0
	var d = current_scene.get_node("PoliceDispatcher"); var g = current_scene.get_node("KillerGhost"); var h = current_scene.get_node("Hud")
	stats.max_patrols=2
	ok("pas de silhouette au départ", not g.visible)
	# silhouette dès l'appel
	p.position=Vector2(60,310); d.report_killer(Vector2(320,264)); await wait(3); ok("silhouette là où le témoin l'a vu", g.visible and g.global_position==Vector2(320,264) and g._ratio==1.0)
	d._pending_chasers[0]=0.01; t=0
	while not (officers().size()==1 and officers()[0]._searching) and t<600: await wait(1); t+=1
	await wait(120); ok("jauge avant l'abandon", g.visible and g._ratio<0.85 and g._ratio>0.6, g._ratio)
	if DisplayServer.get_name()!="headless": await process_frame; root.get_texture().get_image().save_png(output_path("ghost.png"))
	var k = officers()[0]; k.position=p.position+Vector2(90,0); k.facing=Vector2.LEFT; await wait(3); ok("cachée s'il voit le joueur", not g.visible)
	# radio : le collègue de dos, loin, accourt
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(60,310); d._killer_position=Vector2(500,300)
	d._spawn_officer(0); d._spawn_officer(0); var a = officers()[0]; var b = officers()[1]; a.position=p.position+Vector2(110,0); a.facing=Vector2.LEFT; b.position=Vector2(400,300); b.facing=Vector2.RIGHT; b._start_search(); await wait(4)
	ok("radio : le collègue est prévenu", not b._searching and b.last_seen_position.distance_to(p.position)<5, b.last_seen_position)
	# patrouilles
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(60,310)
	stats.max_patrols=2
	for i in 3: var v := mk(Vector2(400+i*20,300),Vector2.DOWN); await wait(1); v.die(); d.remove_body(v)
	ok("une patrouille par corps, jusqu'au maximum", d._pending_patrols.size()==stats.max_patrols, d._pending_patrols.size()); d._pending_patrols.assign([0.01,0.02]); await wait(300)
	ok("patrouillent sans identifier", d.count_patrols()==2 and not d.is_killer_identified() and officers().all(func(o): return o.mode==5), officers().map(func(o): return o.mode)); await wait(300); ok("ne repartent pas", officers().size()==2)
	var v2 := mk(Vector2(320,300),Vector2.DOWN); await wait(1); v2.die(); d.report_body(v2,v2.position); t=0
	while is_instance_valid(v2) and t<900: await wait(1); t+=1
	ok("une patrouille ramasse", not is_instance_valid(v2), t/60.0)
	# faux témoignage, poursuivi
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(60,310); d._killer_position=Vector2(320,300); d._spawn_officer(0); k=officers()[0]; k.position=Vector2(330,250); k.facing=Vector2.RIGHT; k.stats=k.stats.duplicate(); k.stats.vision_distance=20.0; await wait(2)
	await tap("false_call"); await wait(30); ok("téléphone", String(p._sprite.animation).begins_with("phone")); Input.action_press("move_right"); await wait(3); Input.action_release("move_right"); ok("bouger annule sans perdre l'appel", p._call_time_left<0 and p.get_calls_left()==1)
	await tap("false_call"); await wait(170); ok("envoyés aux toilettes", k.last_seen_position==Vector2(568,184) and p.get_calls_left()==0, k.last_seen_position); await tap("false_call"); await wait(2); ok("une seule fois", p._call_time_left<0)
	h=current_scene.get_node("Hud"); await wait(2); ok("ressources affichées", h._tools_label.text=="C canettes 5  T tenue 1  V appel 0", h._tools_label.text); ok("texte dans son cadre", h._tools_label.get_minimum_size().x<=188, h._tools_label.get_minimum_size().x)
	# faux témoignage sans poursuite
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(60,310); await tap("false_call"); await wait(160); ok("sans poursuite : un policier part voir", d.get_next_report()!=null and d.get_next_arrival()>0 and not d.is_killer_identified())
	# policier fan
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); stats.fan_chance=1.0; p.position=Vector2(60,310); d._spawn_officer(5); k=officers()[0]; k.position=Vector2(320,220); t=0
	while not String(k._sprite.animation).begins_with("headbang") and t<900: await wait(1); t+=1
	ok("policier fan : headbangue dans la fosse", k.mode==6 and k.position.y<205, t/60.0); var x := mk(k.position+Vector2(30,0),Vector2.UP); x.set_vision_enabled(false); await wait(2); x.die(); await wait(30); ok("ne voit pas le corps à côté", not d.is_reported(x) and k.mode==6)
	t=0
	while k.mode==6 and t<700: await wait(1); t+=1
	ok("puis reprend son service", k.mode!=6, t/60.0); await wait(60); ok("une fois par morceau", k.mode!=6)
	stats.fan_chance=0.0
	quit()
