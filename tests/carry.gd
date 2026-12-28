extends "police.gd"
func tap(a: String) -> void:
	Input.action_press(a); await physics_frame; await physics_frame; Input.action_release(a)
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var o := Vector2(320,200)
	await fresh(); var d = current_scene.get_node("PoliceDispatcher")
	p.position=o; var v := mk(o+Vector2(8,0),Vector2.DOWN)
	await tap("carry"); ok("on ne porte pas un vivant", not p.is_carrying())
	await press(); await wait(40)
	p.position=o+Vector2(60,0); await tap("carry"); ok("corps trop loin", not p.is_carrying())
	p.position=o; await tap("carry"); ok("corps porté", p.is_carrying())
	var a := p.position; Input.action_press("move_right"); await wait(60); Input.action_release("move_right"); await wait(2)
	ok("vitesse réduite (45)", absf(p.position.x-a.x-45)<3, p.position.x-a.x)
	ok("le corps suit", v.position.distance_to(p.position)<2)
	var alive := mk(p.position+Vector2(8,0),Vector2.RIGHT); await wait(3); await press(); ok("pas de meurtre en portant", not alive.is_dead()); alive.free()
	Input.action_press("headbang"); await wait(5); ok("pas de headbang en portant", not p.is_headbanging()); Input.action_release("headbang")
	var w := mk(p.position+Vector2(70,0),Vector2.LEFT); await wait(20)
	ok("vu en portant -> panique", st(w)=="Panic", st(w)); w.free()
	await tap("carry"); ok("corps posé", not p.is_carrying() and v.position.distance_to(p.position)<1)
	p.position=Vector2(100,320)
	w=mk(v.position+Vector2(60,0),Vector2.LEFT); await wait(20); ok("corps posé, joueur loin -> enquête", st(w)=="Investigate", st(w)); w.free()
	# headbang
	p.position=o; Input.action_press("headbang"); await wait(5); ok("headbang à l'arrêt", p.is_headbanging())
	var ys := {}; for i in 40: await process_frame; ys[p._sprite.frame]=1
	ok("headbang animé", ys.size()==2, ys.keys())
	Input.action_press("move_left"); await wait(5); ok("interrompu en marchant", not p.is_headbanging()); ok("position rétablie", String(p._sprite.animation).begins_with("walk"), p._sprite.animation); Input.action_release("move_left"); await wait(3)
	v.free(); v=mk(p.position+Vector2(8,0),Vector2.DOWN); w=mk(p.position+Vector2(60,0),Vector2.LEFT); await wait(3); await press(); await wait(20)
	ok("headbang ne cache pas un meurtre", v.is_dead() and st(w)=="Panic", st(w)); w.free(); await wait(20)
	# policier trompé par le headbang
	p.position=Vector2(60,320); var trompe := 0
	d.report_killer(p.position); await wait(603)
	var off = officers()[0]; await wait(200); ok("policier cherche au hasard", off._searching)
	off.position=p.position+Vector2(100,0); off.facing=Vector2.LEFT; Input.action_release("headbang"); await wait(5); ok("reprend la poursuite", not off._searching)
	Input.action_press("headbang"); off.position=p.position+Vector2(40,0); off._agent.target_position=off.position; await wait(60); ok("reconnu de près -> arrêté", get_tree().paused); Input.action_release("headbang")
	# policier qui trouve le corps porté
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=o; v=mk(o+Vector2(8,0),Vector2.DOWN)
	await wait(3); await press(); await wait(40); d.report_body(v,v.position); await tap("carry"); await wait(1000)
	ok("policier trouve le corps porté -> arrestation", get_tree().paused and is_instance_valid(v))
	# corps ramassé pendant qu'un PNJ enquête
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=o; v=mk(o+Vector2(8,0),Vector2.DOWN)
	await wait(3); await press(); await wait(40); p.position=Vector2(60,320); w=mk(o+Vector2(100,0),Vector2.LEFT); await wait(20)
	var before := st(w); d.remove_body(v); await wait(400); ok("corps disparu pendant l'enquête", before=="Investigate" and calm(w), st(w))
	quit()
