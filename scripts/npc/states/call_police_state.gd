class_name CallPoliceState
extends NpcState
## CALL_POLICE : le PNJ téléphone, à l'arrêt. S'il meurt avant la fin, l'appel est annulé.

var _time_left: float = 0.0


func enter() -> void:
	_time_left = npc.stats.call_duration
	if npc.role == Npc.Role.INFLUENCER:
		_time_left *= npc.stats.influencer_call_factor
	elif npc.role == Npc.Role.DRUNK:
		npc.say(&"drunk_call")
	npc.stop()
	npc.idle_action = &"phone"
	AudioManager.play(&"phone")


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left > 0.0:
		return
	_report()
	npc.resume_routine()


## Il découvre le tueur pendant qu'il signale un corps : il fuit, puis rappellera.
func on_killer_seen() -> void:
	if not npc.killer_identified:
		super()


func on_body_seen(_body: Npc) -> void:
	pass


func on_noise_heard(_source: Vector2) -> void:
	pass


func _report() -> void:
	# Personne ne croit l'ivrogne.
	if npc.role == Npc.Role.DRUNK:
		npc.killer_identified = false
		return
	var dispatcher: PoliceDispatcher = get_tree().get_first_node_in_group(&"police_dispatcher")
	if npc.killer_identified:
		npc.killer_identified = false
		dispatcher.report_killer(npc.threat_position)
	else:
		# Le corps a pu être caché pendant l'appel : le témoin l'a vu, la police viendra.
		var body: Npc = npc.inspected_body if is_instance_valid(npc.inspected_body) else null
		dispatcher.report_body(body, npc.investigate_position)
