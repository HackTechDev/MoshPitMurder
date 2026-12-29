#!/usr/bin/env python3
"""Construit les niveaux camping, coulisses, parking et hôtel dans scenes/level/, à partir de level.tscn.

Attention : relancer ce script écrase ces quatre scènes, y compris les retouches faites dans
l'éditeur. Les éléments communs (HUD, police, foule, fenêtres) sont recopiés de level.tscn.
"""
import base64
import random
import re
import struct
from pathlib import Path

LEVELS = Path(__file__).resolve().parent.parent / "scenes" / "level"
W, H = 40, 23
GRASS = [((0, 0), 40), ((0, 1), 40), ((1, 1), 12), ((2, 1), 4), ((3, 1), 4), ((4, 1), 1)]
MUD = [((3, 0), 10), ((5, 1), 10), ((6, 1), 3), ((7, 1), 1), ((8, 1), 1)]
PLANKS = [((4, 0), 10), ((9, 1), 10), ((8, 3), 2)]
TILES = [((6, 0), 12), ((8, 2), 1), ((9, 2), 1)]
CLEAN_TILES = [((6, 0), 1)]
ASPHALT = [((9, 0), 1)]
FRONTS = [((0, 3), 12), ((1, 3), 1), ((2, 3), 1), ((3, 3), 1)]


class Map:
    def __init__(self, seed, ground):
        self.random = random.Random(seed)
        self.ground, self.walls = {}, {}
        self.fill(0, 0, W, H, ground)
        for x in range(W):
            self.walls[x, 0] = self.pick(FRONTS)
            if not 18 <= x <= 21:
                self.walls[x, 22] = (1, 0)
        for y in range(H):
            self.walls[0, y] = self.walls[39, y] = (1, 0)
        self.fill(18, 21, 22, 23, [((8, 0), 1)])

    def pick(self, choices):
        return self.random.choices([c for c, _ in choices], [w for _, w in choices])[0]

    def fill(self, x0, y0, x1, y1, choices):
        for x in range(x0, x1):
            for y in range(y0, y1):
                self.ground[x, y] = self.pick(choices)

    def pit(self, x0, y0, x1, y1):
        """Boue avec ses bords, de (x0, y0) inclus à (x1, y1) exclu."""
        self.fill(x0, y0, x1, y1, MUD)
        for x in range(x0, x1):
            self.ground[x, y0], self.ground[x, y1 - 1] = (1, 2), (6, 2)
        for y in range(y0, y1):
            self.ground[x0, y], self.ground[x1 - 1, y] = (3, 2), (4, 2)
        self.ground[x0, y0], self.ground[x1 - 1, y0] = (0, 2), (2, 2)
        self.ground[x0, y1 - 1], self.ground[x1 - 1, y1 - 1] = (5, 2), (7, 2)

    def stage(self, center):
        """Petite scène de dix tuiles de large, contre le mur du haut."""
        x0 = center - 5
        for i in range(10):
            self.walls[x0 + i, 1] = (0, 4)
            self.walls[x0 + i, 2] = self.walls[x0 + i, 3] = (2, 0)
            self.walls[x0 + i, 4] = (5, 3) if i in (1, 8) else (6, 3) if i in (4, 6) else (4, 3)
        self.walls[center - 1, 1], self.walls[center, 1] = (1, 4), (2, 4)
        for i in (0, 1, 8, 9):
            self.walls[x0 + i, 2], self.walls[x0 + i, 3] = (3, 4), (3, 5)
        for dx in (0, 1):
            for dy in (0, 1):
                self.walls[center - 1 + dx, 2 + dy] = (4 + dx, 4 + dy)

    def bar(self, x0, x1):
        """Comptoir contre le mur du haut, servi par le bas."""
        for x in range(x0, x1):
            self.walls[x, 1] = (7, 5) if x % 3 else (8, 5)
            self.walls[x, 2] = (7, 4) if x % 2 else (5, 0)

    def wall(self, x0, y0, x1, y1):
        """Cloison : dessus sombre, façade sur la dernière ligne."""
        for x in range(x0, x1):
            for y in range(y0, y1):
                self.walls[x, y] = self.pick(FRONTS) if y == y1 - 1 else (1, 0)

    def cabins(self, rows):
        """Mur de droite des toilettes ; les cabines sont des objets posés entre les tuiles."""
        for y in range(min(rows) - 1, max(rows) + 2):
            if y not in rows:
                self.walls[38, y] = (1, 0)


