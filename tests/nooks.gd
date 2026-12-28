extends "police.gd"
# Partout où le joueur peut se tenir, un policier doit pouvoir l'arrêter et ramasser un corps.
func _initialize() -> void:
	for path in root.get_node("GameSession").LEVELS: await check(path)
	quit()
func check(level: String) -> void:
	change_scene_to_file(level); await load_level(); await fresh(); print("--- ",level.get_file())
	var stats: PoliceStats = load("res://resources/police_stats.tres"); var reach := minf(stats.arrest_distance,stats.collect_distance)
	var map: RID = p.get_world_2d().navigation_map; var space := p.get_world_2d().direct_space_state
	# Un peu plus petit que les pieds du joueur, pour ne pas compter les simples contacts.
	var shape := RectangleShape2D.new(); shape.size=Vector2(11.8,5.8)
	var q := PhysicsShapeQueryParameters2D.new(); q.shape=shape; q.collision_mask=1
	var start := Vector2i(p.position); var seen := {start:true}; var todo: Array[Vector2i] = [start]; var bad := {}
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		var path := NavigationServer2D.map_get_path(map,Vector2(320,340),Vector2(c),true)
		if path.is_empty() or path[-1].distance_to(c)>reach: bad[c/16]=c
		for s in [Vector2i(2,0),Vector2i(-2,0),Vector2i(0,2),Vector2i(0,-2)]:
			var n: Vector2i = c+s
			if seen.has(n) or not Rect2i(0,0,641,361).has_point(n): continue
			q.transform=Transform2D(0,Vector2(n)+Vector2(0,-3))
			if space.intersect_shape(q,1).is_empty(): seen[n]=true; todo.append(n)
	ok(level.get_file()+" parcouru", seen.size()>30000, seen.size())
	ok("aucun recoin hors d'atteinte", bad.is_empty(), "tuiles %s" % [bad.keys()])
