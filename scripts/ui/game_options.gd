class_name GameOptions
extends GridContainer
## Choix de la partie, dans la fenêtre de départ. Chaque bouton passe au choix suivant.

@onready var _level: Button = $Level
@onready var _difficulty: Button = $Difficulty
@onready var _targets: Button = $Targets
@onready var _daily: Button = $Daily


func _ready() -> void:
	_level.pressed.connect(func() -> void:
		GameSession.level_index = (GameSession.level_index + 1) % GameSession.LEVELS.size()
	)
	_difficulty.pressed.connect(func() -> void:
		GameSession.difficulty_index = (
			(GameSession.difficulty_index + 1) % GameSession.DIFFICULTIES.size()
		)
	)
	_targets.pressed.connect(func() -> void: GameSession.clue_mode = not GameSession.clue_mode)
	_daily.pressed.connect(func() -> void: GameSession.daily = not GameSession.daily)
	for button: Button in [_level, _difficulty, _targets, _daily]:
		button.pressed.connect(_update)
	_update()


func _update() -> void:
	_level.text = "Lieu : %s" % GameSession.get_level_name()
	_difficulty.text = "Difficulté : %s" % GameSession.get_difficulty().display_name
	_targets.text = "Cibles : %s" % ("indices" if GameSession.uses_clues() else "marquées")
	_daily.text = "Partie du jour : %s" % ("oui" if GameSession.daily else "non")
	# La partie du jour est la même pour tous : rien d'autre à choisir.
	for button: Button in [_level, _difficulty, _targets]:
		button.disabled = GameSession.daily
