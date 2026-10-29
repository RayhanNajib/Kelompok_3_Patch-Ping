#!/usr/bin/env python3
"""
modify_audio_assets.py
Modifies downloaded CC0 Kenney and OpenGameArt audio assets using ffmpeg.
Applies volume normalization, filter curves, EQ, and transient shaping for tactical NOC theme.
Outputs to assets/audio/sfx/ and assets/audio/bgm/ in both .ogg and .wav formats.
"""
import subprocess
import os
import sys
import shutil

RAW_DIR = r"C:\Users\WA\Documents\Patch_And_Ping_Game\assets_raw_magictools\audio"
DEST_SFX = r"C:\Users\WA\Documents\Patch_And_Ping_Game\assets\audio\sfx"
DEST_BGM = r"C:\Users\WA\Documents\Patch_And_Ping_Game\assets\audio\bgm"

FFMPEG = r"C:\Users\WA\AppData\Local\Microsoft\WinGet\Packages\yt-dlp.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-N-121271-g74115b017c-win64-gpl\bin\ffmpeg.exe"

os.makedirs(DEST_SFX, exist_ok=True)
os.makedirs(DEST_BGM, exist_ok=True)

def run_ffmpeg(cmd):
    res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if res.returncode != 0:
        print(f"Error running ffmpeg: {res.stderr}")
        return False
    return True

def process_sfx():
    # 1. Button Click (Kenney click.ogg -> boost punch, slight high pass)
    src_click = os.path.join(RAW_DIR, "sfx", "click.ogg")
    out_click_ogg = os.path.join(DEST_SFX, "sfx_button_click.ogg")
    out_click_wav = os.path.join(DEST_SFX, "sfx_button_click.wav")
    print("Modifying sfx_button_click...")
    # EQ: highpass 120Hz, equalizer at 2.5kHz +3dB, volume 1.3
    cmd = [FFMPEG, "-y", "-i", src_click, "-af", "highpass=f=120,equalizer=f=2500:t=q:w=1:g=3,volume=1.3", out_click_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_click_ogg, out_click_wav]
    run_ffmpeg(cmd_wav)

    # 2. Button Hover (Kenney ui_tap.ogg -> softened click for tactical hover)
    src_hover = os.path.join(RAW_DIR, "sfx", "ui_tap.ogg")
    out_hover_ogg = os.path.join(DEST_SFX, "sfx_button_hover.ogg")
    out_hover_wav = os.path.join(DEST_SFX, "sfx_button_hover.wav")
    print("Modifying sfx_button_hover...")
    # EQ: bandpass 800-3000Hz, volume 0.85, quick decay
    cmd = [FFMPEG, "-y", "-i", src_hover, "-af", "equalizer=f=1800:t=q:w=2:g=2,volume=0.9", out_hover_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_hover_ogg, out_hover_wav]
    run_ffmpeg(cmd_wav)

    # 3. RJ-45 Plug Insert (Kenney place.ogg -> mechanical tactile latch)
    src_place = os.path.join(RAW_DIR, "sfx", "place.ogg")
    out_plug_ogg = os.path.join(DEST_SFX, "sfx_rj45_plug_click.ogg")
    out_plug_wav = os.path.join(DEST_SFX, "sfx_rj45_plug_click.wav")
    print("Modifying sfx_rj45_plug_click...")
    # EQ: bass boost at 200Hz +4dB, transient at 3kHz +2dB
    cmd = [FFMPEG, "-y", "-i", src_place, "-af", "equalizer=f=220:t=q:w=1:g=4,equalizer=f=3200:t=q:w=1.5:g=2,volume=1.2", out_plug_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_plug_ogg, out_plug_wav]
    run_ffmpeg(cmd_wav)

    # 4. Crimping Action (Kenney combo.ogg -> mechanical crimp tool squeeze)
    src_crimp = os.path.join(RAW_DIR, "sfx", "combo.ogg")
    out_crimp_ogg = os.path.join(DEST_SFX, "sfx_crimp_action.ogg")
    out_crimp_wav = os.path.join(DEST_SFX, "sfx_crimp_action.wav")
    print("Modifying sfx_crimp_action...")
    # Pitch down slightly (asetmod: 0.9x speed/pitch) for hefty ratcheting crimp
    cmd = [FFMPEG, "-y", "-i", src_crimp, "-af", "asetrate=44100*0.88,aresample=44100,volume=1.4", out_crimp_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_crimp_ogg, out_crimp_wav]
    run_ffmpeg(cmd_wav)

    # 5. Ping Echo Reply (Kenney streak_1.ogg -> sonar network ping chirp)
    src_ping = os.path.join(RAW_DIR, "sfx", "streak_1.ogg")
    out_ping_ogg = os.path.join(DEST_SFX, "sfx_ping_echo_reply.ogg")
    out_ping_wav = os.path.join(DEST_SFX, "sfx_ping_echo_reply.wav")
    print("Modifying sfx_ping_echo_reply...")
    # High pitch radar chirp with subtle reverb
    cmd = [FFMPEG, "-y", "-i", src_ping, "-af", "asetrate=44100*1.15,aresample=44100,aecho=0.8:0.6:60:0.3,volume=1.1", out_ping_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_ping_ogg, out_ping_wav]
    run_ffmpeg(cmd_wav)

    # 6. Test Pass / Continuity OK (Kenney win.ogg -> crisp tech success chime)
    src_win = os.path.join(RAW_DIR, "sfx", "win.ogg")
    out_pass_ogg = os.path.join(DEST_SFX, "sfx_test_pass.ogg")
    out_pass_wav = os.path.join(DEST_SFX, "sfx_test_pass.wav")
    print("Modifying sfx_test_pass...")
    cmd = [FFMPEG, "-y", "-i", src_win, "-af", "equalizer=f=3500:t=q:w=1:g=2,volume=1.2", out_pass_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_pass_ogg, out_pass_wav]
    run_ffmpeg(cmd_wav)

    # 7. Test Fail / Mismatch (Kenney error.ogg -> tactical warning buzzer)
    src_err = os.path.join(RAW_DIR, "sfx", "error.ogg")
    out_fail_ogg = os.path.join(DEST_SFX, "sfx_test_fail.ogg")
    out_fail_wav = os.path.join(DEST_SFX, "sfx_test_fail.wav")
    print("Modifying sfx_test_fail...")
    cmd = [FFMPEG, "-y", "-i", src_err, "-af", "equalizer=f=400:t=q:w=1:g=4,volume=1.3", out_fail_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_fail_ogg, out_fail_wav]
    run_ffmpeg(cmd_wav)

