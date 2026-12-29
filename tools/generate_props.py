#!/usr/bin/env python3
"""Dessine les cachettes et la console dans assets/props/.

Attention : relancer ce script écrase les PNG, y compris les retouches faites à la main.
Chaque planche de cachette contient trois images côte à côte : vide, entamée, pleine.
"""
import random
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from generate_sprites import write_png  # noqa: E402

COLORS = {
    "o": "1a1420", "g": "4f9c86", "G": "3d8270", "d": "2a5c50", "w": "dfe4e0", "v": "b0b8b4",
    "r": "d04838", "l": "58c060", "b": "7a0c1a", "B": "b01c2c", "s": "f0c09c", "k": "24202c",
    "m": "5f7a48", "M": "4c643a", "n": "3a4e2e", "h": "7a9660", "y": "e0b030", "c": "4a4652",
    "E": "d07838", "F": "a85828", "H": "884420", "4": "f8a0c8", "5": "c87098", "1": "2c4a5c", "2": "3a6478", "3": "8ac0d0",
    "C": "35323e", "e": "8a8694", "f": "2c2834", "t": "7a3a48", "T": "5c2834", "p": "4a6aa0",
}

CABIN = [
    [
        "..oooooooooooo..", ".owwwwwwwwwwwwo.", "owwwwwwwwwwwwwwo", "ovvvvvvvvvvvvvvo",
        "oooooooooooooooo", "oGGddddddddddGGo", "oGGdggggggggdGGo", "oGGdgdgdgdggdGGo",
        "oGGdgdgdgdggdGGo", "oGGdggggggggdGGo", "oGGdggggggggdGGo", "oGGdggwwwwggdGGo",
        "oGGdggwoowggdGGo", "oGGdggwwwwggdGGo", "oGGdggwoowggdGGo", "oGGdggggggggdGGo",
        "oGGdgggggglldGGo", "oGGdgggggglldGGo", "oGGdggggggggdGGo", "oGGdggggggggdGGo",
        "oGGdggggggggdGGo", "oGGdggggggggdGGo", "oGGddddddddddGGo", "oGGGGGGGGGGGGGGo",
        "oddddddddddddddo", "oooooooooooooooo",
    ],
]
# Occupée : verrou rouge, et quelque chose coule sous la porte.
CABIN.append([row.replace("ll", "rr") for row in CABIN[0]])
CABIN[1][21:] = ["oGGdgbggbbggdGGo", "oGGddbddbbdddGGo", "oGGGGbbGbbbGGGGo", "oddddbbbbbbbdddo",
                 "ooooobBbbBbooooo"]
# Une cabine ne contient qu'un corps : l'image « entamée » ne sert que si on augmente sa capacité.
CABIN.append(CABIN[1])

BIN_FRONT = [
    "oooooooooooooooooooooooooooooooo",
    "ohhhhhhhhhhhhhhhhhhhhhhhhhhhhhho",
    "ommmmmmmmmmmmmmmmmmmmmmmmmmmmmmo",
    "omMmmmMmmmmMmmmmmmmMmmmmMmmmmMmo",
    "omMmmmMmmmmMmyyyyymMmmmmMmmmmMmo",
    "omMmmmMmmmmMmyoyoymMmmmmMmmmmMmo",
    "omMmmmMmmmmMmyyoyymMmmmmMmmmmMmo",
    "omMmmmMmmmmMmyoyoymMmmmmMmmmmMmo",
    "omMmmmMmmmmMmyyyyymMmmmmMmmmmMmo",
    "omMmmmMmmmmMmmmmmmmMmmmmMmmmmMmo",
    "onnnnnnnnnnnnnnnnnnnnnnnnnnnnnno",
    "oooooooooooooooooooooooooooooooo",
    "..okko....................okko..",
    "..oooo....................oooo..",
]
BIN_OPEN = [
    "..oooooooooooooooooooooooooooo..",
    ".onnnnnnnnnnnnnnnnnnnnnnnnnnnno.",
    ".onMMMMMMMMMMMMMMMMMMMMMMMMMMno.",
    ".onMMMMMMMMMMMMMMMMMMMMMMMMMMno.",
    ".onnnnnnnnnnnnnnnnnnnnnnnnnnnno.",
    "oooooooooooooooooooooooooooooooo",
    "okkkkkkkkkkkkkkkkkkkkkkkkkkkkkko",
    "okkkkkkkkkkkkkkkkkkkkkkkkkkkkkko",
]
BIN_CLOSED = [
    "................................",
    "................................",
    "................................",
    "..oooooooooooooooooooooooooooo..",
    ".onhhhhhhhhhhhhhhhhhhhhhhhhhhno.",
    "onnMMMMMMMMMMMMMMMMMMMMMMMMMMnno",
    "onnMMMMMMMMMMMMMMMMMMMMMMMMMMnno",
    "onnnnnnnnnnnnnnnnnnnnnnnnnnnnnno",
]
def stamp(rows, art, x0, y0):
    grid = [list(row) for row in rows]
    for y, row in enumerate(art):
        for x, key in enumerate(row):
            if key != ".":
                grid[y0 + y][x0 + x] = key
    return ["".join(row) for row in grid]


