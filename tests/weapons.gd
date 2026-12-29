extends "hazards.gd"
# Noyade, armes à usage unique, reflet sur les objets utilisables.
func _initialize() -> void:
	cm = root.get_node("ConcertManager")
	await drowning()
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
