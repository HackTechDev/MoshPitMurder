extends "sprites.gd"
func on(e: String) -> bool:
	var s = am.BANK.effects[StringName(e)]
	return am._voices.any(func(v): return v.stream==s and v.playing)
var am
func _initialize() -> void:
	am = root.get_node("AudioManager"); var cm := root.get_node("ConcertManager")
	am._use_bank_songs() # indépendant du dossier bands/
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	ok("banque complète", am.BANK.effects.size()>=24 and am.BANK.effects.values().all(func(s): return s!=null and s.get_length()>0.1))
	var clips := []; for b in am.BANK.bands: clips.append_array(b.clips)
	ok("quatre groupes, deux extraits au moins", am.BANK.bands.size()==4 and am.BANK.bands.all(func(b): return b.clips.size()>=2 and b.band!="" and b.title!="" and b.style!="") and clips.size()==10)
	ok("boucles", clips.all(func(s): return s.loop and s.get_length()>=39.9) and am.BANK.crowd.loop_mode==1 and am.BANK.effects[&"stab"].loop_mode==0)
	ok("bus", AudioServer.get_bus_index("Music")>0 and AudioServer.get_bus_index("SFX")>0)
	ok("musique au départ, pas de foule", am._music.playing and not am._crowd.playing)
	var titres := {}
	for i in 4:
		titres[am._music.stream]=1; cm._time_left=0.0; await wait(3)
		if i==0:
			ok("silence : musique coupée, foule", not am._music.playing and am._crowd.playing); ok("accord final", on("song_end")); await wait(150); ok("fondu de la foule", absf(am._crowd.volume_db+14)<0.1, am._crowd.volume_db)
		cm._time_left=0.0; await wait(3)
	ok("quatre extraits différents", titres.size()==4); ok("reprise", am._music.playing and not am._crowd.playing)
	var o := Vector2(320,240)
	await fresh(); cm._song_playing=true; p.position=o; mk(o+Vector2(-9,0),Vector2.LEFT); await wait(3); await press(); ok("morceau : couteau sans cri", on("stab") and not on("death"))
	await fresh(); cm._song_playing=false; p.position=o; mk(o+Vector2(-9,0),Vector2.LEFT); await wait(3); await press(); ok("silence : couteau et cri", on("stab") and on("death"))
	await wait(40); Input.action_press("carry"); await wait(2); ok("ramasse", on("pick_up")); Input.action_release("carry"); await wait(3)
	Input.action_press("carry"); await wait(2); ok("pose", on("drop")); Input.action_release("carry")
	var n := mk(Vector2(100,300),Vector2.DOWN); n.set_vision_enabled(false)
	n.change_state(^"Panic"); ok("cri de panique", on("scream_1") or on("scream_2") or on("scream_3"))
	n.change_state(^"CallPolice"); ok("téléphone", on("phone")); n.change_state(^"Sleep"); ok("ronflement", on("snore"))
	n.investigate_position=n.position; n.change_state(^"Investigate"); ok("hein ?", on("huh"))
	var d = current_scene.get_node("PoliceDispatcher"); d.report_killer(Vector2(60,320)); ok("sirène", on("siren")); d._spawn_officer(0); ok("sifflet", on("whistle"))
	for v in am._voices: v.stream=am.BANK.effects[&"siren"]; v.play()
	current_scene._end_game(false); await wait(2); ok("défaite malgré la pause", on("defeat") and get_tree().paused); ok("musique suspendue", am._music.stream_paused or not am._music.can_process())
	current_scene._restart(); await wait(20); ok("relance : son coupé puis musique", not on("defeat") and am._music.playing)
	quit()
