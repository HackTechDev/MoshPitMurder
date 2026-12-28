#!/usr/bin/env python3
"""Dessine les tuiles 16x16 du décor dans assets/tiles/festival_tiles.png.

Attention : relancer ce script écrase le PNG, y compris les retouches faites à la main.
La position de chaque tuile (voir ATLAS) est utilisée par le TileSet : ne pas la changer.
"""
import random
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from generate_sprites import write_png  # noqa: E402

SIZE = 16
COLUMNS = 10
OUTLINE = "1a1420"


class Tile:
    def __init__(self, fill=None):
        self.p = [[fill] * SIZE for _ in range(SIZE)]

    def px(self, x, y, color):
        if 0 <= x < SIZE and 0 <= y < SIZE:
            self.p[y][x] = color

    def rect(self, x, y, w, h, color):
        for j in range(y, y + h):
            for i in range(x, x + w):
                self.px(i, j, color)

    def box(self, x, y, w, h, fill, line=OUTLINE):
        self.rect(x, y, w, h, line)
        self.rect(x + 1, y + 1, w - 2, h - 2, fill)

    def art(self, x, y, rows, colors):
        for j, row in enumerate(rows):
            for i, key in enumerate(row):
                if key != ".":
                    self.px(x + i, y + j, colors[key])

    def speckle(self, seed, colors, count):
        rng = random.Random(seed)
        for _ in range(count):
            x, y, color = rng.randrange(SIZE), rng.randrange(SIZE), rng.choice(colors)
            self.px(x, y, color)
            if rng.random() < 0.5:
                self.px((x + 1) % SIZE, y, color)


# --- Sols ----------------------------------------------------------------------------------

def grass(seed, detail=None):
    t = Tile("3e4f38")
    t.speckle(seed, ["46583f", "374732"], 16)
    if detail == "tufts":
        for x, y in ((3, 4), (10, 9), (5, 12)):
            t.art(x, y, ["a.a", "aba", ".b."], {"a": "566b49", "b": "4b5f41"})
    elif detail == "flowers":
        for x, y, c in ((4, 5, "c8b860"), (11, 3, "b8b0c0"), (9, 11, "c8b860")):
            t.art(x, y, [".a.", "aba", ".a."], {"a": c, "b": "8a7038"})
    elif detail == "pebbles":
        for x, y in ((3, 10), (11, 5)):
            t.art(x, y, [".aa.", "abbb", ".cc."], {"a": "7a7a78", "b": "62625f", "c": "2f3c2b"})
    elif detail == "cup":
        t.art(5, 6, ["ooooo.", "oawwwo", "oawwwo", "ooooo."],
              {"o": "2a3426", "a": "a83440", "w": "b8b4a8"})
    return t


MUD, MUD_LIGHT, MUD_DARK = "50443f", "5a4d47", "463a36"


def mud(seed, detail=None):
    t = Tile(MUD)
    t.speckle(seed, [MUD_LIGHT, MUD_DARK], 18)
    if detail == "steps":
        for x, y in ((3, 3), (9, 8)):
            t.art(x, y, ["aa", "aa", "..", "aa"], {"a": "3d322f"})
    elif detail == "puddle":
        t.art(3, 5, ["..aaaaa..", ".abbbbbaa", "abbcbbbba", ".aabbbaa.", "...aaa..."],
              {"a": "3d322f", "b": "4a4c58", "c": "6a7080"})
    elif detail == "ticket":
        t.art(9, 4, ["ooo.", "awao", "aaao", ".oo."], {"o": "3d322f", "a": "b8a070", "w": "7a3038"})
        t.art(3, 11, ["aba"], {"a": "8a8a88", "b": "62625f"})
    return t


def mud_edge(seed, left=False, right=False, top=False, bottom=False):
    """Bord irrégulier entre la boue et l'herbe."""
    t, g, rng = mud(seed), grass(seed + 50), random.Random(seed)
    widths = [rng.choice((2, 3, 3, 4)) for _ in range(SIZE)]
    for y in range(SIZE):
        for x in range(SIZE):
            depths = []
            if left:
                depths.append(x - widths[y])
            if right:
                depths.append(SIZE - 1 - x - widths[y])
            if top:
                depths.append(y - widths[x])
            if bottom:
                depths.append(SIZE - 1 - y - widths[x])
            depth = min(depths)
            if depth < 0:
                t.px(x, y, g.p[y][x])
            elif depth == 0:
                t.px(x, y, "3d3a30")
    return t


