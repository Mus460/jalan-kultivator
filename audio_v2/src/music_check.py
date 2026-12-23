"""Ukur audio_v2/music/*.wav. python music_check.py [folder_png]"""
import sys, glob, wave, os, numpy as np
from scipy.signal import resample_poly, spectrogram
from music_engine import SR, OUT, lufs, hz, _pluck, pluck, _phrase
def read(p):
    with wave.open(p, "rb") as w: assert (w.getframerate(), w.getnchannels(), w.getsampwidth()) == (SR, 2, 2), p; return np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, 2).T / 32768
db = lambda v: 10 * np.log10(v + 1e-12); bad = 0
def pitch(x, m):
    S = np.abs(np.fft.rfft(x * np.hanning(len(x)), 2 ** 19)); f = np.arange(len(S)) * SR / 2 ** 19; s = abs(np.log2(np.maximum(f, 1) / hz(m))) < .04; return 1200 * np.log2(f[s][S[s].argmax()] / hz(m))
c = [pitch(_pluck(k, m, 4, 0)[2000:40000], m) for k in ("zheng", "pipa", "qin") for m in (45, 57, 69, 81)]; bad += max(map(abs, c)) > 5; print("sumbang petik (sen):", np.round(c, 1))
c = [pitch(_phrase(k, [(0, 2, m, .8)], 1.)[1][8000:80000], m) for k in ("dizi", "xiao", "erhu", "horn") for m in (62, 74)]; print("suara panjang (sen, termasuk goyangan):", np.round(c, 1))
print(f"{'berkas':30}{'dtk':>7}{'LUFS':>7}{'puncak':>8}{'true pk':>8}{'LRA':>6}{'korel':>7}{'mono dB':>8}  sub<80 80-250 250-1k 1-4k 4-10k >10k (dB relatif) | sambungan")
for p in sorted(glob.glob(os.path.join(OUT, "*.wav"))):
    n = os.path.basename(p)[:-4]; x = read(p); loop = n.startswith("music_"); L = lufs(x); pk = np.abs(x).max(); tp = max(np.abs(resample_poly(x[:, i:i + SR * 20], 4, 1, axis=1)).max() for i in range(0, x.shape[1], SR * 20))
    st = np.array([lufs(x[:, i:i + 3 * SR]) for i in range(0, x.shape[1] - 3 * SR, SR)]); st = st[st > L - 20]; lra = np.percentile(st, 95) - np.percentile(st, 10)
    S = (np.abs(np.fft.rfft(x.mean(0))) ** 2); f = np.arange(len(S)) * SR / x.shape[1]; tot = S.sum(); B = [db(S[(f >= a) & (f < b)].sum() / tot) for a, b in ((20, 80), (80, 250), (250, 1000), (1000, 4000), (4000, 10000), (10000, 22050))]
    err = []; info = f"awal/akhir {np.abs(x[:, 0]).max():.4f}/{np.abs(x[:, -1]).max():.4f}"
    if loop:
        d = np.diff(np.concatenate([x[:, -2:], x[:, :2]], 1)); q = np.abs(d).max() / np.quantile(np.abs(np.diff(x)), .999); k = SR // 20
        r = np.array([db((x[:, i:i + k] ** 2).mean()) for i in range(0, x.shape[1] - k, k)]); j = abs(r[0] - r[-1]); lim = np.abs(np.diff(r)).max(); info = f"loncat {q:.2f} (<1), beda rms {j:.1f} dB (terbesar di dalam lagu {lim:.1f})"
        if q > 1 or j > lim: err.append("sambungan")
    elif np.abs(x[:, [0, -1]]).max() > .003: err.append("klik")
    if 20 * np.log10(tp) > -1: err.append("puncak")
    if not n.endswith("drums") and not -18.6 < L < -15.9: err.append("lufs")
    co = np.corrcoef(x)[0, 1]; mono = db((x.mean(0) ** 2).mean()) - db((x ** 2).mean()); bad += bool(err)
    print(f"{n:30}{x.shape[1] / SR:7.2f}{L:7.1f}{20 * np.log10(pk):8.2f}{20 * np.log10(tp):8.2f}{lra:6.1f}{co:7.2f}{mono:8.1f}  " + " ".join(f"{b:6.1f}" for b in B) + f" | {info} {'GAGAL ' + ','.join(err) if err else 'ok'}")
    if sys.argv[1:]:
        import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
        F, t, Z = spectrogram(x.mean(0), SR, nperseg=4096, noverlap=2048); fig, a = plt.subplots(2, 1, figsize=(15, 8), gridspec_kw={"height_ratios": [4, 1]}); a[0].pcolormesh(t, F[4:], db(Z[4:]), vmin=-105, vmax=-35, cmap="magma", rasterized=True); a[0].set_yscale("log"); a[0].set_ylim(45, 16000); a[0].set_title(n)
        a[1].plot(np.arange(len(st)), st) if len(st) > 1 else None; a[1].set_ylabel("LUFS 3 dtk"); a[1].set_xlim(0, t[-1]); fig.tight_layout(); fig.savefig(os.path.join(sys.argv[1], n + ".png"), dpi=60); plt.close(fig)
print("SEMUA LULUS" if not bad else f"{bad} GAGAL"); sys.exit(int(bad > 0))