def encode(cells):
    data = struct.pack("<H", 0)
    for (x, y), (ax, ay) in sorted(cells.items(), key=lambda c: (c[0][1], c[0][0])):
        data += struct.pack("<hhHHHH", x, y, 0, ax, ay, 0)
    return base64.b64encode(data).decode()


def replace(text, pattern, value):
    result, count = re.subn(pattern, lambda m: m[1] + value, text, count=1, flags=re.S)
    assert count == 1, pattern
    return result


def build(name, level_map, spots, positions, zones, center, weapons, root="", nodes="", resources="",
          night=""):
    text = (LEVELS / "level.tscn").read_text()
    # Pas de deuxième scène avec les mêmes identifiants.
    text = re.sub(r" unique_id=\d+", "", text)
    for layer, cells in (("Ground", level_map.ground), ("Obstacles", level_map.walls)):
        text = replace(text, r'(\[node name="%s" type="TileMapLayer".*?tile_map_data = )'
                             r'PackedByteArray\("[^"]*"\)' % layer,
                       f'PackedByteArray("{encode(cells)}")')
    # Le chanteur ne tombe que dans la fosse : chaque lieu a son propre danger.
    text, count = re.subn(r'\[node name="SingerTrap" .*?\n\n', "", text, flags=re.S)
    assert count == 1
    text = re.sub(r'\[ext_resource [^\n]*id="(18_singer_trap|13_singer_dive)"\]\n', "", text)
    text = text.replace('dive_sheet = ExtResource("13_singer_dive")\n', "")
    # Les rondes suivent le plan de la fosse, ses buissons aussi.
    text = re.sub(r'\[node name="TargetRoutes" .*?(?=\[node name="PoliceDispatcher")', "", text,
                  flags=re.S)
    text = re.sub(r'\[sub_resource type="Curve2D" .*?\n\n', "", text, flags=re.S)
    text = re.sub(r'\[ext_resource [^\n]*id="(14_bush|25_route)"\]\n', "", text)
    # Un groupe électrogène seulement là où l'on donne sa place.
    if "Generator" not in positions:
        text, count = re.subn(r'\[node name="Generator" .*?\n\n', "", text, flags=re.S)
        assert count == 1
        text = re.sub(r'\[ext_resource [^\n]*id="18_generator"\]\n', "", text)
    for node, (kind, x, y) in zip(("WeaponA", "WeaponB"), weapons):
        text = replace(text, r'(\[node name="%s" [^\n]*\n)position = [^\n]*\nweapon = [^\n]*' % node,
                       f'position = Vector2({x}, {y})\nweapon = ExtResource("24_{kind}")')
    # Cachettes : toutes celles du niveau d'origine sont remplacées.
    text = re.sub(r'\[node name="\w+" parent="Entities/HidingSpots" instance=.*?\n\n', "", text,
                  flags=re.S)
    listing = "".join(
        f'[node name="{spot}" parent="Entities/HidingSpots" instance=ExtResource("{kind}")]\n'
        f"position = Vector2({x}, {y})\n\n" for spot, kind, x, y in spots)
    text = text.replace('[node name="SoundDesk"', listing + '[node name="SoundDesk"')
    for node, (x, y) in positions.items():
        text = replace(text, r'(\[node name="%s" [^\n]*\n(?:(?!\[node).)*?position = )'
                             r"Vector2\([^)]*\)" % node, f"Vector2({x}, {y})")
    for node, dx, y in (("Drummer", 0, -39), ("Guitarist", -40, -12), ("Bassist", 40, -12),
                        ("Singer", -20, -10)):
        text = replace(text, r'(\[node name="%s" [^\n]*\nposition = )Vector2\([^)]*\)' % node,
                       f"Vector2({center + dx}, {y})")
    for zone, (x0, y0, x1, y1, fx, fy) in zones.items():
        for key, value in (("left", x0), ("top", y0), ("right", x1), ("bottom", y1)):
            text = replace(text, r'(\[node name="%s" type="ReferenceRect".*?offset_%s = )[\d.]+'
                           % (zone, key), f"{value}.0")
        text = replace(text, r'(\[node name="%s" type="ReferenceRect".*?facing = )Vector2\([^)]*\)'
                       % zone, f"Vector2({fx}, {fy})")
    text = replace(text, r'(\[node name="StageLights".*?position = )Vector2\([^)]*\)',
                   f"Vector2({center}, 18)")
    if night:
        text = text.replace('script = ExtResource("21_lighting")\n',
                            f'script = ExtResource("21_lighting")\nbase_color = {night}\n', 1)
    text = text.replace('script = ExtResource("3_level")\n',
                        'script = ExtResource("3_level")\n' + root, 1)
    text = text.replace("\n[sub_resource", resources + "\n[sub_resource", 1)
    if nodes:
        text = text.replace('[node name="Player"', nodes + '[node name="Player"', 1)
    (LEVELS / f"{name}.tscn").write_text(text)


