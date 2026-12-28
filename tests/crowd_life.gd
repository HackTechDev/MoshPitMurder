extends "carry.gd"
# Vie de la foule : personnalités, amis, soupçon, panique contagieuse, file d'attente, wall of death.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var ns := get_tree().get_nodes_in_group("npcs"); var cm = root.get_node("ConcertManager"); var t := 0
	ok("personnalités", [1,2,3].map(func(r): return ns.filter(func(n): return n.role==r).size())==[2,1,1]); ok("aucune cible particulière", ns.all(func(n): return n.role==0 or not n._target_marker.visible)); ok("6 paires d'amis", ns.filter(func(n): return n.friend!=null and n.friend.friend==n).size()==12)
	var L: NpcLines = ns[0].stats.lines; var f: Font = ns[0]._line_label.get_theme_font("font"); var manque := ""; var large := 0.0
	for k in L.lines:
		for x in L.lines[k]:
			large=maxf(large,f.get_string_size(x,0,-1,11).x)
			for c in x: if not f.has_char(c.unicode_at(0)): manque+=c
	ok("répliques affichables", manque=="" and large<=180, [manque,large])
	var o := Vector2(320,264); var d; var w: Npc
	for c in [["ivrogne",1],["influenceur",3]]:
		await fresh(); d=current_scene.get_node("PoliceDispatcher"); p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w=mk(o+Vector2(60,0),Vector2.LEFT); w.set_role(c[1]); await wait(3); await press(); await wait(20)
		if c[1]==3: ok("influenceur : témoigne tout de suite", st(w)=="CallPolice", st(w)); await wait(130); ok("tueur identifié plus vite", d.is_killer_identified())
		else: await wait(660); ok("ivrogne : personne ne le croit", not d.is_killer_identified() and calm(w), st(w))
	await fresh(); p.position=o; mk(o+Vector2(8,0),Vector2.DOWN); w=mk(o+Vector2(90,0),Vector2.LEFT); w.set_role(2); await wait(3); await press(); await wait(20); ok("videur : poursuit", st(w)=="Tackle", st(w)); t=0
	while not get_tree().paused and t<400: await wait(1); t+=1
	ok("videur : attrape", get_tree().paused, t/60.0)
	# amis
	await fresh(); p.position=Vector2(60,320); var a := mk(o,Vector2.DOWN); var b := mk(Vector2(500,300),Vector2.RIGHT); a.befriend(b); b.stats=b.stats.duplicate(); b.stats.friend_worry_delay=0.5; a.die(); a.free(); await wait(40)
	ok("cherche son ami", st(b)=="Investigate" and b.investigate_position==o, st(b)); b.free()
	# soupçon : rester près d'un corps
	var v := mk(o,Vector2.DOWN); await wait(1); v.die(); p.position=o+Vector2(10,0); w=mk(o+Vector2(60,0),Vector2.LEFT); w.known_bodies.append(v); await wait(130); ok("soupçonne", w.suspicion>=w.stats.suspicion_warning and st(w)=="Wander" and w._status_icon.visible, w.suspicion)
	Input.action_press("headbang"); await wait(60); var s1 := w.suspicion; await wait(60); ok("headbang : le soupçon baisse", w.suspicion<s1); Input.action_release("headbang"); await wait(300); ok("démasqué", st(w)=="Panic", st(w)); w.free()
	# panique contagieuse, seulement pendant un silence
	for silence in [true,false]:
		await fresh(); cm._song_playing=not silence; p.position=o; w=mk(o+Vector2(60,0),Vector2.LEFT); a=mk(o+Vector2(60,40),Vector2.RIGHT); a.set_vision_enabled(false); await wait(2); w.threat_position=o; w.change_state(^"Panic"); await wait(2)
		ok("panique contagieuse" if silence else "pas pendant un morceau", (st(a)=="Panic")==silence and not a.killer_identified, st(a))
		if silence: await wait(380); ok("puis se calme, sans appeler", st(w)=="CallPolice" and st(a)!="CallPolice", st(a))
	# file d'attente
	await fresh(); p.position=Vector2(60,320); var c1 = ents.get_node("HidingSpots/Cabin2"); var q: Array[Npc] = []
	for i in 3: q.append(mk(Vector2(560-i*12,184),Vector2.RIGHT)); q[i].stats=q[i].stats.duplicate(); q[i].stats.queue_patience=60.0; q[i].toilet=c1; q[i].change_state(^"UseToilet")
	await wait(170); ok("un dedans, deux dans la file", c1.user!=null and c1.queue.size()==2, c1.queue.size()); if DisplayServer.get_name()!="headless": await process_frame; root.get_texture().get_image().save_png(output_path("queue.png"))
	var passes := {}; t=0
	while t<900 and passes.size()<3: await wait(1); t+=1; if c1.user!=null: passes[c1.user]=1
	ok("chacun son tour", passes.size()==3, t/60.0); q[0].die(); await wait(2); ok("cabine rendue si le PNJ meurt", c1.user!=q[0] and q[0] not in c1.queue)
	# wall of death
	await fresh(); cm._song.energy=0.9; cm._wall_planned=true; var S = cm.SETTINGS; cm._time_left=cm.get_phase_duration()*(1.0-S.pogo_start)+S.wall_duration-0.1; var g: Array[Npc] = []
	for i in 10: var n := mk(Vector2(250+i*15,110+(i%4)*18),Vector2.UP); n.change_state(^"WatchShow"); g.append(n)
	await wait(5); ok("wall of death annoncé", cm.is_wall_of_death()); await wait(270); var mid := g.filter(func(n): return absf(n.position.x-320)<50).size(); ok("la fosse s'ouvre", mid<=1, mid); var gauche := g.filter(func(n): return n.position.x<320)
	await wait(180); ok("puis se referme", cm.is_pogo() and gauche.any(func(n): return n.position.x>320), g.map(func(n): return int(n.position.x)))
	quit()
