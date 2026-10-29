#!/usr/bin/env python3
"""
Generator Lengkap Audio SFX dan Musik Latar (BGM)
Proyek: Patch & Ping: LAN Operations (Godot 4.7)
Format: WAV 16-bit PCM Mono / Stereo, 44.1 kHz
Zero Emoji Compliance
"""

import os
import shutil
import wave
import numpy as np

SAMPLE_RATE = 44100

def write_wav(file_path: str, data: np.ndarray, num_channels: int = 1):
    os.makedirs(os.path.dirname(file_path), exist_ok=True)
    data = np.clip(data, -0.95, 0.95)
    data_int16 = (data * 32767).astype(np.int16)
    with wave.open(file_path, "wb") as wf:
        wf.setnchannels(num_channels)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(data_int16.tobytes())

def generate_button_hover() -> np.ndarray:
    duration = 0.05
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    freq = 1200 + 400 * (t / duration)
    envelope = np.exp(-t * 80)
    wave_data = 0.35 * np.sin(2 * np.pi * freq * t) * envelope
    return wave_data

def generate_button_click() -> np.ndarray:
    duration = 0.08
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    click = np.sin(2 * np.pi * 320 * t) * np.exp(-t * 90)
    tick = np.sin(2 * np.pi * 2400 * t) * np.exp(-t * 180)
    noise = (np.random.rand(len(t)) * 2 - 1) * np.exp(-t * 220) * 0.15
    return 0.5 * (click + 0.6 * tick + noise)

def generate_wire_straighten() -> np.ndarray:
    duration = 0.16
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    chirp = np.sin(2 * np.pi * (450 + 600 * t) * t) * np.exp(-t * 25)
    friction = (np.random.rand(len(t)) * 2 - 1) * np.exp(-t * 35) * 0.2
    return 0.4 * (chirp + friction)

def generate_lab_ambient_bgm() -> np.ndarray:
    # 12.0 detik seamless ambient loop
    duration = 12.0
    t = np.linspace(0, duration, int(SAMPLE_RATE * duration), endpoint=False)
    
    # 1. Server room low frequency hum (50Hz ground loop + 100Hz transformer hum)
    hum = 0.22 * np.sin(2 * np.pi * 50 * t) + 0.12 * np.sin(2 * np.pi * 100 * t)
    
    # 2. Ambient synth pad chord progression:
    # 0 - 3s: Am (A2 110, C3 130.81, E3 164.81, G3 196.00)
    # 3 - 6s: Fmaj7 (F2 87.31, A2 110, C3 130.81, E3 164.81)
    # 6 - 9s: C (C2 65.41, G2 98.00, C3 130.81, E3 164.81)
    # 9 - 12s: Em (E2 82.41, B2 123.47, E3 164.81, G3 196.00)
    pad = np.zeros_like(t)
    quarters = [
        ([110.0, 130.81, 164.81, 196.0], 0.0, 3.0),
        ([87.31, 110.0, 130.81, 164.81], 3.0, 6.0),
        ([65.41, 98.0, 130.81, 164.81], 6.0, 9.0),
        ([82.41, 123.47, 164.81, 196.0], 9.0, 12.0)
    ]
    for freqs, start_t, end_t in quarters:
        mask = (t >= start_t) & (t < end_t)
        sub_t = t[mask] - start_t
        seg_dur = end_t - start_t
        env = np.sin(np.pi * (sub_t / seg_dur)) # Smooth bell envelope
        chord = np.zeros_like(sub_t)
        for f in freqs:
            chord += 0.06 * np.sin(2 * np.pi * f * sub_t)
            # Add subtle octave overtone
            chord += 0.02 * np.sin(2 * np.pi * (f * 2) * sub_t)
        pad[mask] += chord * env

    # 3. Soft rhythmic packet transmission blips (network heartbeat arpeggio)
    beats = 16
    beat_dur = duration / beats
    arps = np.zeros_like(t)
    arp_notes = [523.25, 659.25, 783.99, 1046.50] # C5, E5, G5, C6
    for i in range(beats):
        bt_start = i * beat_dur
        bt_mask = (t >= bt_start) & (t < bt_start + 0.12)
        local_t = t[bt_mask] - bt_start
        note = arp_notes[i % len(arp_notes)]
        blip = 0.07 * np.sin(2 * np.pi * note * local_t) * np.exp(-local_t * 30)
        arps[bt_mask] += blip

    # 4. Subtle stereo-like warm air texture
    air = (np.random.rand(len(t)) * 2 - 1) * 0.015

    bgm_mix = hum + pad + arps + air
    return bgm_mix

def main():
    base_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    raw_audio_dir = os.path.join(base_dir, "assets_raw_ai", "audio_raw")
    prod_sfx_dir = os.path.join(base_dir, "assets", "audio", "sfx")
    prod_bgm_dir = os.path.join(base_dir, "assets", "audio", "bgm")

    os.makedirs(raw_audio_dir, exist_ok=True)
    os.makedirs(prod_sfx_dir, exist_ok=True)
    os.makedirs(prod_bgm_dir, exist_ok=True)

    print("[AUDIO GENERATOR] Memulai sintesis SFX dan BGM...")

    # SFX 1: Button Hover
    hover_raw = os.path.join(raw_audio_dir, "sfx_button_hover.wav")
    hover_prod = os.path.join(prod_sfx_dir, "sfx_button_hover.wav")
    write_wav(hover_raw, generate_button_hover())
    shutil.copy2(hover_raw, hover_prod)
    print("  -> sfx_button_hover.wav tersimpan.")

    # SFX 2: Button Click
    click_raw = os.path.join(raw_audio_dir, "sfx_button_click.wav")
    click_prod = os.path.join(prod_sfx_dir, "sfx_button_click.wav")
    write_wav(click_raw, generate_button_click())
    shutil.copy2(click_raw, click_prod)
    print("  -> sfx_button_click.wav tersimpan.")

    # SFX 3: Wire Straighten
    straight_raw = os.path.join(raw_audio_dir, "sfx_wire_straighten.wav")
    straight_prod = os.path.join(prod_sfx_dir, "sfx_wire_straighten.wav")
    write_wav(straight_raw, generate_wire_straighten())
    shutil.copy2(straight_raw, straight_prod)
    print("  -> sfx_wire_straighten.wav tersimpan.")

    # BGM: Lab Ambient
    bgm_raw = os.path.join(raw_audio_dir, "bgm_lab_ambient.wav")
    bgm_prod = os.path.join(prod_bgm_dir, "bgm_lab_ambient.wav")
    write_wav(bgm_raw, generate_lab_ambient_bgm())
    shutil.copy2(bgm_raw, bgm_prod)
    print("  -> bgm_lab_ambient.wav tersimpan.")

    print("[AUDIO GENERATOR] Seluruh berkas audio berhasil dibuat.")

if __name__ == "__main__":
    main()
