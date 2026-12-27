#!/usr/bin/env python3
"""Synthétise la musique et les bruitages dans assets/audio/ (nécessite numpy).

Attention : relancer ce script écrase les WAV portant les mêmes noms.
Les boucles sont calculées dans un tampon circulaire : leur raccord est inaudible.
"""
import sys
import wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

RATE = 44100      # calcul
OUT_RATE = 22050  # fichiers
E1 = 41.2


# --- Outils --------------------------------------------------------------------------------

def shape(signal, curve):
    """Filtre un signal par une courbe de gain fonction de la fréquence."""
    freqs = np.fft.rfftfreq(len(signal), 1 / RATE)
    return np.fft.irfft(np.fft.rfft(signal) * curve(freqs), len(signal))


def band(low, high, slope=2):
    def curve(f):
        f = np.maximum(f, 1.0)
        return 1 / np.sqrt(1 + (low / f) ** (2 * slope)) / np.sqrt(1 + (f / high) ** (2 * slope))
    return curve


def formants(*peaks):
    def curve(f):
        return sum(gain * np.exp(-((f - freq) / width) ** 2) for freq, width, gain in peaks)
    return curve


def seconds(duration):
    return np.arange(int(duration * RATE)) / RATE


def fade(signal, attack=0.003, release=0.02):
    a, r = max(1, int(attack * RATE)), max(1, int(release * RATE))
    signal = signal.copy()
    signal[:a] *= np.linspace(0, 1, a)
    signal[-r:] *= np.linspace(1, 0, r)
    return signal


def normalize(signal, peak=0.9):
    return signal * peak / (np.max(np.abs(signal)) + 1e-9)


def add(buffer, signal, time, gain=1.0):
    """Ajoute un son ; ce qui dépasse de la fin revient au début (boucle)."""
    index = (int(round(time * RATE)) + np.arange(len(signal))) % len(buffer)
    np.add.at(buffer, index, signal * gain)


def place(length, *sounds):
    """Assemble des sons (signal, instant, gain) sans boucler."""
    buffer = np.zeros(int(length * RATE))
    for signal, time, gain in sounds:
        start = int(time * RATE)
        end = min(len(buffer), start + len(signal))
        buffer[start:end] += signal[:end - start] * gain
    return buffer


