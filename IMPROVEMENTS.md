# Idées d'amélioration

Rien de ce qui suit n'est développé : c'est une réserve d'idées à trier.

- **Effort** : S (petit), M (moyen), L (gros), par rapport aux étapes déjà réalisées.
- **★** : mes priorités.
- **(HP)** : classé « hors prototype » dans `CLAUDE.md`.

## Par où commencer

1. **Jouer et régler** : quelques parties complètes, avant d'ajouter quoi que ce soit. La police vient de
   changer : c'est elle qu'il faut surveiller en premier.
2. **Concert limité** : sans limite de temps, attendre le morceau suivant est toujours le meilleur choix.
3. **Cachettes moins sûres** : cacher un corps n'a aujourd'hui aucun risque une fois le geste fait.
4. **Score de fin de partie** : peu d'effort, et une raison de recommencer.
5. **Pogo ou slam** : l'idée la plus propre à ce jeu, une fois les règles solides.

## 1. Renforcer l'alternance morceau / silence

C'est ce qui distingue le jeu : les idées de cette partie devraient passer avant les autres.

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Pogo (HP)** : à certains moments du morceau, la fosse se déchaîne. Un meurtre dans la mêlée passe inaperçu, mais le joueur est bousculé. | Un moment fort à attendre et à préparer | L |
| **Fin de morceau annoncée** : la jauge clignote et le batteur accélère pendant les 5 dernières secondes. | Tension, et moins de défaites ressenties comme injustes | S |
| **Morceaux différents** : une ballade couvre moins le bruit, un morceau rapide attire plus de monde dans la fosse. | Chaque morceau change la tactique | M |
| **Solo de batterie** : quelques secondes de bruit au milieu d'un silence. | Une occasion courte et risquée | S |
| **Saboter la sono** : couper le son attire un technicien et vide la fosse ; relancer la musique couvre un meurtre. | Le joueur agit enfin sur le rythme | M |
| ★ **Concert limité** : le groupe joue un nombre fixe de morceaux, affiché à l'écran. Après le dernier, la foule rentre chez elle, cibles comprises. | Attendre a enfin un coût | M |
| **Rappel** : s'il reste une ou deux cibles à la fin, headbanger dans la fosse fait revenir le groupe pour un dernier morceau. | Un sursis dans le ton, et un vrai rôle pour le headbang | M |
| **Titre du morceau** : au début de chaque morceau, afficher le groupe et la chanson lus dans `bands.json`. | Les noms écrits par le joueur servent à quelque chose | S |
| **Réglages par chanson** : durée et énergie dans `bands.json`, l'énergie attirant plus ou moins de monde dans la fosse. | Chaque bande-son change la partie | M |

## 2. Rendre les corps plus intéressants

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Cachettes fouillées** : un policier appelé pour un corps disparu inspecte la cachette la plus proche. | Il faut choisir où cacher, pas seulement cacher | M |
| ★ **Cabine occupée** : un PNJ qui va aux toilettes peut ouvrir une cabine et découvrir le corps. | Les cabines, très pratiques, deviennent risquées | M |
| **Traces de sang** : porter un corps laisse des gouttes qui mènent les témoins à la cachette. | Le trajet compte autant que la destination | M |
| **Faire passer un corps pour un ivrogne** : l'asseoir au bar trompe les PNJ de loin, pas de près. | Très dans le ton, et une solution sans cachette | M |
| **Aide au portage** : afficher la touche E près d'un corps à soulever, comme pour les cachettes. | L'action se découvre sans explication | S |
| ★ **Slam** : pendant un morceau, jeter un corps dans la fosse ; la foule le porte à bout de bras et le dépose plus loin. | Absurde, très visuel, et le corps finit où l'on ne veut pas | L |
| **Signalement maintenu** : aujourd'hui, cacher un corps annule aussitôt son signalement, comme si la police le savait. Elle devrait venir et chercher. | Même règle que pour un corps déplacé | S |
| **Corps vus par la police** : un policier de passage ignore un corps que personne n'a signalé. Il devrait le ramasser. | Corrige un comportement étrange | S |

