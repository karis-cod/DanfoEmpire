# Makes the game's own synthesized sounds (no licence needed): the "week complete" win
# jingles (and an afrobeat groove generator, not used in the game now).
#   python tools/make_sounds.py            -> assets/audio/win.wav (WIN_PICK) and blowout.wav
#   python tools/make_sounds.py <folder>   -> also writes all three win candidates there
import sys
import wave

import numpy as np

RATE = 44100
WIN_PICK = "arcade"  # which win variant goes into the game: "brass", "afro" or "arcade"
rng = np.random.default_rng(7)  # fixed: the same sounds every time the tool runs


def silence(seconds: float) -> np.ndarray:
    return np.zeros(int(seconds * RATE))


def add(out: np.ndarray, sound: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(at * RATE)
    n = min(len(sound), len(out) - i)
    if n > 0:
        out[i:i + n] += sound[:n] * gain


def env(n: int, attack: float, decay: float, sustain: float = 0.0, release: float = 0.05) -> np.ndarray:
    t = np.arange(n) / RATE
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    d = sustain + (1 - sustain) * np.exp(-np.maximum(t - attack, 0) / max(decay, 1e-4))
    r = np.clip((n / RATE - t) / release, 0, 1)
    return a * d * r


def note_freq(name: str) -> float:
    names = {"C": 0, "C#": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "Ab": 8, "A": 9, "Bb": 10, "B": 11}
    pitch, octave = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((names[pitch] + 12 * (octave + 1) - 69) / 12)


# --- instruments -----------------------------------------------------------------------

def brass(freq: float, length: float, bright: float = 1.0) -> np.ndarray:
    n = int(length * RATE)
    t = np.arange(n) / RATE
    vib = 1 + 0.005 * np.sin(2 * np.pi * 5.5 * t) * np.clip(t / 0.25, 0, 1)
    opening = np.clip(t / 0.06, 0, 1)  # the tone brightens as the player blows
    s = np.zeros(n)
    for k in range(1, 9):
        for detune in (0.998, 1.0, 1.002):  # three slightly detuned "players"
            s += np.sin(2 * np.pi * freq * k * detune * vib * t) * (opening ** (k * 0.3)) / k ** (1.6 - 0.4 * bright)
    return s * env(n, 0.015, 0.6, 0.55, 0.08) / 3


def square(freq: float, length: float) -> np.ndarray:
    n = int(length * RATE)
    t = np.arange(n) / RATE
    s = np.sign(np.sin(2 * np.pi * freq * t)) * 0.6 + np.sin(2 * np.pi * freq * 2 * t) * 0.15
    return s * env(n, 0.003, 0.12, 0.35, 0.03)


def pluck(freq: float, length: float, bright: float = 0.6) -> np.ndarray:
    # Karplus-Strong string: a clean highlife guitar
    n = int(length * RATE)
    period = int(RATE / freq)
    buf = rng.uniform(-1, 1, period)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % period]
        buf[i % period] = (buf[i % period] * bright + buf[(i + 1) % period] * (1 - bright)) * 0.996
    return out * env(n, 0.002, 0.5, 0.0, 0.05)


def bass(freq: float, length: float) -> np.ndarray:
    n = int(length * RATE)
    t = np.arange(n) / RATE
    s = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(2 * np.pi * freq * 2 * t)
    return s * env(n, 0.005, 0.25, 0.3, 0.04)


def kick() -> np.ndarray:
    n = int(0.35 * RATE)
    t = np.arange(n) / RATE
    f = 45 + 110 * np.exp(-t / 0.04)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t / 0.12)


def hp_noise(n: int, amount: float) -> np.ndarray:
    x = rng.uniform(-1, 1, n)
    return x - amount * np.concatenate(([0.0], x[:-1]))  # simple high-pass: brighter noise


def clap() -> np.ndarray:
    n = int(0.22 * RATE)
    t = np.arange(n) / RATE
    burst = sum(np.exp(-np.maximum(t - d, 0) / 0.012) * (t >= d) for d in (0.0, 0.011, 0.022))
    return hp_noise(n, 0.85) * (burst * 0.6 + np.exp(-t / 0.07) * 0.5)


def shaker(accent: float) -> np.ndarray:
    n = int(0.06 * RATE)
    t = np.arange(n) / RATE
    return hp_noise(n, 0.97) * np.exp(-t / 0.018) * accent


def crash() -> np.ndarray:
    n = int(1.6 * RATE)
    t = np.arange(n) / RATE
    return hp_noise(n, 0.92) * np.exp(-t / 0.55) * 0.6


def talking_drum(start_freq: float, end_freq: float, length: float = 0.22) -> np.ndarray:
    n = int(length * RATE)
    t = np.arange(n) / RATE
    f = end_freq + (start_freq - end_freq) * np.exp(-t / 0.05)  # the squeezed-drum pitch bend
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t / 0.09)


def chord(names: list, length: float, voice) -> np.ndarray:
    return sum(voice(note_freq(n), length) for n in names) / len(names)


# --- the sounds --------------------------------------------------------------------------

def win_brass() -> np.ndarray:
    # Pickup run, a big accented note with a crash, then a rising finish on a held major chord.
    out = silence(2.6)
    s = 0.105  # one 16th at about 142 bpm
    for i, n in enumerate(["G4", "C5", "E5"]):
        add(out, brass(note_freq(n), s * 0.95), i * s, 0.7)
    add(out, brass(note_freq("G5"), s * 3, 1.2), 3 * s, 0.9)
    add(out, kick(), 3 * s, 0.9)
    add(out, crash(), 3 * s, 0.5)
    add(out, brass(note_freq("E5"), s * 0.9), 6 * s, 0.7)
    add(out, brass(note_freq("G5"), s * 0.9), 7 * s, 0.7)
    for i in range(4):  # snare roll into the last chord
        add(out, clap(), 6 * s + i * s / 2, 0.25 + i * 0.1)
    add(out, chord(["C5", "E5", "G5", "C6"], 1.5, lambda f, l: brass(f, l, 1.3)), 8 * s, 1.0)
    add(out, kick(), 8 * s, 1.0)
    add(out, crash(), 8 * s, 0.8)
    return out


