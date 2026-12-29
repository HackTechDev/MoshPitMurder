class_name WeaponData
extends Resource
## Arme improvisée, qui casse au premier coup. Chacune a un avantage et un défaut.

@export var texture: Texture2D
@export var sound: StringName = &"stab"
## Portée du coup, et ouverture de l'angle devant le joueur.
@export_range(1.0, 200.0, 1.0, "suffix:px") var reach: float = 20.0
@export_range(0.0, 360.0, 1.0, "suffix:°") var swing_angle: float = 140.0
@export_range(1, 20) var max_victims: int = 1
## Vitesse du joueur tant qu'il la porte, par rapport à la normale.
@export_range(0.1, 1.0, 0.05) var speed_factor: float = 1.0
## Distance où le coup s'entend même pendant un morceau, et effet sur celle d'un silence.
@export_range(0.0, 640.0, 1.0, "suffix:px") var song_noise: float = 0.0
@export_range(0.0, 5.0, 0.1) var silence_noise_factor: float = 1.0
## Durée pendant laquelle le joueur, couvert de sang, goutte et paraît louche.
@export_range(0.0, 120.0, 0.5, "suffix:s") var stain_duration: float = 0.0
