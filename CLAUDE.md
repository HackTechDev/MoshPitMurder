# Mosh Pit Murder : jeu d'infiltration dans un festival Metal

## Concept
Jeu 2D en pixel art, vue de dessus 3/4, dans l'esprit de Party Hard. Le joueur incarne un tueur
dans un festival de Metal : il élimine des cibles sans être identifié par les témoins.
Ton : humour noir, absurde, violence cartoon.

Mécanique centrale : **l'alternance morceau / silence**. Pendant un morceau, personne n'entend
les meurtres. Entre deux morceaux, tout s'entend.

Univers, personnages, noms de groupes et graphismes doivent être originaux.

## Technique
- Godot 4.7, GDScript typé, sous Linux
- Rendu : Compatibility
- Code et noms de fichiers en anglais, commentaires en français
- Valeur par défaut d'un tableau `Packed…Array` exporté : `PackedStringArray()`, jamais `[]`, sinon
  Godot perd la liste à l'export (à vérifier avec `tests/run_tests.sh --pack`)
- Aucune valeur d'équilibrage en dur : tout passe par des `@export` ou des `Resource`

### Réglages pixel art
- Résolution de base : 640x360 (x2 = 720p, x3 = 1080p, x6 = 4K)
- `display/window/stretch/mode` = `viewport`, `aspect` = `keep`, `scale_mode` = `integer`
- `rendering/textures/canvas_textures/default_texture_filter` = `Nearest`
- `rendering/2d/snap/snap_2d_transforms_to_pixel` = `true`
- Tuiles : 16x16. Personnages : 16x24, origine aux pieds
- `y_sort_enabled` sur le parent des personnages et du décor
- Pas de rotation ni de mise à l'échelle non entière des sprites

## Arborescence
```
scenes/   player/ npc/ police/ level/ ui/
scripts/  autoload/ characters/ player/ npc/ police/ level/ ui/
resources/
assets/   sprites/ tiles/ props/ ui/ audio/
bands/    chansons du joueur : MP3 et bands.json (contenu ignoré par git, joint aux exports Linux et Windows)
docs/     captures du README
tests/    tests automatiques (voir tests/README.md)
tools/    exports, mise à jour du site (../MoshPitMurder_website), génération des graphismes et des sons
```

## Prototype : la petite scène
Un seul écran : une scène, une fosse, un bar, des toilettes, une sortie.
Graphismes en pixel art et sons déjà en place, générés par les scripts de `tools/`.
Aucun recoin de 16 px ou moins où le joueur peut entrer : la police ne peut pas l'y suivre.

### Joueur (`CharacterBody2D`)
- Déplacement 8 directions
- Tuer : au contact, avec un délai de récupération
- Étrangler (A) : dans le dos, touche maintenue ; inaudible, mais très visible pendant l'acte
- Objets du décor (`Interactable`, touche E) : console, ampli qui tombe, flaque électrifiée, pinte
  empoisonnée, costume de mascotte (méconnaissable, mais on lui demande des photos : `PHOTO`)
- Pousser (E) : dans le dos de quelqu'un, vers un danger proche (`Hazard`) ; vu et entendu comme un
  meurtre. Un danger par lieu : feu de camp, monte-charge (`StageLift`, le corps disparaît), bus sur
  cric (`JackedBus`), chanteur qui tombe de scène (`SingerTrap`, la fosse) ; et la flaque sous tension
- Noyer (E) : dans une cabine occupée ; l'entrée se voit, le corps est caché sur place
- Armes à usage unique (`WeaponPickup`, `resources/weapon_*.tres`) : une en main, casse au premier coup
- Essence : bidon du `Generator`, flaques `FuelSpot` versées en marchant puis allumées ; le feu tue aussi
  le joueur et fait exploser le groupe
- Piscine (`Pool`, hôtel) : baigneurs (`SWIM`), acide versé avec `AcidBarrel`, corps dissous
- `Glint` : reflet sur les objets utilisables
- Les flâneurs viennent voir les curiosités (`Attraction`), dos tourné
- Canettes (C) : le bruit attire les curieux ; nombre limité
- Changer de tenue (T) : près d'un corps, une fois par partie, la police perd la trace
- Porter / poser un corps : vitesse réduite, très suspect si vu
- Headbang : paraît innocent, à l'arrêt uniquement
- Cacher un corps dans une cachette (cabine, benne, caisse, buisson) : il peut y être découvert
- Se cacher (E, mains libres) dans une cachette `can_shelter` : les buissons de la fosse ; invisible,
  sauf si la police fouille ce buisson ; impossible sous les yeux d'un poursuivant ; on peut en
  surgir pour tuer ou étrangler
- Slam : lâcher un corps dans la fosse bondée pendant un morceau, la foule l'emporte
- Posé au bar, un corps passe de loin pour un ivrogne
- Porter un corps laisse des gouttes de sang, que certains témoins suivent (`FOLLOW_TRAIL`)

### PNJ (`CharacterBody2D` + `NavigationAgent2D`), 30 au départ
Machine à états, un script par état :
`WANDER`, `WATCH_SHOW`, `DRINK`, `SLEEP`, `INVESTIGATE`, `PANIC`, `CALL_POLICE`, `DEAD`

