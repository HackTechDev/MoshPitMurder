<h1><img src="docs/images/logo.png" alt="Mosh Pit Murder"></h1>

Un jeu d'infiltration en pixel art, vu de dessus, dans un festival de metal. Vous êtes le tueur caché dans le public : éliminez vos dix cibles sans vous faire arrêter. Humour noir et violence de dessin animé.

![Le festival vu de dessus : le groupe sur scène, le public dans la fosse, le bar à gauche et les toilettes à droite](docs/images/concert.webp)

## Le principe

Tout repose sur l'alternance entre morceaux et silences :

- **Morceau (40 s)** : le public est dans la fosse et personne n'entend les meurtres. Il suffit de ne pas être vu.
- **Silence (15 s)** : la foule part au bar et aux toilettes, et chaque meurtre s'entend.

Après huit morceaux, le public rentre chez lui : une cible qui s'en va, c'est perdu.

| | |
|---|---|
| ![Quatre témoins paniquent autour du tueur et de sa victime](docs/images/meurtre.webp) | ![Le tueur porte un corps devant une benne](docs/images/cachette.webp) |
| **Évitez les témoins.** Qui vous voit s'enfuit, puis appelle la police. Rattrapez-le avant la fin de son appel. | **Cachez les corps.** Dans une benne, une cabine de toilettes ou un buisson, par exemple. Attention aux traces de sang. |
| ![Trois policiers courent derrière le tueur](docs/images/poursuite.webp) | ![La foule se presse au bar pendant un silence](docs/images/silence.webp) |
| **Semez la police.** Elle court là où elle vous a vu, cherche, puis abandonne. | **Ayez l'air normal.** De loin, un policier ne reconnaît pas un spectateur qui secoue la tête. |

## Choisir sa partie

