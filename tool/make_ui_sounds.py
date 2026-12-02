#!/usr/bin/env python3
"""Writes Stufe's four answer sounds to assets/sounds/ (standard library only).

Soft, short mallet tones: a rising pair for correct, one mid note for almost,
one low muted note for wrong, a rising arpeggio when a session ends. Synthesised
here instead of downloaded so there is no licence to track; replace the WAVs
with any other short sounds of the same names to change them.

    python3 tool/make_ui_sounds.py
"""

import math
import os
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")


def note(freq, length, start, peak=0.35, decay=18.0, harmonics=((1, 1.0), (2, 0.25), (4, 0.08)), total=0):
    """One mallet-like note: 4 ms attack, exponential decay, a few harmonics."""
    samples = [0.0] * total
    for i in range(int(length * RATE)):
        t = i / RATE
        env = min(1.0, t / 0.004) * math.exp(-decay * t)
        v = sum(a * math.sin(2 * math.pi * freq * h * t) for h, a in harmonics)
        j = int(start * RATE) + i
        if j < total:
            samples[j] += peak * env * v / sum(a for _, a in harmonics)
    return samples


def mix(length, notes):
    total = int(length * RATE)
    out = [0.0] * total
    for n in notes:
        for i, v in enumerate(note(*n, total=total)):
            out[i] += v
    # Fade the last 10 ms so nothing clicks.
    fade = int(0.010 * RATE)
    for i in range(fade):
        out[total - fade + i] *= 1 - i / fade
    return out


def write(name, samples):
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))
    print(path, os.path.getsize(path), "bytes")


def main():
    os.makedirs(OUT, exist_ok=True)
    e5, g5, a5, c5, c6, d4 = 659.25, 783.99, 880.0, 523.25, 1046.5, 293.66
    write("correct", mix(0.24, [(e5, 0.16, 0.0), (a5, 0.16, 0.07)]))
    write("almost", mix(0.20, [(g5, 0.18, 0.0)]))
    # Low and muted: fewer harmonics and a faster decay, so it informs, not scolds.
    write("wrong", mix(0.20, [(d4, 0.18, 0.0, 0.30, 22.0, ((1, 1.0), (2, 0.15)))]))
    write("finished", mix(0.55, [(c5, 0.3, 0.0), (e5, 0.3, 0.08), (g5, 0.3, 0.16), (c6, 0.35, 0.24)]))


if __name__ == "__main__":
    main()
