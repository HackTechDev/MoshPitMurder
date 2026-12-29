class_name SongInfo
extends RefCounted
## Chanson jouée par le groupe, avec ce qu'elle change dans la partie.

var stream: AudioStream
var title: String = ""
var band: String = ""
## Style de musique du groupe, par exemple « Black metal ».
var style: String = ""
## Durée du morceau en secondes, ou 0 pour la durée par défaut du concert.
var duration: float = 0.0
## Endroit où elle s'est arrêtée, en secondes : elle reprendra là.
var resume_position: float = 0.0
## De 0 (ballade) à 1 (déchaîné) : attire la foule, couvre le bruit et déclenche les pogos.
var energy: float = 0.7


## « Groupe - Titre », ou le titre seul quand le groupe n'a pas de nom.
func get_full_title() -> String:
	return title if band.is_empty() else "%s - %s" % [band, title]


## Annonce au début d'un morceau : « Groupe - Titre (Style) ».
func get_announcement() -> String:
	var text: String = get_full_title()
	return text if style.is_empty() else "%s (%s)" % [text, style]