La fenêtre de départ propose cinq lieux (la fosse, le camping la nuit, les coulisses, le parking des
bus, l'hôtel et sa piscine), trois difficultés, des cibles marquées ou décrites par un indice, et une partie du jour identique
pour tous. L'affiche de fin donne le rang, du simple spectateur à la légende.

| | |
|---|---|
| ![Le camping la nuit, avec ses tentes et son feu de camp](docs/images/camping.webp) | ![Les coulisses, divisées par des cloisons](docs/images/coulisses.webp) |
| **Le camping.** La nuit, on voit moins loin. On se réchauffe au feu, dos tourné. | **Les coulisses.** Des cloisons coupent la vue. Attention au monte-charge ouvert. |
| ![Le parking et ses bus de tournée](docs/images/parking.webp) | ![L'hôtel et sa piscine, au pied d'une petite scène](docs/images/hotel.webp) |
| **Le parking.** Les soutes des bus servent de cachettes. L'un d'eux tient sur un cric. | **L'hôtel.** Une piscine, des baigneurs, et un bidon mal étiqueté. |

![L'affiche de fin : rang Roadie, score, chiffres de la soirée et victimes](docs/images/affiche.webp)

## Les rondes et les buissons de la fosse

Dans la fosse, chaque cible suit sa ronde : les mêmes arrêts, dans le même ordre, avec ou sans musique.
Observez-la, puis attendez-la à un endroit isolé.

Les buissons cachent un corps, ou vous : E pour entrer, E ou une direction pour sortir. Tapi, vous êtes
invisible et vous pouvez attaquer qui passe à portée. Mais impossible d'y entrer sous les yeux d'un
poursuivant, et la police peut fouiller le buisson.

## Tuer avec le décor

Un reflet signale les objets utilisables avec E.

| | |
|---|---|
| ![Le chanteur tombe de scène au-dessus du premier rang](docs/images/chanteur.webp) | ![Une traînée d'essence en feu devant la fosse](docs/images/feu.webp) |
| **La fosse.** Tirez sur le câble du micro : le chanteur embroche le premier rang. | **L'essence.** Versez, allumez, courez. |
| ![Des baigneurs dans une piscine devenue verte](docs/images/piscine.webp) | ![Le tueur derrière une personne qui se réchauffe au feu de camp](docs/images/pousser.webp) |
| **La piscine.** Il ne restera que les os. | **Le feu de camp.** Une petite poussée suffit. |

- **Pousser** : de dos, dans le feu de camp, le monte-charge, la flaque sous tension ou la piscine acide.
- **Faire tomber** : l'ampli de la fosse, ou le bus sur cric du parking.
- **Noyer** : suivre quelqu'un dans une cabine de toilettes. Le corps y est déjà caché.
- **Mettre le feu** : prendre le bidon du groupe électrogène, appuyer sur E pour verser en marchant, encore
  sur E pour s'arrêter, puis sur E près de la traînée pour l'allumer. Et s'éloigner.
- **Armes à usage unique**, avec Espace : le pied de micro porte loin mais ralentit, la guitare frappe
  trois personnes mais s'entend, la bouteille est discrète mais vous couvre de sang.
- **Dissoudre** : à l'hôtel, le bidon de produit rend la piscine acide pour ses baigneurs.

## Les touches

| Touche | Action |
|---|---|
| Flèches ou ZQSD | Se déplacer |
| Espace | Tuer une personne au contact |
| A (maintenue, dans le dos) | Étrangler : silencieux, mais très visible |
| E | Porter, poser ou cacher un corps ; se cacher dans un buisson ; se servir d'un objet du décor ; pousser quelqu'un, de dos, dans un danger |
| C | Lancer une canette pour attirer les curieux |
| T (près d'un corps) | Changer de tenue, une fois par partie |
| V (à l'arrêt) | Faux témoignage, une fois par partie : envoyer la police à l'autre bout du festival |
| F (maintenue, à l'arrêt) | Headbang : se fondre dans le public |
| R | Recommencer |
| N / P (en fin de partie) | Choisir une autre partie / Enregistrer l'affiche |
| Échap | Pause : volumes, confort, choix des touches, autre partie, quitter |
| F1 | Debug : cônes de vision, états et rayon d'audition |

![La fenêtre de départ rappelle le contexte, le but et les touches](docs/images/depart.webp)

## À la manette

Stick ou croix : se déplacer. A : tuer, B : headbang, X : porter ou utiliser, Y : étrangler. LB : tenue,
RB : canette, Back : faux appel. Start : pause. En fin de partie, stick droit enfoncé : recommencer,
stick gauche enfoncé : autre partie.

## Lancer le jeu

Il faut [Godot 4.7](https://godotengine.org/download). Ouvrez `project.godot` dans l'éditeur et appuyez sur F5, ou, en ligne de commande :

```
git clone https://github.com/HackTechDev/MoshPitMurder.git
cd MoshPitMurder
godot --import
godot
```

`godot` désigne ici votre exécutable Godot.

## Ajouter vos chansons

Copiez vos MP3 dans le dossier `bands`, puis créez-y un fichier `bands.json` :

```json
{
	"groupes": [
		{
			"name": "Mon groupe",
			"style": "Black metal",
			"chansons": ["morceau1.mp3", "morceau2.mp3"]
		}
	]
}
```

Une chanson peut aussi préciser son titre, la durée du morceau en secondes et son énergie, de 0 (ballade) à 1 (déchaînée). Plus elle est énergique, plus la fosse se remplit :

```json
{"fichier": "morceau1.mp3", "titre": "Morceau un", "duree": 45, "energie": 0.9}
```

Un autre groupe joue à chaque morceau, et une longue chanson reprend là où elle s'était arrêtée. Le nom du groupe et le titre restent affichés pendant tout le morceau. Le style choisit aussi les musiciens : s'il contient « death », « black » ou « doom », le groupe a ses propres dessins.

![Quatre groupes sur la même scène : le thrash et son chanteur à tête de bouc, le black metal aux visages peints, le doom en robes de moines, le death et sa goule](docs/images/groupes.webp)

Vos chansons remplacent les extraits fournis avec le jeu. Dans la version exportée, ce dossier est à côté de l'exécutable. La version web ne peut pas le lire.

## Exporter et tester

Ces scripts se lancent sous Linux. Indiquez votre exécutable dans la variable `GODOT_BIN` ; les exports demandent aussi les modèles d'exportation de Godot.

```
export GODOT_BIN=/chemin/vers/godot
tools/export_linux.sh      # dans build/linux/, avec le dossier bands/
tools/export_windows.sh    # dans build/windows/, avec le dossier bands/
tools/export_web.sh        # dans build/web/
tests/run_tests.sh         # tests automatiques
```

Voir aussi [les tests](tests/README.md) et [les idées d'amélioration](IMPROVEMENTS.md).

## Licence

Le jeu est sous [licence MIT](LICENSE), sauf les extraits de chansons (`assets/audio/music/`) : créées avec Suno, elles restent soumises aux conditions de ce service.
