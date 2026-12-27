extends "test_base.gd"
# Partie jouée au hasard avec de vraies commandes : tuer, porter, headbang, relancer.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn")
	for i in 10: await physics_frame
	var fins := {}; var tues := 0
	for i in 12000:
		await physics_frame
		if get_tree().paused:
			var r: String = current_scene.get_node("Hud/Result/Panel/Title").text; fins[r]=fins.get(r,0)+1
			current_scene._restart(); for k in 5: await physics_frame
			continue
		if i%20==0:
			for a in ["move_left","move_right","move_up","move_down","kill","carry","headbang"]:
				if randf()<0.35: Input.action_press(a)
				else: Input.action_release(a)
		if i%200==0:
			var c := get_tree().get_nodes_in_group("npcs").filter(func(n): return not n.is_dead())
			if not c.is_empty(): get_tree().get_first_node_in_group("player").position=c.pick_random().position
	print("fins de partie ",fins); quit()
