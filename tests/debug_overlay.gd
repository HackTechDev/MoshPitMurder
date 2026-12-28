extends "police.gd"
func snap(n: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame; await process_frame
	root.get_texture().get_image().save_png(output_path("%s.png" % n))
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var ov = current_scene.get_node("DebugOverlay")
	ok("caché au départ", not ov.visible)
	current_scene._game_over=true # le videur ne met pas fin au test
	await key(KEY_F1); ok("F1 affiche", ov.visible)
	await wait(1200); await snap("shot7a")
	root.get_node("ConcertManager")._time_left=0.0; await wait(60)
	var v: Npc = get_tree().get_nodes_in_group("npcs")[0]; p.position=v.position+Vector2(5,0); await wait(3); await press()
	for d in 3: await wait(200)
	current_scene.get_node("PoliceDispatcher")._spawn_officer(1); await wait(5); await snap("shot7b")
	var noms := {}
	for n in get_tree().get_nodes_in_group("npcs"): noms[n.get_state_name()]=1
	ok("noms d'état", noms.has("DRINK") or noms.has("WANDER"), noms.keys())
	# un cône ne traverse pas un mur
	var n := mk(Vector2(575,160),Vector2.UP)
	var m := 999.0
	for q in n.get_vision_edge(12): m=minf(m,q.y)
	ok("cône arrêté par le mur", m>=127.0 and m<=129.0, m)
	var t := Time.get_ticks_usec(); for i in 300: await process_frame
	print("ms/frame avec debug ",(Time.get_ticks_usec()-t)/3e5)
	await key(KEY_F1); ok("F1 masque", not ov.visible)
	quit()
