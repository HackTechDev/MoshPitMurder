extends "hazards.gd"
# Piscine de l'hôtel : baignade, acide, poussée.
func _initialize() -> void:
	cm = root.get_node("ConcertManager")
	await open("hotel"); var pool = ents.get_node("Pool"); var b = ents.get_node("AcidBarrel"); var a = pool.get_node("Attraction"); var rs = root.get_node("GameSession").run; var t := 0
	# de la curiosité à la baignade
	p.position=Vector2(60,320); var v := mk(a.global_position+a.spots[1]+Vector2(-10,0),Vector2.RIGHT); v.stats=v.stats.duplicate(); v.stats.attraction_chance=1.0; v.stats.swim_chance=1.0; v.stats.min_visit=0.5; v.stats.max_visit=0.5; v.get_node("StateMachine/Wander")._pause_left=0.0; v.died.connect(rs.add_kill.bind(v))
	while st(v)!="Swim" and t<900: await wait(1); t+=1
	var edge := v.position; await wait(2); ok("rien sur la margelle", not v._water.visible); await wait(150); ok("il se baigne", st(v)=="Swim" and v._water.visible and not v.is_reachable() and not v.is_vision_enabled() and pool._swimmers==[v], [t,st(v)]); ok("dans l'eau", absf(v.position.x-pool.position.x)<=50 and absf(v.position.y-pool.position.y-36)<=18, v.position-pool.position); await snap("pool_swim")
	v.hear_murder(p.position); ok("n'entend rien", st(v)=="Swim"); v.get_node("StateMachine/Swim")._time_left=0.0; t=0
	while st(v)=="Swim" and t<300: await wait(1); t+=1
	ok("ressort où il est entré", v.position.distance_to(edge)<1 and v.is_reachable() and v.is_vision_enabled() and not v._water.visible and pool._swimmers.is_empty(), v.position-edge)
	# eau propre : pousser ne sert à rien
	var h: Vector2 = pool.get_node("Hazard").global_position; var s := blind(h+Vector2(-74,0),Vector2.RIGHT); p.position=h+Vector2(-84,0); await wait(3); ok("eau propre : pas de poussée", not p.can_push()); s.free()
	# acide
	v.change_state(^"Swim"); await wait(100); p.position=b.position+Vector2(0,8); var w := mk(b.position+Vector2(0,60),Vector2.UP); await wait(3); ok("bidon à portée", p.find_interactable()==b); await tap("carry"); ok("verser se voit", p.is_incriminated() and pool.is_acid() and not v.is_dead()); await wait(20); ok("eau acide devant le baigneur aussi", v._water.visible and v._water.frame==1); ok("un témoin", st(w)=="Panic", st(w)); w.free(); await wait(90)
	ok("dissous, mais compté", not is_instance_valid(v) and rs.innocents_killed==1 and pool._bones.size()==1 and get_tree().get_nodes_in_group("bodies").is_empty()); await snap("pool_acid"); ok("bidon vide", not b.is_ready() and b._sprite.frame==1)
	# pousser dans l'acide, depuis un long côté : pas jusqu'au centre
	v=blind(h+Vector2(40,-46),Vector2.DOWN); p.position=h+Vector2(40,-56); await wait(3); ok("acide : on peut pousser", p.can_push()); await tap("carry"); await wait(40); ok("dissous au bord", not is_instance_valid(v) and pool._bones.size()==2 and pool._bones[1].global_position.distance_to(h+Vector2(40,-18))<2)
	# personne ne plonge dans l'acide, puis l'eau redevient propre
	v=mk(a.global_position+a.spots[1],Vector2.RIGHT); v.stats=v.stats.duplicate(); v.stats.swim_chance=1.0; var ws = v.get_node("StateMachine/Wander"); ws._attraction=a; ok("personne n'y plonge", not ws._wants_to_swim()); await wait(1200); ok("diluée", not pool.is_acid() and pool._bones.is_empty() and pool._sprite.frame<2 and not pool.get_node("Hazard").active)
	quit()