def planks(base, light, dark, seed, vertical=False):
    t = Tile(base)
    rng = random.Random(seed)
    for row in range(4):
        y = row * 4
        t.rect(0, y + 3, SIZE, 1, dark)
        joint = (3 + row * 7 + seed * 5) % SIZE
        t.rect(joint, y, 1, 3, dark)
        for _ in range(2):
            t.rect(rng.randrange(12), y + rng.randrange(3), rng.randrange(2, 5), 1, light)
    if vertical:
        t.p = [list(row) for row in zip(*t.p)]
    return t


def bar_floor(seed, stain=False):
    t = planks("5c4836", "655040", "4a392b", seed)
    if stain:
        t.art(5, 6, [".aaa.", "a...a", "a...a", ".aaa."], {"a": "4a392b"})
    return t


def toilet_floor(detail=None):
    t = Tile("6f8388")
    for y in (0, 8):
        for x in (0, 8):
            t.rect(x, y, 7, 7, "788d92" if (x + y) % 16 == 0 else "72868b")
            t.rect(x, y, 7, 1, "82979b")
    for i in range(SIZE):
        t.px(i, 7, "5a6c70")
        t.px(i, 15, "5a6c70")
        t.px(7, i, "5a6c70")
        t.px(15, i, "5a6c70")
    if detail == "puddle":
        t.art(3, 5, ["..aaaa..", ".abbbbaa", "abcbbbba", ".aabbaa.", "...aa..."],
              {"a": "667a58", "b": "8a9a50", "c": "a8b468"})
    elif detail == "paper":
        t.art(2, 9, ["wwwww..", "vvvvwww", ".....vv"], {"w": "d8dcd8", "v": "b0b8b8"})
    return t


def exit_floor():
    t = Tile("44464a")
    t.speckle(9, ["4c4e53", "3c3e42"], 14)
    for row in range(2):
        t.art(4, 2 + row * 7, ["a......a", "aa....aa", ".aa..aa.", "..aaaa..", "...aa..."],
              {"a": "4fae62"})
    return t


# --- Murs ----------------------------------------------------------------------------------

WALL_TOP, WALL_LIGHT, WALL_DARK = "35303c", "423c4a", "28242e"


def wall_top():
    t = Tile(WALL_TOP)
    t.speckle(21, [WALL_LIGHT, WALL_DARK], 10)
    return t


def wall_front(decor=None):
    t = Tile("5a4448")
    t.rect(0, 0, SIZE, 4, WALL_TOP)
    t.rect(0, 0, SIZE, 1, WALL_LIGHT)
    t.rect(0, 4, SIZE, 1, OUTLINE)
    for row in range(3):
        y = 5 + row * 4
        t.rect(0, y + 3, SIZE, 1, "3a2c32")
        for x in range(row % 2 * 4, SIZE, 8):
            t.rect(x, y, 1, 3, "3a2c32")
        t.rect(2 + row * 4, y, 3, 1, "6a5256")
    t.rect(0, 15, SIZE, 1, OUTLINE)
    if decor == "poster_skull":
        t.box(3, 5, 10, 10, "c8bc98", "2a2028")
        t.art(5, 7, [".kkkk.", "kwkkwk", "kkkkkk", ".kwwk.", "rrrrrr"],
              {"k": "2a2028", "w": "c8bc98", "r": "a83440"})
    elif decor == "poster_bolt":
        t.box(3, 5, 10, 10, "383050", "2a2028")
        t.art(6, 6, ["..yy", ".yy.", "yyyy", "..yy", ".yy.", ".y.."], {"y": "d8b040"})
    elif decor == "lamp":
        t.art(6, 6, [".oo.", "oyyo", "oyyo", ".oo."], {"o": OUTLINE, "y": "f0c860"})
        t.rect(5, 11, 6, 1, "8a6a50")
    return t


# --- Scène ---------------------------------------------------------------------------------

def stage():
    return planks("6e4c34", "7a563b", "553a29", 3)