def win_afro() -> np.ndarray:
    # One bar of a bright afrobeat groove, then a horn stab and a held chord.
    out = silence(3.0)
    beat = 60 / 120
    groove(out, 0.0, 1, beat)
    for i, n in enumerate(["C5", "E5", "G5"]):
        add(out, brass(note_freq(n), beat / 2 * 0.9, 1.2), 4 * beat - 1.5 * beat + i * beat / 2, 0.8)
    add(out, chord(["C5", "E5", "G5", "C6"], 1.2, lambda f, l: brass(f, l, 1.3)), 4 * beat, 1.0)
    add(out, kick(), 4 * beat, 1.0)
    add(out, crash(), 4 * beat, 0.6)
    return out


def win_arcade() -> np.ndarray:
    # A fast "level clear" arpeggio up two octaves, a trill, then a bright chord.
    out = silence(2.0)
    s = 0.06
    run = ["C5", "E5", "G5", "C6", "E6", "G6", "C7"]
    for i, n in enumerate(run):
        add(out, square(note_freq(n), s * 1.4), i * s, 0.45)
    t0 = len(run) * s
    for i in range(6):
        add(out, square(note_freq("G6" if i % 2 else "E6"), s), t0 + i * s, 0.35)
    add(out, chord(["C6", "E6", "G6"], 1.0, square), t0 + 6 * s, 0.6)
    add(out, crash(), t0 + 6 * s, 0.3)
    return out


def groove(out: np.ndarray, at: float, bars: int, beat: float) -> None:
    sixteenth = beat / 4
    for b in range(bars):
        bar = at + b * 4 * beat
        for step in range(16):  # shekere: every 16th, with a lilt on the off-beats
            accent = 0.9 if step % 4 == 0 else 0.55 if step % 2 == 0 else 0.35
            swing = sixteenth * 0.12 if step % 2 else 0.0
            add(out, shaker(accent), bar + step * sixteenth + swing, 0.35)
        for step in (0, 6, 8, 11):  # kick: the afrobeat push, not four on the floor
            add(out, kick(), bar + step * sixteenth, 0.8)
        for step in (4, 12):
            add(out, clap(), bar + step * sixteenth, 0.5)
        for step, (a, z) in zip((3, 7, 10, 14, 15), ((260, 180), (200, 280), (300, 190), (220, 170), (250, 330))):
            add(out, talking_drum(a, z), bar + step * sixteenth, 0.45)
        line = [("C2", 0), ("C2", 3), ("Eb2", 6), ("F2", 8), ("G2", 11), ("F2", 13), ("Eb2", 14)]
        for n, step in line:
            add(out, bass(note_freq(n), sixteenth * 2.2), bar + step * sixteenth, 0.6)
        riff = ["G4", "C5", "E5", "C5", "D5", "G4", "B4", "D5"]  # highlife guitar, C to G
        for i, n in enumerate(riff):
            add(out, pluck(note_freq(n), sixteenth * 2.5), bar + i * 2 * sixteenth + sixteenth, 0.35)


def blowout() -> np.ndarray:
    # A speaker blowing: a hard pop, a low thump, crackle, then a dying fizz.
    n = int(0.7 * RATE)
    t = np.arange(n) / RATE
    pop = hp_noise(n, 0.3) * np.exp(-t / 0.012) * 1.0
    thump = np.sin(2 * np.pi * np.cumsum(70 + 90 * np.exp(-t / 0.03)) / RATE) * np.exp(-t / 0.09) * 0.9
    crackle = np.zeros(n)
    for _ in range(40):  # random clicks, thinning out
        i = int(rng.exponential(0.12) * RATE)
        if i < n - 200:
            crackle[i:i + 200] += hp_noise(200, 0.9) * np.exp(-np.arange(200) / 40) * rng.uniform(0.2, 0.7)
    fizz = hp_noise(n, 0.97) * np.exp(-t / 0.25) * 0.15
    return pop + thump + crackle + fizz


def afrobeat() -> np.ndarray:
    # About 4 seconds: two bars of groove with a horn stab at the end of each.
    beat = 60 / 112
    out = silence(8 * beat + 0.6)
    groove(out, 0.0, 2, beat)
    for b in range(2):
        stab = b * 4 * beat + 3.5 * beat
        add(out, chord(["E5", "G5", "C6"], beat * 0.45, lambda f, l: brass(f, l, 1.2)), stab, 0.6)
    tail = np.ones(len(out))
    fade = int(0.5 * RATE)
    tail[-fade:] = np.linspace(1, 0, fade)
    return out * tail


def save(path: str, s: np.ndarray) -> None:
    s = s / (np.max(np.abs(s)) or 1.0) * 0.85
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes((s * 32767).astype("<i2").tobytes())


WINS = {"brass": win_brass, "afro": win_afro, "arcade": win_arcade}

if __name__ == "__main__":
    save("assets/audio/win.wav", WINS[WIN_PICK]())
    save("assets/audio/blowout.wav", blowout())
    if len(sys.argv) > 1:
        for name, make in WINS.items():
            save("%s/win_%s.wav" % (sys.argv[1], name), make())
