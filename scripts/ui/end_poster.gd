class_name EndPoster
extends NinePatchRect
## Affiche de fin, façon affiche de festival : rang, score, chiffres et victimes.
## Une touche l'enregistre en image.

signal saved(message: String)

## Dossier d'enregistrement ; vide : le dossier Images de l'utilisateur.
@export_dir var folder: String = ""
@export_range(1, 6) var image_scale: int = 3
@export var victory_color: Color = Color(0.5, 1.0, 0.5)
@export var defeat_color: Color = Color(1.0, 0.35, 0.3)

@onready var _title: Label = $Title
@onready var _rank: Label = $Rank
@onready var _event: Label = $Event
@onready var _numbers: Label = $Numbers
@onready var _challenges: Label = $Challenges
@onready var _victims: Control = $Victims


## « title » remplace le titre habituel, par exemple si une cible s'est échappée.
func fill(victory: bool, title: String) -> void:
	var run: RunStats = GameSession.run
	var difficulty: DifficultySettings = GameSession.get_difficulty()
	var score: int = run.get_score(GameSession.SCORE, victory, difficulty.score_factor)
	var record: int = GameSession.submit_score(score, victory)
	_title.text = title if title else ("Victoire" if victory else "Arrêté !")
	_title.modulate = victory_color if victory else defeat_color
	_rank.text = GameSession.SCORE.get_rank(score, victory)
	_event.text = "%s - %s" % [
		GameSession.get_level_name(),
		"Partie du jour %s" % GameSession.get_today() if GameSession.daily
		else difficulty.display_name,
	]
	_numbers.text = "\n".join([
		_get_score_line(score, record, victory),
		"Durée %d:%02d   Témoins %d" % [
			int(run.duration) / 60, int(run.duration) % 60, run.witnesses
		],
		"Corps cachés %d   Innocents %d" % [run.bodies_hidden, run.innocents_killed],
	])
	var names: PackedStringArray = PackedStringArray()
	for challenge: StringName in run.get_challenges(victory):
		names.append(RunStats.CHALLENGES[challenge])
	_challenges.text = "Défis : %s" % (", ".join(names) if not names.is_empty() else "aucun")
	_show_victims(run.victim_sheets)


## Enregistre l'affiche en PNG, ou la fait télécharger par le navigateur.
func save_image() -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image == null:
		return
	var rect: Rect2i = Rect2i(get_global_rect())
	image = image.get_region(rect)
	image.resize(
		rect.size.x * image_scale, rect.size.y * image_scale, Image.INTERPOLATE_NEAREST
	)
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-")
	var file_name: String = "MoshPitMurder_%s.png" % stamp
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(image.save_png_to_buffer(), file_name, "image/png")
		saved.emit("Affiche téléchargée")
		return
	var target: String = folder if folder else OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var error: Error = image.save_png(target.path_join(file_name))
	saved.emit("Affiche enregistrée" if error == OK else "Enregistrement impossible")


func _get_score_line(score: int, record: int, victory: bool) -> String:
	if victory and score > record:
		return "Score %d   Nouveau record !" % score
	return "Score %d   Record %s" % [score, str(record) if record >= 0 else "-"]


## Les cibles éliminées, allongées en rang au bas de l'affiche.
func _show_victims(sheets: Array[Texture2D]) -> void:
	for child: Node in _victims.get_children():
		child.queue_free()
	for i: int in sheets.size():
		var victim: Sprite2D = Sprite2D.new()
		victim.texture = sheets[i]
		victim.region_enabled = true
		victim.region_rect = CharacterSprite.DEAD_REGION
		victim.centered = false
		victim.position.x = floorf(_victims.size.x / maxi(sheets.size(), 10)) * i
		_victims.add_child(victim)