def stage_front(decor=None):
    t = stage()
    t.rect(0, 6, SIZE, 1, "8e6848")
    t.rect(0, 7, SIZE, 9, "211c28")
    t.rect(0, 7, SIZE, 1, OUTLINE)
    for x in range(1, SIZE, 4):
        t.rect(x, 9, 1, 6, "2e2836")
    t.rect(0, 15, SIZE, 1, OUTLINE)
    if decor == "light":
        t.box(4, 3, 8, 6, "4a4652")
        t.rect(6, 4, 4, 3, "e05848")
        t.rect(7, 4, 2, 1, "f8c0a0")
    elif decor == "monitor":
        t.art(2, 1, ["..oooooooo..", ".okkkkkkkko.", "okdkdkdkdkko", "okkdkdkdkdko",
                     "okdkdkdkdkko", "oooooooooooo"], {"o": OUTLINE, "k": "3a3642", "d": "24202a"})
    elif decor == "mic":
        t.rect(7, 0, 1, 5, "8a8a94")
        t.rect(5, 5, 5, 1, OUTLINE)
    return t


def curtain(seed=0, emblem=None):
    t = Tile("4a1c2c")
    for x in range(0, SIZE, 4):
        t.rect(x, 0, 1, SIZE, "38141f")
        t.rect(x + 2, 0, 1, SIZE, "5c2436")
    t.rect(0, 14, SIZE, 1, "2a0f18")
    t.rect(0, 15, SIZE, 1, "553a29")
    skull = [
        "w..............................w",
        "ww............................ww",
        ".www........wwwwwwww........www.",
        "..wwwww...wwwwwwwwwwww...wwwww..",
        "...wwwwwwwwwwwwwwwwwwwwwwwwww...",
        "......wwwwwkkwwwwwwkkwwwww......",
        ".........wwkkkwwwwkkkww.........",
        ".........wwwkkwwwwkkwww.........",
        "..........wwwwwkkwwwww..........",
        "...........wwwwwwwwww...........",
        "............wkwkkwkw............",
        "............wkwkkwkw............",
    ]
    if emblem is not None:
        t.art(0, 1, [row[emblem * 16:emblem * 16 + 16] for row in skull],
              {"w": "d8cca8", "k": "2a0f18"})
    return t