def save(path, signal, peak=0.9):
    if not np.isfinite(signal).all():
        raise ValueError(f"signal invalide : {path.name}")
    signal = normalize(shape(signal, band(20, 9500, 6)), peak)[::RATE // OUT_RATE]
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(OUT_RATE)
        f.writeframes((np.clip(signal, -1, 1) * 32767).astype("<i2").tobytes())


# --- Instruments ---------------------------------------------------------------------------

def pluck(freq, duration, damping, rng):
    """Corde pincée (Karplus-Strong)."""
    period = max(2, int(round(RATE / freq)))
    block = rng.uniform(-1, 1, period)
    blocks = []
    for _ in range(int(duration * RATE) // period + 1):
        blocks.append(block)
        block = damping * 0.5 * (block + np.roll(block, 1))
    return np.concatenate(blocks)[:int(duration * RATE)]


def chord(semitone, duration, muted, rng):
    """Accord de puissance sur la corde grave."""
    root = 2 * E1 * 2 ** (semitone / 12)
    damping = 0.93 if muted else 0.998
    notes = [(root, 1.0), (root * 1.498, 0.8)] + ([] if muted else [(root * 2, 0.6)])
    length = min(duration, 0.16) if muted else duration
    return fade(sum(pluck(f, length, damping, rng) * g for f, g in notes), 0.001, 0.015)


def distort(signal, drive):
    signal = shape(signal, band(90, 5000))
    signal = np.tanh(normalize(signal, 1.0) * drive)
    # Enceinte de guitare : bosse dans les médiums, aigus coupés.
    return shape(signal, lambda f: band(85, 4300, 3)(f) * (1 + 0.7 * np.exp(-((f - 1700) / 900) ** 2)))


def kick():
    t = seconds(0.22)
    phase = 2 * np.pi * np.cumsum(48 + 130 * np.exp(-t * 45)) / RATE
    click = np.random.default_rng(1).uniform(-1, 1, len(t)) * np.exp(-t * 400)
    return np.sin(phase) * np.exp(-t * 16) + 0.5 * click


def snare():
    t = seconds(0.22)
    noise = shape(np.random.default_rng(2).normal(0, 1, len(t)), band(900, 8000))
    return normalize(noise) * np.exp(-t * 20) + 0.7 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 28)


def hat(duration=0.05, seed=3):
    t = seconds(duration * 3)
    noise = shape(np.random.default_rng(seed).normal(0, 1, len(t)), band(6500, 12000, 4))
    return normalize(noise) * np.exp(-t / duration * 1.6)


def crash():
    t = seconds(1.6)
    noise = shape(np.random.default_rng(4).normal(0, 1, len(t)), band(3000, 11000, 2))
    ring = sum(np.sin(2 * np.pi * f * t) for f in (3120, 4370, 5230, 6890)) * 0.05
    return (normalize(noise) + ring) * np.exp(-t * 2.8)


def voice(freqs, peaks, rough=0.0, seed=0, breath=0.05):
    """Voix : source en dents de scie filtrée par des formants."""
    rng = np.random.default_rng(seed)
    n = len(freqs)
    jitter = np.interp(np.arange(n), np.arange(0, n + 400, 400), rng.normal(0, 1, n // 400 + 2)[:len(np.arange(0, n + 400, 400))])
    phase = np.cumsum(freqs * (1 + 0.012 * jitter + rough * 0.25 * rng.normal(0, 1, n))) / RATE
    source = 2 * (phase % 1) - 1 + breath * rng.normal(0, 1, n)
    if rough:
        source = np.tanh(source * 4) * (0.6 + 0.4 * np.sin(2 * np.pi * np.cumsum(freqs / 2) / RATE))
    return normalize(shape(source, formants(*peaks)), 1.0)


AH = [(750, 160, 1.0), (1250, 200, 0.7), (2700, 350, 0.35), (3600, 400, 0.15)]
OH = [(450, 120, 1.0), (850, 160, 0.6), (2500, 300, 0.12)]
EH = [(520, 130, 1.0), (1750, 220, 0.5), (2500, 300, 0.25)]


# --- Morceaux ------------------------------------------------------------------------------
# Une mesure = 16 doubles croches. Chiffre : corde étouffée, à ce demi-ton. Lettre : accord
# ouvert (A = 0, B = 1…), prolongé par « - ». Point : silence.

GALLOP = ["0.000.000.00D-B-", "0.000.000.00G-F-", "0.000.000.00D-B-", "B---A---G---F---"]
ANTHEM = ["A-------I-------", "D-------K-------", "A-------I-------", "F---G---H-------"]
THRASH = ["0000000000003311", "0000000000006655", "0000000000003311", "B-B-D-D-G-G-F-D-"]
CRUSH = ["A--A--A-....B-A-", "A--A--A-....G-F-", "A--A--A-....B-A-", "D--D--B-A-------"]
DOOM = ["A-------------B-", "A---------G-F---", "A-------------B-", "D-------B-------"]
MARCH = ["0.0.D-0.0.B-0.0.", "0.0.G-0.0.F-D-B-", "0.0.D-0.0.B-0.0.", "I-----H---G-F---"]

BEATS = {
    "gallop": ("x.xxx.xxx.xxx.xx", "....x.......x...", "x.x.x.x.x.x.x.x.", 4),
    "anthem": ("x.....x.x.x.....", "....x.......x...", "x...x...x...x...", 1),
    "thrash": ("x...x...x...x...", "..x...x...x...x.", "x.x.x.x.x.x.x.x.", 4),
    "crush": ("x..x..x.....x.x.", "........x.......", "x...x...x...x...", 2),
    "doom": ("x.......x.x.....", "........x.......", "x...x...x...x...", 1),
    "march": ("xxxxxxxxxxxxxxxx", "....x.......x...", "x...x...x...x...", 2),
}

# Mélodie de guitare solo : (demi-ton au-dessus du mi, durée en doubles croches).
LEADS = {
    "anthem": [(12, 4), (15, 4), (19, 6), (18, 2), (15, 4), (14, 4), (10, 8),
               (12, 4), (15, 4), (20, 6), (19, 2), (17, 4), (18, 4), (19, 8)],
    "doom": [(12, 12), (13, 4), (12, 8), (7, 8), (12, 12), (13, 4), (15, 8), (13, 8)],
}

SONGS = {
    "song_gallop": (160, [("gallop", GALLOP), ("gallop", GALLOP), ("anthem", ANTHEM),
                          ("anthem", ANTHEM)], 11),
    "song_thrash": (184, [("thrash", THRASH), ("thrash", THRASH), ("crush", CRUSH),
                          ("crush", CRUSH), ("thrash", THRASH)], 22),
    "song_doom": (112, [("doom", DOOM), ("march", MARCH), ("doom", DOOM)], 33),
}


def parse_bar(bar):
    """Renvoie des notes (position, durée, demi-ton, étouffée)."""
    notes = []
    for i, key in enumerate(bar):
        if key.isdigit():
            notes.append((i, 1, int(key), True))
        elif key.isalpha():
            length = 1
            while i + length < 16 and bar[i + length] == "-":
                length += 1
            notes.append((i, length, ord(key) - ord("A"), False))
    return notes


def build_song(name):
    tempo, sections, seed = SONGS[name]
    rng = np.random.default_rng(seed)
    step = 60 / tempo / 4
    bars = [(style, index, bar) for style, riff in sections for index, bar in enumerate(riff)]
    total = int(round(len(bars) * 16 * step * RATE))
    left, right, bass, lead, drums, growl = (np.zeros(total) for _ in range(6))
    parts = {"k": kick(), "s": snare(), "h": hat(), "c": crash()}

    for number, (style, index, bar) in enumerate(bars):
        start = number * 16 * step
        for position, length, semitone, muted in parse_bar(bar):
            time, duration = start + position * step, length * step
            # Deux prises légèrement différentes épaississent le son.
            add(left, chord(semitone, duration, muted, rng), time)
            add(right, chord(semitone, duration, muted, rng), time + 0.006)
            tone = pluck(E1 * 2 ** (semitone / 12), max(duration, 0.12), 0.996, rng)
            add(bass, fade(tone, 0.002, 0.02), time)
        kicks, snares, hats, crash_every = BEATS[style]
        for i in range(16):
            time = start + i * step
            if kicks[i] == "x":
                add(drums, parts["k"], time, 1.0)
            if snares[i] == "x":
                add(drums, parts["s"], time, 0.8)
            if hats[i] == "x":
                add(drums, parts["h"], time, 0.25)
        if index % crash_every == 0:
            add(drums, parts["c"], start, 0.45)
        if index == 3:
            for i, gain in zip(range(12, 16), (0.5, 0.6, 0.75, 0.9)):
                add(drums, parts["s"], start + i * step, gain)
        # Chant guttural : quelques syllabes par mesure, sauf quand la guitare solo joue.
        if style not in LEADS and index % 2 == 0:
            for i, peaks in ((0, OH), (4, AH), (7, EH), (10, OH)):
                t = seconds(step * 2.6)
                freqs = 78 - 14 * t / t[-1]
                add(growl, fade(voice(freqs, peaks, 1.0, int(rng.integers(1e6)), 0.4), 0.02, 0.09),
                    start + i * step)
        if style in LEADS and index == 0:
            time = start
            for semitone, length in LEADS[style]:
                duration = length * step
                t = seconds(duration)
                freq = 4 * E1 * 2 ** (semitone / 12) * (1 + 0.006 * np.sin(2 * np.pi * 5.5 * t))
                note = 2 * ((np.cumsum(freq) / RATE) % 1) - 1
                add(lead, fade(note, 0.008, 0.03), time)
                time += duration

    guitars = distort(left, 14) + distort(right, 11)
    mix = (0.62 * normalize(guitars)
           + 0.45 * normalize(shape(np.tanh(3 * normalize(bass)), band(40, 900)))
           + 0.75 * normalize(drums)
           + 0.22 * normalize(shape(growl, band(150, 3500)))
           + 0.2 * (normalize(shape(np.tanh(2 * lead), band(400, 3500))) if lead.any() else 0))
    # Légère compression d'ensemble.
    return np.tanh(1.3 * mix)


# --- Bruitages -----------------------------------------------------------------------------

def crowd_loop():
    """Brouhaha : une quarantaine de voix qui bavardent, et quelques verres."""
    rng = np.random.default_rng(5)
    out = np.zeros(int(12 * RATE))
    for person in range(42):
        pitch, time = rng.uniform(95, 230), rng.uniform(0, 12)
        gain, end = rng.uniform(0.15, 0.6), time + rng.uniform(3, 8)
        while time < end:
            t = seconds(rng.uniform(0.09, 0.24))
            peaks = [AH, OH, EH][rng.integers(3)]
            syllable = voice(pitch * (1 + rng.uniform(-0.15, 0.15)) * np.ones(len(t)), peaks,
                             0, int(rng.integers(1e6)))
            add(out, syllable * np.maximum(np.sin(np.pi * t / t[-1]), 0) ** 1.5, time, gain)
            time += t[-1] + rng.uniform(0.01, 0.12)
    out = shape(out, band(150, 2600))
    for _ in range(5):
        t = seconds(0.5)
        f = rng.uniform(2300, 3400)
        clink = (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 2.41 * t)) * np.exp(-t * 14)
        add(out, clink, rng.uniform(0, 12), 0.35 * np.max(np.abs(out)) / 1.5)
    return out


def cheer(duration=2.6, seed=6):
    rng = np.random.default_rng(seed)
    out = np.zeros(int(duration * RATE))
    for _ in range(34):
        length = rng.uniform(0.7, 1.6)
        t = seconds(length)
        pitch = rng.uniform(160, 420) * (1 + 0.25 * np.sin(np.pi * t / length))
        shout = voice(pitch, AH if rng.random() < 0.6 else OH, 0, int(rng.integers(1e6)), 0.3)
        out = out + place(duration, (shout * np.sin(np.pi * t / length), rng.uniform(0, duration - length), rng.uniform(0.3, 1)))
    t = seconds(duration)
    noise = shape(rng.normal(0, 1, len(t)), band(500, 4000))
    return normalize(out) + 0.35 * normalize(noise) * np.sin(np.pi * t / duration)


def ringing_chord(semitone, duration, seed, drive=12):
    rng = np.random.default_rng(seed)
    t = seconds(duration)
    return distort(chord(semitone, duration, False, rng), drive) * np.exp(-t * 1.4)


def song_end():
    return place(3.4, (normalize(ringing_chord(0, 3.2, 7)), 0, 0.8), (kick(), 0, 0.9),
                 (crash(), 0, 0.6), (normalize(cheer()), 0.5, 0.45))


def stab():
    t = seconds(0.3)
    rng = np.random.default_rng(8)
    swish = shape(rng.normal(0, 1, len(t)), band(2500, 8000)) * np.exp(-((t - 0.04) / 0.025) ** 2)
    squish = shape(rng.normal(0, 1, len(t)), band(200, 1400)) * np.exp(-np.maximum(t - 0.07, 0) * 22) * (t > 0.07)
    squish *= 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 38 * t))
    thud = np.sin(2 * np.pi * 85 * t) * np.exp(-np.maximum(t - 0.07, 0) * 25) * (t > 0.07)
    return 0.6 * normalize(swish) + normalize(squish) + 0.8 * thud


