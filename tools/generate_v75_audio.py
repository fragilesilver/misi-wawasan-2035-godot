#!/usr/bin/env python3
"""Generates v7.5.0 punchy layered mech SFX:
- sfx_mech_thruster_boost.wav (deep jet/plasma thruster ignition whoosh)
- sfx_mech_servo_aim.wav      (hydraulic servo whine + optical target lock chirp)
- sfx_limb_shear.wav          (heavy metallic armor crunch + hydraulic snap)
"""
import math
import os
import random
import struct
import wave

SFX_DIR = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio", "sfx")
os.makedirs(SFX_DIR, exist_ok=True)
SR = 22050


def write_wav(name: str, samples: list[float]) -> None:
    path = os.path.join(SFX_DIR, name)
    ints = [int(max(-0.98, min(0.98, s)) * 32767.0) for s in samples]
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(struct.pack("<" + "h" * len(ints), *ints))
    print(f"Generated {name} ({os.path.getsize(path)} bytes)")


def gen_thruster_boost() -> None:
    dur = 0.42
    n = int(SR * dur)
    rng = random.Random(7501)
    out = []
    lp1 = 0.0
    lp2 = 0.0
    ph = 0.0
    for i in range(n):
        t = i / SR
        # Smooth attack + roaring jet sustain + decay
        env = min(1.0, t / 0.04) * math.exp(-max(0.0, t - 0.14) * 5.2)
        white = rng.random() * 2.0 - 1.0
        # Dual lowpass filtered jet rumble + mid whoosh
        lp1 += 0.14 * (white - lp1)
        lp2 += 0.035 * (white - lp2)
        # Rising turbine pitch sweep
        freq = 160.0 + 380.0 * (1.0 - math.exp(-t * 9.0))
        ph += 2.0 * math.pi * freq / SR
        turbine = math.sin(ph) * 0.22 + math.sin(ph * 2.01) * 0.10
        out.append((lp1 * 0.65 + lp2 * 0.85 + turbine) * env * 0.95)
    write_wav("sfx_mech_thruster_boost.wav", out)


def gen_servo_aim() -> None:
    dur = 0.26
    n = int(SR * dur)
    out = []
    ph = 0.0
    ph_c = 0.0
    for i in range(n):
        t = i / SR
        # Mechanical hydraulic servo pitch up (0..0.16s)
        s_env = min(1.0, t / 0.02) * math.exp(-max(0.0, t - 0.11) * 18.0)
        f_servo = 320.0 + 540.0 * min(1.0, t / 0.14)
        ph += 2.0 * math.pi * f_servo / SR
        servo = (math.sin(ph) * 0.45 + math.sin(ph * 3.0) * 0.18) * s_env
        # Optical target lock double-chirp at end (0.14..0.24s)
        chirp = 0.0
        if t >= 0.14:
            ct = t - 0.14
            c_env = math.exp(-ct * 34.0)
            ph_c += 2.0 * math.pi * 1980.0 / SR
            chirp = math.sin(ph_c) * c_env * 0.36
        out.append((servo + chirp) * 0.78)
    write_wav("sfx_mech_servo_aim.wav", out)


def gen_limb_shear() -> None:
    dur = 0.48
    n = int(SR * dur)
    rng = random.Random(7503)
    out = []
    lp = 0.0
    ph_boom = 0.0
    ph_metal = 0.0
    for i in range(n):
        t = i / SR
        # Heavy low crunch impact + shearing metallic screech + spark crackle
        white = rng.random() * 2.0 - 1.0
        lp += 0.22 * (white - lp)
        crunch = lp * math.exp(-t * 9.5) * 0.75
        f_boom = 145.0 * math.exp(-t * 7.5) + 42.0
        ph_boom += 2.0 * math.pi * f_boom / SR
        boom = math.sin(ph_boom) * math.exp(-t * 8.0) * 0.65
        f_met = 1620.0 * math.exp(-t * 2.8) + 420.0
        ph_metal += 2.0 * math.pi * f_met / SR
        metal = (math.sin(ph_metal) * 0.4 + math.sin(ph_metal * 1.41) * 0.3) * math.exp(-t * 14.0) * 0.42
        snap = (rng.random() * 2.0 - 1.0) * math.exp(-max(0.0, abs(t - 0.08)) * 90.0) * 0.55
        out.append((crunch + boom + metal + snap) * 0.90)
    write_wav("sfx_limb_shear.wav", out)


if __name__ == "__main__":
    gen_thruster_boost()
    gen_servo_aim()
    gen_limb_shear()
