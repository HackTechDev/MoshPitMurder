extends "carry.gd"
# Chaque niveau : foule en place, zones et objets accessibles, police qui arrive et arrête.
func _initialize() -> void:
	var gs = root.get_node("GameSession")
	for path in gs.LEVELS:
		var nom: String = path.get_file().get_basename(); change_scene_to_file(path); await load_level(); await wait(5)
		ok(nom+" : 30 festivaliers", get_tree().get_nodes_in_group("npcs").size()==30 and gs.get_level_path()==path, gs.get_level_path())
		var o: TileMapLayer = ents.get_node("Obstacles"); var dedans := get_tree().get_nodes_in_group("npcs").filter(func(n): var c := o.get_cell_tile_data(o.local_to_map(n.position+Vector2(0,-3))); return c!=null and c.get_collision_polygons_count(0)>0)
		ok(nom+" : personne dans un mur", dedans.is_empty(), dedans.size()); await wait(600)
		if DisplayServer.get_name()!="headless": await process_frame; root.get_texture().get_image().save_png(output_path("level_%s.png"%nom))
		await fresh(); var map: RID = p.get_world_2d().navigation_map; var from: Vector2 = current_scene.get_node("ExitPoint").position
		ok(nom+" : joueur bien placé", NavigationUtils.is_reachable(map,from,p.position))
		for z in current_scene.get_node("Zones").get_children():
			var n := 0
			for i in 100: if NavigationUtils.is_reachable(map,from,z.position+z.size*Vector2(randf(),randf())): n+=1
			ok(nom+" : zone "+z.name, n>=55, "%d %%" % n)
		var bad := []; var places := 0
		for s in get_tree().get_nodes_in_group("hiding_spots"):
			places+=s.capacity
			var e: Vector2 = NavigationServer2D.map_get_closest_point(map,s.get_front_position())
			if not NavigationUtils.is_reachable(map,from,e) or s.get_distance_to(e)>18 or (s.is_toilet and s.get_distance_to(e)>16): bad.append(s.name)
		ok(nom+" : cachettes accessibles", bad.is_empty(), bad); ok(nom+" : assez de cachettes, pas trop", places>=8 and places<=(21 if nom=="level" else 16), places)
		bad=[]
		for s in get_tree().get_nodes_in_group("interactables"):
			var best := INF
			for x in range(-30,31,6):
				for y in range(-30,31,6):
					var e: Vector2 = NavigationServer2D.map_get_closest_point(map,s.position+Vector2(x,y))
					if NavigationUtils.is_reachable(map,from,e): best=minf(best,s.get_distance_to(e))
			if best>s.use_distance: bad.append([s.name,best])
		ok(nom+" : objets accessibles", bad.is_empty(), bad)
		var d = current_scene.get_node("PoliceDispatcher"); d._killer_position=p.position; d._spawn_officer(0); var t := 0
		while not get_tree().paused and t<900: await wait(1); t+=1
		ok(nom+" : arrestation", get_tree().paused, t/60.0); get_tree().paused=false
	quit()
