extends "carry.gd"
# Ce que deviennent les corps : fouille, cabines, traces de sang, faux ivrogne, slam.
func body(pos: Vector2) -> Npc:
	var v := mk(pos,Vector2.DOWN); await wait(1); v.die(); return v
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); await fresh()
	var hs = ents.get_node("HidingSpots"); var d = current_scene.get_node("PoliceDispatcher"); var cm = root.get_node("ConcertManager"); var t := 0
	# aide au portage
	p.position=Vector2(320,300); var v = await body(p.position+Vector2(8,0)); await wait(2); ok("touche E près d'un corps", p._key_hint.visible)
	await tap("carry"); await wait(2); ok("plus d'aide en portant", not p._key_hint.visible)
	# trace de sang jusqu'à la benne
	p.position=Vector2(240,328); Input.action_press("move_left"); await wait(150); Input.action_release("move_left"); var drops := get_tree().get_nodes_in_group("blood_drops")
	ok("gouttes de sang", drops.size()>=3, drops.size()); await tap("carry"); var b = hs.get_node("DumpsterSouth"); ok("caché dans la benne", b.has_body(), p.position)
	p.position=Vector2(500,300); var w := mk(Vector2(270,310),Vector2.LEFT); w.stats=w.stats.duplicate(); w.stats.trail_chance=1.0; await wait(20); ok("suit la trace", st(w)=="FollowTrail", st(w)); t=0
	while st(w)=="FollowTrail" and t<900: await wait(1); t+=1
	ok("trouve le corps caché et appelle", st(w)=="CallPolice", t/60.0); await wait(260); w.free(); ok("corps signalé", d.get_next_report()!=null)
	# la police fouille la cachette
	d._pending_collector=0.01; t=0
	while b.has_body() and t<1500: await wait(1); t+=1
	ok("la police fouille la benne", not b.has_body() and b._sprite.frame==0, t/60.0)
	# cabines
	await fresh(); hs=ents.get_node("HidingSpots"); var c = hs.get_node("Cabin2"); w=mk(Vector2(570,170),Vector2.RIGHT); w.toilet=c; w.change_state(^"UseToilet"); t=0
	while c.user==null and t<300: await wait(1); t+=1
	ok("entre dans la cabine", c.user==w and not w.visible and not c.has_room(), t/60.0); await wait(260); ok("ressort", c.user==null and w.visible and w.is_vision_enabled())
	v=await body(Vector2(500,300)); c.store(v); w.position=Vector2(580,170); w.toilet=c; w.change_state(^"UseToilet"); t=0
	while st(w)=="UseToilet" and t<300: await wait(1); t+=1
	ok("découvre le corps de la cabine", st(w)=="CallPolice", st(w)); w.free()
	# faux ivrogne
	await fresh(); p.position=Vector2(96,200); v=await body(p.position); await tap("carry"); await tap("carry"); await wait(2); ok("assis au bar", v.is_disguised and not v._blood.visible and String(v._sprite.animation).begins_with("sleep"), v._sprite.animation)
	p.position=Vector2(500,320); w=mk(v.position+Vector2(60,0),Vector2.LEFT); await wait(20); ok("de loin : un ivrogne", st(w)=="Wander", st(w)); w.position=v.position+Vector2(20,0); await wait(20); ok("de près : un corps", st(w)=="Investigate", st(w)); w.free()
	p.position=v.position; await tap("carry"); ok("on peut le reprendre", p.is_carrying() and not v.is_disguised)
	# slam
	await fresh(); p.position=Vector2(200,140)
	for i in 6: mk(Vector2(230+i*20,120+i*8),Vector2.UP).set_vision_enabled(false)
	v=await body(p.position); await tap("carry"); await tap("carry"); await wait(10); ok("porté par la foule", not p.is_carrying() and v.is_carried and v.position!=p.position); w=mk(v.position+Vector2(0,40),Vector2.UP); await wait(20); ok("personne n'y croit", st(w)=="Wander", st(w)); w.free()
	await wait(500); ok("reposé plus loin", not v.is_carried and v.position.distance_to(p.position)>80, v.position.distance_to(p.position))
	quit()