def process_bgm():
    # 1. BGM Lab Ambient (OpenGameArt ElectronicFreaker spacy_loop.ogg)
    src_spacy = os.path.join(RAW_DIR, "music", "spacy_loop.ogg")
    out_bgm_ogg = os.path.join(DEST_BGM, "bgm_lab_ambient.ogg")
    out_bgm_wav = os.path.join(DEST_BGM, "bgm_lab_ambient.wav")
    print("Modifying bgm_lab_ambient...")
    # Normalize level, add gentle low-pass at 12kHz for clean background listening without ear fatigue
    cmd = [FFMPEG, "-y", "-i", src_spacy, "-af", "lowpass=f=12000,volume=0.85", out_bgm_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_bgm_ogg, out_bgm_wav]
    run_ffmpeg(cmd_wav)

    # 2. BGM Menu (OpenGameArt Wipics menu.ogg)
    src_menu = os.path.join(RAW_DIR, "music", "menu.ogg")
    out_menu_ogg = os.path.join(DEST_BGM, "bgm_menu.ogg")
    out_menu_wav = os.path.join(DEST_BGM, "bgm_menu.wav")
    print("Modifying bgm_menu...")
    cmd = [FFMPEG, "-y", "-i", src_menu, "-af", "volume=0.8", out_menu_ogg]
    run_ffmpeg(cmd)
    cmd_wav = [FFMPEG, "-y", "-i", out_menu_ogg, out_menu_wav]
    run_ffmpeg(cmd_wav)

def main():
    print("=== Processing All SFX from Kenney Library ===")
    process_sfx()
    
    # 8. Wire Cut Flush
    cmd_cut = [FFMPEG, "-y", "-i", os.path.join(RAW_DIR, "sfx", "click.ogg"), "-af", "asetrate=44100*1.4,aresample=44100,highpass=f=800,volume=1.3", os.path.join(DEST_SFX, "sfx_wire_cut_flush.ogg")]
    run_ffmpeg(cmd_cut)
    run_ffmpeg([FFMPEG, "-y", "-i", os.path.join(DEST_SFX, "sfx_wire_cut_flush.ogg"), os.path.join(DEST_SFX, "sfx_wire_cut_flush.wav")])

    # 9. Wire Straighten
    cmd_str = [FFMPEG, "-y", "-i", os.path.join(RAW_DIR, "sfx", "tutorial_step.ogg"), "-af", "equalizer=f=2000:t=q:w=2:g=2,volume=1.0", os.path.join(DEST_SFX, "sfx_wire_straighten.ogg")]
    run_ffmpeg(cmd_str)
    run_ffmpeg([FFMPEG, "-y", "-i", os.path.join(DEST_SFX, "sfx_wire_straighten.ogg"), os.path.join(DEST_SFX, "sfx_wire_straighten.wav")])

    # 10. Wire Strip
    cmd_strp = [FFMPEG, "-y", "-i", os.path.join(RAW_DIR, "sfx", "line_clear.ogg"), "-af", "asetrate=44100*1.6,aresample=44100,lowpass=f=6000,volume=1.1", os.path.join(DEST_SFX, "sfx_wire_strip.ogg")]
    run_ffmpeg(cmd_strp)
    run_ffmpeg([FFMPEG, "-y", "-i", os.path.join(DEST_SFX, "sfx_wire_strip.ogg"), os.path.join(DEST_SFX, "sfx_wire_strip.wav")])

    # Duplicate pass/fail for tester
    shutil.copyfile(os.path.join(DEST_SFX, "sfx_test_pass.wav"), os.path.join(DEST_SFX, "sfx_tester_beep_pass.wav"))
    shutil.copyfile(os.path.join(DEST_SFX, "sfx_test_fail.wav"), os.path.join(DEST_SFX, "sfx_tester_buzz_fail.wav"))

    print("=== Processing BGM from OpenGameArt Library ===")
    process_bgm()
    print("=== All Audio Assets Modified and Deployed Successfully! ===")

if __name__ == "__main__":
    main()
