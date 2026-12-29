extends "sprites.gd"
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var cm := root.get_node("ConcertManager"); var b = current_scene.get_node("Entities/Band").get_children()
	ok("4 musiciens", b.size()==4)
	var seen := {}
	for m in b: seen[m.name]={}
	for i in 150: await process_frame; for m in b: seen[m.name][m.frame]=1
	ok("tous jouent pendant le morceau", seen.values().all(func(s): return s.size()>=3 and s.keys().max()<=3), seen)
	await wait(900); await snap("art1")
	cm._time_left=0.0; await wait(3)
	for m in b: seen[m.name]={}
	for i in 400: await process_frame; for m in b: seen[m.name][m.frame]=1
	ok("pause pendant le silence", seen.values().all(func(s): return s.keys().min()>=4 and s.size()==2), seen)
	await snap("shot_silence")
	cm._time_left=0.0; await wait(3); ok("reprise", b.all(func(m): return m.frame<=3))
	ok("ni témoins ni victimes", b.all(func(m): return not m.is_in_group("npcs") and not m.is_in_group("murder_listeners")))
	ok("joueur immobile sans commande", p.position==Vector2(320,264), p.position)
	# le public passe devant la scène
	await fresh(); var n := mk(Vector2(288,88),Vector2.UP); await wait(3)
	ok("public devant le groupe", n.position.y > current_scene.get_node("Entities/Band").position.y)
	# un groupe par style : musiciens différents, changés dans la fumée
	var am = root.get_node("AudioManager"); var cmb = root.get_node("ConcertManager"); var bande: Array = current_scene.get_node("Entities/Band").get_children(); var vus := {}
	for c in [["Thrash metal",""],["Old school death metal","death"],["Black metal symphonique","black"],["Funeral DOOM","doom"],["",""]]:
		var s := SongInfo.new(); s.style=c[0]; s.title="t"; s.stream=am._songs[0].stream; am._songs=[s] as Array[SongInfo]; am._playlist.clear(); am._lineup.clear()
		cmb._song_playing=false; cmb._time_left=0.0; await wait(3); var avant: bool = bande[0]._smoke.visible; await wait(60)
		var noms: Array = bande.map(func(b): return b.texture.resource_path.get_file()); vus[noms]=1
		var debut: String = "band_%s_" % c[1] if c[1] else "band_"
		ok("musiciens : "+(c[0] if c[0] else "sans style"), noms==["drummer","guitarist","bassist","singer"].map(func(r): return debut+r+".png") and not bande[0]._smoke.visible, noms)
		if c[1]!="": ok("fumée : "+c[0], avant)
	ok("quatre groupes différents", vus.size()==4)
	# le style change pendant une chute : le nouveau chanteur attend d'être remonté
	var ch: BandMember = bande[3]; ch.dive(func(): return ch.global_position+Vector2(0,40), func(): pass); await wait(5); ch._look=ch.looks[2]; ch._apply_look(); await wait(35); ok("tombe avec son dessin", ch.texture==ch.looks[2].singer_dive); while ch.is_diving(): await wait(1)
	ok("remonte avec son dessin", ch.texture==ch.looks[2].singer and ch.hframes==6)
	quit()
