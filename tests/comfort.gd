extends "quit_dialog.gd"
# Impact, lumières, réglages, touches modifiables et manette.
func pad(i: int, down: bool) -> void:
	var e := InputEventJoypadButton.new(); e.button_index=i as JoyButton; e.pressed=down; e.pressure=1.0 if down else 0.0; Input.parse_input_event(e); await wait(2)
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await fresh()
	var us = root.get_node("UserSettings"); var cm = root.get_node("ConcertManager"); var im = current_scene.get_node("Impact"); var o := Vector2(320,264)
	# impact
	p.position=o; mk(o+Vector2(8,0),Vector2.DOWN).set_vision_enabled(false); await wait(3); Input.action_press("kill"); await physics_frame; await physics_frame; Input.action_release("kill")
	ok("arrêt sur image et gouttes", Engine.time_scale<0.1 and im._drops.size()==im.drop_count, [Engine.time_scale,im._drops.size()]); await wait(8); await snap("impact"); await wait(60); ok("tout redevient normal", Engine.time_scale==1.0 and im._drops.is_empty() and root.canvas_transform==Transform2D.IDENTITY, [Engine.time_scale,im._drops.size()])
	im.hit(o); await fresh(); im=current_scene.get_node("Impact"); ok("relance pendant l'arrêt", Engine.time_scale==1.0)
	us.set_shake(false); im.hit(o); await wait(1); ok("secousses coupées, gouttes gardées", Engine.time_scale==1.0 and im._shake_left<=0 and im._drops.size()>0); us.set_shake(true)
	# lumières
	var li = current_scene.get_node("Lighting"); var sl = current_scene.get_node("StageLights"); await wait(60); var clair: Color = li.color; ok("projecteurs pendant un morceau", sl.visible); cm._song_playing=false; await wait(90); ok("silence : plus terne, projecteurs éteints", li.color.v<clair.v-0.1 and not sl.visible, [clair,li.color])
	cm.set_physics_process(false); cm._solo_active=true; await wait(2); ok("solo : le batteur est éclairé", sl.visible); cm._solo_active=false; cm.set_physics_process(true); cm._song_playing=true
	us.set_dark_scenery(true); ok("décor sombre", current_scene.get_node("Ground").modulate.v<0.7 and p.modulate==Color.WHITE); await wait(60); await snap("dark"); us.set_dark_scenery(false); ok("décor normal", current_scene.get_node("Ground").modulate==Color.WHITE)
	# volumes, dans la fenêtre de pause
	var q = current_scene.get_node("QuitDialog"); var bus := AudioServer.get_bus_index("Music"); await esc(); await snap("pause")
	await click(q._music_button); ok("musique à 80 %", us.music_volume==80 and q._music_button.text=="Musique : 80 %" and absf(AudioServer.get_bus_volume_db(bus)-linear_to_db(0.8))<0.01, q._music_button.text)
	for i in 4: await click(q._music_button)
	ok("musique coupée", us.music_volume==0 and AudioServer.is_bus_mute(bus)); await click(q._music_button); ok("retour à 100 %", us.music_volume==100 and not AudioServer.is_bus_mute(bus)); await click(q._shake_button); ok("bouton secousses", not us.shake and q._shake_button.text=="Secousses : non"); await click(q._shake_button)
	# touches : G pour porter, puis échange
	await click(q._keys_button); var k = q._keys_panel; ok("fenêtre des touches", k.visible and not q._panel.visible); await click(k._buttons[&"carry"]); ok("attend une touche", k._waiting==&"carry"); await snap("keys"); await ui(KEY_G); ok("G pour porter", us.get_key(&"carry")==KEY_G and k._buttons[&"carry"].text=="Porter, utiliser : G", k._buttons[&"carry"].text)
	await click(k._buttons[&"throw"]); await ui(KEY_G); ok("touches échangées", us.get_key(&"throw")==KEY_G and us.get_key(&"carry")==KEY_C); await click(k._buttons[&"kill"]); await ui(KEY_P); ok("touche réservée refusée", us.get_key(&"kill")==KEY_SPACE and k._message.text!="", k._message.text)
	await click(k._buttons[&"kill"]); await esc(); ok("Échap annule le choix", k.visible and k._waiting==&"" and us.get_key(&"kill")==KEY_SPACE)
	var trop := []; var f: Font = k._message.get_theme_font("font")
	for c in k._grid.get_children()+q._panel.get_node("Settings").get_children()+[q._quit_button,q._continue_button,k._reset,k._back]:
		if c.get_minimum_size().x>c.size.x+0.1: trop.append(c.text)
		for x in c.text: if not f.has_char(x.unicode_at(0)): trop.append(c.text)
	ok("textes dans les boutons", trop.is_empty(), trop); await esc(); ok("Échap revient à la pause", q.visible and not k.visible and q._panel.visible); await esc(); ok("Échap reprend la partie", not q.visible and not get_tree().paused)
	# en jeu, avec la nouvelle touche
	p.position=o; var v := mk(o+Vector2(8,0),Vector2.DOWN); await wait(1); v.die(); await wait(2); await key(KEY_E); await wait(2); ok("l'ancienne touche ne sert plus", not p.is_carrying()); ok("touche dessinée à jour", p._key_hint.hframes==1 and p._key_hint.texture.region.position.x==30.0, p._key_hint.hframes); await key(KEY_C); await wait(2); ok("la nouvelle touche porte", p.is_carrying())
	p.position=Vector2(128,328); await wait(2); var s = ents.get_node("HidingSpots/DumpsterSouth"); ok("aide de la cachette à jour", s._hint.visible and s._hint.hframes==1); p.position=o; await wait(2); ok("puis la flèche", s._hint.hframes==2 and s._hint.frame==0)
	ok("aide-mémoire à jour", current_scene.get_node("Hud")._tools_label.text.begins_with("G canettes") and current_scene.get_node("IntroDialog")._keys_label.text.split("\n")[2]=="C")
	# enregistrement
	us.save_path=output_path("settings_test.cfg"); us.set_music_volume(40); us.reset_keys(); us.set_key(&"headbang",KEY_H); us.save_path=output_path("settings_test.cfg"); var chemin: String = us.save_path; us.save_path=""; us.set_music_volume(100); us.reset_keys(); us.save_path=chemin; us._load(); ok("réglages enregistrés", us.music_volume==40 and us.get_key(&"headbang")==KEY_H and us.get_key(&"carry")==KEY_E); us.save_path=""; us.set_music_volume(100); us.reset_keys()
	# manette
	await fresh(); p.position=o; v=mk(o+Vector2(8,0),Vector2.DOWN); await wait(3); await pad(0,true); await pad(0,false); ok("manette : A tue", v.is_dead()); await pad(1,true); await wait(30); ok("manette : B headbang, sans ouvrir la pause", p.is_headbanging() and not current_scene.get_node("QuitDialog").visible); await pad(1,false); var x0: float = p.position.x; await pad(14,true); await wait(20); await pad(14,false); ok("manette : croix", p.position.x>x0+10)
	var m := InputEventJoypadMotion.new(); m.axis=JOY_AXIS_LEFT_X; m.axis_value=-1.0; Input.parse_input_event(m); await wait(20); ok("manette : stick", p.velocity.x<-50, p.velocity); m=m.duplicate(); m.axis_value=0.0; Input.parse_input_event(m); await wait(2)
	await pad(6,true); await pad(6,false); ok("manette : Start met en pause", current_scene.get_node("QuitDialog").visible); q=current_scene.get_node("QuitDialog"); await pad(1,true); await pad(1,false); ok("manette : B referme", not q.visible)
	# autre partie
	await esc(); await click(q._new_game_button); await wait(20); ok("autre partie : fenêtre de départ", current_scene.get_node("IntroDialog").visible and get_tree().paused)
	await wait(5); await pad(0,true); await pad(0,false); await wait(10); ok("manette : A commence", not current_scene.get_node("IntroDialog").visible and not get_tree().paused)
	quit()
