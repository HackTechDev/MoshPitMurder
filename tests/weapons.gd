extends "hazards.gd"
# Noyade, armes à usage unique, reflet sur les objets utilisables.
func _initialize() -> void:
	cm = root.get_node("ConcertManager")
	await drowning()
	await swings()
	quit()
func drowning() -> void:
	await open("level"); var c: HidingSpot = ents.get_node("HidingSpots/Cabin2"); var rs = root.get_node("GameSession").run; cm._song_playing=false; await wait(2)
	ok("reflet sur les objets", get_tree().get_nodes_in_group("interactables").all(func(i): return i._glint.visible==i.is_ready() and i._sprite.get_rect().has_point(i._glint.position-i._sprite.position)))
	var v := mk(c.get_front_position(),Vector2.RIGHT); v.died.connect(rs.add_kill.bind(v)); v.toilet=c; v.change_state(^"UseToilet"); p.position=c.get_front_position()+Vector2(0,8); ok("cabine vide : rien", p.find_occupied_toilet()==null); var t := 0
	while c.user==null and t<120: await wait(1); t+=1
	await wait(2); ok("cabine occupée : touche affichée", p.find_occupied_toilet()==c and p._key_hint.visible); await snap("drown")
	var far := mk(c.get_front_position()+Vector2(-60,40),Vector2.LEFT); await tap("carry"); ok("entrer se voit", p.is_incriminated() and not p._sprite.visible); await wait(40); ok("dedans, plus rien à voir", not p.is_incriminated())
	var a := p.position; Input.action_press("move_left"); await wait(20); Input.action_release("move_left"); ok("bloqué pendant l'acte", p.position.distance_to(a)<1 and not v.is_dead()); await wait(100)
	ok("noyé et déjà caché", not is_instance_valid(v) and c.has_body() and c.user==null and p._sprite.visible and rs.bodies_hidden==1 and rs.innocents_killed==1); ok("personne n'a entendu", calm(far), st(far)); far.free()
	var w := mk(c.get_front_position(),Vector2.RIGHT); p.position=Vector2(60,320); w.toilet=c; w.change_state(^"UseToilet"); await wait(60); ok("le suivant découvre le corps", st(w)=="CallPolice", st(w)); w.free()
	# quelqu'un fait la queue : il voit entrer le tueur
	await fresh(); c=ents.get_node("HidingSpots/Cabin2"); v=mk(c.get_front_position(),Vector2.RIGHT); v.toilet=c; v.change_state(^"UseToilet"); t=0
	while c.user==null and t<120: await wait(1); t+=1
	w=mk(c.get_front_position()+Vector2(-40,0),Vector2.RIGHT); p.position=c.get_front_position()+Vector2(0,8); await wait(3); await tap("carry"); await wait(20); ok("la file a tout vu", st(w)=="Panic", st(w))
func swings() -> void:
	await open("level"); var o := Vector2(320,264); var a = ents.get_node("WeaponA"); p.position=a.position+Vector2(0,6); await wait(3); ok("arme à portée", p.find_interactable()==a); await tap("carry")
	ok("ramassée, une seule à la fois", p.has_weapon() and not a._sprite.visible and not ents.get_node("WeaponB").is_ready() and p._weapon_sprite.visible); await snap("weapon_mic")
	# pied de micro : lent, mais longue portée
	p.position=o; var x := p.position.x; Input.action_press("move_right"); await wait(60); Input.action_release("move_right"); ok("pied de micro : ralentit", absf(p.position.x-x-58.5)<4, p.position.x-x)
	p.position=o; p._facing=Vector2.RIGHT; var v := blind(o+Vector2(28,0),Vector2.LEFT); var w := blind(o+Vector2(-20,0),Vector2.LEFT); await wait(3); await press(); ok("touche de loin, devant seulement", v.is_dead() and not w.is_dead() and not p.has_weapon()); v.free(); w.free()
	# guitare : trois victimes, mais s'entend pendant un morceau
	for n in ["guitar","bottle"]:
		await fresh(); cm._song_playing=n=="guitar"; p.position=o; p._facing=Vector2.RIGHT; p.take_weapon(load("res://resources/weapon_%s.tres" % n)); var vs := []
		for q in [Vector2(14,-10),Vector2(16,0),Vector2(14,10),Vector2(12,18)]: vs.append(blind(o+q,Vector2.LEFT))
		w=mk(o+Vector2(-45,0),Vector2.LEFT); await wait(3); if n=="guitar": await snap("weapon_guitar")
		await press(); await wait(2); var dead := vs.filter(func(e): return e.is_dead()).size()
		if n=="guitar": ok("guitare : trois d'un coup", dead==3, dead); ok("guitare : entendue pendant un morceau", st(w)=="Investigate", st(w)); ok("propre", not p.is_stained())
		else:
			ok("bouteille : une seule, sans bruit", dead==1 and st(w)=="Wander", [dead,st(w)]); ok("bouteille : tache", p.is_stained() and p.get_suspicion_rate(w)>0.0)
			w.free(); Input.action_press("move_left"); await wait(90); Input.action_release("move_left"); ok("goutte en marchant", get_tree().get_nodes_in_group("blood_drops").size()>=3); await snap("weapon_bottle"); await wait(800); ok("puis sèche", not p.is_stained())
	# rien à frapper : l'arme reste en main
	await fresh(); p.position=o; p.take_weapon(load("res://resources/weapon_bottle.tres")); await wait(3); await press(); ok("dans le vide : gardée", p.has_weapon())
