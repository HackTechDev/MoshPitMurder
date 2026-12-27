extends "sprites.gd"
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var cm := root.get_node("ConcertManager"); var b = current_scene.get_node("Entities/Band").get_children()
	ok("4 musiciens", b.size()==4)
	var seen := {}
	for m in b: seen[m.name]={}
	for i in 150: await process_frame; for m in b: seen[m.name][m.frame]=1
	ok("tous jouent pendant le morceau", seen.values().all(func(s): return s.size()>=3 and s.keys().max()<=3), seen)
	await wait(900); await snap("art1")
	cm._time_left=0.0; await wait(3)
	for m in b: seen[m.name]={}
	for i in 400: await process_frame; for m in b: seen[m.name][m.frame]=1
	ok("pause pendant le silence", seen.values().all(func(s): return s.keys().min()>=4 and s.size()==2), seen)
	await snap("shot_silence")
	cm._time_left=0.0; await wait(3); ok("reprise", b.all(func(m): return m.frame<=3))
	ok("ni témoins ni victimes", b.all(func(m): return not m.is_in_group("npcs") and not m.is_in_group("murder_listeners")))
	ok("joueur immobile sans commande", p.position==Vector2(320,264), p.position)
	# le public passe devant la scène
	await fresh(); var n := mk(Vector2(288,88),Vector2.UP); await wait(3)
	ok("public devant le groupe", n.position.y > current_scene.get_node("Entities/Band").position.y)
	quit()
