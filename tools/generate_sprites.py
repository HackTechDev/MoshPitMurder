#!/usr/bin/env python3
"""Dessine les planches des personnages dans assets/sprites/.

Attention : relancer ce script écrase les PNG, y compris les retouches faites à la main.

Planche : cases de 16x24, une colonne par pose (voir POSES), trois lignes (face, dos, profil
droit). Le corps allongé (24x16) est placé sous ces lignes, en bas à gauche.
"""
import struct
import sys
import zlib
from pathlib import Path

W, H = 16, 24
DIRS = ("down", "up", "side")
POSES = (
    "idle", "step_a", "step_b", "bang", "panic_a", "panic_b", "drink_a", "drink_b",
    "phone", "sleep_a", "sleep_b", "kill_a", "kill_b", "carry", "carry_a", "carry_b",
)

# Lettres : O contour, S/s peau, H/h cheveux, T/t haut, V/v veste, L motif, P/p pantalon,
# B chaussures, E yeux, D barbe, C/c couvre-chef, X accessoire.
COMMON = {
    "O": "1a1420", "E": "1a1420", "W": "f4f0e6", "K": "3a3d4a", "G": "f0a828", "M": "5a1020",
    "Z": "c8d4e0", "R": "c81e32", "N": "e87890", "Q": "7ad0f0", "B": "2c2630",
}

# --- Corps : lignes 10 à 23 de la case ---------------------------------------------------

TORSO = {
    "down": [
        "....OOOOOOOO....",
        "...OTTTTTTTTO...",
        "..OTTTTTTTTTTO..",
        "..OTtTTTTTTtTO..",
        "..OTtTTTTTTtTO..",
        "..OSOTTTTTTOSO..",
        "..OSOTTTTTTOSO..",
        "...OOttttttOO...",
    ],
    "side": [
        ".....OOOOOO.....",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OTTttTTO....",
        "....OTTttTTO....",
        "....OTTSSTTO....",
        "....OTTSSTTO....",
        "....OttttttO....",
    ],
}
TORSO["up"] = TORSO["down"]

# Bras levés : lignes 5 à 17.
ARMS_UP = {
    "down": [
        ".OO..........OO.",
        "OSSO........OSSO",
        "OSSO........OSSO",
        "OSSO........OSSO",
        "OTTO........OTTO",
        "OTTTOOOOOOOOTTTO",
        ".OTTTTTTTTTTTTO.",
        "..OOTTTTTTTTOO..",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OttttttO....",
    ],
    "side": [
        ".OO..........OO.",
        "OSSO........OSSO",
        "OSSO........OSSO",
        "OTSO........OSTO",
        ".OTTO......OTTO.",
        ".OTTTOOOOOOTTTO.",
        "..OTTTTTTTTTTO..",
        "...OOTTTTTTOO...",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OTTTTTTO....",
        "....OttttttO....",
    ],
}
ARMS_UP["up"] = ARMS_UP["down"]

# Jambes : lignes 18 à 23.
LEGS_FRONT = {
    "idle": [
        "....OPPPPPPO....",
        "....OPPPPPPO....",
        "....OPPOOPPO....",
        "....OPpOOpPO....",
        "....OBBOOBBO....",
        "....OOOOOOOO....",
    ],
    "a": [
        "....OPPPPPPO....",
        "....OPPPPPPO....",
        "....OPPOOppO....",
        "....OPPOOBBO....",
        "....OBBOOOO.....",
        "....OOOO........",
    ],
}
LEGS_FRONT["b"] = [row[::-1] for row in LEGS_FRONT["a"]]
LEGS_SIDE = {
    "idle": [
        "....OPPPPPPO....",
        "....OPPPPPPO....",
        ".....OPPPPO.....",
        ".....OPPPPO.....",
        ".....OBBBBBO....",
        ".....OOOOOOO....",
    ],
    "a": [
        "....OPPPPPPO....",
        "....OPPPPPPO....",
        "...OppOOPPPO....",
        "..OppO..OPPO....",
        "..OBBBO.OBBBO...",
        "..OOOOO.OOOOO...",
    ],
    "b": [
        "....OPPPPPPO....",
        "....OPPPPPPO....",
        "...OPPPOOppO....",
        "..OPPO..OppO....",
        "..OBBBO.OBBBO...",
        "..OOOOO.OOOOO...",
    ],
}
SITTING = [
    "..OPPPPPPPPPPO..",
    ".OBBPPOOOOPPBBO.",
    ".OBBOO....OOBBO.",
    ".OOOO......OOOO.",
]

