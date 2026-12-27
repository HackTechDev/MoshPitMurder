extends "cop.gd"
func an(n) -> String: return String(n._sprite.animation)
func snap(n: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame; await process_frame
	root.get_texture().get_image().save_png(output_path("%s.png" % n))
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level()
	var looks := {}
	for n in get_tree().get_nodes_in_group("npcs"): looks[n._sprite.sheet]=1
	ok("festivaliers variés", looks.size()>=5, looks.size())
	await wait(1300); ok("public qui headbangue", get_tree().get_nodes_in_group("npcs").any(func(n): return an(n)=="headbang_up")); await snap("art1")
	var o := Vector2(320,240)
	await fresh(); var cm := root.get_node("ConcertManager"); p.position=o
	for c in [["move_left","walk_side",true],["move_right","walk_side",false],["move_up","walk_up",false],["move_down","walk_down",false]]:
		Input.action_press(c[0]); await wait(4); ok("joueur "+c[0], an(p)==c[1] and p._sprite.flip_h==c[2], an(p)); Input.action_release(c[0])
	await wait(3); ok("joueur à l'arrêt", an(p)=="idle_down", an(p))
	p.position=o; var v := mk(o+Vector2(-9,0),Vector2.LEFT); await wait(3); await press()
	ok("coup de couteau vers la victime", an(p)=="kill_side" and p._sprite.flip_h, an(p)); ok("corps allongé", an(v)=="dead" and v._blood.visible)
	var L := {}; var i := 0
	for s in ["Drink","Sleep","CallPolice","Panic","WatchShow"]:
		var n := mk(Vector2(200+i*30,300),Vector2.DOWN); n.set_vision_enabled(false); n.change_state(NodePath(s)); L[s]=n; i+=1
	await wait(10)
	ok("téléphone", an(L["CallPolice"]).begins_with("phone"), an(L["CallPolice"])); ok("dort", an(L["Sleep"]).begins_with("sleep")); ok("panique", an(L["Panic"]).begins_with("panic"), an(L["Panic"]))
	L["Drink"].stop(); await wait(3); ok("boit", an(L["Drink"])=="drink_side" and L["Drink"]._sprite.flip_h, an(L["Drink"]))
	var k := cop(o+Vector2(60,30),Vector2.LEFT); current_scene.get_node("PoliceDispatcher")._reported_bodies.clear(); k.mode=2; await wait(5); ok("policier marche", an(k).begins_with("walk"), an(k))
	await snap("art2"); k.free()
	await wait(30); Input.action_press("carry"); await wait(3); Input.action_release("carry"); await wait(3)
	ok("porte à bout de bras", an(p).begins_with("carry") and not v._blood.visible and v._sprite.position.y<0, an(p)); await snap("art3")
	Input.action_press("carry"); await wait(3); Input.action_release("carry"); await wait(2); ok("corps reposé", v._blood.visible and v._sprite.position==Vector2.ZERO)
	k=cop(v.position+Vector2(8,0),Vector2.LEFT); current_scene.get_node("PoliceDispatcher")._reported_bodies.append(v); await wait(20); ok("policier penché sur le corps", an(k).begins_with("collect"), an(k))
	quit()
