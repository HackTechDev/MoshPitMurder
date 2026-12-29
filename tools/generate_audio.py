#!/usr/bin/env python3
"""Synthétise les bruitages dans assets/audio/sfx/ (nécessite numpy).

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


def hide():
    """Couvercle qui grince, puis choc sourd."""
    t = seconds(0.3)
    creak = 2 * ((np.cumsum(170 + 240 * t + 30 * np.sin(2 * np.pi * 17 * t)) / RATE) % 1) - 1
    creak = fade(shape(creak, band(500, 2600)), 0.03, 0.08)
    slam = shape(np.random.default_rng(18).normal(0, 1, len(t)), band(300, 3000)) * np.exp(-t * 30)
    return place(0.75, (normalize(creak), 0, 0.3), (thud(62, 19), 0.3, 1.0), (normalize(slam), 0.36, 0.5))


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


def snare(seed):
    t = seconds(0.18)
    noise = shape(np.random.default_rng(seed).normal(0, 1, len(t)), band(1200, 8000))
    return normalize(noise) * np.exp(-t * 28) + 0.6 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30)


def drum_solo():
    """Roulements de plus en plus serrés, puis coup de cymbale."""
    sounds, time, step, index = [], 0.0, 0.2, 0
    while time < 2.9:
        tom = thud((150, 120, 95, 75)[index % 4], 50 + index)
        sounds.append((snare(index) if index % 3 else normalize(tom), time, 0.8))
        if index % 2 == 0:
            sounds.append((kick(), time, 0.8))
        time, step, index = time + step, max(step * 0.965, 0.09), index + 1
    return place(3.5, *sounds, (kick(), 2.95, 1.0), (crash(), 2.95, 0.7))


def desk():
    """Interrupteur, puis ronflement électrique."""
    t = seconds(0.45)
    hum = np.tanh(4 * np.sin(2 * np.pi * 100 * t)) * np.exp(-t * 7)
    click = shape(np.random.default_rng(60).normal(0, 1, len(t)), band(1500, 7000)) * np.exp(-t * 90)
    return normalize(click) + 0.4 * hum


def amp_crash():
    t = seconds(1.2)
    debris = shape(np.random.default_rng(61).normal(0, 1, len(t)), band(400, 6000)) * np.exp(-t * 5)
    return place(1.8, (thud(45, 62), 0, 1.0), (normalize(debris), 0.02, 0.7),
                 (normalize(ringing_chord(-5, 1.5, 63)), 0.05, 0.6), (crash(), 0.05, 0.4))


def zap():
    t = seconds(0.6)
    buzz = np.sign(np.sin(2 * np.pi * 100 * t)) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 27 * t)))
    noise = shape(np.random.default_rng(64).normal(0, 1, len(t)), band(2000, 9000))
    return fade(shape(buzz, band(300, 5000)) + 0.6 * normalize(noise) * np.abs(buzz), 0.002, 0.1)


def can():
    t = seconds(0.25)
    ring = sum(g * np.sin(2 * np.pi * f * t) for f, g in ((2100, 1), (3370, 0.7), (5120, 0.4)))
    clink = ring * np.exp(-t * 26)
    return place(0.7, (clink, 0, 0.9), (clink, 0.17, 0.5), (clink, 0.29, 0.3), (clink, 0.37, 0.15))


def choke():
    t = seconds(1.2)
    freqs = 150 - 50 * t / 1.2 + 12 * np.sin(2 * np.pi * 14 * t)
    return fade(voice(freqs, EH, 0.3, 65, 0.6), 0.05, 0.3) * (0.6 + 0.4 * np.sin(2 * np.pi * 7 * t))


def burn():
    """Souffle de flammes, puis grésillement."""
    t = seconds(1.6)
    rng = np.random.default_rng(66)
    whoosh = shape(rng.normal(0, 1, len(t)), band(80, 900)) * np.exp(-((t - 0.18) / 0.22) ** 2)
    pops = (rng.random(len(t)) > 0.9985) * rng.random(len(t))
    sizzle = shape(rng.normal(0, 1, len(t)), band(3000, 9000)) * np.exp(-t * 2.2)
    crackle = shape(pops, band(900, 6000))
    return fade(normalize(whoosh) + 0.25 * normalize(sizzle) + 0.5 * normalize(crackle), 0.01, 0.3)


def lift_fall():
    """Cri qui s'éloigne, puis un choc tout en bas."""
    return place(1.7, (scream(700, 220, 0.9, 67), 0, 0.6), (thud(48, 68), 1.0, 0.9))