# --- Têtes : 12 colonnes, posées en x = 2, y = 0 ------------------------------------------

HEADS = {
    "long": {
        "down": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OHHhHHhHHO.",
            ".OHhSSSShHO.",
            ".OHESSSSEHO.",
            ".OHESSSSEHO.",
            ".OHSSSSSSHO.",
            ".OHhSssShHO.",
            ".OHhOOOOhHO.",
            ".OHhO..OhHO.",
            ".OhO....OhO.",
            "..O......O..",
        ],
        "up": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OHHHHHHHHO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHhhHHhhHO.",
            ".OHhHHhHhHO.",
            ".OhOhHhOhhO.",
            "..O.OOO.OO..",
        ],
        "side": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OHHHHhHHHO.",
            ".OHHHhSSSSO.",
            ".OHHHhSSESO.",
            ".OHHHhSSESSO",
            ".OHHHhSSSSO.",
            ".OHHhhSssO..",
            ".OHHhOOOO...",
            ".OHHhO......",
            ".OhhO.......",
            "..OO........",
        ],
        "bang": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OHHHhhHHHO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHhHHHHhHO.",
            ".OHhHhHhHHO.",
            ".OHHhHHhHhO.",
            "..OHhHhHHO..",
            "..OhOHhOhO..",
            "...O.OO.O...",
        ],
    },
    "mohawk": {
        "down": [
            ".....OO.....",
            "....OHHO....",
            "...OOHHOO...",
            "..OsSHHSsO..",
            ".OSSShhSSSO.",
            ".OSESSSSESO.",
            ".OSESSSSESO.",
            ".OsSSSSSSsO.",
            "..OsSssSsO..",
            "...OOOOOO...",
        ],
        "up": [
            ".....OO.....",
            "....OHHO....",
            "...OOHHOO...",
            "..OsSHHSsO..",
            ".OSSSHHSSSO.",
            ".OSSSHHSSSO.",
            ".OSSSHhSSSO.",
            ".OsSShhSSsO.",
            "..OsSSSSsO..",
            "...OOOOOO...",
        ],
        "side": [
            "..OOO.OO.O..",
            ".OHHHOHHOHO.",
            ".OHHHHHHHHO.",
            ".OhhHhhHhhO.",
            ".OSSSSSSSSO.",
            ".OSSsSSSESO.",
            ".OSSsSSSESSO",
            ".OsSSSSSSSO.",
            "..OsSSSssO..",
            "...OOOOOO...",
        ],
    },
    "beard": {
        "down": [
            "...OOOOOO...",
            "..OSSWSSSO..",
            ".OSSWSSSSSO.",
            ".OSSSSSSSSO.",
            ".OSDDSSDDSO.",
            ".OSESSSSESO.",
            ".ODESSSSEDO.",
            ".ODDDDDDDDO.",
            ".ODDdMMdDDO.",
            "..ODDDDDDO..",
            "..OdDDDDdO..",
            "...OdDDdO...",
            "....OOOO....",
        ],
        "up": [
            "...OOOOOO...",
            "..OSSSWSSO..",
            ".OSSSSSWSSO.",
            ".OSSSSSSSSO.",
            ".OSSSSSSSSO.",
            ".OSSSSSSSSO.",
            ".OSssssssSO.",
            ".OsSSSSSSsO.",
            "..OssssssO..",
            "...OOOOOO...",
        ],
        "side": [
            "...OOOOOO...",
            "..OSSSWSSO..",
            ".OSSSSSWSSO.",
            ".OSSSSSSSSO.",
            ".OSSSSSSDDO.",
            ".OSSsSSSESO.",
            ".OSSsDSSESSO",
            ".OsSSDDDDDO.",
            "..OsDDDDMDO.",
            "...ODDDDDDO.",
            "....OdDDDdO.",
            ".....OOOOO..",
        ],
    },
    "cap": {
        "down": [
            "...OOOOOO...",
            "..OCCCCCCO..",
            ".OCCCCCCCCO.",
            ".OCCcXXcCCO.",
            ".OccccccccO.",
            ".OHESSSSEHO.",
            ".OHESSSSEHO.",
            ".OsSSSSSSsO.",
            "..OsSssSsO..",
            "...OOOOOO...",
        ],
        "up": [
            "...OOOOOO...",
            "..OCCCCCCO..",
            ".OCCCCCCCCO.",
            ".OCCCCCCCCO.",
            "OccccccccccO",
            "OcCCCCCCCCcO",
            ".OOOOOOOOOO.",
            ".OhHHHHHHhO.",
            "..OsSSSSsO..",
            "...OOOOOO...",
        ],
        "side": [
            "...OOOOOO...",
            "..OCCCCCCO..",
            ".OCCCCCCCCO.",
            ".OCCCCCCCCO.",
            "OcccccccccO.",
            "OCCOHSSSESO.",
            "OOOHHSSSESSO",
            "..OHsSSSSSO.",
            "...OsSSssO..",
            "...OOOOOO...",
        ],
    },
    "bob": {
        "down": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            "OHHHHHHHHHHO",
            "OHHhhhhhhHHO",
            "OHHESSSSEHHO",
            "OHHESSSSEHHO",
            "OHHSSSSSSHHO",
            "OhHOsNNsOHhO",
            ".OO.OOOO.OO.",
        ],
        "up": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            "OHHHHHHHHHHO",
            "OHHHHHHHHHHO",
            "OHHhHHHHhHHO",
            "OHHhHHHHhHHO",
            "OHhHHhhHHhHO",
            "OhhhhhhhhhhO",
            ".OOOOOOOOOO.",
        ],
        "side": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            "OHHHHHHHHHO.",
            "OHHHHHhhhHO.",
            "OHHHHhSSESO.",
            "OHHHHhSSESSO",
            "OHHHHhSSSSO.",
            "OhhhhOsSNO..",
            ".OOOO.OOO...",
        ],
    },
    "viking": {
        "down": [
            "OO........OO",
            "OWO.OOOO.OWO",
            "OWWOZZZZOWWO",
            ".OWOZKKZOWO.",
            "..OZZKKZZO..",
            ".OKKKKKKKKO.",
            ".OHESSSSEHO.",
            ".OHESSSSEHO.",
            ".OHDDDDDDHO.",
            ".OHODMMDOHO.",
            ".OhODDDDOhO.",
            "..O.OddO.O..",
            ".....OO.....",
        ],
        "up": [
            "OO........OO",
            "OWO.OOOO.OWO",
            "OWWOZZZZOWWO",
            ".OWOZKKZOWO.",
            "..OZZKKZZO..",
            ".OKKKKKKKKO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHhHHHHhHO.",
            ".OHhHhhHhHO.",
            ".OhOhHHhOhO.",
            "..O.OOOO.O..",
        ],
        "side": [
            "....OO......",
            "...OWOOOO...",
            "..OWWOZZZO..",
            "..OWWOZZZZO.",
            ".OZOOZZZZZO.",
            ".OKKKKKKKKO.",
            ".OHHhSSSESO.",
            ".OHHhSSSESSO",
            ".OHHhDDDDDO.",
            ".OHhODDDMDO.",
            ".OhhOODDDDO.",
            "..OO..OddO..",
            ".......OO...",
        ],
    },
    "killer": {
        "down": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OCCCCCCCCO.",
            ".OHcccccchO.",
            ".OHEWWWWEHO.",
            ".OHEEWWEEHO.",
            ".OHWEWWEWHO.",
            ".OHhWMMWhHO.",
            ".OHhOOOOhHO.",
            ".OHhO..OhHO.",
            ".OhO....OhO.",
            "..O......O..",
        ],
        "up": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OCCCCCCCCO.",
            ".OccCccCccO.",
            ".OHHCHHcHHO.",
            ".OHhCHHchHO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHhhHHhhHO.",
            ".OHhHHhHhHO.",
            ".OhOhHhOhhO.",
            "..O.OOO.OO..",
        ],
        "side": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OHHHHHHHHO.",
            ".OCCCCCCCCO.",
            "OCcccccccWO.",
            "OCOHHhWWEWO.",
            "OcHHHhWEEWWO",
            ".OHHHhWWEWO.",
            ".OHHhhWMMO..",
            ".OHHhOOOO...",
            ".OHHhO......",
            ".OhhO.......",
            "..OO........",
        ],
        "bang": [
            "...OOOOOO...",
            "..OHHHHHHO..",
            ".OCCCCCCCCO.",
            ".OccccccccO.",
            ".OHHhHHhHHO.",
            ".OHHhHHhHHO.",
            ".OHhHHHHhHO.",
            ".OHhHhHhHHO.",
            ".OHHhHHhHhO.",
            "..OHhHhHHO..",
            "..OhOHhOhO..",
            "...O.OO.O...",
        ],
    },
    "officer": {
        "down": [
            "..OOOOOOOO..",
            ".OWWWWWWWWO.",
            ".OWWWGGWWWO.",
            ".OCCCGGCCCO.",
            ".OOOOOOOOOO.",
            ".OHESSSSEHO.",
            ".OSESSSSESO.",
            ".OsDDDDDDsO.",
            "..OsSMMSsO..",
            "...OOOOOO...",
        ],
        "up": [
            "..OOOOOOOO..",
            ".OWWWWWWWWO.",
            ".OWWWWWWWWO.",
            ".OCCCCCCCCO.",
            ".OccccccccO.",
            ".OHHHHHHHHO.",
            ".OhHHHHHHhO.",
            ".OsSSSSSSsO.",
            "..OssssssO..",
            "...OOOOOO...",
        ],
        "side": [
            "..OOOOOOO...",
            ".OWWWWWWWO..",
            ".OWWWWWWGWO.",
            ".OCCCCCCGCO.",
            ".OHOOOOOOOOO",
            ".OHHHSSSESO.",
            ".OHHsSSSESSO",
            ".OsSSSSDDDO.",
            "..OsSSSSMO..",
            "...OOOOOO...",
        ],
    },
}


