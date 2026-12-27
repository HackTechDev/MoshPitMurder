extends "test_base.gd"
# Simule 90 s de jeu et contrôle les PNJ.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn")
	for i in 20: await physics_frame
	var npcs := current_scene.get_node("Entities").get_children().filter(func(n): return n is Npc)
	var nav: NavigationPolygon = current_scene.get_node("NavigationRegion2D").navigation_polygon
	print("PNJ ",npcs.size()," polygones ",nav.get_polygon_count())
	var dist := {}; var last := {}; var still := {}; var maxstill := {}
	var zones := {"fosse":Rect2(160,80,320,112),"bar":Rect2(64,112,64,160),"toilettes":Rect2(528,128,80,112),"interdit_bar":Rect2(16,144,32,96),"interdit_scene":Rect2(176,16,288,64)}
	var seen := {}
	for z in zones: seen[z]={}
	var hors := 0; var mur := 0
	var obs: TileMapLayer = current_scene.get_node("Entities/Obstacles")
	for n in npcs: dist[n]=0.0; last[n]=n.position; still[n]=0; maxstill[n]=0
	var t := Time.get_ticks_usec()
	for i in 5400:
		await physics_frame
		for n in npcs:
			var d: float = n.position.distance_to(last[n]); dist[n]+=d; last[n]=n.position
			still[n] = still[n]+1 if d<0.05 else 0
			maxstill[n]=maxi(maxstill[n],still[n])
			if not Rect2(0,0,640,360).has_point(n.position): hors+=1
			if obs.get_cell_source_id(obs.local_to_map(n.position+Vector2(0,-3)))>=0: mur+=1
			for z in zones:
				if zones[z].has_point(n.position): seen[z][n]=true
	print("distance min/max ",dist.values().min()," / ",dist.values().max())
	print("immobilité max (s) ",maxstill.values().max()/60.0)
	print("hors écran ",hors," dans un mur ",mur)
	for z in zones: print(z," : ",seen[z].size()," PNJ")
	print("ms par frame ",(Time.get_ticks_usec()-t)/5400000.0)
	quit()
