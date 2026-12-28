extends "carry.gd"
# Pièges, meurtre silencieux, canette, changement de tenue et costume.
func snap(n: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame; await process_frame; root.get_texture().get_image().save_png(output_path(n+".png"))
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await fresh()
	var cm = root.get_node("ConcertManager"); var t := 0; var o := Vector2(320,264); var d = current_scene.get_node("PoliceDispatcher")
	# ampli
	var amp = ents.get_node("AmpTrap"); var v := mk(amp.position+amp.impact_offset,Vector2.UP); var w := mk(amp.position+amp.impact_offset+Vector2(-50,0),Vector2.UP); v.set_vision_enabled(false); w.set_vision_enabled(false)
	p.position=amp.position+Vector2(0,8); await wait(3); ok("ampli à portée", p.find_interactable()==amp and amp._hint.visible); await tap("carry"); ok("pas tout de suite", not v.is_dead()); await wait(130); ok("ampli : écrase la victime, pas le voisin", v.is_dead() and not w.is_dead()); ok("une seule fois", p.find_interactable()!=amp); await snap("trap_amp"); w.free(); v.free()
	# coffret et flaque
	var c = ents.get_node("CableTrap"); p.position=c.position+Vector2(-2,8); await wait(2); await tap("carry"); v=mk(c.get_puddle_center(),Vector2.UP); v.set_vision_enabled(false); await wait(30); ok("flaque : délai", not v.is_dead()); await wait(80); ok("flaque : électrocute", v.is_dead() and c.is_live()); await snap("trap_cable"); v.free()
	p.position=c.get_puddle_center(); await wait(3); ok("le joueur aussi", get_tree().paused and current_scene.get_node("Hud")._result_label.text=="Électrocuté !")
	# pinte
	await fresh(); var b = ents.get_node("PoisonTrap"); p.position=Vector2(72,186); await wait(2); ok("pinte à portée", p.find_interactable()==b); await tap("carry"); b.serve_distance=200.0; p.position=o; v=mk(Vector2(80,190),Vector2.LEFT); v.set_vision_enabled(false); v.change_state(^"Drink"); t=0
	while not v.is_dead() and t<900: await wait(1); t+=1
	ok("pinte : s'effondre comme un ivrogne", v.is_dead() and v.is_disguised, t/60.0); ok("pinte resservie propre", not b._poisoned)
	# étrangler
	for x in [["dans le dos, pendant un silence",Vector2.RIGHT,true],["de face",Vector2.LEFT,false]]:
		await fresh(); cm._song_playing=false; p.position=o; v=mk(o+Vector2(10,0),x[1]); w=mk(o+Vector2(0,60),Vector2.DOWN); await wait(3); Input.action_press("silent_kill"); await wait(30)
		if x[2]: ok("se voit pendant l'acte", p.is_incriminated() and not v.is_dead())
		await wait(90); Input.action_release("silent_kill"); await wait(3); ok("étrangler "+x[0], v.is_dead()==x[2] and st(w)=="Wander", st(w))
	await fresh(); p.position=o; v=mk(o+Vector2(10,0),Vector2.RIGHT); await wait(3); Input.action_press("silent_kill"); await wait(20); Input.action_release("silent_kill"); await wait(3); ok("lâchée trop tôt : elle témoigne", st(v)=="Panic" and v.killer_identified and not p.is_incriminated(), st(v))
	# canette
	await fresh(); cm._song_playing=false; p.position=o; p._facing=Vector2.RIGHT; w=mk(o+Vector2(120,40),Vector2.DOWN); await wait(2); await tap("throw"); await wait(40); ok("canette : attire", st(w)=="Investigate" and w.investigate_position.distance_to(o+Vector2(90,0))<2 and p.get_cans_left()==p.can_count-1, w.investigate_position)
	# tenue
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(60,310); v=mk(p.position+Vector2(8,0),Vector2.DOWN); await wait(1); v.die(); d.report_killer(Vector2(320,300)); d._killer_position=Vector2(500,300); d._spawn_officer(0); await wait(2); ok("tenue proposée", p._outfit_hint.visible and d.is_killer_identified()); await tap("change_outfit"); ok("changer de tenue : trace perdue", not d.is_killer_identified() and d.get_next_arrival()<0 and p._sprite.sheet==p.outfit_sheet); ok("une seule fois", not p.can_change_outfit())
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=Vector2(60,310); v=mk(p.position+Vector2(8,0),Vector2.DOWN); await wait(1); v.die(); d._killer_position=p.position; d._spawn_officer(0); officers()[0].position=Vector2(160,310); officers()[0].facing=Vector2.LEFT; await wait(3); ok("impossible sous ses yeux", not p.can_change_outfit())
	# costume
	await fresh(); d=current_scene.get_node("PoliceDispatcher"); var m = ents.get_node("MascotCostume"); p.position=m.position+Vector2(0,8); await wait(2); await tap("carry"); ok("costume enfilé", p.is_costumed() and p._sprite.sheet==p.mascot_sheet and not m._sprite.visible)
	d._killer_position=p.position; d._spawn_officer(0); var k = officers()[0]; k.position=p.position+Vector2(40,20); k.facing=Vector2.LEFT; await wait(30); ok("méconnaissable", not get_tree().paused and not k.is_watching_player()); k.free()
	w=mk(p.position+Vector2(70,30),Vector2.DOWN); await wait(250); ok("on veut une photo", st(w)=="Photo" and w.position.distance_to(p.position)<=22, st(w)); await snap("costume")
	m._time_left=0.0; await wait(3); ok("costume rendu", not p.is_costumed() and calm(w), st(w))
	quit()
