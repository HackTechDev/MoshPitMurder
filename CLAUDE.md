# Jeu d'infiltration dans un festival Metal (titre à définir)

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
scenes/   player/ npc/ level/ ui/
scripts/  autoload/ player/ npc/ level/ ui/
resources/
assets/   sprites/ tiles/ audio/
```

## Prototype : la petite scène
Un seul écran : une scène, une fosse, un bar, des toilettes, une sortie.
Graphismes provisoires : rectangles colorés de 16x24. Pas de pixel art définitif à ce stade.

### Joueur (`CharacterBody2D`)
- Déplacement 8 directions
- Tuer : au contact, avec un délai de récupération
- Porter / poser un corps : vitesse réduite, très suspect si vu
- Headbang : paraît innocent, à l'arrêt uniquement

### PNJ (`CharacterBody2D` + `NavigationAgent2D`), 30 au départ
Machine à états, un script par état :
`WANDER`, `WATCH_SHOW`, `DRINK`, `SLEEP`, `INVESTIGATE`, `PANIC`, `CALL_POLICE`, `DEAD`

- Vision : distance, puis angle, puis raycast contre les murs
- Vérifications de vision étalées sur plusieurs frames (environ 5 par seconde et par PNJ)
- Voit un meurtre : `PANIC`, puis `CALL_POLICE`, le tueur est **identifié**
- Voit un corps : `INVESTIGATE`, puis `CALL_POLICE`, le tueur **n'est pas identifié**
- Un témoin éliminé avant la fin de son appel annule cet appel

### Concert (autoload `ConcertManager`)
- Cycle : morceau 40 s, silence 15 s (réglables)
- Signaux : `song_started`, `song_ended`
- Rayon d'audition d'un meurtre : 0 pendant un morceau, 120 px pendant un silence
- Un PNJ qui entend un meurtre passe en `INVESTIGATE` vers la source
- Pendant un morceau, une majorité de PNJ va dans la fosse ; pendant un silence, ils vont au bar
  et aux toilettes
- Jauge du morceau en cours toujours visible à l'écran

### Police
- Arrive par la sortie 10 s après la fin d'un appel
- Tueur identifié : poursuite, arrestation au contact
- Tueur non identifié : ramasse le corps, puis repart

### Fin de partie
- Victoire : 10 cibles marquées éliminées
- Défaite : arrestation
- Relance immédiate avec une touche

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
Pogo, pièges, sécurité, secouristes, autres niveaux, scénario, pixel art définitif, menus, sauvegarde.
