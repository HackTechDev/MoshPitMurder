extends "carry.gd"
func snap(n: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(output_path("%s.png" % n))
func body_at(o: Vector2) -> Npc:
	var v := mk(o,Vector2.DOWN); v.die(); await wait(2); return v
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	await fresh(); var d = current_scene.get_node("PoliceDispatcher"); var hs = ents.get_node("HidingSpots")
	ok("14 cachettes", hs.get_child_count()==14)
	var map: RID = current_scene.get_world_2d().navigation_map; var ex := Vector2(320,340)
	for s in hs.get_children():
		var r := false
		for a in [Vector2(0,10),Vector2(0,-26),Vector2(-26,-8),Vector2(26,-8),Vector2(-18,-8),Vector2(18,-8)]: 
			if NavigationUtils.is_reachable(map,ex,s.global_position+a): r=true
		ok("accessible "+s.name, r)
		ok("navigation contourne "+s.name, NavigationServer2D.map_get_closest_point(map,s.global_position+Vector2(0,-8)).distance_to(s.global_position+Vector2(0,-8))>=8)
	# approche physique réelle de chaque cachette, en marchant au contact
	for s in hs.get_children():
		var from: Vector2 = s.global_position+(Vector2(-30,-4) if s.name.begins_with("Cabin") else Vector2(0,-32) if s.name.begins_with("Dump") else Vector2(0,30))
		var act := "move_right" if s.name.begins_with("Cabin") else "move_down" if s.name.begins_with("Dump") else "move_up"
		p.position=from; await wait(2); var v = await body_at(from); await tap("carry"); ok("soulevé", p.is_carrying())
		await wait(2); ok("flèche de loin", s._hint.visible and s._hint.frame==0)
		Input.action_press(act); await wait(60); Input.action_release(act); await wait(2)
		ok("bloqué par "+s.name, s.get_distance_to(p.position)>0, p.position); ok("touche E affichée", s._hint.frame==1)
		if s.name=="Cabin2" or s.name=="DumpsterSouth": await snap("hide_"+s.name)
		await tap("carry"); await wait(2)
		ok("caché dans "+s.name, not p.is_carrying() and not is_instance_valid(v) and s._body_count==1 and s._sprite.frame==(2 if s.capacity==1 else 1))
		ok("plus suspect", not p.is_incriminated() and not s._hint.visible)
	# cabine pleine : le corps est posé
	var c = hs.get_node("Cabin1"); p.position=c.global_position+Vector2(-16,-4); var v = await body_at(p.position)
	await tap("carry"); await wait(2); ok("pleine : pas d'indication", not c._hint.visible); await tap("carry"); ok("pleine : corps posé", not p.is_carrying() and is_instance_valid(v) and v.is_in_group("bodies")); v.free()
	var b = hs.get_node("DumpsterSouth"); p.position=b.global_position+Vector2(0,-20)
	for i in 2: await body_at(p.position); await tap("carry"); await tap("carry")
	await wait(2); ok("benne pleine à 3", not b.has_room() and b._sprite.frame==2)
	await snap("hide_full")
	# sans soulever, rien ne se passe
	c = hs.get_node("FlightCase"); p.position=c.global_position+Vector2(0,8); v = await body_at(p.position+Vector2(16,0)); await wait(30); ok("il faut soulever le corps", is_instance_valid(v) and c._body_count==1)
	# meurtre puis cache immédiate devant un témoin
	v.free(); p._cooldown_left=0; v=mk(p.position+Vector2(8,0),Vector2.DOWN); await wait(3); await press()
	Input.action_press("carry"); await physics_frame; await physics_frame; Input.action_release("carry"); await physics_frame; await tap("carry")
	var w := mk(p.position+Vector2(0,50),Vector2.UP); await wait(30); ok("témoin après cache éclair : pas d'erreur", not is_instance_valid(v), st(w)); w.free()
	# corps signalé puis caché : la police ne trouve rien
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); hs=ents.get_node("HidingSpots"); c=hs.get_node("FlightCase"); p.position=c.global_position+Vector2(0,8)
	ok("vidée à la relance", c._body_count==0)
	v = await body_at(p.position); d.report_body(v,v.position); await tap("carry"); await tap("carry"); await wait(2); ok("le signalement reste", d.get_next_report()!=null and not d.get_next_report().has_body())
	await wait(640); ok("la police vient quand même", officers().size()==1)
	await wait(1100); ok("police repart bredouille", d.get_next_report()==null and officers().is_empty() and not get_tree().paused, officers().size())
	# corps caché pendant l'enquête et pendant l'appel d'un témoin
	v = await body_at(p.position); w=mk(p.position+Vector2(0,60),Vector2.UP); await wait(20); var s1 := st(w); w.set_vision_enabled(false)
	await tap("carry"); await tap("carry"); await wait(400); ok("enquête sans suite", s1=="Investigate" and calm(w) and d.get_next_arrival()<0, st(w)); w.free()
	quit()