def scream(high, low, duration, seed):
    t = seconds(duration)
    x = t / duration
    freqs = low + (high - low) * np.sin(np.pi * np.minimum(x * 1.5 + 0.2, 1)) ** 0.7
    freqs = freqs * (1 + 0.035 * np.sin(2 * np.pi * 9 * t))
    return fade(voice(freqs, AH, 0.05, seed, 0.15), 0.02, 0.15) * (1 - 0.4 * x)


def death():
    t = seconds(0.55)
    freqs = 330 * np.exp(-t * 2.2)
    return fade(voice(freqs, EH, 0.15, 9, 0.3), 0.01, 0.2)


def huh():
    t = seconds(0.32)
    return fade(voice(150 + 130 * (t / 0.32) ** 2, OH, 0, 10), 0.03, 0.08)


def snore():
    t = seconds(1.6)
    rng = np.random.default_rng(12)
    rattle = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * (26 + 6 * t) * t))
    inhale = shape(rng.normal(0, 1, len(t)) * rattle, band(150, 900)) * np.exp(-((t - 0.45) / 0.25) ** 2)
    whistle = np.sin(2 * np.pi * np.cumsum(900 - 250 * t) / RATE) * np.exp(-((t - 1.15) / 0.18) ** 2)
    return normalize(inhale) + 0.18 * whistle


