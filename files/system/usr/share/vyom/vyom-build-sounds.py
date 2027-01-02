#!/usr/bin/env python3
"""
Vyom OS 4.4 -- Signature "Vyom-Obsidian" Soundscape Synthesizer
Generates a complete FreeDesktop & KDE Plasma 6 sound theme (/usr/share/sounds/Vyom-Obsidian)
using pure-Python stereo 44.1 kHz harmonic synthesis with soft stereo reverb & zero clipping.
"""
import math
import os
import random
import struct
import sys
import wave

ROOT = sys.argv[1] if len(sys.argv) > 1 else "/"
SR = 44100


def save_wav(path, left, right):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    n = min(len(left), len(right))
    peak = max(1e-6, max(max(abs(x) for x in left[:n]), max(abs(x) for x in right[:n])))
    scale = min(1.0, 0.90 / peak)
    frames = bytearray(n * 4)
    for i in range(n):
        l = max(-32767, min(32767, int(left[i] * scale * 32767.0)))
        r = max(-32767, min(32767, int(right[i] * scale * 32767.0)))
        struct.pack_into("<hh", frames, i * 4, l, r)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(frames)


def add_stereo_reverb(left, right, wet=0.28):
    n = len(left)
    out_l = list(left)
    out_r = list(right)
    taps = [(int(SR * 0.031), 0.34), (int(SR * 0.053), 0.25), (int(SR * 0.089), 0.17), (int(SR * 0.137), 0.11)]
    for idx, (delay, gain) in enumerate(taps):
        d_l = delay
        d_r = delay + (idx + 1) * 97
        for i in range(d_l, n):
            out_l[i] += left[i - d_l] * gain * wet
        for i in range(d_r, n):
            out_r[i] += right[i - d_r] * gain * wet
    return out_l, out_r


def synth_note(buf_l, buf_r, start_s, dur_s, freq, amp=0.35, pan=0.0,
               attack=0.012, decay_exp=3.5, warmth=0.35, bell=0.15):
    i0 = int(start_s * SR)
    count = int(dur_s * SR)
    i1 = min(len(buf_l), i0 + count)
    g_l = math.cos((pan + 1.0) * math.pi * 0.25)
    g_r = math.sin((pan + 1.0) * math.pi * 0.25)
    att_n = max(1, int(attack * SR))
    rel_n = max(1, int(min(0.08, dur_s * 0.3) * SR))
    for i in range(max(0, i0), i1):
        k = i - i0
        t = k / float(SR)
        env = min(1.0, k / float(att_n))
        rem = (i0 + count) - i
        if rem < rel_n:
            env *= rem / float(rel_n)
        env *= math.exp(-decay_exp * (t / max(0.05, dur_s)))
        w1 = math.sin(2.0 * math.pi * freq * t)
        w2 = math.sin(2.0 * math.pi * freq * 2.0 * t) * warmth * math.exp(-2.0 * t)
        w3 = math.sin(2.0 * math.pi * freq * 3.0 * t) * (warmth * 0.32) * math.exp(-4.0 * t)
        wb = math.sin(2.0 * math.pi * freq * 2.756 * t) * bell * math.exp(-9.0 * t)
        s = (w1 + w2 + w3 + wb) * env * amp
        buf_l[i] += s * g_l
        buf_r[i] += s * g_r


def make_buf(dur_s):
    n = int(dur_s * SR)
    return [0.0] * n, [0.0] * n