- Vision : distance, puis angle, puis raycast contre les murs
- Vérifications de vision étalées sur plusieurs frames (environ 5 par seconde et par PNJ)
- Voit un meurtre : `PANIC`, puis `CALL_POLICE`, le tueur est **identifié**
- Voit un corps : `INVESTIGATE`, puis `CALL_POLICE`, le tueur **n'est pas identifié**
- Pendant un silence, certains entrent dans une cabine (`USE_TOILET`) et y découvrent les corps
- Personnalités : ivrogne (personne ne le croit), videur (poursuit, `TACKLE`), influenceur (appelle
  tout de suite) ; paires d'amis qui se cherchent
- Soupçon : traîner près d'un corps ou suivre quelqu'un finit par démasquer le tueur
- Panique contagieuse pendant un silence ; répliques dans `resources/npc_lines.tres`
- Un témoin éliminé avant la fin de son appel annule cet appel
- Cibles de la fosse : une ronde chacune (`TargetRoute`, courbes de `TargetRoutes`, état
  `FOLLOW_ROUTE`), indépendante de la musique ; deux cibles par ronde ; F1 affiche les rondes.
  Les autres lieux n'en ont pas

### Concert (autoload `ConcertManager`)
- Cycle : morceau 40 s, silence 15 s (réglables)
- Signaux : `song_started`, `song_ended`
- Rayon d'audition d'un meurtre : 0 pendant un morceau, 120 px pendant un silence
- Un PNJ qui entend un meurtre passe en `INVESTIGATE` vers la source
- Pendant un morceau, une majorité de PNJ va dans la fosse ; pendant un silence, ils vont au bar
  et aux toilettes
- Jauge du morceau en cours toujours visible à l'écran
- Nombre fixe de morceaux, puis le public rentre chez lui : une cible partie, c'est perdu
- Rappel : headbang dans la fosse pendant le dernier silence, s'il reste peu de cibles
- Pogo (morceau énergique) : dans la fosse, un meurtre passe inaperçu ; solo de batterie : couvre
  le bruit pendant un silence ; ballade : couvre mal le bruit
- Console : coupe ou relance la musique, un PNJ vient réparer (`REPAIR`)
- `bands.json` : un groupe a `name`, `style` et `chansons` ; une chanson est un nom de fichier, ou un objet `fichier`, `titre`, `duree`, `energie`
- Musiciens selon le style : `BandLook` (`resources/band_*.tres`, mots cherchés dans `style`), changés dans un nuage de fumée

### Police
- Arrive par la sortie 10 s après la fin d'un appel
- Ne sait que ce qu'elle voit et ce qu'on lui a signalé (dernier endroit connu)
- Tueur identifié : poursuite, arrestation au contact ; trace perdue : recherche, puis abandon
- Silhouette (`KillerGhost`) là où la police croit trouver le joueur, avec le temps avant l'abandon
- Radio : un poursuivant qui voit le joueur prévient les autres
- Chaque corps trouvé ajoute une patrouille permanente (2 au plus)
- Pendant un morceau, un policier sans rien à faire peut aller headbanguer : il ne voit plus rien
- Faux témoignage (V, une fois) : envoie la police à la zone la plus éloignée du joueur
- Tueur non identifié : va là où le corps a été vu, le ramasse, puis repart ; corps disparu : fouille
  la cachette la plus proche

### Début de partie
- Fenêtre avec le contexte, le but et les touches, une seule fois par lancement du jeu

### Sensations et confort
- `Impact` : arrêt sur image, secousse, éclaboussure ; `Lighting` et `StageLights` : lumière du concert
- Échap : pause, avec volumes, secousses, décor sombre et choix des touches (autoload `UserSettings`,
  enregistré dans `user://settings.cfg`) ; les touches dessinées suivent (`KeyCaps`)
- Manette : boutons définis dans les actions du projet

### Fin de partie
- Victoire : 10 cibles éliminées, marquées ou décrites par un indice
- Défaite : arrestation
- Relance immédiate avec une touche
- Affiche de fin : score, rang, défis, record, victimes ; P l'enregistre en image

### Choix de la partie (autoload `GameSession`)
- Fenêtre de départ, et N en fin de partie : lieu, difficulté, cibles, partie du jour (tirée de la date)
- Difficultés : `resources/difficulty_*.tres` ; barème : `resources/score_settings.tres`
- `RunStats` : bilan de la partie ; records dans `user://records.cfg`
- Niveaux `camping`, `backstage`, `parking`, `hotel` écrits par `tools/generate_levels.py` à partir de
  `level.tscn` : le relancer après une modification des éléments communs

## Étapes
Une étape = un commit. Lancer le projet et vérifier l'absence d'erreur avant de passer à la suivante.
S'arrêter après chaque étape pour que je teste.

1. Projet configuré, niveau en `TileMapLayer`, joueur qui se déplace
2. 30 PNJ qui se déplacent avec navigation
3. Meurtre, corps, vision, panique
4. `ConcertManager`, audition, déplacements de la foule
5. Appel, police, victoire, défaite, HUD
6. Porter un corps, headbang
7. Touche de debug (F1) : cônes de vision, états et rayons d'audition

## Hors prototype (ne pas développer sans demande)
Secouristes, scénario, sauvegarde de partie.
