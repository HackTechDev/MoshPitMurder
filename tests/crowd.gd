extends "test_base.gd"
# Deux cycles complets : phases et répartition de la foule.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn")
	for i in 5: await physics_frame
	var cm := root.get_node("ConcertManager"); var t := [0]
	cm.song_started.connect(func(): print("%.1f s : début morceau" % (t[0]/60.0)))
	cm.song_ended.connect(func(): print("%.1f s : fin morceau" % (t[0]/60.0)))
	var Z := {"fosse":Rect2(160,80,320,112),"bar":Rect2(64,112,64,160),"toilettes":Rect2(528,128,80,112)}
	var slept := {}
	var shots := {3000:"shot4a",2100:"shot4b"}
	for i in 6700:
		await physics_frame
		t[0]+=1
		var npcs := current_scene.get_node("Entities").get_children().filter(func(n): return n is Npc)
		for n in npcs: if n._state_machine.current_state.name=="Sleep": slept[n]=true
		if i%300==0:
			var c := {}
			for z in Z: c[z]=npcs.filter(func(n): return Z[z].has_point(n.position)).size()
			print("%3d s %s %s" % [i/60, "morceau" if cm.is_song_playing() else "SILENCE", c])
		if DisplayServer.get_name()!="headless" and shots.has(i):
			await process_frame
			root.get_texture().get_image().save_png(output_path("%s.png" % shots[i]))
			if i==3000: quit(); return
	print("se sont endormis : ",slept.size())
	quit()
