#!/usr/bin/env python3
"""v1.2 Audio Expansion: Generates the remaining 8 BGM tracks (completing all 14 planned
Phase 2.5 themes) + 3 lightweight looping weather/river ambience OGGs for Allwinner H700."""
import math
import os
import random
import struct
import subprocess
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BGM_DIR = os.path.join(ROOT, "game", "assets", "audio", "bgm")
AMB_DIR = os.path.join(ROOT, "game", "assets", "audio", "ambience")
os.makedirs(BGM_DIR, exist_ok=True)
os.makedirs(AMB_DIR, exist_ok=True)


def save_wav(path, samples, sr=44100):
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.84 / max(peak, 1e-6)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * scale))
            frames.extend(struct.pack("<h", int(v * 32767)))
        wf.writeframes(bytes(frames))


def encode_ogg(wav_tmp, ogg_out, bitrate="96k"):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav_tmp, "-c:a", "libvorbis", "-b:a", bitrate, ogg_out], check=True)
    os.remove(wav_tmp)


def synth_bgm(filename, bpm, bass_seq, lead_seq, chords, seed, bars=8, bell_ratio=2.76, kick_gain=0.28):
    sr = 44100
    step_s = 60.0 / bpm / 4.0
    total_steps = bars * 16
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
            freq = m2f(bn + (0 if bar < bars // 2 else (2 if bar % 2 == 0 else -1)))
            dur = int(step_s * 0.9 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = math.exp(-t * 8.0)
                buf[idx] += (math.sin(2 * math.pi * freq * t) * 0.72 +
                             (1.0 if math.sin(2 * math.pi * freq * t) > 0 else -1.0) * 0.18) * env * 0.24

        ln = lead_seq[(s16 + (bar % 2) * 2) % 16]
        if ln > 0:
            freq = m2f(ln)
            dur = int(step_s * 1.45 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = math.exp(-t * 5.8)
                buf[idx] += (math.sin(2 * math.pi * freq * t) * 0.72 +
                             math.sin(2 * math.pi * freq * bell_ratio * t) * 0.20) * env * 0.16

        if s16 == 0:
            chord = chords[bar % len(chords)]
            dur = int(step_s * 16 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = min(1.0, t * 3.0) * max(0.0, 1.0 - (i / dur) * 0.3)
                buf[idx] += (sum(math.sin(2 * math.pi * m2f(n) * t) for n in chord) / len(chord)) * env * 0.15

        if kick_gain > 0 and s16 in (0, 6, 10):
            dur = int(0.10 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                f = 130.0 * math.exp(-t * 28.0) + 46.0
                buf[idx] += math.sin(2 * math.pi * f * t) * math.exp(-t * 16.0) * kick_gain
        if kick_gain > 0 and s16 in (4, 12):
            dur = int(0.08 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                buf[idx] += rng.uniform(-1, 1) * math.exp(-t * 28.0) * (kick_gain * 0.58)

    wav_tmp = os.path.join(BGM_DIR, f"_{filename}.wav")
    encode_ogg(wav_tmp, os.path.join(BGM_DIR, f"{filename}.ogg"), "96k") if False else None
    save_wav(wav_tmp, buf, sr=sr)
    encode_ogg(wav_tmp, os.path.join(BGM_DIR, f"{filename}.ogg"), "96k")


def generate_ambience():
    sr = 22050
    dur = 4.0
    n = int(dur * sr)

    # 1. Tropical Rain patter (soft filtered noise + gentle droplet ticks)
    rng = random.Random(11)
    rain = [0.0] * n
    lp = 0.0
    for i in range(n):
        w = rng.uniform(-1, 1)
        lp = lp * 0.82 + w * 0.18
        rain[i] = (w * 0.25 + lp * 0.75) * 0.35
    for _ in range(45):
        pos = rng.randint(0, n - 400)
        f = rng.uniform(900, 1900)
        for k in range(300):
            rain[pos + k] += math.sin(2 * math.pi * f * (k / sr)) * math.exp(-k / 45.0) * 0.14
    tmp = os.path.join(AMB_DIR, "_amb_rain.wav")
    save_wav(tmp, rain, sr)
    encode_ogg(tmp, os.path.join(AMB_DIR, "amb_rain.ogg"), "64k")

    # 2. Coastal Gale (slow swirling wind bandpass)
    rng = random.Random(22)
    gale = [0.0] * n
    lp1, lp2 = 0.0, 0.0
    for i in range(n):
        t = i / sr
        mod = 0.55 + 0.45 * math.sin(2 * math.pi * t / dur)
        w = rng.uniform(-1, 1)
        lp1 = lp1 * 0.94 + w * 0.06
        lp2 = lp2 * 0.97 + lp1 * 0.03
        gale[i] = (lp1 - lp2) * 2.2 * mod + math.sin(2 * math.pi * (240 + 40 * mod) * t) * 0.04
    tmp = os.path.join(AMB_DIR, "_amb_gale.wav")
    save_wav(tmp, gale, sr)
    encode_ogg(tmp, os.path.join(AMB_DIR, "amb_gale.ogg"), "64k")

    # 3. Kampong Ayer River lap (gentle low-frequency water swell)
    rng = random.Random(33)
    river = [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / sr
        swell = 0.45 + 0.35 * math.sin(2 * math.pi * 0.5 * t) + 0.2 * math.cos(2 * math.pi * 0.75 * t)
        w = rng.uniform(-1, 1)
        lp = lp * 0.92 + w * 0.08
        river[i] = lp * swell * 0.65
    tmp = os.path.join(AMB_DIR, "_amb_river.wav")
    save_wav(tmp, river, sr)
    encode_ogg(tmp, os.path.join(AMB_DIR, "amb_river.ogg"), "64k")


if __name__ == "__main__":
    # 8 additional BGM tracks completing all 14 Phase 2.5 themes
    synth_bgm("bgm_hangar", 92,
              [43, 0, 0, 43, 0, 47, 0, 0, 40, 0, 0, 40, 0, 45, 0, 0],
              [67, 0, 71, 0, 74, 0, 71, 69, 67, 0, 64, 0, 69, 0, 71, 0],
              [[55, 59, 62], [52, 55, 59], [50, 54, 57], [48, 52, 55]], 511, 6, 1.5, 0.12)
    synth_bgm("bgm_briefing", 108,
              [36, 0, 36, 0, 36, 0, 39, 0, 36, 0, 36, 0, 41, 0, 39, 0],
              [60, 0, 0, 63, 0, 67, 0, 0, 65, 0, 63, 0, 60, 0, 58, 0],
              [[48, 51, 55], [46, 50, 53], [44, 48, 51], [43, 47, 50]], 522, 6, 2.0, 0.20)
    synth_bgm("bgm_map_soas", 128,
              [38, 38, 0, 41, 43, 0, 38, 0, 38, 38, 0, 45, 43, 0, 41, 38],
              [62, 65, 0, 69, 74, 0, 72, 69, 67, 0, 69, 72, 74, 0, 77, 74],
              [[50, 57, 62], [48, 55, 60], [46, 53, 58], [45, 52, 57]], 533, 6, 2.5, 0.34)
    synth_bgm("bgm_map_tutong", 104,
              [35, 0, 0, 35, 0, 38, 0, 40, 35, 0, 0, 35, 42, 0, 40, 0],
              [59, 0, 62, 66, 0, 64, 62, 0, 59, 0, 66, 0, 69, 66, 62, 0],
              [[47, 54, 59], [45, 52, 57], [43, 50, 55], [42, 49, 54]], 544, 6, 2.76, 0.18)
    synth_bgm("bgm_rival_meridian", 134,
              [33, 33, 36, 33, 40, 0, 38, 36, 33, 33, 36, 33, 43, 40, 38, 36],
              [69, 0, 72, 76, 74, 0, 72, 69, 64, 67, 69, 72, 76, 0, 79, 76],
              [[45, 52, 57], [43, 50, 55], [41, 48, 53], [44, 51, 56]], 555, 6, 3.0, 0.36)
    synth_bgm("bgm_finale_apex", 140,
              [38, 38, 0, 38, 41, 43, 45, 0, 38, 38, 45, 0, 48, 45, 43, 41],
              [74, 0, 77, 81, 79, 77, 74, 0, 72, 74, 77, 79, 81, 0, 86, 81],
              [[50, 57, 62], [46, 53, 58], [48, 55, 60], [45, 52, 57]], 566, 6, 2.0, 0.38)
    synth_bgm("bgm_victory", 118,
              [48, 0, 52, 0, 55, 0, 60, 0, 53, 0, 55, 0, 60, 0, 60, 0],
              [72, 74, 76, 0, 79, 0, 84, 0, 77, 79, 81, 0, 84, 0, 88, 0],
              [[60, 64, 67], [65, 69, 72], [67, 71, 74], [60, 64, 67]], 577, 4, 2.0, 0.22)
    synth_bgm("bgm_defeat", 74,
              [38, 0, 0, 0, 36, 0, 0, 0, 34, 0, 0, 0, 33, 0, 0, 0],
              [62, 0, 0, 60, 58, 0, 0, 57, 55, 0, 0, 53, 57, 0, 0, 0],
              [[50, 53, 57], [48, 51, 55], [46, 50, 53], [45, 48, 52]], 588, 4, 2.2, 0.0)
    generate_ambience()
    print("v1.2 full 14-track BGM + 3 ambience OGG expansion complete.")
