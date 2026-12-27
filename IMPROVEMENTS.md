# Idées d'amélioration

Rien de ce qui suit n'est développé : c'est une réserve d'idées à trier.

- **Effort** : S (petit), M (moyen), L (gros), par rapport aux étapes déjà réalisées.
- **★** : mes priorités.
- **(HP)** : classé « hors prototype » dans `CLAUDE.md`.

## Par où commencer

1. **Jouer et régler** : quelques parties complètes, avant d'ajouter quoi que ce soit.
2. **Fouille des cachettes** : cacher un corps n'a aujourd'hui aucun risque une fois le geste fait.
3. **Pogo** : l'idée la plus propre à ce jeu, au cœur de la mécanique morceau / silence.
4. **Score de fin de partie** : donne une raison de recommencer.

## 1. Renforcer l'alternance morceau / silence

C'est ce qui distingue le jeu : les idées de cette partie devraient passer avant les autres.

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Pogo (HP)** : à certains moments du morceau, la fosse se déchaîne. Un meurtre dans la mêlée passe inaperçu, mais le joueur est bousculé. | Un moment fort à attendre et à préparer | L |
| **Fin de morceau annoncée** : la jauge clignote et le batteur accélère pendant les 5 dernières secondes. | Tension, et moins de défaites ressenties comme injustes | S |
| **Morceaux différents** : une ballade couvre moins le bruit, un morceau rapide attire plus de monde dans la fosse. | Chaque morceau change la tactique | M |
| **Solo de batterie** : quelques secondes de bruit au milieu d'un silence. | Une occasion courte et risquée | S |
| **Saboter la sono** : couper le son attire un technicien et vide la fosse ; relancer la musique couvre un meurtre. | Le joueur agit enfin sur le rythme | M |

## 2. Rendre les corps plus intéressants

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Cachettes fouillées** : un policier appelé pour un corps disparu inspecte la cachette la plus proche. | Il faut choisir où cacher, pas seulement cacher | M |
| ★ **Cabine occupée** : un PNJ qui va aux toilettes peut ouvrir une cabine et découvrir le corps. | Les cabines, très pratiques, deviennent risquées | M |
| **Traces de sang** : porter un corps laisse des gouttes qui mènent les témoins à la cachette. | Le trajet compte autant que la destination | M |
| **Faire passer un corps pour un ivrogne** : l'asseoir au bar trompe les PNJ de loin, pas de près. | Très dans le ton, et une solution sans cachette | M |
| **Aide au portage** : afficher la touche E près d'un corps à soulever, comme pour les cachettes. | L'action se découvre sans explication | S |

## 3. Donner de la vie à la foule

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **PNJ particuliers** : l'ivrogne que personne ne croit, le videur (HP) qui poursuit, l'influenceur qui filme tout. | Il faut observer avant d'agir | L |
| **Groupes d'amis** : un PNJ dont l'ami disparaît part à sa recherche. | Isoler une cible devient un vrai problème | M |
| **Soupçon progressif** : courir après quelqu'un ou rester près d'un corps inquiète, avant l'identification. | Moins de tout ou rien | M |
| **Panique contagieuse** : un témoin qui crie pendant un silence fait fuir ses voisins. | Des scènes de chaos, parfois utiles | M |
| **Répliques en bulles** : « C'est du faux sang ? », « Il fait un coma, laisse-le ». | De l'humour à peu de frais | S |

## 4. Plus de façons de tuer, et de s'en sortir

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Pièges du décor (HP)** : ampli qui s'effondre, pinte empoisonnée, câble électrique dans une flaque. | Meurtres à distance, sans témoin direct | L |
| **Changer de tenue** : prendre le t-shirt d'une victime fait perdre sa trace à la police. Une fois par partie. | Une seconde chance après une erreur | M |
| **Diversion** : jeter une canette pour attirer un PNJ, avec le comportement d'enquête existant. | Outil simple pour isoler une cible | S |
| **Meurtre silencieux** : dans le dos, plus lent, inaudible même pendant un silence. | Récompense la patience | M |

## 5. Donner envie de rejouer

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Score de fin** : durée, témoins, corps cachés, avec un rang (« Roadie », « Tête d'affiche », « Légende »). | Une victoire peut toujours être améliorée | S |
| **Défis** : gagner sans être vu, sans cachette, uniquement pendant les silences. | Du contenu sans nouveau niveau | S |
| **Cibles à identifier** : un indice (« crête verte, aime la bière ») à la place du marqueur. | Transforme la recherche en enquête | M |
| **Autres niveaux (HP)** : camping la nuit, coulisses, parking des bus. | De la variété, une fois les règles solides | L |
| **Niveaux de difficulté** : nombre de PNJ, portée de vision, délai de la police. | Presque tout est déjà réglable | S |

## 6. Sensations et confort

| Idée | Intérêt | Effort |
|---|---|---|
| ★ **Impact des meurtres** : arrêt sur image très bref, légère secousse, éclaboussure. | Rend l'action principale plus satisfaisante | S |
| ★ **Premiers pas expliqués** : les touches affichées pendant les premières secondes. | On peut faire essayer le jeu sans rester à côté | S |
| **Ambiance lumineuse** : projecteurs pendant les morceaux, éclairage terne pendant les silences. | La phase se lit sans regarder la jauge | M |
| **Réglage du volume** : musique et bruitages, dans la fenêtre ouverte par Échap. | Attendu par tous les joueurs | S |
| **Manette** : le jeu s'y prête bien. | Confort | S |
| **Accessibilité** : touches modifiables, secousses désactivables, repères qui ne reposent pas que sur la couleur. | Plus de joueurs à l'aise | M |

## 7. Équilibrage à vérifier en jouant

Ces points se règlent sans programmer, dans `resources/` ou dans l'inspecteur.

- **Cachettes** : 12 places pour 10 cibles. Peut-être trop généreux.
- **Silences** : 15 s suffisent-elles à gêner le joueur, ou attend-il simplement le morceau suivant ?
- **Attente** : si le plus sûr est de ne rien faire, il faudra une limite, par exemple un nombre de morceaux.
- **Police** : 10 s avant l'arrivée laissent-elles le temps de réagir sans rendre l'alerte anodine ?
- **Headbang** : est-il assez utile pour que l'on pense à s'en servir ?

## 8. Côté technique

| Idée | Intérêt | Effort |
|---|---|---|
| **Nom du jeu** : `CLAUDE.md` indique encore « titre à définir ». | Mosh Pit Murder semble déjà choisi | S |
| **Droits de la chanson** : vérifier les conditions de Suno avant toute publication. | Évite une mauvaise surprise | S |
