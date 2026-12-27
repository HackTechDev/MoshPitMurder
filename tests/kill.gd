extends "test_base.gd"
var ents: Node2D
var p: Player
func st(n: Npc) -> String: return n._state_machine.current_state.name
func calm(n: Npc) -> bool: return st(n) in ["Wander","WatchShow","Drink"]
func ok(name: String, c: bool, extra = "") -> void: print("OK  " if c else "KO  ", name, " ", extra)
func wait(f: int) -> void:
	for i in f: await physics_frame
func clear() -> void:
	for n in ents.get_children(): if n is Npc: n.free()
	await wait(80) # laisse passer le délai de récupération
func mk(pos: Vector2, dir: Vector2) -> Npc:
	var n: Npc = load("res://scenes/npc/npc.tscn").instantiate()
	n.position = pos
	ents.add_child(n)
	n._activity_delay = -1.0
	n.facing = dir
	n.get_node("StateMachine/Wander")._pause_left = 9999.0
	return n
func press() -> void:
	Input.action_press("kill"); await physics_frame; await physics_frame; Input.action_release("kill")
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn")
	await wait(20)
	ents = current_scene.get_node("Entities"); p = ents.get_node("Player")
	var cm := root.get_node("ConcertManager"); cm._time_left = 1e9
	if current_scene.has_node("PoliceDispatcher"): current_scene.get_node("PoliceDispatcher").set_physics_process(false)
	var o := Vector2(320,264)
	# visibilité du meurtre
	var cases := [
		["témoin de face", o, Vector2(380,264), Vector2.LEFT, "Panic"],
		["témoin de dos", o, Vector2(380,264), Vector2.RIGHT, "Wander"],
		["témoin hors du cône (60°)", o, Vector2(380,264), Vector2.LEFT.rotated(deg_to_rad(60)), "Wander"],
		["témoin dans le cône (40°)", o, Vector2(380,264), Vector2.LEFT.rotated(deg_to_rad(40)), "Panic"],
		["témoin trop loin", o, Vector2(440,264), Vector2.LEFT, "Wander"],
		["mur entre les deux", Vector2(500,150), Vector2(550,150), Vector2.LEFT, "Wander"],
		["vue par la porte", Vector2(500,184), Vector2(550,184), Vector2.LEFT, "Panic"],
		["vue par-dessus le comptoir", Vector2(80,180), Vector2(36,180), Vector2.RIGHT, "Panic"],
	]
	for c in cases:
		await clear()
		p.position = c[1]
		var v := mk(c[1]+Vector2(8,0) if c[0]!="mur entre les deux" else c[1]+Vector2(-8,0), Vector2.DOWN)
		var w := mk(c[2], c[3])
		await wait(5); await press(); 
		var died := v.is_dead()
		# observe seulement la fenêtre du meurtre, avec la victime connue pour isoler ce cas
		w.known_bodies.append(v)
		await wait(24)
		ok(c[0], died and st(w)==c[4], "%s victime morte=%s" % [st(w), died])
	# répétition : aucun témoin ne doit manquer un meurtre
	var missed := 0
	for i in 30:
		await clear()
		p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); var w := mk(Vector2(380,264),Vector2.LEFT)
		await wait(3+i%12); await press(); await wait(26)
		if st(w)!="Panic": missed+=1
	ok("30 meurtres devant témoin", missed==0, "manqués=%d" % missed)
	# corps découvert
	await clear(); p.position=o
	var v := mk(o+Vector2(8,0),Vector2.DOWN)
	await wait(3); await press(); await wait(40); p.position=Vector2(100,320)
	var w := mk(Vector2(400,264),Vector2.LEFT)
	await wait(20); ok("corps vu -> enquête", st(w)=="Investigate", st(w))
	await wait(100); var d := w.position.distance_to(v.position); ok("s'approche du corps", d<=25.0, d)
	await wait(180); ok("fin d'enquête, corps connu", st(w)=="CallPolice" and v in w.known_bodies, st(w))
	w.change_state(^"Wander"); w._activity_delay=-1.0; w.stop(); w.get_node("StateMachine/Wander")._pause_left=9999.0; w.face_towards(v.position)
	await wait(60); ok("pas de seconde enquête", st(w)=="Wander", st(w))
	# corps vu de dos : rien
	var w2 := mk(Vector2(400,300),Vector2.RIGHT); await wait(30); ok("corps derrière -> rien", st(w2)=="Wander", st(w2))
	# délai de récupération + le plus proche d'abord
	await clear(); p.position=o
	var a := mk(o+Vector2(4,0),Vector2.UP); var b := mk(o+Vector2(-12,0),Vector2.LEFT)
	await wait(3); await press(); ok("le plus proche meurt", a.is_dead() and not b.is_dead())
	await wait(20); await press(); ok("récupération respectée", not b.is_dead())
	await wait(45); await press(); ok("second meurtre après 1 s", b.is_dead())
	# hors de portée
	await clear(); p.position=o; var f := mk(o+Vector2(30,0),Vector2.UP)
	await wait(3); await press(); ok("hors de portée", not f.is_dead())
	# panique : fuite, durée, témoin éliminé
	await clear(); p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w = mk(Vector2(360,264),Vector2.LEFT)
	await wait(3); await press(); await wait(120)
	ok("fuit", w.position.distance_to(o)>80.0, w.position.distance_to(o))
	await wait(300); ok("panique puis appel", st(w)=="CallPolice", st(w))
	await clear(); p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w = mk(Vector2(360,264),Vector2.LEFT)
	await wait(3); await press(); await wait(65); p.position=w.position; await wait(3); await press()
	ok("témoin en panique éliminé", w.is_dead(), st(w))
	var fin := w.position; await wait(60); ok("un corps ne bouge plus", w.position==fin)
	# audition
	for c in [["morceau, 60 px",true,60,"Wander"],["silence, 60 px",false,60,"Investigate"],["silence, 118 px",false,118,"Investigate"],["silence, 125 px",false,125,"Wander"]]:
		await clear(); cm._song_playing=c[1]; p.position=o
		mk(o+Vector2(8,0),Vector2.DOWN); w=mk(o+Vector2(c[2],0),Vector2.RIGHT)
		await wait(3); await press(); await wait(10); ok("audition "+c[0], st(w)==c[3], st(w))
	# entendre ne suffit pas à identifier
	var ident := 0
	for i in 20:
		await clear(); p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w=mk(o+Vector2(60,0),Vector2.RIGHT)
		await wait(3); await press()
		for k in 90:
			await physics_frame
			if st(w)=="Panic": ident+=1; break
	ok("entendre n'identifie pas", ident==0, "paniques=%d/20" % ident)
	ok("bruit -> trouve le corps", is_instance_valid(w.inspected_body), st(w))
	# dormeur
	await clear(); p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w=mk(o+Vector2(60,0),Vector2.LEFT); w.change_state(^"Sleep")
	cm._song_playing=true; await wait(3); await press(); await wait(26); ok("dormeur ne voit rien", st(w)=="Sleep", st(w))
	await wait(60); w.facing=Vector2.RIGHT; cm._song_playing=false; mk(p.position+Vector2(8,0),Vector2.DOWN); await wait(3); await press(); await wait(3)
	ok("bruit réveille le dormeur", st(w)=="Investigate", st(w))
	quit()