def shade(color, factor):
    return "%02x%02x%02x" % tuple(int(int(color[i:i + 2], 16) * factor) for i in (0, 2, 4))


def look(head, skin, hair, top, pants, logo=None, vest=None, patches=None, **extra):
    """Décrit un personnage. Les teintes sombres sont déduites des teintes claires."""
    palette = dict(COMMON, S=skin, H=hair, T=top, P=pants, D=extra.get("beard", hair),
                   C=extra.get("hat", hair), X=extra.get("hat_logo", "f4f0e6"),
                   V=vest or top, L=extra.get("logo_color", "f4f0e6"),
                   Y=extra.get("patch_color", "f0c040"))
    for light, dark in zip("SHTPDCV", "shtpdcv"):
        palette[dark] = shade(palette[light], 0.72)
    return {"head": head, "palette": palette, "logo": logo or [], "vest": vest is not None,
            "patches": patches or []}


LOOKS = {
    "player": look("killer", "f0e8e0", "2e2a3a", "c81e32", "34303e", hat="f0c040",
                   logo=[(7, 11, "K"), (8, 11, "K"), (7, 12, "K"), (8, 12, "K"), (7, 13, "K"),
                         (8, 13, "K"), (7, 14, "K"), (8, 14, "K"), (7, 15, "K"), (8, 15, "K")]),
    "officer": look("officer", "e8b08c", "5a3a28", "2850d8", "1e2c68", hat="1e2c68",
                    logo=[(9, 13, "G"), (9, 14, "G"), (7, 12, "K"), (8, 12, "K"), (7, 13, "K"),
                          (5, 17, "K"), (6, 17, "K"), (7, 17, "G"), (8, 17, "G"), (9, 17, "K"),
                          (10, 17, "K")]),
    "fan_01": look("long", "f0c09c", "e8c050", "3c3c48", "4a6aa0",
                   logo=[(6, 13, "L"), (8, 13, "L"), (9, 13, "L"), (6, 14, "L"), (7, 14, "L"),
                         (9, 14, "L")]),
    "fan_02": look("long", "c88a60", "4a3040", "e0dcd0", "3a3444", vest="5078b0",
                   patches=[(6, 12, "Y"), (7, 12, "Y"), (8, 12, "Y"), (9, 12, "Y"), (6, 13, "Y"),
                            (7, 13, "O"), (8, 13, "O"), (9, 13, "Y"), (7, 14, "Y"),
                            (8, 14, "Y")]),
    "fan_03": look("beard", "f0b898", "d87830", "6a7080", "38343e", beard="d87830",
                   logo=[(6, 14, "O"), (7, 14, "L"), (8, 14, "L"), (9, 14, "O")]),
    "fan_04": look("mohawk", "e8b490", "50d850", "4a4450", "8a5a9a", vest="8a50b0",
                   patches=[(6, 13, "L"), (9, 13, "L"), (7, 14, "L"), (8, 14, "L")]),
    "fan_05": look("cap", "8a5a40", "2e2428", "e8e0c8", "6a6048", hat="3a9a8a",
                   logo=[(7, 13, "O"), (8, 13, "O"), (6, 14, "O"), (7, 14, "O"), (8, 14, "O"),
                         (9, 14, "O")]),
    "fan_06": look("bob", "f8d0b8", "f070b0", "3a3444", "5a4a6a",
                   logo=[(6, 13, "N"), (7, 13, "N"), (9, 13, "N"), (7, 14, "N"), (8, 14, "N")]),
    "fan_07": look("long", "e0a888", "b8b4bc", "e89030", "7a6248",
                   logo=[(7, 12, "Y"), (6, 13, "Y"), (7, 13, "L"), (8, 13, "L"), (9, 13, "Y"),
                         (8, 14, "Y")]),
    "fan_08": look("viking", "f0b898", "c89040", "8a6a48", "5a4638", beard="c89040",
                   vest="a08868"),
}


