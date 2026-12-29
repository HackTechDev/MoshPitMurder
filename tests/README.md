# Tests automatiques

```
tests/run_tests.sh                     # tous les tests
tests/run_tests.sh kill police         # seulement ceux-là
tests/run_tests.sh --window ui         # avec affichage, captures dans build/tests/
tests/run_tests.sh --pack build/web/index.pck   # sur un export
```

Les journaux vont dans `build/tests/`, ignoré par git. Le script renvoie 1 en cas d'échec.
Le fichier `.gdignore` masque ce dossier dans l'éditeur Godot et l'exclut des exports.

| Test | Ce qu'il vérifie |
|---|---|
| `kill` | Meurtre, vision des PNJ, panique, enquête, audition |
| `police` | Appels, arrivée, poursuite, arrestation, ramassage, victoire, relance |
| `cop`, `ear` | Ce que le policier voit, ce qu'il entend |
| `trail` | Corps déplacé ou inaccessible, poursuite perdue puis abandonnée |
| `nooks` | Aucun recoin où la police ne peut pas atteindre le joueur |
| `settings` | Réglages qui dépendent les uns des autres |
| `intro` | Fenêtre de départ : contexte, but et touches |
| `bodies` | Fouille, cabines, traces de sang, faux ivrogne, slam |
| `crowd_life` | Personnalités, amis, soupçon, panique contagieuse, file d'attente, wall of death |
| `tricks` | Pièges, meurtre silencieux, canette, changement de tenue, costume |
| `hazards` | Pousser quelqu'un, et les dangers propres à chaque lieu |
| `routes` | Rondes des cibles de la fosse, buissons où le joueur se cache |
| `fuel` | Bidon d'essence, traînée, feu et explosion du groupe électrogène |
| `pool` | Baignade, acide versé dans la piscine de l'hôtel |
| `weapons` | Noyade, armes à usage unique, reflet sur les objets |
| `patrol` | Silhouette, radio, patrouilles, faux témoignage, policier fan |
| `levels` | Chaque niveau : foule, zones, cachettes et objets accessibles, arrestation |
| `session` | Choix de la partie, score, défis, records, indices, partie du jour, affiche |
| `comfort` | Impact, lumières, volumes, touches modifiables, manette |
| `carry`, `hide` | Porter un corps, headbang, cachettes |
| `sprites`, `band` | Animations des personnages et du groupe |
| `bands` | Chansons du dossier `bands/` : lecture, reprise, fichiers refusés |
| `concert` | Pogo, solo, ballade, console, nombre de morceaux, rappel et départ du public |
| `audio` | Musique, foule et bruitages (déclenchement, pas qualité sonore) |
| `ui`, `quit_dialog`, `debug_overlay` | Interface, confirmation de sortie, affichage F1 |
| `close` | Fermeture du jeu sans erreur, en temps réel |
| `bot` | Parties jouées au hasard : aucune erreur attendue (0 contrôle affiché) |

À lancer à la main, leurs mesures se lisent dans le journal : `sim` (déplacements pendant 90 s),
`crowd` (répartition de la foule), `massacre` (tout le monde est tué).

Écrire un test : partir de `ui.gd`, utiliser `ok("nom", condition)`, terminer par `quit()`, puis
ajouter son nom à `ALL_TESTS` dans `run_tests.sh`. Les tests dépendent de valeurs d'équilibrage :
en changer une peut demander de les adapter.