def drown():
    """Bouillonnement étouffé, puis la chasse d'eau."""
    t = seconds(2.6)
    rng = np.random.default_rng(69)
    bubbles = np.zeros(len(t))
    for start in np.sort(rng.uniform(0, 1.5, 26)):
        u = np.clip(t - start, 0, None)
        freq = rng.uniform(180, 420)
        bubbles += (t >= start) * np.sin(2 * np.pi * (freq * u + 900 * u ** 2)) * np.exp(-u * 28)
    flush = shape(rng.normal(0, 1, len(t)), band(200, 1800)) * np.exp(-((t - 1.95) / 0.3) ** 2)
    return fade(normalize(bubbles) + 0.7 * normalize(flush), 0.01, 0.2)


def smash():
    """Guitare fracassée : bois qui casse et cordes qui sonnent."""
    t = seconds(0.4)
    wood = shape(np.random.default_rng(70).normal(0, 1, len(t)), band(300, 3500)) * np.exp(-t * 16)
    return place(1.4, (thud(90, 71), 0, 0.9), (normalize(wood), 0, 0.8),
                 (normalize(ringing_chord(3, 1.2, 72)), 0.01, 0.7))


def glass():
    """Bouteille brisée."""
    t = seconds(0.6)
    rng = np.random.default_rng(73)
    shards = sum(np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, d in
                 zip(rng.uniform(2500, 7500, 12), rng.uniform(8, 30, 12)))
    burst = shape(rng.normal(0, 1, len(t)), band(2000, 9000)) * np.exp(-t * 40)
    return fade(normalize(shards) + normalize(burst), 0.001, 0.1)


def pour():
    """Glouglou d'un bidon que l'on vide."""
    t = seconds(1.0)
    glug = np.sin(2 * np.pi * (170 + 60 * np.sin(2 * np.pi * 5 * t)) * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 5 * t))
    splash = shape(np.random.default_rng(74).normal(0, 1, len(t)), band(900, 5000))
    return fade(glug + 0.35 * normalize(splash), 0.05, 0.3)


def explosion():
    t = seconds(1.8)
    boom = shape(np.random.default_rng(75).normal(0, 1, len(t)), band(30, 700)) * np.exp(-t * 3.2)
    return place(2.2, (thud(38, 76), 0, 1.0), (normalize(boom), 0, 1.0), (crash(), 0.05, 0.3))


def acid():
    """Liquide qui mousse et attaque."""
    t = seconds(2.0)
    rng = np.random.default_rng(77)
    fizz = shape(rng.normal(0, 1, len(t)), band(2500, 8000)) * np.exp(-((t - 0.5) / 0.6) ** 2)
    bubbles = np.zeros(len(t))
    for start in rng.uniform(0, 1.6, 30):
        u = np.clip(t - start, 0, None)
        bubbles += (t >= start) * np.sin(2 * np.pi * rng.uniform(300, 800) * u) * np.exp(-u * 40)
    return fade(0.7 * normalize(fizz) + normalize(bubbles), 0.02, 0.3)


EFFECTS = {
    "acid": (acid, 0.55),
    "pour": (pour, 0.35), "explosion": (explosion, 0.95),
    "drown": (drown, 0.35), "smash": (smash, 0.85), "glass": (glass, 0.5),
    "lift_fall": (lift_fall, 0.7),
    "burn": (burn, 0.7),
    "amp_crash": (amp_crash, 0.9), "zap": (zap, 0.55), "can": (can, 0.6), "choke": (choke, 0.4),
    "drum_solo": (drum_solo, 0.8), "desk": (desk, 0.6),
    "crowd_loop": (crowd_loop, 0.6), "cheer": (cheer, 0.7), "song_end": (song_end, 0.9),
    "stab": (stab, 0.8), "death": (death, 0.7), "huh": (huh, 0.45), "snore": (snore, 0.3),
    "scream_1": (lambda: scream(820, 480, 0.9, 40), 0.6),
    "scream_2": (lambda: scream(560, 300, 0.8, 41), 0.6),
    "scream_3": (lambda: scream(1020, 620, 0.7, 42), 0.55),
    "phone": (phone, 0.4), "siren": (siren, 0.5), "whistle": (whistle, 0.5),
    "pick_up": (pick_up, 0.6), "hide": (hide, 0.8), "drop": (lambda: thud(70, 17), 0.8),
    "target_down": (target_down, 0.6), "victory": (victory, 0.85), "defeat": (defeat, 0.85),
}


def render(job):
    name, target = job
    function, peak = EFFECTS[name]
    signal = function()
    if not name.endswith("_loop"):
        signal = fade(signal, 0.001, 0.01)
    save(target / f"{name}.wav", signal, peak)
    return name


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parent.parent / "assets" / "audio" / "sfx")
    # Des noms en plus du dossier ne créent que ces sons.
    jobs = [(name, target) for name in sys.argv[2:] or EFFECTS]
    with ProcessPoolExecutor(max_workers=3) as pool:
        names = list(pool.map(render, jobs))
    print(f"{len(names)} sons créés dans {target}")


if __name__ == "__main__":
    main()
