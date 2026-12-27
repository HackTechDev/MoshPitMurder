extends "cop.gd"
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var o := Vector2(320,200); var cm := root.get_node("ConcertManager")
	for c in [["morceau, 80 px",true,80,2],["silence, 80 px",false,80,3],["silence, 118 px",false,118,3],["silence, 130 px",false,130,2]]:
		await fresh(); cm._song_playing=c[1]; p.position=o; mk(o+Vector2(-8,0),Vector2.LEFT); await wait(3)
		var k := cop(o+Vector2(c[2],0),Vector2.RIGHT,2); k.exit_position=k.position+Vector2(2000,0); k.set_physics_process(false); await press()
		ok("audition "+c[0], k.mode==c[3], k.mode)
	# entendre n'identifie pas ; il trouve et ramasse le corps
	await fresh(); cm._song_playing=false; var d = current_scene.get_node("PoliceDispatcher")
	p.position=o; var v := mk(o+Vector2(-8,0),Vector2.LEFT); await wait(3)
	var k := cop(o+Vector2(80,0),Vector2.RIGHT); d._reported_bodies.clear(); k.mode=2; k.facing=Vector2.RIGHT; k.set_physics_process(false); await press(); k.set_physics_process(true)
	await wait(30); ok("pas identifié pendant la réaction", k.mode==3 and not d.is_killer_identified())
	p.position=Vector2(60,320); var t := 0
	while k.position.distance_to(o)>17 and t<300: await physics_frame; t+=1
	ok("va vers le bruit", t<200, t/60.0); t=0
	while is_instance_valid(v) and t<400: await physics_frame; t+=1
	ok("ramasse le corps trouvé", not is_instance_valid(v), t/60.0); await wait(10)
	ok("puis repart, sans autre policier", k.mode==2 and d.get_next_arrival()<0 and not get_tree().paused, k.mode)
	# rester sur place les mains libres : pas arrêté ; porter le corps : poursuivi
	await fresh(); cm._song_playing=false; p.position=o; v=mk(o+Vector2(-8,0),Vector2.LEFT); await wait(3)
	k=cop(o+Vector2(80,0),Vector2.RIGHT,2); k.set_physics_process(false); await press(); k.set_physics_process(true); await wait(120)
	ok("innocent à côté du corps : pas poursuivi", k.mode!=0, k.mode)
	Input.action_press("carry"); await wait(3); Input.action_release("carry"); await wait(3); ok("ramasser le corps devant lui -> poursuite", k.mode==0 or get_tree().paused)
	# un poursuivant n'est pas distrait
	await fresh(); cm._song_playing=false; p.position=o; mk(o+Vector2(-8,0),Vector2.LEFT); await wait(3)
	k=cop(o+Vector2(100,0),Vector2.RIGHT,0); await press(); ok("poursuivant non distrait", k.mode==0)
	# corps emporté avant son arrivée
	await fresh(); cm._song_playing=false; p.position=o; v=mk(o+Vector2(-8,0),Vector2.LEFT); await wait(3)
	k=cop(o+Vector2(80,0),Vector2.RIGHT,2); k.set_physics_process(false); await press(); k.set_physics_process(true); v.position=Vector2(60,320); p.position=Vector2(600,320)
	await wait(260); ok("rien trouvé -> repart", k.mode==2 or not is_instance_valid(k))
	quit()
