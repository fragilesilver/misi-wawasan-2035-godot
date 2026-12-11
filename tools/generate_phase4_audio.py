#!/usr/bin/env python3
"""Phase 4 Audio Expansion: Generates district BGM loops (Title, Hub/B-NET, Belait,
Temburong, Boss Conductor) + Railgun/Missile/Hangar/B-NET SFX."""
import math
import os
import random
import struct
import subprocess
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR = os.path.join(ROOT, "game", "assets", "audio", "sfx")
BGM_DIR = os.path.join(ROOT, "game", "assets", "audio", "bgm")
SR = 22050


def save_wav(path, samples, sr=SR):
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.85 / max(peak, 1e-6)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * scale))
            frames.extend(struct.pack("<h", int(v * 32767)))
        wf.writeframes(bytes(frames))


def env_ad(i, n, a=0.05):
    t = i / max(1, n - 1)
    return (t / max(1e-6, a)) if t < a else max(0.0, (1.0 - t) / max(1e-6, 1.0 - a)) ** 1.6


def synth_tone(dur, f0, f1=None, wave_type="sine", attack=0.04, noise_mix=0.0):
    n = int(dur * SR)
    f1 = f0 if f1 is None else f1
    phase = 0.0
    out = []
    rng = random.Random(99)
    for i in range(n):
        t = i / max(1, n - 1)
        freq = f0 + (f1 - f0) * t
        phase += 2.0 * math.pi * freq / SR
        if wave_type == "sine":
            val = math.sin(phase)
        elif wave_type == "square":
            val = 1.0 if math.sin(phase) >= 0 else -1.0
        elif wave_type == "tri":
            val = 2.0 * abs(2.0 * ((phase / (2 * math.pi)) % 1.0) - 1.0) - 1.0
        else:
            val = 2.0 * ((phase / (2 * math.pi)) % 1.0) - 1.0
        if noise_mix > 0.0:
            val = val * (1.0 - noise_mix) + rng.uniform(-1, 1) * noise_mix
        out.append(val * env_ad(i, n, attack))
    return out


def mix(*layers):
    n = max(len(l) for l in layers)
    out = [0.0] * n
    for l in layers:
        for i, v in enumerate(l):
            out[i] += v
    return out


def delay(s, d):
    return [0.0] * int(d * SR) + s


def generate_extra_sfx():
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_rail_fire.wav"),
             mix(synth_tone(0.18, 420, 1880, "sine", 0.1),
                 delay(synth_tone(0.36, 1400, 95, "saw", 0.01, 0.55), 0.14)))
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_missile_launch.wav"),
             mix(synth_tone(0.14, 180, 90, "square", 0.02, 0.5),
                 delay(synth_tone(0.36, 480, 180, "sine", 0.08, 0.78), 0.08)))
    save_wav(os.path.join(SFX_DIR, "sfx_bnet_boot.wav"),
             mix(synth_tone(0.12, 523, 523, "sine", 0.05),
                 delay(synth_tone(0.12, 659, 659, "sine", 0.05), 0.09),
                 delay(synth_tone(0.24, 784, 1046, "tri", 0.05), 0.18)))
    save_wav(os.path.join(SFX_DIR, "sfx_bnet_unlock.wav"),
             mix(synth_tone(0.14, 587, 587, "tri", 0.04),
                 delay(synth_tone(0.14, 880, 880, "tri", 0.04), 0.10),
                 delay(synth_tone(0.30, 1175, 1175, "sine", 0.04), 0.20)))
    save_wav(os.path.join(SFX_DIR, "sfx_hangar_equip.wav"),
             mix(synth_tone(0.16, 210, 85, "square", 0.02, 0.40),
                 delay(synth_tone(0.14, 540, 420, "tri", 0.02, 0.20), 0.10)))