def mirror(rows):
    return [row + row[::-1] for row in rows]


CASE_FRONT = stamp(mirror([
    "oeeooooooooooooo",
    "oecccccccccccccc",
    "occcccccoooocccc",
    "occcccccoeeocccc",
    "oCCCCCCCoeeoCCCC",
    "oCCCCCCCooooCCCC",
    "oCCCCCCCCCCCCCCC",
    "oeCCCCCCCCCCCCCC",
    "oeeooooooooooooo",
    ".okko...........",
]), ["w.w.w", ".www."], 5, 6)
CASE_OPEN = mirror([
    ".ooooooooooooooo",
    "oeeccccccccccccc",
    "oeCCCCCCCCCCCCCC",
    "oeCCCCCCCCCCCCCC",
    "oooooooooooooooo",
    "ottTttTttTttTttT",
    "oTTTTTTTTTTTTTTT",
])
CASE_CLOSED = ["." * 32] * 3 + mirror([
    ".ooooooooooooooo",
    "oeeccccccccccccc",
    "oecccccccccccccc",
    "oecccccccccccccc",
])

BOOTS = ["oo..oo", "okooko", "okkokk", "oppopp"]
ARM = ["osso", "osso", "ssss", "s.ss"]

DUMPSTER = [
    BIN_OPEN + BIN_FRONT,
    stamp(stamp(BIN_OPEN + BIN_FRONT, BOOTS, 20, 4), ["bb", "bB", ".b"], 21, 8),
    stamp(stamp(BIN_CLOSED + BIN_FRONT, ARM, 5, 8), ["bb.b", "bB.b", ".b.."], 22, 8),
]
FLIGHT_CASE = [
    CASE_OPEN + CASE_FRONT,
    stamp(CASE_OPEN + CASE_FRONT, BOOTS, 22, 3),
    stamp(stamp(CASE_CLOSED + CASE_FRONT, ARM, 24, 7), ["bbb", ".bB", ".b."], 5, 7),
]


DESK_ON = [
    "..oooooooooooooooooooooooooooo..",
    ".oeeeeeeeeeeeeeeeeeeeeeeeeeeeeo.",
    ".ocCCCCCCCCCCCCCCCCCCCCCCCCCCco.",
    ".ocClClClCyCyCrCrClClClCyCyCCco.",
    ".ocCCCCCCCCCCCCCCCCCCCCCCCCCCco.",
    ".ocCvCCvCCvCCvCCvCCvCCvCCvCCCco.",
    ".ocCkCCvCCkCCvCCkCCkCCvCCkCCCco.",
    ".ocCkCCkCCkCCkCCvCCkCCkCCvCCCco.",
    ".ocCCCCCCCCCCCCCCCCCCCCCCCCCCco.",
    "oeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeo",
    "oooooooooooooooooooooooooooooooo",
    ".okkkkkkkkkkkkkkkkkkkkkkkkkkkko.",
    ".okCCCCCCCCCCCCCCCCCCCCCCCCCCko.",
    ".okCCCCCCCCCCCwCwCCCCCCCCCCCCko.",
    ".okCCCCCCCCCCCCwCCCCCCCCCCCCCko.",
    ".okCCCCCCCCCCCwCwCCCCCCCCCCCCko.",
    ".okCCCCCCCCCCCCCCCCCCCCCCCCCCko.",
    ".okkkkkkkkkkkkkkkkkkkkkkkkkkkko.",
    ".oooooooooooooooooooooooooooooo.",
    "..oo........................oo..",
]
# Coupée : tous les voyants sont éteints.
DESK_OFF = [row if y != 3 else row.translate(str.maketrans("lyr", "kkk"))
            for y, row in enumerate(DESK_ON)]