class Canvas:
    def __init__(self, width, height):
        self.width, self.height = width, height
        self.rows = [["."] * width for _ in range(height)]

    def put(self, x, y, key):
        if 0 <= x < self.width and 0 <= y < self.height:
            self.rows[y][x] = key

    def blit(self, grid, x0, y0):
        for y, row in enumerate(grid):
            for x, key in enumerate(row):
                if key != ".":
                    self.put(x0 + x, y0 + y, key)


def draw_torso(canvas, person, direction, grid, y0, dy=0):
    """Pose le torse, puis la veste ouverte et le motif."""
    for y, row in enumerate(grid):
        for x, key in enumerate(row):
            if key == ".":
                continue
            if person["vest"] and key in "Tt":
                front = direction == "down" and 6 <= x <= 9
                if not front:
                    key = "V" if key == "T" else "v"
            canvas.put(x, y0 + y + dy, key)
    marks = {"down": person["logo"], "up": person["patches"], "side": []}[direction]
    for x, y, key in marks:
        canvas.put(x, y + dy, key)


def draw_head(canvas, person, direction, dx=0, dy=0, bang=False, face=None):
    heads = HEADS[person["head"]]
    grid = heads[direction]
    if bang and direction == "down":
        # Tête baissée : on voit le sommet du crâne.
        grid = heads.get("bang", heads["up"])
    grid = [list(row) for row in grid]
    if face == "closed" and direction != "up":
        eyes = [(x, y) for y, row in enumerate(grid) for x, k in enumerate(row) if k == "E"]
        top = min(y for _, y in eyes)
        skin = "W" if person["head"] == "killer" else "S"
        for x, y in eyes:
            grid[y][x] = skin if y == top else "E"
    if face == "scream" and direction != "up":
        for x in ((5, 6) if direction == "down" else (8, 9)):
            for y in (7, 8):
                grid[y][x] = "M"
    canvas.blit(grid, 2 + dx, dy)