def synth_bgm(filename, bpm, bass_seq, lead_seq, chords, seed, bell_ratio=2.76, kick_gain=0.30):
    sr = 44100
    step_s = 60.0 / bpm / 4.0
    total_steps = 128
    total_n = int(total_steps * step_s * sr)
    buf = [0.0] * total_n
    rng = random.Random(seed)

    def m2f(m):
        return 440.0 * (2.0 ** ((m - 69) / 12.0))

    for step in range(total_steps):
        start = int(step * step_s * sr)
        bar = step // 16
        s16 = step % 16

        bn = bass_seq[s16]
        if bn > 0:
            freq = m2f(bn + (0 if bar < 4 else (2 if bar % 2 == 0 else -2)))
            dur = int(step_s * 0.9 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = math.exp(-t * 8.0)
                buf[idx] += (math.sin(2 * math.pi * freq * t) * 0.7 +
                             (1.0 if math.sin(2 * math.pi * freq * t) > 0 else -1.0) * 0.2) * env * 0.24

        ln = lead_seq[(s16 + (bar % 2) * 2) % 16]
        if ln > 0:
            freq = m2f(ln)
            dur = int(step_s * 1.5 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = math.exp(-t * 6.0)
                buf[idx] += (math.sin(2 * math.pi * freq * t) * 0.72 +
                             math.sin(2 * math.pi * freq * bell_ratio * t) * 0.20) * env * 0.15

        if s16 == 0:
            chord = chords[bar % len(chords)]
            dur = int(step_s * 16 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = min(1.0, t * 3.0) * max(0.0, 1.0 - (i / dur) * 0.3)
                buf[idx] += (sum(math.sin(2 * math.pi * m2f(n) * t) for n in chord) / len(chord)) * env * 0.14

        if kick_gain > 0 and s16 in (0, 6, 10):
            dur = int(0.10 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                f = 130.0 * math.exp(-t * 28.0) + 48.0
                buf[idx] += math.sin(2 * math.pi * f * t) * math.exp(-t * 16.0) * kick_gain
        if kick_gain > 0 and s16 in (4, 12):
            dur = int(0.08 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                buf[idx] += rng.uniform(-1, 1) * math.exp(-t * 28.0) * (kick_gain * 0.6)

    wav_tmp = os.path.join(BGM_DIR, f"_{filename}.wav")
    ogg_out = os.path.join(BGM_DIR, f"{filename}.ogg")
    save_wav(wav_tmp, buf, sr=sr)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav_tmp, "-c:a", "libvorbis", "-b:a", "112k", ogg_out], check=True)
    os.remove(wav_tmp)


if __name__ == "__main__":
    generate_extra_sfx()
    # Title / Main Theme (Hopeful 104 BPM Wawasan theme)
    synth_bgm("bgm_title", 104,
              [36, 0, 0, 36, 43, 0, 41, 0, 36, 0, 38, 0, 43, 0, 41, 0],
              [60, 0, 67, 0, 72, 71, 67, 0, 64, 0, 67, 69, 72, 0, 74, 0],
              [[48, 55, 60], [50, 57, 62], [45, 52, 57], [43, 50, 55]], 101, 2.0, 0.18)
    # Hub / Hangar / B-NET (Warm 96 BPM Rhodes-synth chill)
    synth_bgm("bgm_hub_bnet", 96,
              [41, 0, 0, 41, 0, 45, 0, 0, 38, 0, 0, 38, 0, 43, 0, 0],
              [65, 0, 69, 0, 72, 0, 69, 67, 65, 0, 62, 0, 67, 0, 69, 0],
              [[53, 57, 60], [50, 53, 57], [48, 52, 55], [46, 50, 53]], 202, 1.5, 0.14)
    # Belait Industrial (Driving 130 BPM heavy metal groove)
    synth_bgm("bgm_belait_industrial", 130,
              [33, 33, 0, 33, 36, 0, 38, 36, 33, 33, 0, 40, 38, 0, 36, 35],
              [57, 0, 60, 62, 0, 64, 62, 0, 69, 0, 67, 64, 62, 0, 60, 57],
              [[45, 52, 57], [43, 50, 55], [41, 48, 53], [40, 47, 52]], 303, 3.1, 0.34)
    # Temburong Canopy (Atmospheric 116 BPM rainforest chimes)
    synth_bgm("bgm_temburong_canopy", 116,
              [40, 0, 40, 0, 43, 0, 47, 0, 40, 0, 45, 0, 43, 0, 42, 0],
              [64, 67, 0, 71, 74, 0, 71, 67, 64, 0, 69, 71, 76, 0, 74, 71],
              [[52, 59, 64], [48, 55, 60], [50, 57, 62], [47, 54, 59]], 404, 2.76, 0.22)
    # Boss Conductor / Finale (Intense 138 BPM synth-choir)
    synth_bgm("bgm_boss_conductor", 138,
              [34, 34, 34, 0, 37, 37, 0, 39, 34, 34, 0, 41, 39, 37, 36, 34],
              [70, 0, 73, 75, 0, 77, 75, 73, 70, 73, 0, 79, 77, 0, 75, 73],
              [[46, 53, 58], [44, 51, 56], [42, 49, 54], [41, 48, 53]], 505, 2.9, 0.36)
    print("Phase 4 BGM & SFX expansion complete.")