AMP = mirror([
    "oooooooo", "oeeeeeee", "ocCCCCCC", "ocCyCrCC", "oooooooo", "okkkkkkk", "okkCCCCk", "okCkkkkC",
    "okCkccck", "okCkckkk", "okCkccck", "okCkkkkC", "okkCCCCk", "okkkkkkk", "okkCCCCk", "okCkkkkC",
    "okCkccck", "okCkccck", "okCkkkkC", "okkCCCCk", "okkkkkkk", "oooooooo",
])
AMP_STANDING = ["." * 40 + row for row in AMP]
# Tombé vers la gauche, éventré.
AMP_FALLEN = ["." * 56] * 8 + [
    "....y......r............................................",
    "..y.oooooooooooooooooooooooooooooo......................",
    "....okkkCCCCkkkkCCCCkkkooeeccccceo..w...................",
    ".y..okCCkkkkCCCCkkkkCCkooeCCCyCCeo.w....................",
    "....okCkkccckCCkccckkCkooeCCCCCCeow.w...................",
    "..r.okCkccwcckkccwcckCkooeCCCrCCeoo.....................",
    "....okCkkccckCCkccckkCkooeCCCCCCeo.....y................",
    "....okCCkkkkCCCCkkkkCCkooeCCCCCCeo......................",
    "..y.okkkCCCCkkkkCCCCkkkooeccccceeo..r...................",
    "....oooooooooooooooooooooooooooooo......................",
    "......y.......r..........y..............................",
] + ["." * 56] * 3
FUSE_BOX = [
    "oooooooooooooo", "oeeeeeeeeeeeeo", "oecccccccccceo", "oeccccyyccccDo".replace("D", "e"),
    "oecccyyccccceo", "oeccyyyyccccDo".replace("D", "e"), "oeccccyyccccDo".replace("D", "e"),
    "oecccyyccccceo", "oecccccccccceo", "oeccoooocccceo", "oeccokrocccceo", "oeccoooocccceo",
    "oeeeeeeeeeeeeo", "oooooooooooooo", ".oo........oo.",
]
FUSE_BOX_ON = [row.replace("okro", "olko") for row in FUSE_BOX]
PINT = ["ooooo..", "owwwoo.", "oyyyo.o", "oyyyo.o", "oyyyoo.", "oyyyo..", "ooooo.."]
PINT_POISONED = [row.replace("y", "l") for row in PINT]
COSTUME = mirror([
    ".oo.....", "owwo....", "owwwo...", ".owwoooo", "..o44444", ".o444444", ".o44ww44", ".o44wo44",
    "..o4444w", "..o54www", "...ooooo", "..o44444", ".o444444", ".o455444", ".o455www", ".o455www",
    ".o444444", "..o55555", "...ooooo",
])
PUDDLE_W, PUDDLE_H = 48, 20


def puddle(phase):
    """Flaque ovale ; phases 1 et 2 : parcourue d'étincelles."""
    rows = []
    for y in range(PUDDLE_H):
        row = ""
        for x in range(PUDDLE_W):
            r = ((x - 23.5) / 24) ** 2 + ((y - 9.5) / 10) ** 2 + 0.12 * ((x * 7 + y * 13) % 5) / 5
            key = "." if r > 1 else "1" if r > 0.72 else "2"
            if key == "2" and (x + 2 * y) % 17 == 0:
                key = "3"
            if phase and key != "." and (x * 3 + y * (5 if phase == 1 else 11)) % 19 < 2:
                key = "y" if (x + y) % 2 else "w"
            row += key
        rows.append(row)
    return rows


