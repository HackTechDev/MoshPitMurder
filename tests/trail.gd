extends "cop.gd"
# Le policier ne sait que ce qu'il voit et ce qu'on lui a signalé.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var o := Vector2(320,264); var far := Vector2(60,300); var t := 0
	# corps signalé puis emporté
	await fresh(); var d = current_scene.get_node("PoliceDispatcher"); p.position=o
	var v := mk(o,Vector2.DOWN); await wait(2); v.die(); d.report_body(v,v.position); d._pending_collector=0.01
	p._try_pick_up(); p.position=far; var near := INF
	while t<1500 and (t<5 or not officers().is_empty()): 
		await physics_frame; t+=1
		for k in officers(): near=minf(near,k.position.distance_to(far))
	ok("corps emporté : le policier ne le suit pas", p.is_carrying() and not get_tree().paused and near>150, near)
	ok("il repart bredouille", officers().is_empty() and d.get_next_report()==null, t/60.0)
	# corps déplacé de quelques pas : trouvé
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=far
	v=mk(o,Vector2.DOWN); await wait(2); v.die(); d.report_body(v,v.position); d._pending_collector=0.01; v.position+=Vector2(30,0)
	await wait(420); ok("corps déplacé tout près : trouvé", not is_instance_valid(v))
	# corps hors d'atteinte (dans la scène) : le policier renonce
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=far
	v=mk(Vector2(320,40),Vector2.DOWN); await wait(2); v.die(); d.report_body(v,v.position); d._pending_collector=0.01; await wait(5); t=0
	while not officers().is_empty() and t<1200: await physics_frame; t+=1
	ok("corps inaccessible : il renonce", officers().is_empty() and is_instance_valid(v), t/60.0)
	# bruit hors d'atteinte
	var k := cop(o,Vector2.UP); k.hear_murder(Vector2(320,40)); await wait(600); ok("bruit inaccessible : il renonce", not is_instance_valid(k) or k.mode==2)
	# poursuite : va au dernier endroit connu, cherche, abandonne, puis s'occupe du corps signalé
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(40,40); p.set_physics_process(false)
	v=mk(Vector2(400,300),Vector2.DOWN); await wait(2); v.die()
	k=cop(o+Vector2(100,40),Vector2.LEFT,0); k.last_seen_position=o; k.stats=k.stats.duplicate(); k.stats.vision_distance=1.0; k.stats.recognition_distance=1.0
	d.report_body(v,v.position); d._pending_collector=-1.0; t=0
	while not k._searching and t<300: await physics_frame; t+=1
	ok("va au dernier endroit connu", k._searching and k.position.distance_to(o)<=17, t/60.0); t=0
	while k.mode==0 and t<900: await physics_frame; t+=1
	ok("abandonne après 10 s", absf(t-600)<5 and not d.is_killer_identified(), t/60.0); t=0
	while is_instance_valid(v) and t<1500: await physics_frame; t+=1
	ok("ramasse ensuite le corps signalé", not is_instance_valid(v), t/60.0)
	# corps caché pendant l'appel : le signalement est fait quand même
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=far
	v=mk(o,Vector2.DOWN); await wait(2); v.die(); var w := mk(o+Vector2(20,0),Vector2.RIGHT); w.inspected_body=v; w.investigate_position=v.position; w.change_state(^"CallPolice"); v.free(); await wait(250)
	ok("corps caché pendant l'appel : signalé", d.get_next_arrival()>0 and not d.get_next_report().has_body()); w.free()
	# derrière un mur, puis de nouveau en vue
	await fresh(); p.position=Vector2(560,150); k=cop(Vector2(480,150),Vector2.RIGHT,0); k.set_physics_process(false)
	ok("ne voit pas à travers un mur", not k._can_spot(p,80.0)); p.position=Vector2(420,150)
	ok("ni loin dans son dos", not k._can_spot(p,60.0)); ok("mais repère de près", k._can_spot(p,40.0))
	k.facing=Vector2.LEFT; k._start_search(); k.set_physics_process(true); await wait(3); ok("revoit le tueur : poursuite reprise", not k._searching and k.last_seen_position==p.position)
	quit()
