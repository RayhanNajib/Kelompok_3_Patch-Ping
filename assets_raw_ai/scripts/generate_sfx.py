import os
import wave
import numpy as np

SAMPLE_RATE = 44100

def write_wav(filename, samples):
    samples = np.clip(samples, -1.0, 1.0)
    int_samples = (samples * 32767).astype(np.int16)
    with wave.open(filename, 'w') as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(int_samples.tobytes())

def generate_wire_strip():
    # Sreeek-snip: white noise filtered with decaying envelope and small snap
    duration = 0.28
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    noise = np.random.uniform(-1, 1, len(t))
    env = np.exp(-t * 12) * (1 - np.exp(-t * 200))
    # Bandpass sensation
    carrier = np.sin(2 * np.pi * 1800 * t)
    sound = (noise * 0.7 + carrier * 0.3) * env
    return sound

def generate_wire_cut():
    # Crap-snip: metallic sharp impact with high frequency decay
    duration = 0.15
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    snap = np.sin(2 * np.pi * 3200 * t) * np.exp(-t * 80)
    thud = np.sin(2 * np.pi * 450 * t) * np.exp(-t * 40)
    noise = np.random.uniform(-0.5, 0.5, len(t)) * np.exp(-t * 60)
    return snap * 0.6 + thud * 0.3 + noise * 0.3

def generate_crimp_action():
    # Ratchet click then heavy metallic crunch/thud
    duration = 0.40
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    sound = np.zeros_like(t)
    
    # 3 small ratchet clicks
    for offset in [0.03, 0.08, 0.14]:
        idx = int(offset * SAMPLE_RATE)
        click_dur = int(0.02 * SAMPLE_RATE)
        if idx + click_dur < len(sound):
            tc = np.linspace(0, 0.02, click_dur, endpoint=False)
            sound[idx:idx+click_dur] += np.sin(2 * np.pi * 2400 * tc) * np.exp(-tc * 200) * 0.4
    
    # Final heavy lock at 0.20s
    lock_idx = int(0.20 * SAMPLE_RATE)
    tl = np.linspace(0, duration - 0.20, len(t) - lock_idx, endpoint=False)
    lock_sound = (np.sin(2 * np.pi * 350 * tl) * 0.5 + np.sin(2 * np.pi * 1200 * tl) * 0.4) * np.exp(-tl * 25)
    sound[lock_idx:] += lock_sound
    return sound

def generate_tester_beep_pass():
    # Pure clean electronic chime 1760 Hz
    duration = 0.10
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    env = np.sin(np.pi * t / duration)
    return np.sin(2 * np.pi * 1760 * t) * env * 0.6

def generate_tester_buzz_fail():
    # Harsh low square buzz 140 Hz
    duration = 0.35
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    env = np.exp(-t * 6)
    # Square wave via odd harmonics
    buzz = np.sign(np.sin(2 * np.pi * 140 * t)) * 0.5
    return buzz * env

def generate_rj45_plug():
    # Crisp plastic click
    duration = 0.12
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    click = np.sin(2 * np.pi * 2800 * t) * np.exp(-t * 90) + np.sin(2 * np.pi * 900 * t) * np.exp(-t * 40)
    return click * 0.6

def generate_ping_reply():
    # Dual harmonic chime: 880 Hz (A5) & 1320 Hz (E6)
    duration = 0.25
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    env = np.exp(-t * 12)
    chime = (np.sin(2 * np.pi * 880 * t) * 0.5 + np.sin(2 * np.pi * 1320 * t) * 0.5) * env
    return chime * 0.7

def main():
    generators = [
        ("sfx_wire_strip.wav", generate_wire_strip()),
        ("sfx_wire_cut_flush.wav", generate_wire_cut()),
        ("sfx_crimp_action.wav", generate_crimp_action()),
        ("sfx_tester_beep_pass.wav", generate_tester_beep_pass()),
        ("sfx_tester_buzz_fail.wav", generate_tester_buzz_fail()),
        ("sfx_rj45_plug_click.wav", generate_rj45_plug()),
        ("sfx_ping_echo_reply.wav", generate_ping_reply()),
    ]

    raw_dir = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets_raw_ai/audio_raw"
    cur_dir = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/audio/sfx"

    for name, samples in generators:
        rpath = os.path.join(raw_dir, name)
        cpath = os.path.join(cur_dir, name)
        write_wav(rpath, samples)
        write_wav(cpath, samples)
        print(f"GENERATED_SFX: {name} (size: {os.path.getsize(cpath)} bytes)")

if __name__ == "__main__":
    main()
