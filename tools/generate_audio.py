#!/usr/bin/env python3
"""Procedural retro-tactical SFX & looping BGM generator for Misi Wawasan 2035.
Outputs 22.05 kHz mono 16-bit WAV SFX (<2 MB total) and looping OGG Vorbis BGM
optimized for Allwinner H700 1 GB RAM handhelds.
"""
import math
import os
import random
import struct
import subprocess
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR = os.path.join(ROOT, "game", "assets", "audio", "sfx")
BGM_DIR = os.path.join(ROOT, "game", "assets", "audio", "bgm")
os.makedirs(SFX_DIR, exist_ok=True)
os.makedirs(BGM_DIR, exist_ok=True)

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
    if t < a:
        return t / max(1e-6, a)
    return max(0.0, (1.0 - t) / max(1e-6, 1.0 - a)) ** 1.6


def synth_tone(dur, f0, f1=None, wave_type="sine", attack=0.04, noise_mix=0.0):
    n = int(dur * SR)
    f1 = f0 if f1 is None else f1
    phase = 0.0
    out = []
    rng = random.Random(42)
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
            val = val * (1.0 - noise_mix) + (rng.uniform(-1, 1)) * noise_mix
        out.append(val * env_ad(i, n, attack))
    return out


def mix_layers(*layers):
    n = max(len(l) for l in layers)
    out = [0.0] * n
    for l in layers:
        for i, v in enumerate(l):
            out[i] += v
    return out


def delay_prepend(samples, delay_s):
    return [0.0] * int(delay_s * SR) + samples


