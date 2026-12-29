#!/usr/bin/env python3
"""Dessine l'icône du jeu : assets/ui/icon.png (256 px) et assets/ui/icon.ico pour Windows.

Un crâne à cornes, comme sur la scène, un couteau planté dedans. Deux dessins : 32x32, et
16x16 pour les petites tailles, où les détails se perdraient.
"""
import struct
import sys
import zlib
from pathlib import Path

COLORS = {
    ".": (0, 0, 0, 0), "O": (26, 20, 32, 255), "b": (74, 24, 40, 255), "B": (104, 32, 52, 255),
    "W": (240, 228, 200, 255), "w": (184, 164, 136, 255), "K": (26, 20, 32, 255),
    "G": (240, 140, 40, 255), "Z": (208, 220, 232, 255), "z": (140, 152, 172, 255),
    "R": (208, 32, 52, 255), "H": (240, 168, 40, 255), "h": (176, 104, 24, 255),
}
# Moitiés gauches : la droite est leur reflet.
SKULL_32 = [
    "WW............",
    "WWW...........",
    "wWW...........",
    "wWWW....WWWWWW",
    ".wWWW.WWWWWWWW",
    ".wWWWWWWWWWWWW",
    "..wWWWWWWWWWWW",
    "...wwWWWWWWWWW",
    ".....WWWWWWWWW",
    ".....WWKKKKWWW",
    ".....WKKKKKKWW",
    ".....WKKGGKKWW",
    ".....WKKGGKKWW",
    ".....wWKKKKWWW",
    "......wWWWWWWK",
    "......wWWWWWKK",
    ".......wWWWWWW",
    ".......wWWWWWW",
    "........WKWWKW",
    "........WKWWKW",
    "........wKwwKw",
]
SKULL_16 = [
    "W......",
    "WW..WWW",
    ".WWWWWW",
    "..WWWWW",
    "..WKKWW",
    "..WGKWW",
    "..WWWWK",
    "...WWWW",
    "...KWKW",
    "...KWKW",
]
KNIFE_32 = [".HH.", ".Hh.", ".Hh.", ".Hh.", "OOOO", ".Zz.", ".Zz.", ".Zz.", "RZzR", "RRRR", ".RR.",
            ".R..", ".R.."]
KNIFE_16 = ["H", "H", "Z", "Z", "R", "R"]


def background(size):
    """Carré aux coins coupés, rideau de scène à l'intérieur."""
    rows = []
    for y in range(size):
        row = []
        for x in range(size):
            corner = min(x, size - 1 - x) + min(y, size - 1 - y)
            edge = min(x, y, size - 1 - x, size - 1 - y)
            row.append("." if corner < size // 16 else
                       "O" if edge < 1 or corner < size // 16 + 1 else
                       "B" if x // (size // 16) % 2 else "b")
        rows.append(row)
    return rows


def paste(rows, art, x0, y0, outlined):
    cells = {(x0 + x, y0 + y): key for y, line in enumerate(art)
             for x, key in enumerate(line) if key != "."}
    if outlined:
        for x, y in cells:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if rows[y + dy][x + dx] in "bB":
                    rows[y + dy][x + dx] = "O"
    for (x, y), key in cells.items():
        rows[y][x] = key


def draw(size):
    rows = background(size)
    if size == 32:
        paste(rows, [half + half[::-1] for half in SKULL_32], 2, 7, True)
        paste(rows, KNIFE_32, 17, 2, True)
    else:
        paste(rows, [half + half[::-1] for half in SKULL_16], 1, 4, True)
        paste(rows, KNIFE_16, 9, 1, True)
    return [[COLORS[key] for key in row] for row in rows]


def scale(pixels, factor):
    return [[p for p in row for _ in range(factor)] for row in pixels for _ in range(factor)]


def png(pixels):
    def chunk(tag, data):
        body = tag + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    raw = b"".join(b"\0" + b"".join(bytes(p) for p in row) for row in pixels)
    header = struct.pack(">IIBBBBB", len(pixels[0]), len(pixels), 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 9))
            + chunk(b"IEND", b""))


def bitmap(pixels):
    """Image d'un .ico : BMP 32 bits sans en-tête de fichier, de bas en haut, puis un masque."""
    size = len(pixels)
    header = struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0, 0, 0, 0, 0, 0)
    colors = b"".join(bytes((b, g, r, a)) for row in reversed(pixels) for r, g, b, a in row)
    mask = b""
    for row in reversed(pixels):
        bits = "".join("0" if p[3] else "1" for p in row)
        bits = bits.ljust((size + 31) // 32 * 32, "0")
        mask += int(bits, 2).to_bytes(len(bits) // 8, "big")
    return header + colors + mask


def ico(images):
    entries, data = b"", b""
    offset = 6 + 16 * len(images)
    for pixels in images:
        size = len(pixels)
        # Windows attend du PNG pour la grande taille seulement.
        image = png(pixels) if size == 256 else bitmap(pixels)
        entries += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(image),
                               offset + len(data))
        data += image
    return struct.pack("<HHH", 0, 1, len(images)) + entries + data


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "ui")
    small, large = draw(16), draw(32)
    (target / "icon.png").write_bytes(png(scale(large, 8)))
    (target / "icon.ico").write_bytes(ico(
        [small, large, scale(small, 3), scale(large, 2), scale(large, 4), scale(large, 8)]))
    print(f"Icône dessinée dans {target}")


if __name__ == "__main__":
    main()
