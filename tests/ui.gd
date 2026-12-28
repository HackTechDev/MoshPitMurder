extends "sprites.gd"
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var cm := root.get_node("ConcertManager"); var h = current_scene.get_node("Hud"); var f: Font = h.get_node("ConcertGauge/Label").get_theme_font("font")
	ok("police pixel partout", f.resource_path.ends_with("font_small.fnt") and h.get_node("Result/Panel/Title").get_theme_font("font").resource_path.ends_with("font_title.fnt"), f.resource_path)
	var manque := ""
	for c in "Morceau Silence 0123456789 / Identifié ! Police : s Victoire Arrêté ! Recommencer":
		if not f.has_char(c.unicode_at(0)): manque+=c
	ok("tous les caractères existent", manque=="", manque)
	ok("police cachée au départ", not h.get_node("Police").visible); ok("jauge morceau", h._concert_gauge.texture_progress==h.song_fill)
	await wait(5)
	var n := mk(Vector2(200,270),Vector2.DOWN); var i := 0
	for s in ["Panic","Investigate","CallPolice","Sleep"]:
		n=mk(Vector2(220+i*40,290),Vector2.DOWN); n.set_vision_enabled(false); n.investigate_position=n.position; if i%2: n.mark_as_target()
		n.change_state(NodePath(s)); ok("bulle "+s, n._status_icon.visible and n._status_icon.frame==i); i+=1
	n.change_state(^"Wander"); ok("bulle retirée", not n._status_icon.visible); n.change_state(^"Sleep")
	cm._time_left=26.0
	current_scene.get_node("PoliceDispatcher").report_killer(p.position); await wait(20); ok("alerte visible", h.get_node("Police").visible, h._police_label.text)
	for l in [h._police_label,h._concert_label,h._targets_label,h.get_node("Result/Panel/Hint")]: ok("texte dans son cadre "+l.text, l.get_theme_font("font").get_string_size(l.text,0,-1,11).x<=l.size.x)
	await snap("art1"); cm._time_left=0.0; await wait(200); ok("jauge silence", h._concert_gauge.texture_progress==h.silence_fill); await snap("shot_silence")
	current_scene._end_game(false); await wait(3); await snap("ui_def"); h.show_result(true); await wait(3); await snap("ui_vic")
	quit()
