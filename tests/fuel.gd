extends "hazards.gd"
# Bidon d'essence : verser, allumer, propagation, panique et explosion.
func spots() -> Array: return get_tree().get_nodes_in_group("fuel_spots")
func _initialize() -> void:
	cm = root.get_node("ConcertManager")
	await open("level"); var g = ents.get_node("Generator"); p.position=g.position+Vector2(12,10); await wait(3); ok("bidon à portée", p.find_interactable()==g and g._sprite.frame==0); await tap("carry"); ok("bidon en main", p.has_fuel() and not g.is_ready() and g._sprite.frame==1)
	p.position=Vector2(400,280); await wait(3); ok("touche : verser", p._key_hint.visible and spots().is_empty()); await tap("carry"); ok("verse", p.is_pouring() and spots().size()==1)
	var w := mk(p.position+Vector2(60,-60),Vector2.DOWN); ok("verser paraît louche", p.get_suspicion_rate(w)>0.0); w.free()
	Input.action_press("move_left"); await wait(80); Input.action_release("move_left"); await tap("carry"); var n := spots().size(); ok("traînée derrière lui, bidon jeté", n>=13 and n<=16 and not p.has_fuel(), n); await snap("fuel_trail")
	# victimes sur la traînée, voisin à côté
	var a := blind(Vector2(395,281),Vector2.LEFT); var b := blind(Vector2(340,281),Vector2.LEFT); w=blind(Vector2(360,303),Vector2.DOWN); var far := blind(Vector2(200,330),Vector2.DOWN)
	await wait(3); ok("peut allumer", p.find_fuel()!=null and p._key_hint.visible); await tap("carry"); ok("le geste se voit", p.is_incriminated() and not spots().any(func(s): return s.is_burning()))
	Input.action_press("move_up"); await wait(50); Input.action_release("move_up"); var t := 0
	while st(w)=="Wander" and t<200: await wait(1); t+=1
	ok("le voisin fuit sans savoir", st(w)=="Panic" and not w.killer_identified, st(w)); await snap("fuel_fire"); await wait(110)
	ok("le feu suit la traînée", a.is_dead() and b.is_dead() and spots().all(func(s): return not s.is_wet()));  ok("au loin, rien", calm(far), st(far)); ok("le joueur s'en sort", not get_tree().paused); await wait(300); ok("le feu s'éteint", not spots().any(func(s): return s.is_burning() or s._flame.visible))
	# explosion
	await fresh(); g=ents.get_node("Generator"); p.position=g.position+Vector2(12,10); a=blind(g.position+Vector2(-40,8),Vector2.LEFT); b=blind(g.position+Vector2(-120,8),Vector2.LEFT); await wait(2); g.use(p); await tap("carry"); ok("une flaque au pied du groupe", spots().size()==1); await tap("carry"); w=mk(g.position+Vector2(-110,-20),Vector2.UP); w.set_vision_enabled(false); await tap("carry"); p.position=Vector2(320,200); await wait(70); await snap("fuel_blast")
	ok("explosion", a.is_dead() and not b.is_dead() and g._sprite.frame==2 and not g.is_ready()); ok("entendue pendant un morceau", st(w)=="Investigate", st(w)); ok("joueur loin : sauf", not get_tree().paused)
	# le joueur dans les flammes
	await fresh(); p.position=Vector2(320,264); p.take_fuel(); await tap("carry"); await tap("carry"); await tap("carry"); await wait(80); ok("grillé", get_tree().paused and current_scene.get_node("Hud")._result_label.text=="Grillé !")
	# bidon vidé
	await fresh(); p.position=Vector2(200,300); p.take_fuel(); await tap("carry"); Input.action_press("move_right"); await wait(260); Input.action_release("move_right"); ok("bidon vide", spots().size()==p.fuel_amount and not p.has_fuel(), spots().size())
	quit()