def sheet(frames):
    def rgba(key):
        if key == ".":
            return (0, 0, 0, 0)
        return tuple(int(COLORS[key][i:i + 2], 16) for i in (0, 2, 4)) + (255,)

    width = len(frames[0][0])
    for frame in frames:
        for row in frame:
            assert len(row) == width, (len(row), row)
    return [[rgba(key) for frame in frames for key in frame[y]] for y in range(len(frames[0]))]


def canvas(width, height):
    return [["."] * width for _ in range(height)]


def tent(fill):
    """Tente canadienne vue de face ; « fill » : 0 fermée, 1 entrouverte, 2 pleine."""
    c = canvas(36, 28)
    for y in range(28):
        half = 2 + y * 15 // 27
        for x in range(18 - half, 18 + half):
            edge = x in (18 - half, 18 + half - 1) or y in (0, 27)
            c[y][x] = "o" if edge else "E" if x < 18 else "F"
            if not edge and y % 9 == 8:
                c[y][x] = "F" if x < 18 else "H"
    opening = [0, 3, 5][fill]
    for y in range(9, 27):
        width = max(1, opening * (y - 8) // 18)
        for x in range(18 - width, 18 + width):
            c[y][x] = "k"
    for y in range(9, 27):
        c[y][18 - max(1, opening * (y - 8) // 18) - 1] = "o"
    if fill:
        for x, key in zip(range(14, 22), "pppbBkoo"):
            c[25][x] = key
        c[26][15:22] = list("bBBbbBb")
    if fill == 2:
        c[24][15:21] = list("ssbppp")
    return ["".join(row) for row in c]


def bus(fill):
    """Bus de tournée vu de côté ; la soute s'ouvre quand on y met quelqu'un."""
    c = canvas(80, 40)
    for y in range(2, 36):
        for x in range(80):
            if (x in (0, 79) and y in (2, 35)):
                continue
            edge = x in (0, 79) or y in (2, 35)
            c[y][x] = "o" if edge else "b" if y > 21 else "k"
    for x in range(2, 78):
        c[3][x] = c[4][x] = "c"
        c[22][x] = "y"
    for x0 in range(4, 72, 11):
        for y in range(8, 18):
            for x in range(x0, x0 + 9):
                c[y][x] = "2" if (x + y) % 9 else "3"
    # Tête de mort peinte sur le flanc.
    skull = ["..www..", ".wwwww.", ".wkwkw.", ".wwwww.", "..wkw.."]
    for dy, row in enumerate(skull):
        for dx, key in enumerate(row):
            if key != ".":
                c[24 + dy][8 + dx] = key
    for x0 in (14, 58):
        for y in range(30, 40):
            for x in range(x0, x0 + 11):
                r = (x - x0 - 5) ** 2 + (y - 34.5) ** 2
                if r <= 28:
                    c[y][x] = "e" if r < 5 else "o"
    for x in range(30, 54):
        for y in range(24, 34):
            edge = x in (30, 53) or y in (24, 33)
            c[y][x] = "o" if edge else ("B" if fill == 0 else "k")
    if fill:
        for i in range(fill):
            y = 31 - i * 3
            c[y][33:51] = list("ssspppppppppkktttt")
            c[y + 1][33:51] = list("bbkbBbkkbbbkkkbkbb")
    for y in range(25, 28):
        c[y][1] = "y"
        c[y][78] = "r"
    return ["".join(row) for row in c]


def lift(is_up):
    """Monte-charge de scène, au ras du sol : cage ouverte sur le noir, ou plateau remonté."""
    c = canvas(48, 26)
    for y in range(26):
        for x in range(48):
            border = min(x, 47 - x, y, 25 - y)
            if border == 0:
                c[y][x] = "o"
            elif border < 4:
                c[y][x] = "y" if (x + y) // 4 % 2 else "k"
            elif border == 4:
                c[y][x] = "o"
            elif is_up:
                c[y][x] = "C" if (x - 5) % 10 == 9 else "e" if y == 5 else "c"
            else:
                # Paroi du fond éclairée, puis le noir.
                c[y][x] = "c" if y < 7 else "C" if y < 10 else "o"
    if is_up:
        for y, row in ((11, "..BB...B."), (12, ".BBBBb.."), (13, "bBBbBBB.b"), (14, "..bBBb")):
            for x, key in enumerate(row):
                if key != ".":
                    c[y][19 + x] = key
    else:
        # Câbles de levage.
        for y in range(5, 14):
            c[y][15] = c[y][32] = "e"
    return ["".join(row) for row in c]


def jacked_bus(has_fallen):
    """Bus en réparation : soulevé par un cric à droite, puis retombé."""
    recolor = str.maketrans({"b": "1", "B": "2", "k": "f"})
    body = [row.translate(recolor) for row in bus(0)]
    # Roue de droite démontée.
    for y in range(29, 40):
        row = list(body[y])
        for x in range(57, 70):
            row[x] = "." if y > 35 else "o"
        body[y] = "".join(row)
    lift_height = 0 if has_fallen else 6
    c = canvas(96, 46)
    for y, row in enumerate(body):
        for x, key in enumerate(row):
            if key != ".":
                c[y + 6 - lift_height][x] = key
    if has_fallen:
        jack = ["....................", "...oooooo...........", "..oyyoyyyoooo.......", "..oooooooeeeooo....."]
        x0, y0 = 76, 42
    else:
        jack = ["oooooo..........", ".oyyo.........oo", ".oyyo.......ooeo", ".oyyo.....ooeeo.", ".oyyooooooeeoo..",
                ".oyyoeeeeeoo....", ".oyyoooooo......", "oyyyyo..........", "oyyyyyo.........", "ooooooo........."]
        x0, y0 = 70, 36
    for dy, row in enumerate(jack):
        for dx, key in enumerate(row):
            if key != "." and x0 + dx < 96:
                c[y0 + dy][x0 + dx] = key
    # Roue démontée, posée contre le flanc.
    if not has_fallen:
        return ["".join(row) for row in c]
    for x, y in ((3, 45), (9, 44), (72, 45), (58, 44), (64, 45)):
        c[y][x] = "3"
    return ["".join(row) for row in c]


def cable_reel(is_pulled):
    """Touret du câble de micro, au pied de la scène : plein, puis vidé d'un coup sec."""
    c = canvas(18, 16)
    for y in range(16):
        for x in range(18):
            r = (x - 8.5) ** 2 + (y - 7) ** 2
            if r <= 49:
                c[y][x] = "o" if r > 36 else "E" if r > 9 and not is_pulled else "H" if r > 9 else "e"
            if not is_pulled and 9 < r <= 36 and int(r) % 7 < 2:
                c[y][x] = "F"
    c[7][8] = c[7][9] = "k"
    c[14][2:16] = list("oooooooooooooo")
    c[15][3:15] = list("oo........oo")
    return ["".join(row) for row in c]


FUEL_CAN = [
    "..ooo...", ".o...oo.", "oooooooo", "orrrrrro", "orrwwrro", "orrwwrro", "orrrrrro", "orrrrrro",
    "oooooooo",
]


def generator(state):
    """Groupe électrogène avec son bidon, sans, puis carbonisé."""
    c = canvas(38, 22)
    for y in range(3, 19):
        for x in range(28):
            edge = x in (0, 27) or y in (3, 18)
            c[y][x] = "o" if edge else "y" if y < 7 else "c" if y < 9 else "C"
    for y in range(10, 17):
        for x in range(3, 13):
            c[y][x] = "k" if y % 2 else "e"
    for y in range(10, 16):
        for x in range(16, 25):
            c[y][x] = "o" if x in (16, 24) or y in (10, 15) else "k"
    c[12][18] = "l"
    c[12][20] = "r"
    c[13][22] = "w"
    # Pot d'échappement et patins.
    for y in range(0, 4):
        c[y][4] = c[y][6] = "o"
        c[y][5] = "e"
    for x in (3, 4, 5, 22, 23, 24):
        c[19][x] = c[20][x] = "o"
    if state == 0:
        for dy, row in enumerate(FUEL_CAN):
            for dx, key in enumerate(row):
                if key != ".":
                    c[12 + dy][30 + dx] = key
    rows = ["".join(row) for row in c]
    if state == 2:
        rows = [row.translate(str.maketrans("yceClrw", "Ckckkkk")) for row in rows]
        rows = [row if y > 7 else row[:9] + "...." + row[13:] for y, row in enumerate(rows)]
    return rows


FUEL = [
    "...HHHHHH.....", ".HHFFFFFFHHH..", "HHFF5FFFFFFHH.", "HFFFFFFFF4FFHH", ".HHFFFFFFFFFHH", "...HHHHFFHHH..",
]


def flame(phase):
    rows = [
        "......y.....", ".....yy...y.", "..y..yry....", "....yrry....", "....yrrry...", "...yrrrry...",
        "...yrwwry...", "..yrwwwrry..", "..yrwwwwry..", ".yrrwwwwrry.", ".yrrwwwrrry.", "..yrrrrrry..",
        "...yyyyyy...",
    ]
    return rows if phase == 0 else [row[::-1] for row in rows]


def pool(is_acid, phase):
    """Piscine vue de dessus : margelle, paroi du fond, eau qui ondule ou acide qui bouillonne."""
    c = canvas(128, 64)
    water, light, wall = ("l", "h", "m") if is_acid else ("2", "3", "1")
    for y in range(64):
        for x in range(128):
            border = min(x, 127 - x, y, 63 - y)
            if border == 0:
                key = "o" if (min(x, 127 - x) > 1 or min(y, 63 - y) > 1) else "."
            elif border < 6:
                key = "v" if x % 16 == 0 or y % 16 == 0 or border == 5 else "w"
            elif y < 12:
                key = wall if (x + y) % 8 else "o"
            else:
                key = water
                wave = (x + 3 * phase + (y // 6) * 11) % 23
                if y % 6 == 2 and wave < 6:
                    key = light
                if is_acid and (x * 13 + y * 29 + phase * 47) % 157 == 0:
                    key = "w"
            c[y][x] = key
    # Échelle.
    for x in (100, 107):
        for y in range(1, 18):
            c[y][x] = "e"
    for y in (6, 10, 14):
        for x in range(101, 107):
            c[y][x] = "e"
    return ["".join(row) for row in c]


# Eau devant un baigneur : cache tout sous les épaules.
SWIM = [
    "....3w3www3w3w3.....", "..33222222222233w...", ".32222222222222223..", "32222222222222222223",
] + ["22222222222222222222"] * 6 + [".222222222222222222.", "..2222222222222222.."]
BONES = [
    ".ooooo..................", "owwwwwo..oo..oo..oo..oo.", "owkwkwoooowoowoowoooowwo", "owwkwwwwwwwwwwwwwwwwwwo.",
    "owwwwwoooowoowoowoooowwo", ".okwko...oo..oo..oo..oo.", "..ooo...................",
]


def acid_barrel(is_empty):
    c = canvas(16, 20)
    for y in range(20):
        for x in range(1, 15):
            edge = x in (1, 14) or y in (0, 19)
            c[y][x] = "o" if edge else "n" if y in (5, 14) else "h" if x < 4 else "M" if x > 11 else "m"
    for dy, row in enumerate(["ooooo", "oyyyo", "oykyo", "oyyyo", "oykyo", "ooooo"]):
        for dx, key in enumerate(row):
            c[7 + dy][5 + dx] = key
    for x in range(3, 13):
        c[1][x] = c[2][x] = "k" if is_empty else "l"
    if not is_empty:
        c[3][11] = c[4][11] = c[5][11] = "l"
    return ["".join(row) for row in c]


MIC_STAND = [
    ".ooo................o.",
    "oeweoooooooooooooooooo",
    "oeeeocececececececececo"[:22],
    ".ooo................o.",
]
GUITAR = [
    "...ooo..............oo",
    "..orrro.oo........ooco",
    ".orrrrrorooooooooooeco",
    ".orrcrrrrrkkkkkkkkkkco",
    ".orrcrrrrrooooooooooeo",
    ".orrrrrorro.......ooco",
    "..orrro.oo..........oo",
    "...ooo................",
]
BOTTLE = [
    ".........ooo",
    "oooooooooogo",
    "ogggwwggggyo",
    "oGGGwwGGGGyo",
    "oooooooooogo",
    ".........ooo",
]


def campfire(phase):
    rows = [
        "........................", "...........y............", "..........yy.....y......",
        "....y.....yry...........", ".........yrry...........", ".........yrrry..........",
        "........yrrrry..........", "........yrwwry..........", ".......yrwwwrry.........",
        "...o...yrwwwwry...o.....", "..oeo.oyrrwwrryo.oeo....", ".oeeoooTtrrrrtTTooeeo...",
        "..ooeeoTTtttTTTToeeoo...", "....ooeeoooooooeeoo.....", "......oooeeeeeooo.......",
        ".........ooooo..........",
    ]
    return rows if phase == 0 else [
        row[::-1] if i < 9 else row for i, row in enumerate(rows)]


def bush(state):
    """Buisson de deux tuiles : vide, entamé, plein (des bottes dépassent), puis les yeux du joueur."""
    grid = canvas(32, 26)
    lumps = [(7, 17, 7, 7), (24, 17, 7, 7), (16, 11, 10, 9), (12, 18, 9, 7), (21, 18, 8, 7)]
    inside = {(x, y) for x in range(32) for y in range(26) for cx, cy, rx, ry in lumps
              if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}
    leaves = random.Random(7)
    for x, y in sorted(inside):
        edge = any((x + dx, y + dy) not in inside for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        light = y + leaves.randint(-3, 3) + abs(x - 13) // 3
        grid[y][x] = "o" if edge else "h" if light < 8 else "m" if light < 14 else (
            "M" if light < 20 else "n")
    rows = ["".join(row) for row in grid]
    if state == 3:
        return stamp(rows, ["ooooooooo", "owwooowwo", "owkooowko", "ooooooooo"], 11, 12)
    if state:
        rows = stamp(rows, ["bb.b", ".bB.", "..b."], 8, 17)
    if state == 2:
        rows = stamp(rows, BOOTS, 19, 21)
    return rows


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "props")
    props = {"cabin": CABIN, "dumpster": DUMPSTER, "flight_case": FLIGHT_CASE,
             "sound_desk": [DESK_ON, DESK_OFF], "amp": [AMP_STANDING, AMP_FALLEN],
             "fuse_box": [FUSE_BOX, FUSE_BOX_ON], "pint": [PINT, PINT_POISONED],
             "costume": [COSTUME], "puddle": [puddle(0), puddle(1), puddle(2)],
             "tent": [tent(i) for i in range(3)], "bus": [bus(i) for i in range(3)],
             "bush": [bush(i) for i in range(4)],
             "campfire": [campfire(0), campfire(1)],
             "cable_reel": [cable_reel(False), cable_reel(True)],
             "mic_stand": [MIC_STAND], "guitar": [GUITAR], "bottle": [BOTTLE],
             "generator": [generator(i) for i in range(3)], "fuel_can": [FUEL_CAN],
             "fuel": [FUEL], "flame": [flame(0), flame(1)],
             "pool": [pool(False, 0), pool(False, 1), pool(True, 0), pool(True, 1)],
             "swim": [SWIM, [row.replace("2", "l").replace("3", "h") for row in SWIM]], "bones": [BONES],
             "acid_barrel": [acid_barrel(False), acid_barrel(True)],
             "lift": [lift(False), lift(True)],
             "jacked_bus": [jacked_bus(False), jacked_bus(True)]}
    for name, frames in props.items():
        write_png(target / f"{name}.png", sheet(frames))
    print(f"{len(props)} objets dessinés dans {target}")


if __name__ == "__main__":
    main()
