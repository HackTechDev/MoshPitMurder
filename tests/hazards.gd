extends "carry.gd"
# Pousser quelqu'un, et les dangers propres à chaque lieu.
var cm
func snap(n: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame; await process_frame; root.get_texture().get_image().save_png(output_path(n+".png"))
func open(level: String) -> void:
	change_scene_to_file("res://scenes/level/%s.tscn" % level); await load_level(); await fresh()
func blind(pos: Vector2, dir: Vector2) -> Npc:
	var n := mk(pos,dir); n.set_vision_enabled(false); return n
func _initialize() -> void:
	cm = root.get_node("ConcertManager")
	await campfire()
	await puddle()
	quit()
func campfire() -> void:
	await open("camping"); var fire = ents.get_node("Campfire"); var o: Vector2 = fire.position
	# le joueur est à gauche, la victime regarde le feu
	p.position=o+Vector2(-32,-3); var v := blind(o+Vector2(-22,-5),Vector2.RIGHT); await wait(3)
	ok("feu : on peut pousser, touche affichée", p.can_push() and p._key_hint.visible)
	v.facing=Vector2.LEFT; await wait(2); ok("pas de face", not p.can_push())
	v.facing=Vector2.RIGHT; p.position=o+Vector2(-12,14); await wait(2); ok("pas dans une autre direction", not p.can_push())
	p.position=o+Vector2(-72,60); v.position=o+Vector2(-62,60); await wait(2); ok("pas loin du feu", not p.can_push())
	p.position=o+Vector2(-32,-3); v.position=o+Vector2(-22,-5); await wait(2)
	var w := mk(o+Vector2(20,40),Vector2(-1,-1).normalized()); var before: int = get_tree().get_nodes_in_group("bodies").size()
	await tap("carry"); ok("poussé, pas encore mort", not v.is_dead() and not v.is_physics_processing()); await wait(30); await snap("push_fire")
	ok("brûlé, le corps reste devant", v.is_dead() and v.position.distance_to(o+Vector2(0,8))<2 and v.modulate!=Color.WHITE and get_tree().get_nodes_in_group("bodies").size()==before+1, v.position-o)
	ok("un témoin a tout vu", st(w)=="Panic" and w.killer_identified, st(w)); w.free()
	p.position=v.position+Vector2(4,8); await wait(80); ok("corps à ramasser", p._find_body_in_reach()==v); await tap("carry"); ok("corps porté", p.is_carrying() and not p.can_push())
	# pendant un silence, la chute s'entend
	await fresh(); cm._song_playing=false; o=ents.get_node("Campfire").position; p.position=o+Vector2(-32,-3); v=blind(o+Vector2(-22,-5),Vector2.RIGHT); w=mk(o+Vector2(0,60),Vector2.DOWN); await wait(3); await tap("carry"); await wait(3); ok("silence : on l'entend", st(w)=="Investigate", st(w))
	# les flâneurs viennent se réchauffer, dos tourné
	await fresh(); o=ents.get_node("Campfire").position; p.position=Vector2(40,330); var a = ents.get_node("Campfire/Attraction"); var visitors := []
	for i in 6: visitors.append(blind(o+Vector2(-60+20*i,60),Vector2.UP)); visitors[i].stats=visitors[i].stats.duplicate(); visitors[i].stats.attraction_chance=1.0
	for n in visitors: n.get_node("StateMachine/Wander")._pause_left=0.0
	await wait(240); var near := visitors.filter(func(n): return n.position.distance_to(a.global_position)<28 and n.facing.dot(n.position.direction_to(a.global_position))>0.9)
	ok("quatre places autour du feu", near.size()>=3 and a._visitors.size()<=4, [near.size(),a._visitors.size()]); await snap("campfire")
	for n in visitors: n.change_state(^"Drink")
	ok("places rendues", a._visitors.is_empty(), a._visitors)
func puddle() -> void:
	await open("level"); var c = ents.get_node("CableTrap"); var o: Vector2 = c.get_puddle_center()
	p.position=o+Vector2(-44,0); var v := blind(o+Vector2(-34,0),Vector2.RIGHT); await wait(3); ok("flaque sans courant : rien", not p.can_push())
	c.use(p); await wait(100); ok("sous tension : on peut pousser", p.can_push()); await tap("carry"); await wait(30); ok("électrocuté", v.is_dead() and not get_tree().paused)
