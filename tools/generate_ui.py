#!/usr/bin/env python3
"""Dessine l'interface dans assets/ui/ : polices, bulles, icônes, jauge et cadres.

Attention : relancer ce script écrase les PNG, y compris les retouches faites à la main.
Les polices sont blanches avec un contour sombre : la couleur du texte les teinte.
"""
import random
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from generate_sprites import write_png  # noqa: E402

CLEAR = (0, 0, 0, 0)
INK = "1a1420"

# --- Police : lettres de 5x7 ---------------------------------------------------------------

GLYPHS = {
    "A": ".###. #...# #...# ##### #...# #...# #...#", "B": "####. #...# #...# ####. #...# #...# ####.",
    "C": ".#### #.... #.... #.... #.... #.... .####", "D": "####. #...# #...# #...# #...# #...# ####.",
    "E": "##### #.... #.... ####. #.... #.... #####", "F": "##### #.... #.... ####. #.... #.... #....",
    "G": ".#### #.... #.... #.### #...# #...# .####", "H": "#...# #...# #...# ##### #...# #...# #...#",
    "I": "### .#. .#. .#. .#. .#. ###", "J": "..### ...#. ...#. ...#. ...#. #..#. .##..",
    "K": "#...# #..#. #.#.. ##... #.#.. #..#. #...#", "L": "#.... #.... #.... #.... #.... #.... #####",
    "M": "#...# ##.## #.#.# #.#.# #...# #...# #...#", "N": "#...# ##..# ##..# #.#.# #..## #..## #...#",
    "O": ".###. #...# #...# #...# #...# #...# .###.", "P": "####. #...# #...# ####. #.... #.... #....",
    "Q": ".###. #...# #...# #...# #.#.# #..#. .##.#", "R": "####. #...# #...# ####. #.#.. #..#. #...#",
    "S": ".#### #.... #.... .###. ....# ....# ####.", "T": "##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#..",
    "U": "#...# #...# #...# #...# #...# #...# .###.", "V": "#...# #...# #...# #...# #...# .#.#. ..#..",
    "W": "#...# #...# #...# #.#.# #.#.# ##.## #...#", "X": "#...# #...# .#.#. ..#.. .#.#. #...# #...#",
    "Y": "#...# #...# .#.#. ..#.. ..#.. ..#.. ..#..", "Z": "##### ....# ...#. ..#.. .#... #.... #####",
    "0": ".###. #...# #..## #.#.# ##..# #...# .###.", "1": "..#.. .##.. ..#.. ..#.. ..#.. ..#.. .###.",
    "2": ".###. #...# ....# ...#. ..#.. .#... #####", "3": "####. ....# ....# .###. ....# ....# ####.",
    "4": "...#. ..##. .#.#. #..#. ##### ...#. ...#.", "5": "##### #.... ####. ....# ....# #...# .###.",
    "6": ".###. #.... #.... ####. #...# #...# .###.", "7": "##### ....# ...#. ..#.. ..#.. .#... .#...",
    "8": ".###. #...# #...# .###. #...# #...# .###.", "9": ".###. #...# #...# .#### ....# ....# .###.",
    "!": "## ## ## ## ## .. ##", "?": ".###. #...# ....# ..##. ..#.. ..... ..#..",
    ".": ". . . . . . #", ",": ".. .. .. .. .. .# #.", ":": ". . # . . # .", "-": "... ... ... ### ... ... ...",
    "_": ".... .... .... .... .... .... ####", "/": "....# ...#. ...#. ..#.. .#... .#... #....",
    "'": "# # . . . . .", "(": ".# #. #. #. #. #. .#", ")": "#. .# .# .# .# .# #.",
    "+": "..... ..#.. ..#.. ##### ..#.. ..#.. .....", "%": "##..# ##..# ...#. ..#.. .#... #..## #..##",
}
ACCENTS = {"acute": ["...#.", "..#.."], "grave": [".#...", "..#.."], "circ": ["..#..", ".#.#."],
           "uml": [".....", ".#.#."]}
