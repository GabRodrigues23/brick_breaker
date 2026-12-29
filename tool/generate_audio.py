"""Generates the placeholder chiptune sounds in assets/audio (pure Python, no dependencies).

Run from the project root: python tool/generate_audio.py
"""

import math
import os
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")


def note(name):
    names = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
    octave = int(name[-1])
    semitone = names[name[0]] + (1 if "#" in name else 0)
    return 440.0 * 2 ** ((semitone - 9 + (octave - 4) * 12) / 12)


def wave_value(kind, phase):
    if kind == "square":
        return 1.0 if phase % 1.0 < 0.5 else -1.0
    if kind == "triangle":
        return 4 * abs(phase % 1.0 - 0.5) - 1
    return math.sin(2 * math.pi * phase)


def tone(freq, seconds, kind="square", volume=0.3, end_freq=None):
    """One note with a fast attack and a linear decay, so every note ends at zero."""
    count = int(RATE * seconds)
    samples, phase = [], 0.0
    for i in range(count):
        t = i / count
        f = freq if end_freq is None else freq + (end_freq - freq) * t
        phase += f / RATE
        attack = min(1.0, i / (RATE * 0.004))
        samples.append(wave_value(kind, phase) * volume * attack * (1 - t))
    return samples


def silence(seconds):
    return [0.0] * int(RATE * seconds)


def mix(*tracks):
    length = max(len(t) for t in tracks)
    return [sum(t[i] for t in tracks if i < len(t)) for i in range(length)]


def save(name, samples):
    path = os.path.join(OUT, name)
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))
    print(name, os.path.getsize(path) // 1024, "KB")


def sequence(notes, seconds, kind="square", volume=0.3):
    out = []
    for n in notes:
        out += silence(seconds) if n is None else tone(note(n), seconds, kind, volume)
    return out


def music():
    step = 60 / 140 / 2  # eighth note at 140 bpm
    melody = (
        "E5 G5 A5 G5 E5 D5 C5 D5 "
        "E5 G5 C6 A5 G5 E5 D5 E5 "
        "A5 C6 A5 G5 E5 G5 A5 G5 "
        "E5 D5 C5 D5 E5 G5 E5 -"
    ).split()
    bass = "C3 C3 A2 A2 F2 G2 C3 C3".split()
    lead = sequence([None if n == "-" else n for n in melody], step, "square", 0.16)
    low = sequence(bass, step * 4, "triangle", 0.32)
    return mix(lead, low)


def main():
    os.makedirs(OUT, exist_ok=True)
    save("bat.wav", tone(330, 0.09, "square", 0.3))
    save("wall.wav", tone(220, 0.07, "triangle", 0.45))
    save("brick.wav", tone(660, 0.05, "square", 0.3) + tone(880, 0.08, "square", 0.3))
    save("power_up.wav", sequence(["C5", "E5", "G5", "C6"], 0.07, "square", 0.3))
    save("lost_life.wav", tone(420, 0.4, "square", 0.3, end_freq=120))
    save("win.wav", sequence(["C5", "E5", "G5", "C6", "G5", "C6"], 0.13, "square", 0.3))
    save("game_over.wav", sequence(["G4", "E4", "C4", "G3"], 0.2, "triangle", 0.5))
    save("music.wav", music())


main()