## 3. Donner de la vie à la foule

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **PNJ particuliers** : l'ivrogne que personne ne croit, le videur (HP) qui poursuit, l'influenceur qui filme tout. | Il faut observer avant d'agir | L |
| **Groupes d'amis** : un PNJ dont l'ami disparaît part à sa recherche. | Isoler une cible devient un vrai problème | M |
| **Soupçon progressif** : courir après quelqu'un ou rester près d'un corps inquiète, avant l'identification. | Moins de tout ou rien | M |
| **Panique contagieuse** : un témoin qui crie pendant un silence fait fuir ses voisins. | Des scènes de chaos, parfois utiles | M |
| **Répliques en bulles** : « C'est du faux sang ? », « Il fait un coma, laisse-le ». | De l'humour à peu de frais | S |
| **File d'attente aux toilettes** : pendant un silence, les PNJ font la queue devant les cabines. | Des cibles immobiles, mais beaucoup de témoins | M |
| **Wall of death** : la fosse s'ouvre en deux, puis se referme. | Un corps laissé au milieu devient invisible, ou très visible | L |

## 4. Plus de façons de tuer, et de s'en sortir

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Pièges du décor (HP)** : ampli qui s'effondre, pinte empoisonnée, câble électrique dans une flaque. | Meurtres à distance, sans témoin direct | L |
| **Changer de tenue** : prendre le t-shirt d'une victime fait perdre sa trace à la police. Une fois par partie. | Une seconde chance après une erreur | M |
| **Diversion** : jeter une canette pour attirer un PNJ, avec le comportement d'enquête existant. | Outil simple pour isoler une cible | S |
| **Meurtre silencieux** : dans le dos, plus lent, inaudible même pendant un silence. | Récompense la patience | M |
| **Costume de mascotte** : se cacher dedans rend méconnaissable, mais tout le monde veut une photo. | Un déguisement avec un vrai défaut | M |

## 5. Une police plus intéressante

Les policiers ne savent plus que ce qu'ils voient et ce qu'on leur dit : on peut maintenant jouer avec.

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Voir ce qu'elle croit** : une silhouette marque le dernier endroit où elle vous a vu, une jauge le temps avant l'abandon. | La nouvelle règle devient lisible | S |
| **Talkies-walkies** : un policier qui vous voit prévient ses collègues. | Trois poursuivants forment une équipe | S |
| **Tension croissante** : chaque corps trouvé ajoute une patrouille, sans que personne soit identifié. | La fin de partie se corse | M |
| **Faux témoignage** : téléphoner soi-même pour envoyer la police ailleurs. Une fois par partie. | Le joueur utilise l'appel à son tour | M |
| **Policier fan** : pendant un morceau, l'un d'eux s'arrête devant la scène et headbangue. | Drôle, et une fenêtre à saisir | S |

## 6. Donner envie de rejouer

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Score de fin** : durée, témoins, corps cachés, avec un rang (« Roadie », « Tête d'affiche », « Légende »). | Une victoire peut toujours être améliorée | S |
| **Défis** : gagner sans être vu, sans cachette, uniquement pendant les silences. | Du contenu sans nouveau niveau | S |
| **Cibles à identifier** : un indice (« crête verte, aime la bière ») à la place du marqueur. | Transforme la recherche en enquête | M |
| **Autres niveaux (HP)** : camping la nuit, coulisses, parking des bus. | De la variété, une fois les règles solides | L |
| **Niveaux de difficulté** : nombre de PNJ, portée de vision, délai de la police. | Presque tout est déjà réglable | S |
| **Affiche de fin** : une image de la soirée, façon affiche de festival, avec le rang et les chiffres. | Donne envie de la montrer | M |
| **Partie du jour** : mêmes places et mêmes cibles pour tous, à partir de la date. | On compare enfin ses scores | M |

## 7. Sensations et confort

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Impact des meurtres** : arrêt sur image très bref, légère secousse, éclaboussure. | Rend l'action principale plus satisfaisante | S |
| **Ambiance lumineuse** : projecteurs pendant les morceaux, éclairage terne pendant les silences. | La phase se lit sans regarder la jauge | M |
| **Réglage du volume** : musique et bruitages, dans la fenêtre ouverte par Échap. | Attendu par tous les joueurs | S |
| **Manette** : le jeu s'y prête bien. | Confort | S |
| **Accessibilité** : touches modifiables, secousses désactivables, repères qui ne reposent pas que sur la couleur. | Plus de joueurs à l'aise | M |

## 8. Équilibrage à vérifier en jouant

Ces points se règlent sans programmer, dans `resources/` ou dans l'inspecteur.

- **Cachettes** : 12 places pour 10 cibles. Peut-être trop généreux.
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