def scene(kind):
    return f'[ext_resource type="PackedScene" path="res://scenes/level/{kind}.tscn" id="20_{kind}"]\n'


def cabins(rows):
    return [(f"Cabin{i + 1}", "14_cabin", 616, (y + 1) * 16) for i, y in enumerate(rows)]


def camping():
    m = Map(1, GRASS)
    m.stage(9)
    m.pit(4, 5, 15, 11)
    m.bar(24, 32)
    m.fill(23, 3, 33, 6, PLANKS)
    m.fill(33, 11, 39, 18, TILES)
    rows = (12, 14, 16)
    m.cabins(rows)
    tents = [("Tent1", 72, 256), ("Tent2", 136, 304), ("Tent3", 216, 240), ("Tent4", 440, 232),
             ("Tent5", 488, 304), ("Tent6", 376, 160)]
    build("camping", m,
          cabins(rows) + [(n, "20_tent", x, y) for n, x, y in tents],
          {"SoundDesk": (272, 112), "AmpTrap": (258, 80), "CableTrap": (440, 120),
           "PoisonTrap": (456, 42), "MascotCostume": (560, 24), "Player": (320, 280),
           "Generator": (568, 324)},
          {"Pit": (72, 90, 232, 172, 0, -1), "Bar": (388, 56, 508, 92, 0, -1),
           "Toilets": (536, 184, 600, 280, 1, 0)}, 144,
          [("guitar", 344, 256), ("bottle", 512, 88)],
          root="vision_factor = 0.75\n",
          resources=scene("tent") + scene("campfire"),
          night="Color(0.5, 0.52, 0.78, 1)",
          nodes='[node name="Campfire" parent="Entities" instance=ExtResource("20_campfire")]\n'
                "position = Vector2(320, 224)\n\n")


def backstage():
    m = Map(2, PLANKS)
    m.stage(30)
    m.fill(24, 5, 36, 10, PLANKS)
    m.bar(3, 11)
    # Loges à gauche, couloir au milieu, réserve à droite : des ouvertures d'au moins trois tuiles.
    m.wall(1, 9, 5, 11)
    m.wall(9, 9, 15, 11)
    m.wall(14, 1, 15, 6)
    m.wall(19, 9, 26, 11)
    m.wall(30, 9, 34, 11)
    m.wall(12, 15, 13, 22)
    m.wall(27, 15, 28, 18)
    m.fill(33, 11, 39, 20, TILES)
    rows = (12, 14, 16, 18)
    m.cabins(rows)
    build("backstage", m,
          cabins(rows) + [("FlightCase1", "14_flight_case", 288, 32),
                          ("FlightCase2", "14_flight_case", 32, 352),
                          ("FlightCase3", "14_flight_case", 480, 352),
                          ("FlightCase4", "14_flight_case", 336, 192),
                          ("Dumpster", "14_dumpster", 224, 352)],
          {"SoundDesk": (232, 232), "AmpTrap": (602, 90), "CableTrap": (160, 216),
           "PoisonTrap": (104, 42), "MascotCostume": (32, 184), "Player": (320, 280)},
          {"Pit": (392, 90, 572, 136, 0, -1), "Bar": (56, 56, 168, 100, 0, -1),
           "Toilets": (536, 184, 600, 312, 1, 0)}, 480,
          [("guitar", 440, 196), ("mic_stand", 184, 88)],
          resources=scene("stage_lift"),
          nodes='[node name="StageLift" parent="Entities" instance=ExtResource("20_stage_lift")]\n'
                "position = Vector2(384, 252)\n\n")


