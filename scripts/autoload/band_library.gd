class_name BandLibrary
extends RefCounted
## Chansons du joueur : le fichier « bands.json » et des MP3, dans le dossier « bands ».
## Ce dossier est à côté de l'exécutable, ou à la racine du projet quand Godot le lance.

const FOLDER_NAME: String = "bands"
const FILE: String = "bands.json"
## Limites : le fichier vient de l'extérieur, et peut contenir n'importe quoi.
const MAX_JSON_LENGTH: int = 1_000_000
const MAX_SONGS: int = 100
const MAX_TITLE: int = 40
const DURATIONS: Vector2 = Vector2(10.0, 300.0)

var songs: Array[SongInfo] = []
## Ce qui a été laissé de côté.
var problems: PackedStringArray = PackedStringArray()


static func get_default_folder() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://" + FOLDER_NAME)
	return OS.get_executable_path().get_base_dir().path_join(FOLDER_NAME)


## Lit les chansons d'un dossier. Sans « bands.json », la bibliothèque est vide.
static func read(folder: String) -> BandLibrary:
	var library: BandLibrary = BandLibrary.new()
	# Un navigateur n'a pas accès aux dossiers du joueur.
	if not OS.has_feature("web") and FileAccess.file_exists(folder.path_join(FILE)):
		library._read_bands(folder)
	return library


func _read_bands(folder: String) -> void:
	var file: FileAccess = FileAccess.open(folder.path_join(FILE), FileAccess.READ)
	if file == null or file.get_length() > MAX_JSON_LENGTH:
		problems.append("%s ne peut pas être lu" % FILE)
		return
	var json: JSON = JSON.new()
	if json.parse(file.get_as_text()) != OK:
		problems.append("%s : erreur vers la ligne %d" % [FILE, json.get_error_line() + 1])
		return
	var bands: Variant = json.data.get("groupes") if json.data is Dictionary else null
	if bands is not Array:
		problems.append("%s : il manque la liste « groupes »" % FILE)
		return
	for band: Variant in bands:
		var entries: Variant = band.get("chansons") if band is Dictionary else null
		if entries is not Array:
			problems.append("%s : un groupe n'a pas de liste « chansons »" % FILE)
			continue
		# « nom » : ancien champ, encore accepté.
		var band_name: String = _read_text(band, "name")
		if band_name.is_empty():
			band_name = _read_text(band, "nom")
		for entry: Variant in entries:
			if songs.size() < MAX_SONGS:
				_add_song(folder, band_name, _read_text(band, "style"), entry)


## Une chanson est un nom de fichier, ou un objet : « fichier », et au besoin « titre »,
## « duree » (secondes) et « energie » (de 0 à 1).
func _add_song(folder: String, band: String, style: String, entry: Variant) -> void:
	var values: Dictionary = entry if entry is Dictionary else {"fichier": entry}
	var path: String = str(values.get("fichier", ""))
	var inside: String = path.replace("\\", "/").simplify_path()
	# Le fichier ne doit pas mener hors du dossier.
	var allowed: bool = (
		not inside.is_absolute_path()
		and not inside.begins_with("..")
		and inside.get_extension().to_lower() == "mp3"
	)
	var full_path: String = folder.path_join(inside)
	if not allowed or not FileAccess.file_exists(full_path):
		problems.append("%s : introuvable, ou pas un MP3" % path)
		return
	var stream: AudioStreamMP3 = AudioStreamMP3.load_from_file(full_path)
	if stream == null or stream.get_length() <= 0.0:
		problems.append("%s : MP3 illisible" % path)
		return
	# Une chanson plus courte qu'un morceau du concert est rejouée.
	stream.loop = true
	var song: SongInfo = SongInfo.new()
	song.stream = stream
	song.band = band
	song.style = style
	song.title = _read_text(values, "titre")
	if song.title.is_empty():
		song.title = inside.get_file().get_basename().capitalize()
	if _is_number(values.get("duree")):
		song.duration = clampf(values["duree"], DURATIONS.x, DURATIONS.y)
	if _is_number(values.get("energie")):
		song.energy = clampf(values["energie"], 0.0, 1.0)
	songs.append(song)


func _read_text(values: Dictionary, key: String) -> String:
	return str(values.get(key, "")).strip_edges().replace("\n", " ").left(MAX_TITLE)


func _is_number(value: Variant) -> bool:
	return value is float or value is int
