extends "police.gd"
func cop(pos: Vector2, dir: Vector2, m: int = 1) -> Officer:
	for x in officers(): x.free()
	var d = current_scene.get_node("PoliceDispatcher"); d._spawn_officer(m)
	var c: Officer = officers()[0]; c.position=pos; c.facing=dir; c._agent.target_position=pos
	return c
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var o := Vector2(320,200)
	for c in [["de face",o,Vector2(400,200),Vector2.LEFT,true],["de dos",o,Vector2(400,200),Vector2.RIGHT,false],["trop loin",o,Vector2(470,200),Vector2.LEFT,false],["derrière un mur",Vector2(500,150),Vector2(560,150),Vector2.LEFT,false],["par la porte",Vector2(500,184),Vector2(560,184),Vector2.LEFT,true]]:
		await fresh(); p.position=c[1]; mk(c[1]+Vector2(-8,0),Vector2.LEFT); await wait(3)
		var k := cop(c[2],c[3]); k.set_physics_process(false) # immobile : seul le regard compte
		await press(); ok("meurtre "+c[0], k._sees_killer()==c[4])
	# cas réel : il ramasse un corps, on tue devant lui, il arrête
	await fresh(); var d = current_scene.get_node("PoliceDispatcher")
	p.position=Vector2(200,250); var v := mk(o,Vector2.UP); v.die()
	var k := cop(o+Vector2(10,0),Vector2.LEFT); d.report_body(v,v.position); await wait(30)
	ok("innocent : ignoré", k.mode==1); p.position=o+Vector2(-60,0); mk(p.position+Vector2(-8,0),Vector2.LEFT); k.facing=Vector2.LEFT
	await wait(3); await press(); await wait(3); ok("passe en poursuite", k.mode==0 and d.is_killer_identified())
	d.report_body(v,v.position); ok("un collègue est envoyé pour le corps", d.get_next_arrival()>0)
	var t := 0
	while not get_tree().paused and t<300: await physics_frame; t+=1
	ok("arrestation", get_tree().paused, t/60.0)
	# en repartant, et en portant un corps
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=o; mk(o+Vector2(-8,0),Vector2.LEFT); await wait(3); await press(); await wait(40)
	k=cop(o+Vector2(0,-60),Vector2.DOWN,2); await wait(10); ok("corps au sol non signalé : il va le ramasser", k.mode==1 and d.get_next_report()!=null)
	Input.action_press("carry"); await wait(4); Input.action_release("carry"); ok("voit le corps porté -> poursuite", p.is_carrying() and k.mode==0)
	current_scene.get_node("DebugOverlay").show(); k.mode=2; k.set_physics_process(false); await wait(5)
	if DisplayServer.get_name()!="headless":
		await process_frame; await process_frame; root.get_texture().get_image().save_png(output_path("shot8.png"))
	quit()
