# Idées d'amélioration

Rien de ce qui suit n'est développé : c'est une réserve d'idées à trier.

- **Effort** : S (petit), M (moyen), L (gros), par rapport aux étapes déjà réalisées.
- **★** : mes priorités.
- **(HP)** : classé « hors prototype » dans `CLAUDE.md`.

## Par où commencer

1. **Jouer et régler** : quelques parties complètes dans chaque lieu. Beaucoup de règles viennent de
   s'ajouter : la section 8 dit quoi surveiller.
2. **Icône et écran de démarrage** : la première image du jeu est encore celle de Godot.
3. **Mesure de l'équilibrage** : des chiffres pour régler les trois difficultés.

## 7. Nouvelles façons de tuer

Idées venues d'une joueuse. Principe : chaque lieu a ses propres dangers.

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Pousser quelqu'un** : action contextuelle, dans le dos d'une personne proche d'un danger. | Base de tous les dangers ci-dessous | M |
| ★ **Feu de camp** (camping) : y pousser quelqu'un. | Le feu n'est qu'un décor | S |
| ★ **Monte-charge ouvert** (coulisses) : y pousser quelqu'un, le corps disparaît. | Un danger propre au lieu | S |
| ★ **Bus sur cric** (parking) : le faire retomber sur quelqu'un. | Un danger propre au lieu | S |
| ★ **Chanteur qui glisse** (la fosse) : il embroche le premier rang avec son pied de micro. | Le plus drôle, et le plus « concert » | M |
| **Reflet sur les objets utilisables** : les pièges se remarquent de plus loin. | On peut finir une partie sans les voir | S |
| **Noyade** : suivre quelqu'un dans une cabine de toilettes. | Discret, le corps est déjà caché | M |
| **Groupe électrogène et bidon d'essence** : verser une traînée, puis l'allumer. | Spectaculaire ; le feu doit se propager et faire fuir la foule | L |
| **Armes à usage unique** : pied de micro, guitare, bouteille, chacune avec un défaut. | Varie le couteau sans le remplacer | M |
| **Piscine à l'acide** : dans un nouveau lieu, l'hôtel du groupe ou l'espace VIP. | Un cinquième lieu avec sa propre idée | L |

## 8. Équilibrage à vérifier en jouant

Ces points se règlent sans programmer, dans `resources/` ou dans l'inspecteur.

- **Cachettes** : 12 à 15 places selon le lieu, pour 10 cibles. Peut-être trop généreux.
- **Silences** : 15 s suffisent-elles à gêner le joueur, ou attend-il simplement le morceau suivant ?
- **Police** : 10 s avant l'arrivée laissent-elles le temps de réagir sans rendre l'alerte anodine ?
- **Poursuite** : 10 s de recherches avant d'abandonner, est-ce trop facile à attendre ?
- **Headbang** : est-il assez utile pour que l'on pense à s'en servir ?

## 9. Côté technique

| Idée | Intérêt | Effort |
|---|---|---|
| **Droits de la chanson** : vérifier les conditions de Suno avant toute publication. | Évite une mauvaise surprise | S |
| ★ **Icône et écran de démarrage** : le jeu affiche encore ceux de Godot. | La première image que l'on voit, surtout sur le web | S |
| **Tests sur GitHub** : lancer `tests/run_tests.sh` à chaque envoi avec GitHub Actions. | Une erreur se voit tout de suite | S |
| **Site en ligne** : le site est prêt, par exemple pour GitHub Pages ou itch.io. | Faire essayer le jeu avec un simple lien | S |
| **Version Windows** : un préréglage et un script d'export, comme pour Linux. | Beaucoup plus de joueurs | S |
| **Traduction anglaise** : sortir les textes de l'interface dans un fichier de traduction. | Peu de textes, donc peu de travail | S |
| **Mesure de l'équilibrage** : le robot de `tests/bot.gd` joue cent parties et compte témoins, appels et arrestations. | Régler avec des chiffres, pas au hasard | M |