ACCENTED = {"É": ("E", "acute"), "È": ("E", "grave"), "Ê": ("E", "circ"), "Ë": ("E", "uml"),
            "À": ("A", "grave"), "Â": ("A", "circ"), "Ô": ("O", "circ"), "Ù": ("U", "grave"),
            "Û": ("U", "circ")}


def glyph_rows(char):
    """Neuf lignes : deux pour l'accent, sept pour la lettre."""
    if char in ACCENTED:
        base, accent = ACCENTED[char]
        return ACCENTS[accent] + GLYPHS[base].split(" ")
    rows = GLYPHS[char].split(" ")
    return ["." * len(rows[0])] * 2 + rows


def rgba(color):
    return tuple(int(color[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def blank(width, height, fill=CLEAR):
    return [[fill] * width for _ in range(height)]


def outline(pixels, color, thickness=1):
    height, width = len(pixels), len(pixels[0])
    result = [row[:] for row in pixels]
    reach = range(-thickness, thickness + 1)
    for y in range(height):
        for x in range(width):
            if pixels[y][x][3] == 0 and any(
                    0 <= y + dy < height and 0 <= x + dx < width and pixels[y + dy][x + dx][3]
                    for dy in reach for dx in reach):
                result[y][x] = color
    return result


def small_glyph(char):
    rows = glyph_rows(char)
    pixels = blank(len(rows[0]) + 2, 11)
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key == "#":
                pixels[y + 1][x + 1] = (255, 255, 255, 255)
    return outline(pixels, rgba(INK)), len(rows[0]) + 1, -1


def title_glyph(char):
    """Lettre géante : biseautée, ombrée vers le bas, avec des coulures."""
    rows, zoom = glyph_rows(char), 4
    width = len(rows[0]) * zoom
    pixels = blank(width + 4, 9 * zoom + 14)
    rng = random.Random(ord(char))

    def full(x, y):
        return 0 <= y < 9 and 0 <= x < len(rows[0]) and rows[y][x] == "#"

    for y in range(9):
        for x in range(len(rows[0])):
            if not full(x, y):
                continue
            for j in range(zoom):
                for i in range(zoom):
                    # Coins libres rognés : les lettres paraissent taillées à la hache.
                    side_x, side_y = (-1 if i == 0 else 1), (-1 if j == 0 else 1)
                    if i in (0, 3) and j in (0, 3) and not full(x + side_x, y) \
                            and not full(x, y + side_y) and not full(x + side_x, y + side_y):
                        continue
                    level = 255 - int(95 * (y * zoom + j) / 36)
                    if j == 0 and not full(x, y - 1):
                        level = 255
                    elif i == 3 and not full(x + 1, y):
                        level = int(level * 0.72)
                    pixels[y * zoom + j + 2][x * zoom + i + 2] = (level, level, level, 255)
            if y == 8 and rng.random() < 0.75:
                drip = rng.randrange(3, 10)
                for j in range(drip):
                    for i in range(1, 3 if j < drip - 2 else 2):
                        pixels[36 + j + 2][x * zoom + i + 2] = (145, 145, 145, 255)
    # Diagonales : un pont entre deux blocs qui ne se touchent que par un coin.
    for y in range(8):
        for x in range(len(rows[0])):
            for side in (-1, 1):
                if full(x, y) and full(x + side, y + 1) and not full(x + side, y) \
                        and not full(x, y + 1):
                    cx, cy = (x + (side == 1)) * zoom + 2, (y + 1) * zoom + 2
                    level = 235 - int(95 * (cy - 2) / 36)
                    for i, j in ((-side, 0), (side, -1), (-2 * side, 0), (2 * side, -1),
                                 (-side, 1), (side, -2)):
                        px, py = cx + i - (i > 0), cy + j
                        if pixels[py][px][3] == 0:
                            pixels[py][px] = (level, level, level, 255)
    return outline(pixels, rgba(INK), 2), width + 2, -2


def write_font(target, name, draw, size, line_height, base, space):
    chars = list(GLYPHS) + list(ACCENTED)
    drawn = {char: draw(char) for char in chars}
    columns = 12
    cell_w = max(len(p[0]) for p, _, _ in drawn.values()) + 1
    cell_h = len(drawn["A"][0]) + 1
    sheet = blank(cell_w * columns, cell_h * (len(chars) // columns + 1))
    lines = []
    for index, char in enumerate(chars):
        pixels, advance, offset = drawn[char]
        x0, y0 = index % columns * cell_w, index // columns * cell_h
        for y, row in enumerate(pixels):
            sheet[y0 + y][x0:x0 + len(row)] = row
        # Les minuscules réutilisent le dessin des majuscules.
        for code in {ord(char), ord(char.lower())}:
            lines.append(f"char id={code} x={x0} y={y0} width={len(pixels[0])} height={len(pixels)} "
                         f"xoffset={offset} yoffset=0 xadvance={advance} page=0 chnl=15")
    lines.append(f"char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance={space} "
                 "page=0 chnl=15")
    write_png(target / f"{name}.png", sheet)
    (target / f"{name}.fnt").write_text("\n".join([
        f'info face="{name}" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 '
        "smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0",
        f"common lineHeight={line_height} base={base} scaleW={len(sheet[0])} scaleH={len(sheet)} "
        "pages=1 packed=0", f'page id=0 file="{name}.png"', f"chars count={len(lines)}", *lines,
    ]) + "\n")


# --- Dessins -------------------------------------------------------------------------------

COLORS = {"o": INK, "w": "f4f0e6", "v": "c4bcb4", "r": "d83a3a", "R": "8a1c2a", "y": "f0b830",
          "Y": "a87420", "b": "4a8ae0", "B": "24488a", "k": "3a3642", "g": "8a8694", "c": "7ad0f0",
          "n": "e8762c", "N": "a04818", "d": "24202c", "l": "5a5664"}

BUBBLE = [
    "..oooooooooooo..",
    ".owwwwwwwwwwwwo.",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "owwwwwwwwwwwwwwo",
    "ovvwwwwwwwwwwvvo",
    ".ovvvvwwwwvvvvo.",
    "..ooooowwooooo..",
    "......owwo......",
    ".......oo.......",
]
SYMBOLS = {
    "alert": (6, 2, ["rrrr", "rrrr", "rrrr", "rrrR", ".rR.", ".rR.", "....", ".rr.", ".rR."]),
    "question": (4, 2, [".yyyyyy.", "yyYYYyyY", "yyY..yyY", "....yyY.", "...yyY..", "...yyY..",
                        "........", "...yy...", "...yY..."]),
    "phone": (3, 2, ["nnn.......", "nnnn...n..", "nnnN.n..n.", "nnN...n.n.", "nnn.n.n.n.",
                     ".nnn......", ".nnnnnnn..", "..nnnnnnn.", "....nnnNN."]),
    "sleep": (3, 2, ["bbbbbb....", "...bb.....", "..bb......", ".bb...bbbb", "bbbbbb..b.",
                     ".......b..", "......bbbb", "..........", ".........."]),
}
TARGET = [
    "..nnnnnnn..",
    ".nnyyyynnn.",
    ".nnnnnnnnN.",
    ".nddnnnddN.",
    ".nddnnnddN.",
    ".nnnndnnnN.",
    "..nnnnnnN..",
    "..ndndndN..",
    "...nnnnN...",
    "....nnN....",
    ".....N.....",
]
ICONS = {
    "skull": [
        "..wwwwwww..",
        ".wwwwwwwwv.",
        ".wwwwwwwwv.",
        ".wddwwwddv.",
        ".wddwwwddv.",
        ".wwwwdwwvv.",
        "..wwwwwvv..",
        "..wdwdwdv..",
        "..wdwdwdv..",
        "...........",
        "...........",
    ],
    "note": [
        "....wwwwww.",
        "....wwwwww.",
        "....w....w.",
        "....w....w.",
        "....w....w.",
        "....w....w.",
        "..www..www.",
        ".wwww.wwww.",
        ".wwv..wwv..",
        "...........",
        "...........",
    ],
    "ear": [
        "...wwwww...",
        "..ww...ww..",
        "..w.www.w..",
        "..w.w.w.w..",
        "....w.w.w..",
        "...ww..ww..",
        "...w..ww...",
        "...w.ww....",
        "...www.....",
        "...........",
        "...........",
    ],
}


def art(rows):
    return [[CLEAR if key == "." else rgba(COLORS[key]) for key in row] for row in rows]


def framed(rows, margin=1):
    """Ajoute un contour sombre autour d'un dessin."""
    pixels = art(rows)
    width = len(pixels[0]) + 2 * margin
    padded = blank(width, len(pixels) + 2 * margin)
    for y, row in enumerate(pixels):
        padded[y + margin][margin:margin + len(row)] = row
    return outline(padded, rgba(INK))


def strip(images):
    return [sum((image[y] for image in images), []) for y in range(len(images[0]))]


def bubble(name):
    x0, y0, rows = SYMBOLS[name]
    pixels = art(BUBBLE)
    for y, row in enumerate(art(rows)):
        for x, color in enumerate(row):
            if color[3]:
                pixels[y0 + y][x0 + x] = color
    return pixels


def siren(phase):
    left, right = ("r", "B") if phase == 0 else ("R", "b")
    shine = "w" if phase == 0 else "r"
    other = "w" if phase else "b"
    rows = ["...........", f"..{left * 3}.{right * 3}..", f".{left}{shine}{left * 2}.{right}{other}{right * 2}.",
            f".{left * 4}.{right * 4}.", f".{left * 4}.{right * 4}.", f".{left * 4}.{right * 4}.",
            ".ggggggggg.", ".lllllllll.", "...........", "...........", "..........."]
    return framed(rows)


def key_cap(letter):
    rows = ["wwwwwwwwwwwww", "w" * 13, "w" * 13, "w" * 13, "w" * 13, "w" * 13, "w" * 13, "w" * 13,
            "w" * 13, "w" * 13, "vvvvvvvvvvvvv", "ggggggggggggg"]
    pixels = framed(rows)
    for y, row in enumerate(GLYPHS[letter].split(" ")):
        for x, key in enumerate(row):
            if key == "#":
                pixels[y + 3][x + 5] = rgba(INK)
    return pixels


def hint_arrow():
    """Flèche posée au-dessus d'une cachette disponible, à la taille d'une touche."""
    rows = ["." * 13, "." * 13, "....yyyyy....", "....yyyyy....", "....yyyyY....", "..yyyyyyyyY..",
            "...yyyyyyY...", "....yyyyY....", ".....yyY.....", "......Y......", "." * 13, "." * 13]
    return framed(rows)


GAUGE_W, GAUGE_H = 200, 16


def gauge_frame():
    pixels = blank(GAUGE_W, GAUGE_H, rgba("14101a"))
    for y in range(GAUGE_H):
        for x in range(GAUGE_W):
            edge = min(x, y, GAUGE_W - 1 - x, GAUGE_H - 1 - y)
            if edge == 0:
                pixels[y][x] = rgba(INK)
            elif edge == 1:
                lit = y == 1 or x == 1
                pixels[y][x] = rgba("8a8694" if lit else "4a4652")
            elif edge == 2:
                pixels[y][x] = rgba(INK)
    # Rivets dans les coins et graduations toutes les dix parts.
    for x in range(20, GAUGE_W - 10, 20):
        pixels[1][x] = pixels[GAUGE_H - 2][x] = rgba("d0ccd8")
    return pixels


def gauge_fill(kind):
    pixels = blank(GAUGE_W, GAUGE_H)
    rng = random.Random(7)
    heights = [rng.randrange(2, 9) for _ in range(GAUGE_W)]
    for y in range(3, GAUGE_H - 3):
        for x in range(3, GAUGE_W - 3):
            if kind == "song":
                # Égaliseur : barres de trois pixels de large.
                level = heights[x // 4]
                color = "a81e30"
                if x % 4 != 3 and GAUGE_H - 4 - y < level:
                    color = "e8483c" if GAUGE_H - 4 - y < level - 1 else "f8a050"
            else:
                # Ligne plate : plus aucun son.
                color = "2c5688"
                if y == 8:
                    color = "8ad0f0"
                elif y in (7, 9):
                    color = "3c70a8"
            pixels[y][x] = rgba(color)
    return pixels


def panel(size=24):
    """Cadre extensible (neuf morceaux, marge de 8)."""
    pixels = blank(size, size, (20, 16, 26, 235))
    for y in range(size):
        for x in range(size):
            edge = min(x, y, size - 1 - x, size - 1 - y)
            if edge in (0, 3):
                pixels[y][x] = rgba(INK)
            elif edge in (1, 2):
                lit = min(x, y) == edge
                pixels[y][x] = rgba("6e6a78" if lit else "3e3a46")
    for cx in (4, size - 6):
        for cy in (4, size - 6):
            for dy, row in enumerate(["ww", "wg"]):
                for dx, key in enumerate(row):
                    pixels[cy + dy][cx + dx] = rgba(COLORS[key])
    return pixels


def tag(size=16):
    """Petite étiquette extensible (marge de 4)."""
    pixels = blank(size, size, (20, 16, 26, 225))
    for y in range(size):
        for x in range(size):
            edge = min(x, y, size - 1 - x, size - 1 - y)
            if edge == 0:
                pixels[y][x] = rgba(INK)
            elif edge == 1:
                pixels[y][x] = rgba("6e6a78" if min(x, y) == 1 else "3e3a46")
    return pixels


def button(focused, size=16):
    """Bouton extensible (marge de 4)."""
    pixels = blank(size, size, rgba("3a3444"))
    for y in range(size):
        for x in range(size):
            edge = min(x, y, size - 1 - x, size - 1 - y)
            if edge == 0:
                pixels[y][x] = rgba(INK)
            elif edge == 1:
                lit = min(x, y) == 1
                colors = ("f0b830", "a87420") if focused else ("6e6a78", "24202c")
                pixels[y][x] = rgba(colors[0 if lit else 1])
    return pixels


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "ui")
    write_font(target, "font_small", small_glyph, 11, 11, 10, 4)
    write_font(target, "font_title", title_glyph, 50, 50, 38, 14)
    images = {
        "status_icons": strip([bubble(name) for name in SYMBOLS]),
        "target_marker": framed(TARGET),
        "icon_skull": framed(ICONS["skull"]), "icon_note": framed(ICONS["note"]),
        "icon_ear": framed(ICONS["ear"]), "icon_siren": strip([siren(0), siren(1)]),
        "key_r": key_cap("R"), "key_t": key_cap("T"), "key_n": key_cap("N"),
        "key_p": key_cap("P"),
        "key_caps": strip([key_cap(c) for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789?"]),
        "hide_hint": strip([hint_arrow(), key_cap("E")]), "gauge_frame": gauge_frame(), "gauge_song": gauge_fill("song"),
        "gauge_silence": gauge_fill("silence"), "panel": panel(), "tag": tag(),
        "button": button(False), "button_focus": button(True),
    }
    for name, pixels in images.items():
        assert len({len(row) for row in pixels}) == 1, name
        write_png(target / f"{name}.png", pixels)
    print(f"{len(images)} images et 2 polices dessinées dans {target}")


if __name__ == "__main__":
    main()
