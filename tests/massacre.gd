extends "test_base.gd"
# Le tueur rejoint et tue tout le monde, en 100 s de jeu simulées.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn")
	for i in 20: await physics_frame
	var ents := current_scene.get_node("Entities"); var p: Player = ents.get_node("Player")
	var npcs := ents.get_children().filter(func(n): return n is Npc)
	current_scene._game_over = true
	var peak := {}; var mur := 0; var t := Time.get_ticks_usec()
	var obs: TileMapLayer = ents.get_node("Obstacles")
	for i in 6000:
		await physics_frame
		var c := {}
		npcs = npcs.filter(func(n): return is_instance_valid(n))
		for n in npcs:
			var s: String = n._state_machine.current_state.name; c[s]=c.get(s,0)+1
			if obs.get_cell_source_id(obs.local_to_map(n.position+Vector2(0,-3)))>=0: mur+=1
		for s in c: peak[s]=maxi(peak.get(s,0),c[s])
		if i%130==0:
			var live := npcs.filter(func(n): return not n.is_dead())
			if live.size()>0: p.position=live[0].position; Input.action_press("kill")
		elif i%130==4: Input.action_release("kill")
		elif i%130<4: pass
		if i==1500 and DisplayServer.get_name()!="headless":
			await process_frame
			root.get_texture().get_image().save_png(output_path("shot5a.png")); quit(); return
	print("corps restants ",npcs.size()," policiers ",get_tree().get_nodes_in_group("officers").map(func(x): return x.mode))
	print("maximum simultané par état ",peak," dans un mur ",mur," ms/frame ",(Time.get_ticks_usec()-t)/6e6)
	quit()
