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
	await lift()
	await bus()
	await singer()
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
	var near := []; var t := 0
	while near.size()<3 and t<900:
		await wait(30); t+=30; near=visitors.filter(func(n): return n.position.distance_to(a.global_position)<28 and n.facing.dot(n.position.direction_to(a.global_position))>0.9)
	ok("quatre places autour du feu", near.size()>=3 and a._visitors.size()<=4, [near.size(),a._visitors.size()]); await snap("campfire")
	for n in visitors: n.change_state(^"Drink")
	ok("places rendues", a._visitors.is_empty(), a._visitors)
func puddle() -> void:
	await open("level"); var c = ents.get_node("CableTrap"); var o: Vector2 = c.get_puddle_center()
	p.position=o+Vector2(-44,0); var v := blind(o+Vector2(-34,0),Vector2.RIGHT); await wait(3); ok("flaque sans courant : rien", not p.can_push())
	c.use(p); await wait(100); ok("sous tension : on peut pousser", p.can_push()); await tap("carry"); await wait(30); ok("électrocuté", v.is_dead() and not get_tree().paused)
func lift() -> void:
	await open("backstage"); var l = ents.get_node("StageLift"); var o: Vector2 = l.get_node("Attraction").global_position; var rs = root.get_node("GameSession").run
	p.position=o+Vector2(-44,3); var v := blind(o+Vector2(-34,2),Vector2.RIGHT); v.died.connect(rs.add_kill.bind(v)); await wait(3); ok("monte-charge : on peut pousser", p.can_push()); await snap("lift_open")
	var before: int = rs.innocents_killed+rs.targets_killed; await tap("carry"); await wait(45); await snap("lift_up")
	ok("disparu, mais compté", not is_instance_valid(v) and rs.innocents_killed+rs.targets_killed==before+1 and get_tree().get_nodes_in_group("bodies").is_empty())
	ok("pas une cachette pour le score", rs.bodies_hidden==0 and p.get_incriminating_body()==null)
	v=blind(o+Vector2(-34,2),Vector2.RIGHT); p.position=o+Vector2(-44,3); await wait(60); ok("plateau remonté : rien", not p.can_push() and l._sprite.frame==1); await wait(1500); ok("puis rouvert", p.can_push() and l._sprite.frame==0)
	v.free(); for d in [[Vector2(44,3),Vector2(34,2)],[Vector2(0,-33),Vector2(0,-23)]]:
		p.position=o+d[0]; v=blind(o+d[1],-d[1].normalized()); await wait(3); ok("place %s" % d[1], p.can_push()); v.free()
func bus() -> void:
	await open("parking"); var b = ents.get_node("JackedBus"); var o: Vector2 = b.position; var a = b.get_node("Attraction")
	var v := blind(a.global_position+a.spots[1],Vector2.UP); var w := blind(o+Vector2(-10,50),Vector2.DOWN); p.position=o+Vector2(-10,30); await wait(3); ok("bus : pas utilisable de face", p.find_interactable()==null)
	p.position=o+Vector2(50,6); await wait(3); ok("cric à portée", p.find_interactable()==b); await snap("bus_jacked"); await tap("carry"); ok("pas tout de suite", not v.is_dead()); await wait(50); await snap("bus_fallen")
	ok("écrase le curieux, pas le voisin", v.is_dead() and not w.is_dead() and b._sprite.frame==1); ok("une seule fois", p.find_interactable()==null and not a.is_in_group("attractions"))
	p.position=v.position+Vector2(0,8); await wait(2); ok("corps à portée", p._find_body_in_reach()==v)
func singer() -> void:
	await open("level"); var s = ents.get_node("SingerTrap"); var b: BandMember = s.singer; var home := b.position; var t := 0
	p.position=s.position+Vector2(0,8); await wait(3); ok("touret à portée", p.find_interactable()==s); cm._song_playing=false; await wait(2); ok("pas pendant un silence", p.find_interactable()==null); cm._song_playing=true; await wait(2)
	var land: Vector2 = b.global_position+s.landing_offset; var v := blind(land+Vector2(14,6),Vector2.UP); var w := blind(land+Vector2(-30,10),Vector2.UP); await snap("singer_ready"); await tap("carry"); await wait(32); ok("pas tout de suite", b.is_diving() and not v.is_dead()); await wait(8); await snap("singer_dive"); await wait(25); await snap("singer_landed")
	ok("embroche le plus proche, pas l'autre", v.is_dead() and not w.is_dead() and b.global_position.distance_to(v.position)<1)
	while b.is_diving() and t<300: await wait(1); t+=1
	ok("il remonte et reprend", b.position.is_equal_approx(home) and b.hframes==6 and b.z_index==0, [t,b.position]); await wait(20); ok("il rechante", b.frame<4); ok("délai avant la suivante", p.find_interactable()==null and s._sprite.frame==1)
	# personne devant : il tombe dans la boue
	w.free(); s._cooldown_left=0.0; await wait(2); await tap("carry"); await wait(60); ok("sans victime", b.is_diving() and b.global_position.distance_to(land)<4, b.global_position)
	# relance pendant la chute
	await fresh(); ok("relance pendant la chute", not ents.get_node("SingerTrap").singer.is_diving())
	for n in ["camping","backstage","parking"]: ok("pas de touret : "+n, not "SingerTrap" in FileAccess.get_file_as_string("res://scenes/level/%s.tscn" % n) if not OS.has_feature("template") else true)