def generate_sfx():
    # UI sounds
    save_wav(os.path.join(SFX_DIR, "sfx_ui_cursor.wav"),
             synth_tone(0.045, 920, 1180, "square", 0.05))
    save_wav(os.path.join(SFX_DIR, "sfx_ui_confirm.wav"),
             mix_layers(synth_tone(0.08, 660, 660, "tri", 0.05),
                        delay_prepend(synth_tone(0.11, 990, 1320, "tri", 0.05), 0.055)))
    save_wav(os.path.join(SFX_DIR, "sfx_ui_cancel.wav"),
             synth_tone(0.09, 520, 320, "tri", 0.05))
    save_wav(os.path.join(SFX_DIR, "sfx_ui_error.wav"),
             mix_layers(synth_tone(0.15, 190, 160, "saw", 0.03),
                        synth_tone(0.15, 145, 130, "square", 0.03)))
    save_wav(os.path.join(SFX_DIR, "sfx_ui_tab.wav"),
             synth_tone(0.07, 740, 1080, "sine", 0.04, 0.15))
    save_wav(os.path.join(SFX_DIR, "sfx_ui_phase_banner.wav"),
             mix_layers(synth_tone(0.55, 220, 330, "tri", 0.08),
                        synth_tone(0.55, 660, 660, "sine", 0.03),
                        delay_prepend(synth_tone(0.35, 880, 1320, "sine", 0.05), 0.12)))
    save_wav(os.path.join(SFX_DIR, "sfx_ui_skill_chain.wav"),
             mix_layers(synth_tone(0.12, 587, 880, "square", 0.04),
                        delay_prepend(synth_tone(0.14, 880, 1175, "tri", 0.04), 0.08),
                        delay_prepend(synth_tone(0.22, 1175, 1760, "sine", 0.04), 0.16)))

    # Mech movement
    save_wav(os.path.join(SFX_DIR, "sfx_mech_step_wood.wav"),
             mix_layers(synth_tone(0.16, 175, 78, "tri", 0.03, 0.28),
                        synth_tone(0.09, 340, 180, "sine", 0.02)))
    save_wav(os.path.join(SFX_DIR, "sfx_mech_step_water.wav"),
             mix_layers(synth_tone(0.24, 240, 110, "sine", 0.08, 0.65),
                        synth_tone(0.18, 620, 280, "sine", 0.05, 0.55)))
    save_wav(os.path.join(SFX_DIR, "sfx_mech_hover.wav"),
             mix_layers(synth_tone(0.26, 210, 290, "sine", 0.15, 0.22),
                        synth_tone(0.26, 420, 580, "tri", 0.15)))

    # Weapons
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_rifle_shot.wav"),
             mix_layers(synth_tone(0.13, 380, 95, "saw", 0.02, 0.55),
                        synth_tone(0.08, 920, 210, "square", 0.01, 0.45)))
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_shotgun.wav"),
             mix_layers(synth_tone(0.28, 220, 55, "saw", 0.01, 0.72),
                        synth_tone(0.18, 520, 120, "square", 0.01, 0.60)))
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_keris_slash.wav"),
             mix_layers(synth_tone(0.24, 1480, 320, "saw", 0.04, 0.35),
                        synth_tone(0.26, 740, 160, "tri", 0.04)))
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_emp_pulse.wav"),
             mix_layers(synth_tone(0.42, 980, 68, "sine", 0.03, 0.25),
                        synth_tone(0.35, 1640, 140, "square", 0.02, 0.38)))
    save_wav(os.path.join(SFX_DIR, "sfx_wpn_plasma_invader.wav"),
             mix_layers(synth_tone(0.34, 620, 1280, "saw", 0.05, 0.20),
                        synth_tone(0.34, 310, 180, "sine", 0.05)))

    # Impacts / Shields / Destruction / Capture / Repair
    save_wav(os.path.join(SFX_DIR, "sfx_hit_armor.wav"),
             mix_layers(synth_tone(0.15, 480, 120, "square", 0.01, 0.65),
                        synth_tone(0.11, 1120, 440, "tri", 0.01)))
    save_wav(os.path.join(SFX_DIR, "sfx_hit_shield_metal.wav"),
             mix_layers(synth_tone(0.28, 720, 610, "tri", 0.01, 0.20),
                        synth_tone(0.30, 1180, 1020, "sine", 0.01)))
    save_wav(os.path.join(SFX_DIR, "sfx_hit_shield_shatter.wav"),
             mix_layers(synth_tone(0.45, 1680, 220, "saw", 0.02, 0.55),
                        delay_prepend(synth_tone(0.35, 1120, 180, "square", 0.02, 0.45), 0.06)))
    save_wav(os.path.join(SFX_DIR, "sfx_hit_miss_whiz.wav"),
             synth_tone(0.14, 1200, 420, "sine", 0.08, 0.35))
    save_wav(os.path.join(SFX_DIR, "sfx_part_break.wav"),
             mix_layers(synth_tone(0.45, 290, 52, "saw", 0.01, 0.72),
                        delay_prepend(synth_tone(0.35, 840, 190, "square", 0.02, 0.55), 0.08)))
    save_wav(os.path.join(SFX_DIR, "sfx_mech_explode.wav"),
             mix_layers(synth_tone(0.85, 180, 38, "saw", 0.01, 0.80),
                        delay_prepend(synth_tone(0.65, 260, 48, "square", 0.02, 0.75), 0.14)))
    save_wav(os.path.join(SFX_DIR, "sfx_pilot_eject.wav"),
             mix_layers(synth_tone(0.48, 320, 1480, "sine", 0.06, 0.45),
                        synth_tone(0.18, 220, 90, "square", 0.01, 0.55)))
    save_wav(os.path.join(SFX_DIR, "sfx_field_capture.wav"),
             mix_layers(synth_tone(0.14, 523, 523, "tri", 0.04),
                        delay_prepend(synth_tone(0.14, 659, 659, "tri", 0.04), 0.10),
                        delay_prepend(synth_tone(0.24, 1046, 1046, "sine", 0.04), 0.20)))
    save_wav(os.path.join(SFX_DIR, "sfx_repair_nanite.wav"),
             mix_layers(synth_tone(0.42, 440, 880, "sine", 0.12),
                        delay_prepend(synth_tone(0.32, 660, 1320, "tri", 0.10), 0.09)))