def amp(top):
    """Mur d'amplis : deux tuiles superposées."""
    t = stage()
    if top:
        t.rect(0, 0, SIZE, SIZE, OUTLINE)
        t.rect(1, 1, 14, 4, "2e2a34")
        t.rect(2, 2, 12, 2, "b89848")
        for x in (3, 5, 7, 9):
            t.px(x, 3, OUTLINE)
        t.px(12, 2, "e04838")
        t.rect(1, 6, 14, 10, "33303a")
        for y in range(7, 16, 2):
            for x in range(2 + (y // 2) % 2, 14, 2):
                t.px(x, y, "4a4652")
    else:
        t.rect(0, 0, SIZE, 15, OUTLINE)
        t.rect(1, 0, 14, 13, "33303a")
        for cx in (4, 11):
            t.art(cx - 2, 3, [".ooo.", "okkko", "okdko", "okkko", ".ooo."],
                  {"o": OUTLINE, "k": "54505e", "d": "8a8694"})
        t.rect(1, 12, 14, 1, "24202a")
    return t


DRUMS = [
    "..yyyyyy................yyyyyy..",
    ".yYYYYYYy..............yYYYYYYy.",
    "..yyyyyy................yyyyyy..",
    "....s....oooooo..oooooo....s....",
    "....s...owwwwwwoowwwwwwo...s....",
    "....s...oWWWWWWooWWWWWWo...s....",
    "....s...orrrrrroorrrrrro...s....",
    "....s...oRrrrrroorrrrrRo...s....",
    "....s....oooooo..oooooo....s....",
    "....s......s........s......s....",
    "..oooooo..oooooooooooo..oooooo..",
    ".owwwwwwoowwwwwwwwwwwwoowwwwwwo.",
    ".oWWWWWWowwwwwwwwwwwwwwoWWWWWWo.",
    ".orrrrrrowwwwwkkkkwwwwwworrrrro.",
    ".orrrrrowwwwwkkwwkkwwwwwworrrro.",
    ".orrrrrowwwwwkwwwwkwwwwwworrrro.",
    ".oRrrrrowwwwwkkwwkkwwwwwworrrRo.",
    ".oRrrrrrowwwwwkkkkwwwwwworrrrRo.",
    "..oooooooWwwwwwwwwwwwwWoooooooo.",
    "...s..s.oWWwwwwwwwwwwWWo.s..s...",
    "...s..s..ooWWWWWWWWWWoo..s..s...",
    "..s....s...oooooooooo...s....s..",
]


def drums(column, row):
    t = stage()
    colors = {"o": OUTLINE, "y": "a88830", "Y": "e0c050", "s": "7a7a84", "w": "e0d8c8",
              "W": "b0a898", "r": "8a2838", "R": "6a1c2a", "k": "2a2028"}
    rows = [line[column * 16:column * 16 + 16] for line in DRUMS]
    t.art(0, 6 - row * 16, rows, colors)
    return t


def guitar():
    t = stage()
    t.art(4, 0, ["...oo...", "...kk...", "...bb...", "...bb...", "...bb...", "...bb...",
                 ".o.bb.o.", "omobbomo", "ommbbmmo", ".ommmmo.", ".omkkmo.", "ommmmmmo",
                 "ommkkmmo", ".oooooo."],
          {"o": OUTLINE, "k": "2a2028", "b": "b08858", "m": "4a9a90"})
    return t


def mic_top():
    t = stage()
    t.art(6, 6, [".oo.", "ohmo", "ommo", ".oo."], {"o": OUTLINE, "h": "b8b8c0", "m": "70707a"})
    t.rect(7, 10, 1, 6, "8a8a94")
    return t


# --- Bar -----------------------------------------------------------------------------------

WOOD, WOOD_LIGHT, WOOD_DARK = "9c6c3c", "b8864c", "7a5230"


def counter_front(decor=None):
    t = Tile(WOOD_DARK)
    t.rect(0, 0, SIZE, 7, WOOD)
    t.rect(0, 0, SIZE, 1, OUTLINE)
    t.rect(0, 1, SIZE, 1, WOOD_LIGHT)
    t.rect(0, 7, SIZE, 1, OUTLINE)
    for x in (1, 9):
        t.rect(x, 9, 6, 5, "684428")
        t.rect(x, 9, 6, 1, "5a3a22")
    t.rect(0, 15, SIZE, 1, OUTLINE)
    if decor == "beer":
        beer(t, 6, 1)
    return t


def beer(t, x, y):
    t.art(x, y, ["oooo.", "owwoo", "oyyko", "oyyoo", "oooo."],
          {"o": OUTLINE, "w": "f0ece0", "y": "e0a030", "k": WOOD})


def counter_side(decor=None):
    """Portion verticale du comptoir, vue de dessus."""
    t = Tile(WOOD)
    t.rect(0, 0, 1, SIZE, OUTLINE)
    t.rect(15, 0, 1, SIZE, OUTLINE)
    t.rect(1, 0, 1, SIZE, WOOD_LIGHT)
    t.rect(13, 0, 2, SIZE, WOOD_DARK)
    for y in (3, 10):
        t.rect(5, y, 5, 1, WOOD_DARK)
    if decor == "beer":
        beer(t, 4, 2)
        beer(t, 8, 9)
    elif decor == "taps":
        t.box(3, 2, 9, 11, "8a8a94")
        for y in (4, 7, 10):
            t.rect(5, y, 5, 1, "5a5a64")
            t.rect(9, y - 1, 2, 2, "d8b040")
    return t


def shelf():
    t = bar_floor(1)
    t.box(0, 0, 13, 16, "684428")
    colors = ("4a8a50", "a04838", "c89838", "5a7aa0")
    for row in range(2):
        t.rect(1, 7 + row * 7, 11, 1, "4a2f1c")
        for i in range(4):
            x = 2 + i * 3 - (i == 3)
            t.rect(x, 3 + row * 7, 2, 4, colors[(i + row) % 4])
            t.px(x, 2 + row * 7, "d8d0c0")
    return t


def keg():
    t = bar_floor(2)
    t.art(1, 1, ["..oooooooo..", ".ohhhhhhhho.", "ohkkkkkkkkho", "ommmmmmmmmmo", "oddddddddddo",
                 "ommmmmmmmmmo", "ommmyyyymmmo", "ommmyyyymmmo", "ommmmmmmmmmo", "oddddddddddo",
                 "ommmmmmmmmmo", ".ommmmmmmmo.", "..oooooooo.."],
          {"o": OUTLINE, "h": "b0b4bc", "k": "70747e", "m": "8e929c", "d": "62666e",
           "y": "d8b040"})
    return t


# --- Toilettes -----------------------------------------------------------------------------

def cabin():
    t = toilet_floor()
    t.box(0, 0, 16, 16, "3d8270")
    t.rect(1, 1, 14, 2, "c8d0cc")
    t.rect(1, 3, 14, 1, "2a5c50")
    t.box(3, 4, 10, 12, "4f9c86", "2a5c50")
    for x in (5, 7, 9):
        t.rect(x, 6, 1, 2, "2a5c50")
    t.rect(10, 10, 2, 2, "d04838")
    t.rect(4, 14, 8, 1, "3d8270")
    return t


def asphalt(line=False):
    t = Tile("3a3844")
    t.speckle(31, ["42404c", "34323c", "4a4854"], 26)
    if line:
        t.rect(7, 0, 2, 16, "b8b4a0")
        t.speckle(32, ["3a3844"], 6)
    return t


ATLAS = {
    (9, 0): asphalt(), (9, 3): asphalt(True),
    # Ligne 0 : tuiles de base.
    (0, 0): grass(1), (1, 0): wall_top(), (2, 0): stage(), (3, 0): mud(1), (4, 0): bar_floor(1),
    (5, 0): counter_front(), (6, 0): toilet_floor(), (7, 0): cabin(), (8, 0): exit_floor(),
    # Ligne 1 : variantes des sols.
    (0, 1): grass(2), (1, 1): grass(3, "tufts"), (2, 1): grass(4, "flowers"),
    (3, 1): grass(5, "pebbles"), (4, 1): grass(6, "cup"), (5, 1): mud(2),
    (6, 1): mud(3, "steps"), (7, 1): mud(4, "puddle"), (8, 1): mud(5, "ticket"),
    (9, 1): bar_floor(2),
    # Ligne 2 : bords de la fosse, puis autres sols.
    (0, 2): mud_edge(10, left=True, top=True), (1, 2): mud_edge(11, top=True),
    (2, 2): mud_edge(12, right=True, top=True), (3, 2): mud_edge(13, left=True),
    (4, 2): mud_edge(14, right=True), (5, 2): mud_edge(15, left=True, bottom=True),
    (6, 2): mud_edge(16, bottom=True), (7, 2): mud_edge(17, right=True, bottom=True),
    (8, 2): toilet_floor("puddle"), (9, 2): toilet_floor("paper"),
    # Ligne 3 : façades des murs, bord de scène.
    (0, 3): wall_front(), (1, 3): wall_front("poster_skull"), (2, 3): wall_front("poster_bolt"),
    (3, 3): wall_front("lamp"), (4, 3): stage_front(), (5, 3): stage_front("light"),
    (6, 3): stage_front("monitor"), (7, 3): stage_front("mic"), (8, 3): bar_floor(3, True),
    # Lignes 4 et 5 : matériel de scène et bar.
    (0, 4): curtain(), (1, 4): curtain(emblem=0), (2, 4): curtain(emblem=1), (3, 4): amp(True),
    (4, 4): drums(0, 0), (5, 4): drums(1, 0), (6, 4): guitar(), (7, 4): counter_front("beer"),
    (8, 4): counter_side(), (9, 4): counter_side("beer"),
    (3, 5): amp(False), (4, 5): drums(0, 1), (5, 5): drums(1, 1), (6, 5): counter_side("taps"),
    (7, 5): shelf(), (8, 5): keg(), (9, 5): mic_top(),
}


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "tiles" / "festival_tiles.png")
    rows = max(y for _, y in ATLAS) + 1
    pixels = [[(0, 0, 0, 0)] * (COLUMNS * SIZE) for _ in range(rows * SIZE)]
    for (column, row), tile in ATLAS.items():
        for y in range(SIZE):
            for x in range(SIZE):
                color = tile.p[y][x]
                pixels[row * SIZE + y][column * SIZE + x] = tuple(
                    int(color[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
    write_png(target, pixels)
    print(f"{len(ATLAS)} tuiles dessinées dans {target}")


if __name__ == "__main__":
    main()