def parking():
    m = Map(3, ASPHALT)
    m.stage(20)
    m.pit(14, 5, 27, 10)
    m.bar(1, 10)
    m.fill(1, 3, 11, 6, PLANKS)
    rows = (6, 8, 10, 12)
    m.cabins(rows)
    # Places de stationnement.
    for x in (4, 11, 27, 34):
        for y in range(11, 20):
            m.ground[x, y] = (9, 3)
    m.fill(33, 5, 39, 14, TILES)
    buses = [("Bus1", 120, 224), ("Bus2", 120, 304), ("Bus3", 432, 224), ("Bus4", 520, 304)]
    build("parking", m,
          cabins(rows) + [(n, "20_bus", x, y) for n, x, y in buses],
          {"SoundDesk": (464, 112), "AmpTrap": (438, 84), "CableTrap": (240, 200),
           "PoisonTrap": (88, 42), "MascotCostume": (560, 24), "Player": (376, 296),
           "Generator": (348, 192)},
          {"Pit": (232, 90, 424, 156, 0, -1), "Bar": (40, 56, 152, 92, 0, -1),
           "Toilets": (536, 88, 600, 216, 1, 0)}, 320,
          [("mic_stand", 440, 176), ("bottle", 152, 100)],
          resources=scene("bus") + scene("jacked_bus"),
          nodes='[node name="JackedBus" parent="Entities" instance=ExtResource("20_jacked_bus")]\n'
                "position = Vector2(272, 264)\n\n")


def hotel():
    """Hôtel du groupe : concert privé au bord de la piscine."""
    m = Map(4, CLEAN_TILES)
    m.stage(9)
    m.fill(3, 5, 16, 11, PLANKS)
    m.bar(24, 34)
    m.fill(23, 3, 35, 6, PLANKS)
    m.fill(1, 15, 12, 21, GRASS)
    m.fill(28, 17, 39, 21, GRASS)
    rows = (10, 12, 14)
    m.cabins(rows)
    build("hotel", m,
          cabins(rows) + [("Dumpster", "14_dumpster", 128, 352),
                          ("FlightCase1", "14_flight_case", 480, 352),
                          ("FlightCase2", "14_flight_case", 272, 32)],
          {"SoundDesk": (216, 232), "AmpTrap": (258, 80), "CableTrap": (496, 136),
           "PoisonTrap": (456, 42), "MascotCostume": (600, 24), "Player": (320, 296)},
          {"Pit": (72, 90, 232, 172, 0, -1), "Bar": (388, 56, 540, 92, 0, -1),
           "Toilets": (536, 152, 600, 248, 1, 0)}, 144,
          [("bottle", 552, 88), ("guitar", 56, 280)],
          resources=scene("pool") + scene("acid_barrel"),
          nodes='[node name="Pool" parent="Entities" instance=ExtResource("20_pool")]\n'
                "position = Vector2(368, 160)\n\n"
                '[node name="AcidBarrel" parent="Entities" node_paths=PackedStringArray("pool") '
                'instance=ExtResource("20_acid_barrel")]\n'
                'position = Vector2(480, 240)\npool = NodePath("../Pool")\n\n')


if __name__ == "__main__":
    camping()
    backstage()
    parking()
    hotel()
    print(f"4 niveaux écrits dans {LEVELS}")