def generate_bgm():
    """Synthesize a crisp 16-bar 122 BPM tactical synth + gulintangan loop (OGG Vorbis)."""
    sr = 44100
    bpm = 122.0
    step_s = 60.0 / bpm / 4.0  # 16th-note grid
    total_steps = 128          # 8 bars seamless loop (~15.7s)
    total_n = int(total_steps * step_s * sr)
    buf = [0.0] * total_n

    # D minor pentatonic / Nusantara-flavored tactical ostinato (MIDI notes)
    bass_seq = [38, 38, 0, 38, 41, 0, 43, 0, 38, 38, 0, 45, 43, 0, 41, 40]
    gamelan_seq = [62, 0, 69, 65, 0, 67, 69, 0, 74, 0, 72, 69, 67, 0, 65, 62]
    pad_chords = [
        [50, 57, 62], [50, 57, 65], [48, 55, 62], [46, 53, 60]
    ]
    rng = random.Random(2035)

    def m2f(m):
        return 440.0 * (2.0 ** ((m - 69) / 12.0))

    for step in range(total_steps):
        start = int(step * step_s * sr)
        bar = step // 16
        s16 = step % 16

        # 1. Driving PS1 tactical bass
        bn = bass_seq[s16]
        if bn > 0:
            freq = m2f(bn + (0 if bar < 4 else (2 if bar == 6 else 0)))
            dur = int(step_s * 0.85 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = math.exp(-t * 9.0)
                val = (math.sin(2 * math.pi * freq * t) * 0.65 +
                       (1.0 if math.sin(2 * math.pi * freq * t) > 0 else -1.0) * 0.25)
                buf[idx] += val * env * 0.28

        # 2. Metallic Gulintangan / Gamelan resonant pulse
        gn = gamelan_seq[(s16 + (bar % 2) * 2) % 16]
        if gn > 0 and (bar >= 1):
            freq = m2f(gn)
            dur = int(step_s * 1.6 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = math.exp(-t * 6.5)
                val = (math.sin(2 * math.pi * freq * t) * 0.7 +
                       math.sin(2 * math.pi * freq * 2.76 * t) * 0.22)  # Metallic inharmonic bell overtone
                buf[idx] += val * env * 0.16

        # 3. Warm atmospheric synth pad on bar downbeats
        if s16 == 0:
            chord = pad_chords[bar % len(pad_chords)]
            dur = int(step_s * 16 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                env = min(1.0, t * 4.0) * max(0.0, 1.0 - (i / dur) * 0.35)
                val = sum(math.sin(2 * math.pi * m2f(n) * t) for n in chord) / len(chord)
                buf[idx] += val * env * 0.14

        # 4. Crisp tactical breakbeat (Kick on 0, 6, 10; Snare on 4, 12; Hat on odd 16ths)
        if s16 in (0, 6, 10):
            dur = int(0.11 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                f = 135.0 * math.exp(-t * 28.0) + 46.0
                buf[idx] += math.sin(2 * math.pi * f * t) * math.exp(-t * 16.0) * 0.34
        if s16 in (4, 12):
            dur = int(0.09 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                buf[idx] += (rng.uniform(-1, 1) * 0.65 + math.sin(2 * math.pi * 210 * t) * 0.35) * math.exp(-t * 26.0) * 0.22
        if s16 % 2 == 1:
            dur = int(0.03 * sr)
            for i in range(dur):
                idx = start + i
                if idx >= total_n:
                    break
                t = i / sr
                buf[idx] += rng.uniform(-1, 1) * math.exp(-t * 70.0) * 0.08

    wav_tmp = os.path.join(BGM_DIR, "_bgm_kampong_ayer.wav")
    ogg_out = os.path.join(BGM_DIR, "bgm_kampong_ayer.ogg")
    save_wav(wav_tmp, buf, sr=sr)
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", wav_tmp, "-c:a", "libvorbis", "-b:a", "128k", ogg_out],
        check=True
    )
    os.remove(wav_tmp)


if __name__ == "__main__":
    generate_sfx()
    generate_bgm()
    print("Audio SFX + BGM generation complete.")
