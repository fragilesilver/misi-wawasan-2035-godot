#!/usr/bin/env python3
"""Generates authentic metallic bullet ricochet WAV SFX (sfx_hit_ricochet.wav) for Misi Wawasan 2035."""
import math
import os
import random
import struct
import wave

OUT_PATH = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio", "sfx", "sfx_hit_ricochet.wav")
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

SR = 22050
DUR = 0.34
N = int(SR * DUR)
rng = random.Random(2035)

samples = []
phase1 = 0.0
phase2 = 0.0
phase_ping = 0.0

for i in range(N):
    t = i / SR
    # 1. Sharp metallic steel impact transient (0..0.035s)
    env_hit = math.exp(-t * 95.0)
    noise = (rng.random() * 2.0 - 1.0) * env_hit * 0.42

    # 2. High-Q metallic armor ring ping (2.8 kHz + 4.3 kHz inharmonic overtone)
    env_ping = math.exp(-t * 28.0)
    phase_ping += 2.0 * math.pi * 2850.0 / SR
    ping = (math.sin(phase_ping) * 0.55 + math.sin(phase_ping * 1.52) * 0.35) * env_ping * 0.48

    # 3. Classic Doppler-warbled ricochet whine sweeping downward with slight spin modulation
    whine_env = min(1.0, t / 0.012) * math.exp(-max(0.0, t - 0.012) * 9.5)
    f_whine = 2550.0 * math.exp(-t * 3.8) + 640.0 + 120.0 * math.sin(2.0 * math.pi * 26.0 * t)
    phase1 += 2.0 * math.pi * f_whine / SR
    phase2 += 2.0 * math.pi * (f_whine * 1.98) / SR
    whine = (math.sin(phase1) * 0.65 + math.sin(phase2) * 0.22) * whine_env * 0.56

    val = max(-0.98, min(0.98, noise + ping + whine))
    samples.append(int(val * 32767.0))

with wave.open(OUT_PATH, "wb") as wf:
    wf.setnchannels(1)
    wf.setsampwidth(2)
    wf.setframerate(SR)
    wf.writeframes(struct.pack("<" + "h" * N, *samples))

print(f"Generated {OUT_PATH} ({os.path.getsize(OUT_PATH)} bytes)")