def draw_pose(person, direction, pose):
    c = Canvas(W, H)
    legs = LEGS_SIDE if direction == "side" else LEGS_FRONT
    side = direction == "side"
    step = pose[-1] if pose[-2:] in ("_a", "_b") else "idle"

    if pose in ("sleep_a", "sleep_b"):
        breath = 1 if pose == "sleep_b" else 0
        draw_torso(c, person, direction, TORSO[direction][:6], 14)
        c.blit(SITTING, 0, 20)
        draw_head(c, person, direction, 0, 5 + breath, face="closed")
        return c

    if pose == "bang":
        c.blit(legs["idle"], 0, 18)
        if direction == "up":
            draw_head(c, person, direction, 0, 3)
            draw_torso(c, person, direction, TORSO[direction], 10)
        else:
            draw_torso(c, person, direction, TORSO[direction], 10)
            draw_head(c, person, direction, 2 if side else 0, 4 if side else 5, bang=True)
        return c

    if pose.startswith(("panic", "carry")):
        c.blit(legs[step], 0, 18)
        draw_torso(c, person, direction, ARMS_UP[direction], 5)
        bob = 1 if step == "b" else 0
        draw_head(c, person, direction, 0, bob, face="scream" if pose[0] == "p" else None)
        return c

    walking = pose in ("step_a", "step_b")
    c.blit(legs[step if walking else "idle"], 0, 18)
    draw_torso(c, person, direction, TORSO[direction], 10)
    draw_head(c, person, direction, 0, 1 if walking else 0)

    if pose == "drink_a" and direction != "up":
        c.blit(["OOOO.", "OFWOO", "OGGKO", "OGGKO", "OOOO."] if side else
               ["OOOO", "OWWO", "OGGO", "OGGO", "OOOO"], 10 if side else 9, 12)
        c.blit(["SS"], 9 if side else 11, 15)
    elif pose == "drink_b" and direction != "up":
        c.blit(["OOOO", "OWWO", "OGGO", "OGGO", "OOOO"], 11 if side else 6, 5 if side else 7)
        c.blit(["OSSO", "OTTO"], 10, 10) if side else c.blit(["OSO", "OTO", "OTO"], 10, 10)
    elif pose == "phone":
        if side:
            c.blit(["OOO", "OKO", "OQO", "OSO", "OSO", "OTO", "OTO"], 6, 4)
        else:
            c.blit(["OOO", "OKO", "OQO", "OSO", "OSO", "OTO", "OTO", "OTO"], 12, 4)
    elif pose == "kill_a":
        blade = [".O.", "OWO", "OWO", "OZO", "OZO", "KKK", "OSO", "OTO", "OTO", "OTO"]
        c.blit(blade, 13, 2)
    elif pose == "kill_b":
        if side:
            c.blit(["OOOO...", "TTSKOOO", "ttSKWWZ", "OOOKOOO"], 9, 12)
        elif direction == "down":
            c.blit(["OTTO", "OSSO", "KKKK", "OWZO", "OWZO", "OWZO", "OWZO", ".OO."], 9, 13)
        else:
            c.blit([".O.", "OWO", "OWO", "OZO", "KKK", "OSO", "OTO", "OTO", "OTO", "OTO"], 11, 0)
    return c


