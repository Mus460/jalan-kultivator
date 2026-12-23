"""Unduh lagu latar berlisensi CC BY 4.0, samakan kenyaringannya, simpan ke audio_v2/lagu/*.ogg.
python tools/pasang_lagu.py [nama...], lalu ./run.sh headless -s "$PWD/tools/kompres_audio.gd" -- music_ (dan stinger_ending)
Mau lagu buatan sendiri kembali? Hapus berkas .ogg-nya, lalu jalankan kompres_audio.gd lagi."""
import re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import quote

ROOT = Path(__file__).resolve().parent.parent
ASLI, HASIL = ROOT / "musik_unduhan", ROOT / "audio_v2/lagu"
K = "https://incompetech.com/music/royalty-free/mp3-royaltyfree/"   # Kevin MacLeod
S = "https://www.silvermansound.com/wp-content/uploads/"            # Shane Ivers
LAGU = {   # nama -> (alamat, LUFS lagu lama yang digantikan)
    "music_title": (S + "imperial-china-cinematic.mp3", -17.1), "music_day": (K + "Shenyang.mp3", -17.1), "music_night": (K + "Ripples.mp3", -17.6),
    "music_meditate": (S + "zen-garden.mp3", -18.1), "music_lentera": (K + "Guzheng City.mp3", -17.1), "music_kabut": (K + "Ishikari Lore.mp3", -17.6),
    "music_pasir": (K + "Desert City.mp3", -17.1), "music_puncak": (K + "Frozen Star.mp3", -17.6), "music_langit": (K + "Ascending the Vale.mp3", -17.1),
    "music_battle": (K + "Big Mojo.mp3", -16.7), "music_boss": (K + "Five Armies.mp3", -16.6), "music_arga": (K + "The Descent.mp3", -16.6),
    "music_duka": (K + "Heartbreaking.mp3", -18.1), "music_romansa": (K + "Senbazuru.mp3", -17.6), "stinger_ending": (S + "summer-rain.mp3", -17.1)}
MULAI = {"music_battle": 32.95, "music_boss": 14.1}   # detik yang dilewati: pembukanya terlalu pelan untuk pertarungan singkat
SUNYI = "silenceremove=start_periods=1:start_threshold=-50dB"


def ff(*a):
    r = subprocess.run(["ffmpeg", "-nostdin", "-hide_banner", "-y", *map(str, a)], capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode: raise RuntimeError(r.stderr[-400:])
    return r.stderr


def lufs(p): return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", ff("-i", p, "-af", "ebur128", "-f", "null", "-"))[-1])


def pasang(n):
    url, target = LAGU[n]
    src, out = ASLI / (n.split("_")[1] + ".mp3"), HASIL / (n + ".ogg")
    # -C - melanjutkan unduhan yang terputus; berkas yang sudah utuh dibiarkan
    r = subprocess.run(["curl", "-sfL", "-C", "-", "--retry", "3", "-A", "Mozilla/5.0", "-o", str(src), quote(url, safe=":/")])
    if r.returncode not in (0, 22, 33) or r.returncode == 22 and not src.exists(): raise RuntimeError(f"{n}: curl {r.returncode}")
    ff("-i", src, "-vn", "-map_metadata", "-1", "-ar", "44100", "-ac", "2", "-af",
       f"{SUNYI},areverse,{SUNYI},areverse,atrim=start={MULAI.get(n, 0)},asetpts=PTS-STARTPTS,volume={target - lufs(src):.2f}dB,alimiter=limit=0.89:level=false", "-c:a", "libvorbis", "-q:a", "5", out)
    akhir = lufs(out)
    assert abs(akhir - target) < 1.0, f"{n}: {akhir} LUFS, seharusnya {target}"
    return f"{n}: {akhir} LUFS, {out.stat().st_size / 1e6:.1f} MB"


if __name__ == "__main__":
    ASLI.mkdir(exist_ok=True); HASIL.mkdir(exist_ok=True)
    with ThreadPoolExecutor(3) as x:
        for r in x.map(pasang, sys.argv[1:] or LAGU): print(r, flush=True)
