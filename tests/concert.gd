extends "cop.gd"
# Déroulement du concert : pogo, solo, ballade, nombre de morceaux, rappel, console.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var cm := root.get_node("ConcertManager"); var h = current_scene.get_node("Hud"); var S: ConcertSettings = cm.SETTINGS
	cm._song.energy=0.7; cm._time_left=cm.get_phase_duration()*(1.0-S.pogo_start)-1.0; await wait(3)
	ok("pogo au milieu du morceau", cm.is_pogo() and h._concert_label.text.begins_with("Pogo"), h._concert_label.text)
	cm._song.energy=0.5; ok("pas de pogo sur un morceau calme", not cm.is_pogo()); cm._song.energy=0.1; ok("ballade : on entend de près", cm.get_hearing_radius()==S.ballad_hearing_radius)
	# meurtre dans la mêlée, puis hors de la fosse
	for c in [["dans la fosse : inaperçu",Vector2(320,140),"non"],["hors de la fosse : vu",Vector2(320,300),"oui"]]:
		await fresh(); cm._song.energy=0.7; cm._time_left=cm.get_phase_duration()*(1.0-S.pogo_start)-1.0
		p.position=c[1]; mk(c[1]+Vector2(6,0),Vector2.DOWN); var w := mk(c[1]+Vector2(50,0),Vector2.LEFT); await wait(3); await press(); await wait(20)
		ok("pogo, meurtre "+c[0], (st(w)=="Panic")==(c[2]=="oui"), st(w))
	await fresh(); cm._song.energy=0.7; cm._time_left=cm.get_phase_duration()*(1.0-S.pogo_start)-1.0; p.position=Vector2(320,140); var far := 0.0
	# Les bousculades peuvent le ramener au point de départ : on retient le plus grand écart.
	for i in 120: await wait(1); far=maxf(far,p.position.distance_to(Vector2(320,140)))
	ok("bousculé", far>5.0, far)
	# fin annoncée, titre
	h=current_scene.get_node("Hud"); cm._time_left=cm.get_phase_duration()-1.0; await wait(3); ok("titre annoncé", h._announcement.text!="", h._announcement.text)
	cm._time_left=4.0; await wait(2); ok("fin annoncée", cm.is_song_ending() and h._announcement.text=="")
	ok("groupe et titre jusqu'à la fin", h._song.visible and h._song_label.text==cm.get_song().get_full_title() and cm.get_song().band in h._song_label.text, h._song_label.text)
	var vrai: SongInfo = cm._song; cm._song=SongInfo.new(); cm._song.band="W".repeat(40); cm._song.title="W".repeat(40); await wait(2); ok("titre trop long : la sortie reste visible", h._song.get_rect().end.x<=288.0, h._song.get_rect()); cm._song=vrai
	cm._song_playing=false; await wait(2); ok("rien pendant un silence", not h._song.visible); cm._song_playing=true
	# solo
	cm._time_left=0.0; await wait(2); cm._solo_planned=true; cm._time_left=S.silence_duration*(1.0-S.solo_start)-1.0; await wait(3); ok("solo : bruit couvert", cm.is_solo() and cm.get_hearing_radius()==0.0)
	cm._time_left=1.0; await wait(3); ok("solo fini", not cm.is_solo() and cm.get_hearing_radius()==S.silence_hearing_radius)
	# console : coupe, réparation, relance
	await fresh(); var desk = ents.get_node("SoundDesk"); p.position=desk.position+Vector2(0,6); var t := mk(desk.position+Vector2(60,30),Vector2.DOWN); await wait(3); ok("console à portée", p.find_interactable()==desk)
	Input.action_press("carry"); await wait(2); Input.action_release("carry"); ok("musique coupée, technicien appelé", not cm.is_song_playing() and st(t)=="Repair", st(t)); ok("pas deux fois de suite", p.find_interactable()==null)
	cm._time_left=1e9; var k := 0
	while not cm.is_song_playing() and k<900: await wait(1); k+=1
	ok("réparée, la musique reprend", cm.is_song_playing(), k/60.0)
	cm._end_song(); cm._time_left=1e9; desk._cooldown_left=0.0; await wait(2); Input.action_press("carry"); await wait(2); Input.action_release("carry"); ok("relance pendant un silence", cm.is_song_playing(), [p.position, desk._cooldown_left, p.find_interactable(), cm._song_number, p._find_body_in_reach()])
	# dernier morceau, rappel, puis départ
	get_tree().reload_current_scene(); await load_level(); var l = current_scene
	cm._song_number=S.song_count; cm._end_song(); await wait(2); ok("dernier silence", cm.is_last_silence()); ok("trop de cibles : pas de rappel", not l.can_ask_encore())
	l._targets_killed=l.target_count-1; p.position=Vector2(320,180); Input.action_press("headbang"); await wait(int(S.encore_headbang_duration*60)+10); Input.action_release("headbang")
	ok("rappel obtenu", cm.is_song_playing() and cm.get_song_count()==S.song_count+1); cm._end_song(); await wait(2); ok("un seul rappel", not l.can_ask_encore() and cm.is_last_silence())
	cm._time_left=0.0; await wait(260); ok("le public s'en va", cm.is_over() and get_tree().get_nodes_in_group("npcs").any(func(n): return st(n)=="Leave")); k=0
	while not get_tree().paused and k<1500: await wait(1); k+=1
	ok("cible partie : perdu", get_tree().paused and l.get_node("Hud")._result_label.text=="Trop tard !", k/60.0)
	quit()