def draw_dead(person):
    """Corps allongé : la pose de face, les yeux clos et la langue pendante, couchée."""
    c = Canvas(W, H)
    c.blit(LEGS_FRONT["idle"], 0, 18)
    draw_torso(c, person, "down", TORSO["down"], 10)
    draw_head(c, person, "down", face="closed")
    if person["head"] not in ("beard", "viking"):
        c.put(8, 8, "N")
        c.put(8, 9, "N")
    lying = Canvas(H, W)
    for y in range(H):
        for x in range(W):
            lying.rows[W - 1 - x][y] = c.rows[y][x]
    return lying


def used_poses(name):
    if name == "player":
        return {"idle", "step_a", "step_b", "bang", "kill_a", "kill_b", "carry", "carry_a",
                "carry_b"}
    if name == "officer":
        return {"idle", "step_a", "step_b", "bang"}
    return set(POSES) - {"kill_a", "kill_b", "carry", "carry_a", "carry_b"}


def to_pixels(canvas, palette):
    palette = dict(palette, F=palette["W"])
    return [[(0, 0, 0, 0) if k == "." else
             tuple(int(palette[k][i:i + 2], 16) for i in (0, 2, 4)) + (255,)
             for k in row] for row in canvas.rows]


def write_png(path, pixels):
    raw = b"".join(b"\0" + b"".join(bytes(p) for p in row) for row in pixels)

    def chunk(tag, data):
        body = tag + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    header = struct.pack(">IIBBBBB", len(pixels[0]), len(pixels), 8, 6, 0, 0, 0)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
                     + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def build_sheet(name, person):
    sheet = [[(0, 0, 0, 0)] * (W * len(POSES)) for _ in range(H * 3 + 16)]

    def paste(canvas, x0, y0):
        for y, row in enumerate(to_pixels(canvas, person["palette"])):
            sheet[y0 + y][x0:x0 + len(row)] = row

    for row, direction in enumerate(DIRS):
        for column, pose in enumerate(POSES):
            if pose in used_poses(name):
                paste(draw_pose(person, direction, pose), column * W, row * H)
    if name.startswith("fan"):
        paste(draw_dead(person), 0, H * 3)
    return sheet


def build_blood():
    rows = [
        "......RRRRRRR.....RRR.......",
        "...RRRRRRRRRRRRRRRRRRRR.....",
        "..RRRRRRRRRRRRRRRRRRRRRRR...",
        ".RRRRrRRRRRRRRRRRRRRRRRRRR..",
        "RRRRRRRRRRRRRRRRRRRRRRRRRRR.",
        "RRRRRRRRRRRRRRRRRRRRRrRRRRRR",
        ".RRRRRRRRRRRRRRRRRRRRRRRRRRR",
        "..RRRRRRRrRRRRRRRRRRRRRRRRR.",
        "...RRRRRRRRRRRRRRRRRRRRRR...",
        ".RR..RRRRRRRRR..RRRRRRR..R..",
        ".RR.....RRRR......RRR.......",
    ]
    colors = {".": (0, 0, 0, 0), "R": (122, 12, 26, 255), "r": (176, 28, 44, 255)}
    return [[colors[k] for k in row] for row in rows]


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "sprites")
    for name, person in LOOKS.items():
        write_png(target / f"{name}.png", build_sheet(name, person))
    write_png(target / "blood.png", build_blood())
    print(f"{len(LOOKS)} personnages dessinés dans {target}")


if __name__ == "__main__":
    main()
