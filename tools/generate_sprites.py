#!/usr/bin/env python3
"""Dessine les planches des personnages dans assets/sprites/.

Attention : relancer ce script écrase les PNG, y compris les retouches faites à la main.

Planche : cases de 16x24, une colonne par pose (voir POSES), trois lignes (face, dos, profil
droit). Le corps allongé (24x16) est placé sous ces lignes, en bas à gauche.

Groupes (band_*.png, puis band_death_*, band_black_* et band_doom_*) : six cases de 32x24 en ligne, quatre pour jouer, deux pour la pause.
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
    "goat": {
        "down": [
            "WO........OW",
            "WWO......OWW",
            "OWWOOOOOOWWO",
            ".OWWWWWWWWO.",
            "..OWWWWWWO..",
            ".OWKKWWKKWO.",
            ".OWKGWWGKWO.",
            "..OWWWWWWO..",
            "..OZWKKWZO..",
            "...OWWWWO...",
            "...OZKKZO...",
            "....OOOO....",
        ],
        "bang": [
            "............",
            "WO........OW",
            "WWO......OWW",
            "OWWOOOOOOWWO",
            ".OWWWZZWWWO.",
            ".OWWWZZWWWO.",
            ".OWWWWWWWWO.",
            "..OWKWWKWO..",
            "...OZWWZO...",
            "....OOOO....",
        ],
    },
    "mascot": {
        "down": [
            "WO........OW",
            "WWO......OWW",
            "OWWOOOOOOWWO",
            ".OSSSSSSSSO.",
            ".OSSSSSSSSO.",
            ".OSWWSSWWSO.",
            ".OSWKSSKWSO.",
            ".OSSSWWSSSO.",
            "..OSWKKWSO..",
            "..OsWWWWsO..",
            "...OOOOOO...",
        ],
        "up": [
            "WO........OW",
            "WWO......OWW",
            "OWWOOOOOOWWO",
            ".OSSSSSSSSO.",
            ".OSSSSSSSSO.",
            ".OSSSSSSSSO.",
            ".OSSSssSSSO.",
            ".OSSSssSSSO.",
            "..OSSSSSSO..",
            "..OssssssO..",
            "...OOOOOO...",
        ],
        "side": [
            ".OWO........",
            ".OWWO.......",
            "..OWWOOOO...",
            ".OSSWWSSSO..",
            ".OSSSSSSSO..",
            ".OSSSSWWSO..",
            ".OSSSSWKSOO.",
            ".OSSSSSSWWWO",
            ".OsSSSSSWWKO",
            "..OsssssWWO.",
            "...OOOOOOO..",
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


# Têtes des musiciens de death, de black et de doom : de face, puis baissées.
HEADS["curtain"] = {"down": HEADS["long"]["up"], "bang": HEADS["long"]["bang"]}
HEADS["corpse"] = {
    "down": [
        "...OOOOOO...",
        "..OHHHHHHO..",
        ".OHHHHHHHHO.",
        ".OHHhHHhHHO.",
        ".OHhWWWWhHO.",
        ".OHKKWWKKHO.",
        ".OHKRWWRKHO.",
        ".OHWKWWKWHO.",
        ".OHhWKKWhHO.",
        ".OHhOOOOhHO.",
        ".OHhO..OhHO.",
        ".OhO....OhO.",
        "..O......O..",
    ],
    "bang": HEADS["long"]["bang"],
}
HEADS["plague"] = {
    "down": [
        "....OOOO....",
        "...OCCCCO...",
        "...OCCCCO...",
        ".OOOccccOOO.",
        "OCCCCCCCCCCO",
        ".OOOOOOOOOO.",
        "..OKRKKRKO..",
        "..OKKWWKKO..",
        "...OKWWKO...",
        "....OWWO....",
        "....OZWO....",
        ".....OZO....",
        "......O.....",
    ],
    "bang": [
        "............",
        "...OOOOOO...",
        ".OOCCCCCCOO.",
        "OCCCccccCCCO",
        "OCCcCCCCcCCO",
        "OCCcCCCCcCCO",
        "OCCCccccCCCO",
        ".OOCCCCCCOO.",
        "...OOWWOO...",
        "....OZWO....",
        ".....OO.....",
    ],
}
HEADS["ghoul"] = {
    "down": [
        "...OOOOOO...",
        "..ONNMNNNO..",
        ".ONMNNMNMNO.",
        ".ONNMNNNMNO.",
        ".OSOOSSOOSO.",
        ".OSKKSSWWSO.",
        ".OSKGSSWESO.",
        ".OsSSssSSsO.",
        "..OWEWEWEO..",
        "..OEWEWEWO..",
        "...OOOOOO...",
    ],
    "bang": [
        "...OOOOOO...",
        "..ONNMNNNO..",
        ".ONMNMNMNNO.",
        ".ONNMNMNNMO.",
        ".ONMNNMNMNO.",
        ".ONNMNNNMNO.",
        ".OSNNMNNMSO.",
        "..OSSSSSSO..",
        "...OOOOOO...",
    ],
}
HOOD_BANG = [
    "............",
    ".....OO.....",
    "...OOCCOO...",
    "..OCCCCCCO..",
    ".OCCCccCCCO.",
    ".OCCcCCcCCO.",
    ".OCCcCCcCCO.",
    ".OCCCccCCCO.",
    "..OCCCCCCO..",
    "...OOOOOO...",
]
HEADS["hood"] = {
    "down": [
        ".....OO.....",
        "...OOCCOO...",
        "..OCCCCCCO..",
        ".OCCCccCCCO.",
        ".OCcOOOOcCO.",
        ".OCOEEEEOCO.",
        ".OCOGEEGOCO.",
        ".OCOEEEEOCO.",
        ".OCcOEEOcCO.",
        "..OCcOOcCO..",
        "...OCCCCO...",
        "....OOOO....",
    ],
    "bang": HOOD_BANG,
}
HEADS["hermit"] = {
    "down": [
        ".....OO.....",
        "...OOCCOO...",
        "..OCCCCCCO..",
        ".OCCCccCCCO.",
        ".OCcssssOCO.",
        ".OCOSSSSOCO.",
        ".OCOESSEOCO.",
        ".OCODSSDOCO.",
        ".OCDDMMDDCO.",
        "..ODDDDDDO..",
        "..ODDDDDDO..",
        "..ODdDDdDO..",
        "...ODDDDO...",
        "...OdDDdO...",
        "....OddO....",
        ".....OO.....",
    ],
    "bang": HOOD_BANG,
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
    "player_outfit": look("cap", "f0e8e0", "2e2a3a", "4a8a5a", "5a4a3a", hat="4a6ad0",
                          logo=[(6, 13, "L"), (7, 13, "L"), (8, 13, "L"), (9, 13, "L")]),
    "player_mascot": look("mascot", "f8a0c8", "e868a8", "f8c0dc", "e868a8",
                          logo=[(7, 13, "W"), (8, 13, "W"), (7, 14, "W"), (8, 14, "W")]),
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
    "fan_bouncer": look("beard", "c89070", "24202c", "1e1c24", "24222c", beard="24202c",
                        logo=[(6, 13, "Y"), (7, 13, "Y"), (8, 13, "Y"), (9, 13, "Y"),
                              (6, 14, "Y"), (9, 14, "Y")]),
    "fan_influencer": look("bob", "f8d0b8", "f4e080", "f4f0e6", "e060a0",
                           logo=[(6, 13, "N"), (7, 14, "N"), (8, 14, "N"), (9, 13, "N")]),
    "fan_drunk": look("cap", "f09880", "5a4030", "c8a040", "5a4638", hat="d83a3a",
                      logo=[(6, 13, "L"), (7, 13, "L"), (7, 14, "L"), (8, 14, "L")]),
}


# --- Groupe --------------------------------------------------------------------------------

BAND_W = 32
STUDS = [(5, 11, "Z"), (10, 11, "Z"), (6, 17, "Z"), (8, 17, "Z"), (9, 17, "Z")]
BAND = {
    "band_singer": look("goat", "d8b8a0", "2a2630", "2e2a36", "3a3444",
                        logo=STUDS + [(7, 13, "W"), (8, 13, "W"), (7, 14, "W"), (8, 14, "W")]),
    "band_guitarist": look("long", "f0c8a8", "8a58c8", "2e2a36", "3a3444", logo=STUDS),
    "band_bassist": look("beard", "a87050", "2a2428", "3a4a40", "34303e", beard="2a2428",
                         logo=STUDS),
    "band_drummer": look("mohawk", "e8b490", "40c0d8", "e8b490", "34303e"),
}
INSTRUMENTS = {"band_guitarist": "4fc0a8", "band_bassist": "e07030"}
GUITAR = [
    ".................OO.",
    "...............OObKO",
    ".............OObbKKO",
    "..OOO......OObbbOO..",
    ".OmmmOO..OObbbOO....",
    ".OmmmmmOObbbOO......",
    ".OmmKKmmbbOO........",
    ".OmmKKmmmO..........",
    "..OmmmmmmO..........",
    "...OOOOOO...........",
]


# Guitares : pointes pour le death, « V » pour le black, grosse caisse pour le doom.
GUITAR_NECK = [
    ".................OO.",
    "...............OObKO",
]
GUITAR_AXE = GUITAR_NECK + [
    ".O...........OObbKKO",
    ".OOO..OO...OObbbOO..",
    ".OmmOOmO.OObbbOO....",
    "..OmmmmOObbbOO......",
    "..OmKKmmbbOO........",
    ".OmmKKmmmmO.........",
    "OmmmmOmmOOO.........",
    "OOOOO.OO............",
]
GUITAR_V = GUITAR_NECK + [
    "OO...........OObbKKO",
    "OmmOO......OObbbOO..",
    ".OmmmOO..OObbbOO....",
    "..OmmmmOObbbOO......",
    "..OmmKmmbbOO........",
    ".OmmmmmmmO..........",
    "OmmOOOOmmO..........",
    "OOO....OOmO.........",
    ".........OO.........",
]
GUITAR_ROUND = GUITAR_NECK + [
    "..OOOO.......OObbKKO",
    ".OmmmmO....OObbbOO..",
    "OmmmmmmOOOObbbOO....",
    "OmmmmmmmbbbbOO......",
    "OmmKKmmbbmOO........",
    "OmmKKmmmmmO.........",
    "OmmmmmmmmO..........",
    ".OmmmmmmO...........",
    "..OOOOOO............",
]
SPLATTER = [(6, 12, "R"), (7, 12, "R"), (9, 13, "R"), (6, 13, "R"), (8, 14, "R"), (7, 15, "R"),
            (9, 16, "R")]
SPIKES = [(3, 10, "Z"), (4, 11, "Z"), (11, 11, "Z"), (12, 10, "Z"), (6, 17, "Z"), (8, 17, "Z"),
          (9, 17, "Z")]
CROSS = [(7, 12, "Z"), (7, 13, "Z"), (7, 14, "Z"), (6, 14, "Z"), (8, 14, "Z"), (7, 15, "Z")]
ROPE = [(5, 16, "b"), (6, 16, "b"), (7, 16, "b"), (8, 16, "b"), (9, 16, "b"), (10, 16, "b"),
        (9, 17, "b")]
# Autres groupes, par style : les musiciens, puis la forme et les couleurs des guitares.
OTHER_BANDS = {
    "death": ({
        "singer": look("ghoul", "8ab060", "8ab060", "d8d4c8", "5a6a3a", logo=SPLATTER),
        "guitarist": look("curtain", "d8a888", "c04a28", "4a4450", "5a6a3a", logo=SPLATTER),
        "bassist": look("beard", "f0c0a0", "b86830", "e8e0c8", "6a5a3a", beard="b86830",
                        logo=SPLATTER),
        "drummer": look("curtain", "e0a888", "8a5a38", "e0a888", "34303e", logo=SPLATTER),
    }, GUITAR_AXE, {"guitarist": "a81e2e", "bassist": "7a9a3a"}),
    "black": ({
        "singer": look("corpse", "f4f0e6", "4a4660", "2a2632", "2a2632",
                       logo=SPIKES + CROSS),
        "guitarist": look("corpse", "f4f0e6", "d8d0b8", "2a2632", "2a2632", logo=SPIKES),
        "bassist": look("plague", "c8c0b8", "4a4660", "343044", "2a2632", hat="4a4660",
                        logo=SPIKES),
        "drummer": look("corpse", "e8e4dc", "4a4660", "e8e4dc", "2a2632", logo=CROSS),
    }, GUITAR_V, {"guitarist": "e8e4f0", "bassist": "8a2030"}),
    "doom": ({
        "singer": look("hermit", "d8b090", "d8d4d0", "6a4a88", "6a4a88", hat="6a4a88",
                       beard="d8d4d0", logo=ROPE),
        "guitarist": look("hood", "c8a080", "8a6a48", "8a6a48", "8a6a48", hat="8a6a48",
                          logo=ROPE),
        "bassist": look("hood", "a87050", "4a7060", "4a7060", "4a7060", hat="4a7060",
                        logo=ROPE),
        "drummer": look("hood", "c8a080", "7a3a48", "7a3a48", "7a3a48", hat="7a3a48"),
    }, GUITAR_ROUND, {"guitarist": "e0a030", "bassist": "5a88b8"}),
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
        grid = heads.get("bang") or heads["up"]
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


def draw_dead(person, face="closed"):
    """Corps allongé : la pose de face, les yeux clos et la langue pendante, couchée."""
    c = Canvas(W, H)
    c.blit(LEGS_FRONT["idle"], 0, 18)
    draw_torso(c, person, "down", TORSO["down"], 10)
    draw_head(c, person, "down", face=face)
    if person["head"] not in ("beard", "viking"):
        c.put(8, 8, "N")
        c.put(8, 9, "N")
    lying = Canvas(H, W)
    for y in range(H):
        for x in range(W):
            lying.rows[W - 1 - x][y] = c.rows[y][x]
    return lying


def draw_band_front(role, person, frame, guitar=GUITAR):
    """Chanteur, guitariste ou bassiste : quatre images de jeu, deux de pause."""
    c = Canvas(BAND_W, H)
    body = Canvas(W, H)
    playing, bang, drinking = frame < 4, frame in (1, 3), frame == 5
    singer = role == "singer"
    body.blit(LEGS_FRONT[{0: "a", 2: "b"}.get(frame, "idle")], 0, 18)
    draw_torso(body, person, "down", TORSO["down"], 10)
    draw_head(body, person, "down", 0, 4 if bang else 0, bang=bang)
    c.blit(body.rows, 8, 0)

    if singer:
        # Micro sur pied, tenu à bout de bras quand il chante.
        if playing:
            lean = 0 if frame in (0, 1) else 1
            c.blit(["OOO", "OZO", "OKO", "OSO", "OTO"], 14 + lean, 9)
            if frame == 2:
                # Cornes du diable.
                c.blit(["O.O.", "SOS.", "SSS.", "OSO.", "OTO.", "OTO.", "OTO.", "OTO."], 21, 3)
                c.blit(["OTTTO", "TTTO."], 19, 11)
        else:
            c.blit(["OOO", "OZO", "OKO", ".K."] + [".K."] * 7 + ["OOO"], 24, 12)
    else:
        c.blit(guitar, 6, 11)
        c.blit(["SS", "SS"], 19 if frame % 2 else 17, 14)
        c.blit(["OSS", "OSS"], 10, 14 + (2 if frame in (1, 3) else 0))
    if drinking:
        c.blit(["OOOO", "OWWO", "OGGO", "OGGO", "OOOO"], 14, 7)
        c.blit(["OSO", "OTO", "OTO"], 18, 10)
    return c


def draw_singer_dive(person, has_landed):
    """Chanteur qui tombe de scène, à plat ventre, son pied de micro pointé vers le bas."""
    c = Canvas(40, 36)
    # Sa tête de bouc n'a pas de version aux yeux clos.
    lying = draw_dead(person, None).rows
    y0 = 14 if has_landed else 1
    # Le pied traverse : base en l'air, micro planté vers le bas.
    top = 2 if has_landed else 6
    pole = ["OOOOOOO", ".OOOOO."] + ["..OKO.."] * 18 + ["..OZO..", "...O..."]
    c.blit(pole[:-4] if has_landed else pole, 25, top)
    c.blit(lying, 6, y0)
    if not has_landed:
        # Bras qui battent l'air.
        c.blit(["OSO", "OSO", "OTO"], 14, 13)
        c.blit(["OTO", "OSO"], 19, 0)
    return c


def draw_drummer(person, frame):
    """Buste seul : le reste est caché par la batterie, dessinée dans les tuiles."""
    c = Canvas(BAND_W, H)
    bang = frame in (1, 3)
    for y, row in enumerate(TORSO["down"][:6]):
        for x, key in enumerate(row):
            # Bras retirés : ils tiennent les baguettes.
            if key != "." and 4 <= x <= 11:
                c.put(8 + x, 18 + y, "O" if x in (4, 11) else key)
    body = Canvas(W, H)
    draw_head(body, person, "down", 0, 9 + (2 if bang else 0))
    c.blit(body.rows, 8, 0)
    raised = [["..b.....", "..b.....", "...b....", "..OSO...", "..OSO...", "..OSSO..",
               "...OSSO.", "....OSSO", ".....OO."], 4, 9]
    lowered = [["..OOOOOO", ".OSSSSSO", "bSSOOOO.", ".bOO....", "..bb...."], 4, 18]
    if frame < 4:
        left_up = frame in (0, 1)
        for is_left in (True, False):
            rows, x, y = raised if is_left == left_up else lowered
            rows = rows if is_left else [row[::-1] for row in rows]
            c.blit(rows, x if is_left else BAND_W - x - 8, y)
    else:
        rows, x, y = lowered
        c.blit(rows, x, y)
        if frame == 5:
            c.blit(["OOOO", "OWWO", "OGGO", "OGGO", "OOOO"], 14, 16)
            c.blit(["OOO..", "SSSO.", "OOSSO", "..OSO"], 17, 18)
        else:
            c.blit([row[::-1] for row in rows], BAND_W - x - 8, y)
    return c


def build_band_sheet(role, person, instrument=None, guitar=GUITAR):
    palette = dict(person["palette"], m=instrument or "000000", b="d0a468")
    frames = [draw_drummer(person, i) if role == "drummer"
              else draw_band_front(role, person, i, guitar) for i in range(6)]
    images = [to_pixels(frame, palette) for frame in frames]
    return [sum((image[y] for image in images), []) for y in range(H)]


def build_dive_sheet(singer):
    palette = dict(singer["palette"], m="000000", b="d0a468")
    dive = [to_pixels(draw_singer_dive(singer, landed), palette) for landed in (False, True)]
    return [a + b for a, b in zip(*dive)]


def build_smoke():
    """Fumée de scène, cinq cases de 32x32 : elle monte, cache un musicien, puis se dissipe."""
    # Boules de fumée : centre et rayon, pour chaque case.
    frames = [
        [(10, 28, 4), (17, 27, 5), (23, 29, 3)],
        [(8, 25, 6), (16, 21, 8), (24, 25, 6), (16, 28, 7)],
        [(9, 24, 8), (22, 24, 8), (16, 17, 9), (10, 13, 7), (22, 12, 7), (16, 8, 6)],
        [(7, 17, 6), (25, 16, 6), (15, 8, 6), (12, 26, 5), (22, 27, 4)],
        [(5, 11, 3), (26, 9, 3), (15, 4, 3), (21, 20, 2)],
    ]
    pixels = []
    for y in range(32):
        row = []
        for balls in frames:
            for x in range(32):
                inside = [(cx, cy, r) for cx, cy, r in balls
                          if (x - cx) ** 2 + (y - cy) ** 2 <= r * r]
                # Éclairée d'en haut : le bas de chaque boule est dans l'ombre.
                lit = any((x - cx + 1) ** 2 + (y - cy + 2) ** 2 <= (r - 1) ** 2
                          for cx, cy, r in inside)
                row.append((0, 0, 0, 0) if not inside else
                           (212, 208, 220, 255) if lit else (156, 150, 172, 255))
        pixels.append(row)
    return pixels


def used_poses(name):
    if name.startswith("player"):
        return {"idle", "step_a", "step_b", "bang", "kill_a", "kill_b", "carry", "carry_a",
                "carry_b", "phone"}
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


def build_blood_drop():
    rows = ["..RR....", ".RRRR...", ".RRrR.R.", "..RR....", "......R."]
    colors = {".": (0, 0, 0, 0), "R": (122, 12, 26, 255), "r": (176, 28, 44, 255)}
    return [[colors[k] for k in row] for row in rows]


def build_can():
    rows = [".OOO.", "OrWrO", "OrrrO", ".OOO."]
    colors = {".": (0, 0, 0, 0), "O": (26, 20, 32, 255), "r": (208, 72, 56, 255),
              "W": (244, 240, 230, 255)}
    return [[colors[k] for k in row] for row in rows]


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "sprites")
    for name, person in LOOKS.items():
        write_png(target / f"{name}.png", build_sheet(name, person))
    for name, person in BAND.items():
        write_png(target / f"{name}.png",
                  build_band_sheet(name.removeprefix("band_"), person, INSTRUMENTS.get(name)))
    write_png(target / "band_singer_dive.png", build_dive_sheet(BAND["band_singer"]))
    for style, (members, guitar, colors) in OTHER_BANDS.items():
        for role, person in members.items():
            write_png(target / f"band_{style}_{role}.png",
                      build_band_sheet(role, person, colors.get(role), guitar))
        write_png(target / f"band_{style}_singer_dive.png", build_dive_sheet(members["singer"]))
    write_png(target / "smoke.png", build_smoke())
    write_png(target / "blood.png", build_blood())
    write_png(target / "can.png", build_can())
    write_png(target / "blood_drop.png", build_blood_drop())
    count = len(LOOKS) + len(BAND) + sum(len(band[0]) for band in OTHER_BANDS.values())
    print(f"{count} personnages dessinés dans {target}")


if __name__ == "__main__":
    main()