def build_all_sounds():
    base = os.path.join(ROOT, "usr/share/sounds/Vyom-Obsidian")
    stereo = os.path.join(base, "stereo")
    os.makedirs(stereo, exist_ok=True)

    with open(os.path.join(base, "index.theme"), "w", encoding="utf-8", newline="\n") as f:
        f.write("""[Sound Theme]
Name=Vyom Obsidian
Comment=Signature Obsidian Crystal & Warm Gold Soundscape for Vyom OS
Inherits=ocean,freedesktop
Directories=stereo

[stereo]
OutputProfile=stereo
""")

    # 1. STARTUP ("Vyom Crystal Awakening": Warm Dmaj9 ascending bloom)
    l, r = make_buf(2.45)
    synth_note(l, r, 0.00, 2.25, 146.83, amp=0.22, pan=0.0,  attack=0.14, decay_exp=2.0, warmth=0.40, bell=0.02)
    synth_note(l, r, 0.06, 2.15, 220.00, amp=0.18, pan=-0.1, attack=0.12, decay_exp=2.2, warmth=0.35, bell=0.04)
    for t0, f, p, a in [
        (0.08, 293.66, -0.35, 0.24),
        (0.24, 369.99, -0.15, 0.26),
        (0.42, 440.00,  0.15, 0.28),
        (0.62, 659.25,  0.35, 0.30),
        (0.84, 739.99,  0.00, 0.32),
    ]:
        synth_note(l, r, t0, 1.55, f, amp=a, pan=p, attack=0.02, decay_exp=2.6, warmth=0.28, bell=0.22)
    l, r = add_stereo_reverb(l, r, wet=0.36)
    save_wav(os.path.join(stereo, "desktop-login.wav"), l, r)
    save_wav(os.path.join(stereo, "theme-demo.wav"), l, r)

    # 2. SHUTDOWN / LOGOUT ("Obsidian Eclipse": Serene descending fifths)
    l, r = make_buf(1.85)
    for t0, f, p, a in [
        (0.02, 587.33,  0.28, 0.25),
        (0.20, 440.00,  0.10, 0.25),
        (0.38, 369.99, -0.10, 0.24),
        (0.56, 293.66, -0.25, 0.26),
        (0.62, 146.83,  0.00, 0.22),
    ]:
        synth_note(l, r, t0, 1.25, f, amp=a, pan=p, attack=0.025, decay_exp=3.0, warmth=0.32, bell=0.12)
    l, r = add_stereo_reverb(l, r, wet=0.34)
    save_wav(os.path.join(stereo, "desktop-logout.wav"), l, r)

    # 3. RESTART ("Orbital Cycle": Smooth down-up-resolve harmonic sweep)
    l, r = make_buf(1.60)
    for t0, f, p, a in [
        (0.02, 440.00, -0.30, 0.24),
        (0.16, 329.63, -0.10, 0.22),
        (0.34, 493.88,  0.15, 0.25),
        (0.52, 587.33,  0.30, 0.28),
    ]:
        synth_note(l, r, t0, 1.00, f, amp=a, pan=p, attack=0.018, decay_exp=3.1, warmth=0.25, bell=0.18)
    l, r = add_stereo_reverb(l, r, wet=0.30)
    save_wav(os.path.join(stereo, "system-restart.wav"), l, r)

    # 4. TACTILE UI CLICK ("Obsidian Glass Tap": 38ms crisp woody-glass micro-click)
    l, r = make_buf(0.06)
    synth_note(l, r, 0.000, 0.032, 1480.0, amp=0.28, pan=0.0, attack=0.001, decay_exp=8.5, warmth=0.18, bell=0.22)
    synth_note(l, r, 0.002, 0.045,  620.0, amp=0.22, pan=0.0, attack=0.002, decay_exp=7.0, warmth=0.30, bell=0.05)
    save_wav(os.path.join(stereo, "button-pressed.wav"), l, r)
    save_wav(os.path.join(stereo, "button-pressed-modifier.wav"), l, r)

    # 5. WINDOW OPEN & CLOSE
    l, r = make_buf(0.18)
    synth_note(l, r, 0.00, 0.14, 523.25, amp=0.18, pan=-0.12, attack=0.010, decay_exp=5.0, warmth=0.20, bell=0.12)
    synth_note(l, r, 0.03, 0.14, 783.99, amp=0.20, pan= 0.12, attack=0.012, decay_exp=5.5, warmth=0.18, bell=0.16)
    save_wav(os.path.join(stereo, "window-new.wav"), l, r)

    l, r = make_buf(0.16)
    synth_note(l, r, 0.00, 0.12, 659.25, amp=0.18, pan= 0.12, attack=0.008, decay_exp=5.5, warmth=0.20, bell=0.10)
    synth_note(l, r, 0.03, 0.12, 440.00, amp=0.18, pan=-0.12, attack=0.010, decay_exp=6.0, warmth=0.25, bell=0.06)
    save_wav(os.path.join(stereo, "window-close.wav"), l, r)

    # 6. VOLUME CHANGE POP
    l, r = make_buf(0.12)
    synth_note(l, r, 0.00, 0.10, 587.33, amp=0.30, pan=0.0, attack=0.004, decay_exp=6.5, warmth=0.22, bell=0.10)
    save_wav(os.path.join(stereo, "audio-volume-change.wav"), l, r)

    # 7. NOTIFICATION / MESSAGE CHIME
    l, r = make_buf(0.65)
    synth_note(l, r, 0.00, 0.42, 659.25, amp=0.28, pan=-0.18, attack=0.008, decay_exp=4.2, warmth=0.22, bell=0.24)
    synth_note(l, r, 0.11, 0.50, 987.77, amp=0.30, pan= 0.18, attack=0.008, decay_exp=3.8, warmth=0.20, bell=0.26)
    l, r = add_stereo_reverb(l, r, wet=0.26)
    save_wav(os.path.join(stereo, "message-new-instant.wav"), l, r)
    save_wav(os.path.join(stereo, "message-new-email.wav"), l, r)
    save_wav(os.path.join(stereo, "dialog-information.wav"), l, r)
    save_wav(os.path.join(stereo, "outcome-success.wav"), l, r)

    # 8. WARNING & AUTH / UAC PROMPT
    l, r = make_buf(0.55)
    synth_note(l, r, 0.00, 0.28, 440.00, amp=0.30, pan=-0.1, attack=0.006, decay_exp=4.8, warmth=0.35, bell=0.18)
    synth_note(l, r, 0.13, 0.36, 523.25, amp=0.30, pan= 0.1, attack=0.006, decay_exp=4.2, warmth=0.35, bell=0.20)
    l, r = add_stereo_reverb(l, r, wet=0.20)
    save_wav(os.path.join(stereo, "dialog-warning.wav"), l, r)
    save_wav(os.path.join(stereo, "dialog-warning-auth.wav"), l, r)
    save_wav(os.path.join(stereo, "dialog-question.wav"), l, r)

    # 9. ERROR / CRITICAL
    l, r = make_buf(0.45)
    synth_note(l, r, 0.00, 0.22, 233.08, amp=0.34, pan=0.0, attack=0.005, decay_exp=5.5, warmth=0.45, bell=0.08)
    synth_note(l, r, 0.12, 0.28, 196.00, amp=0.36, pan=0.0, attack=0.005, decay_exp=5.0, warmth=0.48, bell=0.06)
    save_wav(os.path.join(stereo, "dialog-error.wav"), l, r)
    save_wav(os.path.join(stereo, "dialog-error-serious.wav"), l, r)
    save_wav(os.path.join(stereo, "dialog-error-critical.wav"), l, r)
    save_wav(os.path.join(stereo, "outcome-failure.wav"), l, r)
    save_wav(os.path.join(stereo, "bell-window-system.wav"), l, r)

    # 10. USB / DEVICE CONNECTED & POWER PLUG
    l, r = make_buf(0.48)
    synth_note(l, r, 0.00, 0.26, 440.00, amp=0.28, pan=-0.2, attack=0.006, decay_exp=4.8, warmth=0.22, bell=0.20)
    synth_note(l, r, 0.10, 0.34, 659.25, amp=0.32, pan= 0.2, attack=0.006, decay_exp=4.2, warmth=0.20, bell=0.24)
    l, r = add_stereo_reverb(l, r, wet=0.22)
    save_wav(os.path.join(stereo, "device-added.wav"), l, r)
    save_wav(os.path.join(stereo, "power-plug.wav"), l, r)
    save_wav(os.path.join(stereo, "battery-full.wav"), l, r)

    # 11. USB / DEVICE DISCONNECTED & POWER UNPLUG
    l, r = make_buf(0.48)
    synth_note(l, r, 0.00, 0.26, 659.25, amp=0.28, pan= 0.2, attack=0.006, decay_exp=4.8, warmth=0.22, bell=0.18)
    synth_note(l, r, 0.10, 0.34, 440.00, amp=0.28, pan=-0.2, attack=0.006, decay_exp=4.5, warmth=0.24, bell=0.16)
    l, r = add_stereo_reverb(l, r, wet=0.22)
    save_wav(os.path.join(stereo, "device-removed.wav"), l, r)
    save_wav(os.path.join(stereo, "power-unplug.wav"), l, r)

    # 12. LOW BATTERY ALERT
    l, r = make_buf(0.75)
    for t0, f in [(0.00, 523.25), (0.16, 440.00), (0.34, 349.23)]:
        synth_note(l, r, t0, 0.30, f, amp=0.28, pan=0.0, attack=0.008, decay_exp=4.5, warmth=0.30, bell=0.15)
    save_wav(os.path.join(stereo, "battery-caution.wav"), l, r)
    save_wav(os.path.join(stereo, "battery-low.wav"), l, r)

    # 13. EMPTY TRASH (Tactile airy paper/glass whoosh, macOS-inspired)
    l, r = make_buf(0.38)
    rng = random.Random(42)
    prev_l = prev_r = 0.0
    for i in range(len(l)):
        t = i / float(SR)
        env = math.sin(min(1.0, t / 0.36) * math.pi) ** 1.4
        burst = 0.65 + 0.35 * math.sin(2.0 * math.pi * 11.0 * t)
        nl = rng.uniform(-1.0, 1.0)
        nr = rng.uniform(-1.0, 1.0)
        prev_l = 0.72 * prev_l + 0.28 * nl
        prev_r = 0.72 * prev_r + 0.28 * nr
        l[i] = (nl - prev_l) * env * burst * 0.34
        r[i] = (nr - prev_r) * env * burst * 0.34
    synth_note(l, r, 0.14, 0.20, 293.66, amp=0.14, pan=0.0, attack=0.01, decay_exp=6.0, warmth=0.2, bell=0.1)
    save_wav(os.path.join(stereo, "trash-empty.wav"), l, r)

    # 14. SCREENSHOT SHUTTER (Crisp mechanical double-click, macOS-inspired)
    l, r = make_buf(0.16)
    rng2 = random.Random(99)
    for click_t, amp in [(0.005, 0.42), (0.062, 0.34)]:
        i0 = int(click_t * SR)
        for k in range(int(0.022 * SR)):
            if i0 + k >= len(l):
                break
            e = math.exp(-k / (SR * 0.0045))
            v = (rng2.uniform(-1.0, 1.0) * 0.6 + math.sin(2.0 * math.pi * 2400.0 * k / SR) * 0.4) * e * amp
            l[i0 + k] += v
            r[i0 + k] += v
    save_wav(os.path.join(stereo, "screen-capture.wav"), l, r)
    save_wav(os.path.join(stereo, "camera-shutter.wav"), l, r)

    count = len([f for f in os.listdir(stereo) if f.endswith(".wav")])
    print(f"vyom-build-sounds: Synthesized {count} stereo 44.1kHz WAV sounds in {stereo}")


if __name__ == "__main__":
    build_all_sounds()
