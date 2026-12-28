extends "kill.gd"
# Réglages qui dépendent les uns des autres : en changer un seul peut casser une règle du jeu.
func _initialize() -> void:
	change_scene_to_file("res://scenes/level/level.tscn"); await wait(20)
	p = current_scene.get_node("Entities/Player")
	var n: NpcStats = load("res://resources/npc_stats.tres"); var c: PoliceStats = load("res://resources/police_stats.tres")
	ok("un témoin a le temps de voir un meurtre", p.murder_visible_duration>n.vision_interval)
	ok("entendre n'identifie pas (PNJ)", n.noise_reaction_time>p.murder_visible_duration)
	ok("entendre n'identifie pas (police)", c.noise_reaction_time>p.murder_visible_duration)
	ok("un témoin en fuite peut être rattrapé", n.panic_speed<p.move_speed)
	ok("on peut semer la police", c.chase_speed<p.move_speed)
	quit()