def phone():
    keys = [(770, 1336), (697, 1209), (852, 1477)]
    sounds = []
    for i, (a, b) in enumerate(keys):
        t = seconds(0.11)
        tone = np.sin(2 * np.pi * a * t) + np.sin(2 * np.pi * b * t)
        sounds.append((fade(np.tanh(2 * tone), 0.004, 0.01), i * 0.16, 0.6))
    t = seconds(0.45)
    sounds.append((fade(np.sin(2 * np.pi * 440 * t), 0.01, 0.03), 0.65, 0.4))
    return place(1.15, *sounds)


def siren():
    t = seconds(2.4)
    freqs = np.where((t // 0.5) % 2 == 0, 435.0, 580.0)
    tone = np.tanh(3 * np.sin(2 * np.pi * np.cumsum(freqs) / RATE))
    return shape(tone, band(300, 2500)) * np.sin(np.pi * t / 2.4) ** 0.6


def whistle():
    t = seconds(0.55)
    warble = 1 + 0.03 * np.sign(np.sin(2 * np.pi * 34 * t))
    tone = np.sin(2 * np.pi * np.cumsum(2350 * warble) / RATE)
    breath = shape(np.random.default_rng(13).normal(0, 1, len(t)), band(1800, 4500))
    return fade(tone + 0.25 * normalize(breath), 0.01, 0.06)


def thud(freq, seed):
    t = seconds(0.25)
    noise = shape(np.random.default_rng(seed).normal(0, 1, len(t)), band(80, 700))
    return np.sin(2 * np.pi * freq * t * np.exp(-t * 2)) * np.exp(-t * 18) + 0.6 * normalize(noise) * np.exp(-t * 25)


def pick_up():
    t = seconds(0.28)
    grunt = fade(voice(105 + 40 * t / 0.28, EH, 0.1, 14, 0.2), 0.03, 0.08)
    return place(0.35, (grunt, 0, 0.8), (thud(110, 15), 0.02, 0.4))


def target_down():
    t = seconds(0.9)
    bell = sum(g * np.sin(2 * np.pi * f * t) * np.exp(-t * d)
               for f, g, d in ((220, 1, 4), (277, 0.6, 5), (523, 0.5, 6), (1187, 0.3, 9)))
    return fade(bell, 0.002, 0.05)


def victory():
    notes = [(0, 0.0, 0.16), (0, 0.18, 0.16), (0, 0.36, 0.16), (3, 0.54, 0.3), (5, 0.86, 0.3),
             (7, 1.18, 0.3), (12, 1.5, 1.8)]
    sounds = [(normalize(ringing_chord(s, d, 20 + i)), t, 0.8) for i, (s, t, d) in enumerate(notes)]
    drums = [(kick(), t, 0.8) for _, t, _ in notes] + [(crash(), 1.5, 0.6)]
    return place(3.4, *sounds, *drums)


def defeat():
    t = seconds(0.12)
    click = shape(np.random.default_rng(16).normal(0, 1, len(t)), band(2500, 8000)) * np.exp(-t * 60)
    cuffs = [(normalize(click), 0, 0.7), (normalize(click), 0.14, 0.7)]
    notes = [(5, 0.4, 0.4), (4, 0.82, 0.4), (3, 1.24, 0.4), (-1, 1.66, 1.6)]
    return place(3.3, *cuffs, *[(normalize(ringing_chord(s, d, 30 + i)), t, 0.8)
                                for i, (s, t, d) in enumerate(notes)])


EFFECTS = {
    "crowd_loop": (crowd_loop, 0.6), "cheer": (cheer, 0.7), "song_end": (song_end, 0.9),
    "stab": (stab, 0.8), "death": (death, 0.7), "huh": (huh, 0.45), "snore": (snore, 0.3),
    "scream_1": (lambda: scream(820, 480, 0.9, 40), 0.6),
    "scream_2": (lambda: scream(560, 300, 0.8, 41), 0.6),
    "scream_3": (lambda: scream(1020, 620, 0.7, 42), 0.55),
    "phone": (phone, 0.4), "siren": (siren, 0.5), "whistle": (whistle, 0.5),
    "pick_up": (pick_up, 0.6), "drop": (lambda: thud(70, 17), 0.8),
    "target_down": (target_down, 0.6), "victory": (victory, 0.85), "defeat": (defeat, 0.85),
}


def render(job):
    kind, name, target = job
    if kind == "music":
        save(target / "music" / f"{name}.wav", build_song(name), 0.9)
    else:
        function, peak = EFFECTS[name]
        signal = function()
        if not name.endswith("_loop"):
            signal = fade(signal, 0.001, 0.01)
        save(target / "sfx" / f"{name}.wav", signal, peak)
    return name


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "audio")
    jobs = [("music", name, target) for name in SONGS] + [("sfx", name, target) for name in EFFECTS]
    with ProcessPoolExecutor(max_workers=3) as pool:
        names = list(pool.map(render, jobs))
    print(f"{len(names)} sons créés dans {target}")


if __name__ == "__main__":
    main()
