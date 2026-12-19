"""
Yeralti Savaslari - ses efekti ve muzik sentezleyici (numpy + scipy).

Tema: karanlik maden / magara. Tum sesler kod ile uretilir, dis dosya yoktur.
Calistirma (yeralti-savaslari-app klasorunden):
    pip install numpy scipy
    python scripts/generate_audio.py

Cikti: assets/sounds/*.wav  (mono, 16-bit, 44.1 kHz). Dosya adlari
lib/core/audio/audio_service.dart ile birebir ayni, Dart tarafinda degisiklik gerekmez.
Sabit tohum kullanilir; her calistirmada ayni dosyalar cikar.
"""
import os
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
from scipy.io import wavfile

SR = 44100
rng = np.random.default_rng(1913)
TAU = 2 * np.pi


# --------------------------------------------------------------------------
# Yardimcilar
# --------------------------------------------------------------------------
def tt(dur):
    return np.arange(int(SR * dur)) / SR


def noise(dur):
    return rng.uniform(-1.0, 1.0, int(SR * dur))


def _filt(x, kind, cutoff, order=4):
    sos = butter(order, cutoff, btype=kind, fs=SR, output="sos")
    return sosfilt(sos, x)


def lowpass(x, fc, order=4):
    return _filt(x, "lowpass", min(fc, SR / 2 - 100), order)


def highpass(x, fc, order=4):
    return _filt(x, "highpass", fc, order)


def bandpass(x, lo, hi, order=3):
    return _filt(x, "bandpass", [lo, min(hi, SR / 2 - 100)], order)


def decay(dur, rate, attack=0.002):
    """Ustel sonum zarfi, kisa yumusak atak ile (tik sesi olmasin)."""
    t = tt(dur)
    env = np.exp(-t * rate)
    if attack > 0:
        env *= np.minimum(t / attack, 1.0)
    return env


def phase_of(freq):
    """Anlik frekans dizisinden faz."""
    return TAU * np.cumsum(freq) / SR


def pitch_drop(f_start, f_end, rate, dur):
    t = tt(dur)
    return f_end + (f_start - f_end) * np.exp(-t * rate)


def saw_from_phase(ph):
    return 2.0 * ((ph / TAU) % 1.0) - 1.0


def place(buf, sig, start_s, gain=1.0):
    i = int(start_s * SR)
    if i >= len(buf):
        return
    j = min(len(buf), i + len(sig))
    buf[i:j] += sig[: j - i] * gain


def soft_clip(x, drive=1.0):
    return np.tanh(x * drive) / np.tanh(drive)


def make_ir(rt60, damp_hz=3200, seed=5):
    r = np.random.default_rng(seed)
    n = int(SR * rt60 * 1.1)
    t = np.arange(n) / SR
    ir = r.uniform(-1, 1, n) * np.exp(-t * (6.9 / rt60))
    ir = lowpass(ir, damp_hz, 2)
    ir[0] = 0.0
    return ir / (np.sqrt(np.sum(ir ** 2)) + 1e-9)


def cave_reverb(x, mix=0.2, rt60=0.7, damp_hz=3200):
    """Magara yanki: kuru sesin sonuna kuyruk payi ekler, islenmis kopyayi karistirir."""
    tail = int(SR * rt60 * 0.9)
    xp = np.concatenate([x, np.zeros(tail)])
    ir = make_ir(rt60, damp_hz)
    wet = fftconvolve(xp, ir)[: len(xp)]
    wet *= np.max(np.abs(xp)) / (np.max(np.abs(wet)) + 1e-9)
    return xp * (1.0 - mix * 0.5) + wet * mix


def trim_tail(x, thresh=0.003):
    peak = np.max(np.abs(x)) + 1e-12
    idx = np.where(np.abs(x) > peak * thresh)[0]
    end = (idx[-1] + int(0.02 * SR)) if len(idx) else len(x)
    return x[: min(end, len(x))]


def finish(x, peak=0.9, fade_ms=12):
    x = trim_tail(x)
    x = x - np.mean(x)
    x = x / (np.max(np.abs(x)) + 1e-12) * peak
    n = int(SR * fade_ms / 1000)
    if 0 < n < len(x):
        x[-n:] *= np.linspace(1.0, 0.0, n)
    x[:8] *= np.linspace(0.0, 1.0, 8)  # basta cizirti olmasin
    return x


def save(name, x, out_dir):
    path = os.path.join(out_dir, name)
    pcm = np.clip(x * 32767.0, -32768, 32767).astype(np.int16)
    wavfile.write(path, SR, pcm)
    print(f"[OK] {name:22s} {len(x) / SR:5.2f}s  tepe={np.max(np.abs(x)):.2f}")


def bell_partials(freq, dur, base_decay, ratios=(1.0, 2.01, 3.0, 4.17), amps=(1.0, 0.5, 0.28, 0.14)):
    """Metalik / cani andiran ton: harmonik olmayan kismi sesler, ust kisimlar daha hizli soner."""
    t = tt(dur)
    out = np.zeros_like(t)
    for k, (r, a) in enumerate(zip(ratios, amps)):
        out += a * np.sin(TAU * freq * r * t) * np.exp(-t * base_decay * (1 + 0.9 * k))
    return out * np.minimum(t / 0.001, 1.0)


def thump(f0, f1, rate, dur, amp_rate=None):
    f = pitch_drop(f0, f1, rate, dur)
    return np.sin(phase_of(f)) * decay(dur, amp_rate or rate * 0.6, 0.002)


# --------------------------------------------------------------------------
# Efektler
# --------------------------------------------------------------------------
def gen_dig():
    """Kazma kayaya carpar: sert tik + govde + ucusan tas parcalari."""
    x = np.zeros(int(SR * 0.6))
    place(x, bandpass(noise(0.04), 1800, 7000) * decay(0.04, 140, 0.0005), 0, 1.0)
    place(x, thump(190, 62, 38, 0.22, 22), 0, 1.1)
    place(x, lowpass(noise(0.14), 1500) * decay(0.14, 34), 0.002, 0.8)
    for st, amp in [(0.045, 0.22), (0.085, 0.16), (0.14, 0.11)]:
        f = rng.uniform(1900, 4300)
        t = tt(0.12)
        place(x, np.sin(TAU * f * t) * np.exp(-t * 70) * amp, st)
    return finish(cave_reverb(x, 0.2, 0.55), 0.85)


def gen_pistol():
    x = np.zeros(int(SR * 0.5))
    place(x, highpass(noise(0.06), 1200) * decay(0.06, 85, 0.0003), 0, 1.0)
    place(x, lowpass(noise(0.10), 900) * decay(0.10, 38), 0, 0.8)
    place(x, thump(260, 70, 45, 0.16, 20), 0, 0.9)
    return finish(soft_clip(cave_reverb(x, 0.28, 0.8), 1.6), 0.9)


def gen_rifle():
    x = np.zeros(int(SR * 0.45))
    place(x, highpass(noise(0.05), 2200) * decay(0.05, 120, 0.0003), 0, 1.0)
    place(x, bandpass(noise(0.08), 500, 3500) * decay(0.08, 55), 0, 0.7)
    place(x, thump(330, 95, 60, 0.12, 30), 0, 0.55)
    place(x, highpass(noise(0.02), 3000) * decay(0.02, 300), 0.09, 0.25)  # mekanik klik
    return finish(soft_clip(cave_reverb(x, 0.24, 0.7), 1.8), 0.9)


def gen_shotgun():
    x = np.zeros(int(SR * 0.9))
    place(x, highpass(noise(0.12), 500) * decay(0.12, 28, 0.0004), 0, 1.0)
    place(x, lowpass(noise(0.30), 1300) * decay(0.30, 11), 0, 1.0)
    place(x, thump(170, 38, 22, 0.40, 8), 0, 1.3)
    # pompa: iki metalik tik
    for st in (0.36, 0.50):
        place(x, bandpass(noise(0.03), 1500, 5000) * decay(0.03, 150, 0.0005), st, 0.35)
        place(x, thump(900, 400, 80, 0.04, 60), st, 0.15)
    return finish(soft_clip(cave_reverb(x, 0.32, 1.0), 1.7), 0.95)


def gen_laser():
    dur = 0.38
    t = tt(dur)
    f = 2400 * np.exp(-t * 10) + 240
    ph = phase_of(f)
    fm = np.sin(ph + 2.2 * np.sin(ph * 0.5))
    sig = (0.6 * fm + 0.35 * saw_from_phase(ph) + 0.25 * np.sin(2 * ph)) * decay(dur, 8, 0.001)
    sig = lowpass(sig, 7000)
    x = np.zeros(int(SR * 0.6))
    place(x, sig, 0, 1.0)
    place(x, highpass(noise(0.012), 4500) * decay(0.012, 250, 0.0003), 0, 0.5)
    return finish(cave_reverb(x, 0.18, 0.5), 0.7)


def gen_rocket():
    dur = 1.0
    n = int(SR * dur)
    t = np.arange(n) / SR
    x = np.zeros(n)
    place(x, thump(150, 45, 18, 0.25, 9), 0, 0.9)  # atesleme
    ign = bandpass(noise(0.1), 300, 3000) * decay(0.1, 30, 0.001)
    place(x, ign, 0, 0.8)
    # firlayan roket: bant genisligi zamanla yukselir
    wl = bandpass(noise(dur), 200, 700) * np.exp(-t * 2.2) * np.minimum(t / 0.05, 1)
    wm = bandpass(noise(dur), 700, 2200) * np.exp(-((t - 0.25) / 0.22) ** 2) * 0.9
    wh = bandpass(noise(dur), 2200, 7500) * np.exp(-((t - 0.38) / 0.18) ** 2) * 0.55
    x += wl * 0.9 + wm + wh
    x += np.sin(phase_of(70 + 25 * t)) * np.exp(-t * 3) * 0.5  # motor guruldamasi
    return finish(soft_clip(cave_reverb(x, 0.25, 0.9), 1.3), 0.9)


def gen_explosion():
    dur = 2.2
    n = int(SR * dur)
    t = np.arange(n) / SR
    x = np.zeros(n)
    sub = np.sin(phase_of(28 + 40 * np.exp(-t * 3.5))) * np.exp(-t * 2.4) * np.minimum(t / 0.006, 1)
    x += sub * 1.4
    x += bandpass(noise(dur), 50, 300) * np.exp(-t * 3.5) * np.minimum(t / 0.004, 1) * 1.0
    x += bandpass(noise(dur), 300, 1600) * np.exp(-t * 7) * np.minimum(t / 0.003, 1) * 0.9
    x += bandpass(noise(dur), 1600, 8000) * np.exp(-t * 18) * np.minimum(t / 0.002, 1) * 0.6
    # tas ve kaya yagmuru: giderek seyrelen tikirtilar
    for _ in range(46):
        st = 0.12 + rng.exponential(0.35)
        if st > dur - 0.2:
            continue
        f = rng.uniform(900, 4500)
        d = rng.uniform(0.01, 0.03)
        place(x, bandpass(noise(d), f * 0.7, f * 1.4) * decay(d, 5.0 / d, 0.0005), st, rng.uniform(0.08, 0.28) * np.exp(-st * 1.2))
    return finish(soft_clip(cave_reverb(x, 0.38, 1.5, 2600), 1.5), 0.95)


def gen_gold():
    """Altin/elmas: iki parcali parlak metalik 'ting-ting' ve parilti."""
    x = np.zeros(int(SR * 1.0))
    for st, f, amp in [(0.0, 1976, 0.9), (0.075, 2637, 1.0), (0.15, 3951, 0.55)]:
        place(x, bell_partials(f, 0.7, 7.0, ratios=(1.0, 2.76, 5.40), amps=(1.0, 0.45, 0.2)), st, amp)
        place(x, highpass(noise(0.01), 5000) * decay(0.01, 300, 0.0003), st, 0.25)
    return finish(cave_reverb(x, 0.22, 0.8, 6000), 0.7)


def gen_hit():
    """Dusmana darbe: agir, tok, etli kaya sesi."""
    x = np.zeros(int(SR * 0.4))
    place(x, thump(210, 60, 36, 0.2, 24), 0, 1.0)
    place(x, lowpass(noise(0.12), 1100) * decay(0.12, 42), 0, 0.8)
    place(x, bandpass(noise(0.03), 900, 4000) * decay(0.03, 160, 0.0005), 0, 0.5)
    return finish(soft_clip(cave_reverb(x, 0.15, 0.45), 1.3), 0.8)


def gen_roar():
    """Magara canavari: vibrato'lu testere dalgasi + govde rezonanslari + hirilti."""
    dur = 1.0
    n = int(SR * dur)
    t = np.arange(n) / SR
    contour = 135 - 45 * (t / dur) + 14 * np.sin(np.pi * t / dur)
    f = contour * (1 + 0.035 * np.sin(TAU * 6.5 * t))
    ph = phase_of(f)
    src = saw_from_phase(ph) * 0.8 + saw_from_phase(ph * 0.5 + 0.3) * 0.5
    grow = 0.55 + 0.45 * np.sin(TAU * 31 * t)  # hirilti (genlik modulasyonu)
    voice = src * grow
    body = (
        bandpass(voice, 250, 480) * 1.0
        + bandpass(voice, 700, 1100) * 0.7
        + bandpass(voice, 1800, 2600) * 0.25
    )
    breath = bandpass(noise(dur), 600, 3500) * 0.18 * np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 2
    env = np.minimum(t / 0.09, 1.0) * np.exp(-np.maximum(t - 0.55, 0) * 5.0)
    x = soft_clip((body + breath) * env * 2.0, 2.2)
    return finish(cave_reverb(x, 0.3, 1.1, 2800), 0.85)


def gen_upgrade():
    """Demirci: kisa tok kudret + yukselen arpej cani + parilti."""
    x = np.zeros(int(SR * 1.7))
    # anvil darbesi: dusuk, harmonik olmayan metal
    anvil = bell_partials(420, 0.5, 9.0, ratios=(1.0, 2.40, 3.90, 5.80), amps=(1.0, 0.8, 0.5, 0.35))
    place(x, anvil, 0, 0.9)
    place(x, bandpass(noise(0.025), 1500, 7000) * decay(0.025, 200, 0.0003), 0, 0.5)
    place(x, thump(180, 70, 30, 0.12, 25), 0, 0.5)
    # yukselen arpej (Mi majorunda)
    for k, (f, st) in enumerate([(659.25, 0.20), (830.61, 0.30), (987.77, 0.40), (1318.51, 0.50)]):
        place(x, bell_partials(f, 0.9, 5.0, ratios=(1.0, 2.0, 3.01), amps=(1.0, 0.35, 0.15)), st, 0.55 + 0.1 * k)
    # parilti
    t = tt(0.8)
    shimmer = (np.sin(TAU * 2637 * t) + np.sin(TAU * 3951 * t) * 0.6) * np.exp(-t * 4) * np.minimum(t / 0.05, 1)
    place(x, shimmer, 0.50, 0.18)
    return finish(cave_reverb(x, 0.25, 1.0, 5000), 0.8)


def _brass(freq, dur, atk=0.03, rel=0.25):
    n = int(SR * (dur + rel))
    t = np.arange(n) / SR
    sig = np.zeros(n)
    for cents in (-6, 0, 6):
        fr = freq * 2 ** (cents / 1200)
        sig += saw_from_phase(TAU * fr * t) / 3
    sig = lowpass(sig, 2400, 2) + 0.15 * np.sin(TAU * freq * t)
    env = np.minimum(t / atk, 1.0)
    rel_start = dur
    env *= np.where(t < rel_start, 1.0, np.exp(-(t - rel_start) * (5.0 / rel)))
    env *= 0.85 + 0.15 * np.sin(TAU * 5.2 * t)  # hafif vibrato hissi
    return sig * env


def gen_stage_clear():
    """Bolum tamam: kisa borazan fanfari + son akorda parilti."""
    x = np.zeros(int(SR * 2.8))
    for f, st, d in [(261.63, 0.00, 0.14), (329.63, 0.16, 0.14), (392.00, 0.32, 0.14), (523.25, 0.48, 0.14)]:
        place(x, _brass(f, d, 0.02, 0.1), st, 0.7)
    final_t = 0.66
    for f, g in [(130.81, 0.8), (261.63, 0.7), (329.63, 0.6), (392.00, 0.6), (523.25, 0.7), (659.25, 0.4)]:
        place(x, _brass(f, 0.95, 0.04, 0.5), final_t, g)
    for k, f in enumerate([1046.5, 1318.51, 1567.98, 2093.0]):
        place(x, bell_partials(f, 0.9, 6.0, ratios=(1.0, 2.76), amps=(1.0, 0.3)), final_t + 0.05 + 0.06 * k, 0.28)
    return finish(cave_reverb(x, 0.3, 1.4, 4500), 0.8)


def gen_hurt():
    """Oyuncu hasar alir: tok darbe + kisa acili inleme."""
    dur = 0.4
    n = int(SR * dur)
    t = np.arange(n) / SR
    f = 235 * np.exp(-t * 4.5) + 95
    ph = phase_of(f)
    grunt = (saw_from_phase(ph) * 0.8 + np.sin(ph) * 0.4)
    grunt = bandpass(grunt, 350, 1400) * 1.4 + lowpass(grunt, 300) * 0.5
    grunt *= np.minimum(t / 0.01, 1) * np.exp(-t * 7.5)
    x = np.zeros(int(SR * 0.6))
    place(x, soft_clip(grunt, 2.0), 0.0, 0.8)
    place(x, thump(160, 55, 34, 0.18, 22), 0, 1.0)
    place(x, bandpass(noise(0.05), 600, 3500) * decay(0.05, 80, 0.0005), 0, 0.5)
    return finish(cave_reverb(x, 0.18, 0.5), 0.85)


def gen_click():
    """Arayuz tiklamasi: kisa, kuru tas/maden tik."""
    x = np.zeros(int(SR * 0.12))
    place(x, bandpass(noise(0.012), 2000, 6500) * decay(0.012, 300, 0.0002), 0, 0.8)
    t = tt(0.05)
    place(x, np.sin(TAU * 1480 * t) * np.exp(-t * 110) * np.minimum(t / 0.0005, 1), 0, 0.5)
    place(x, thump(260, 130, 70, 0.04, 70), 0, 0.5)
    return finish(x, 0.5, 6)


# --------------------------------------------------------------------------
# Magara muzigi (kesintisiz dongu)
# --------------------------------------------------------------------------
def gen_cave_bgm():
    """12 sn karanlik ambiyans. Frekanslar/LFO'lar dongu uzunluguna tam sigar,
    ruzgar ve yanki kuyruklari basa sarilir; dongu noktasinda tik olmaz."""
    D = 12
    N = SR * D
    t = np.arange(N) / SR

    def circ(x, fn):  # dongusel filtre: 3 kopya filtrele, ortadakini al
        return fn(np.tile(x, 3))[N: 2 * N]

    # --- Drone: A minor (La - Mi - Do), her frekans*12 tam sayi ---
    drone = np.zeros(N)
    voices = [(55.0, 1.0, 0.0), (110.25, 0.45, 0.3), (82.5, 0.55, 0.5), (65.4167, 0.5, 0.8), (164.75, 0.14, 0.15)]
    for fr, amp, lfo_ph in voices:
        for det in (-0.25, 0.25):  # kucuk detune -> yavas vurma (beating)
            ph = TAU * (fr + det) * t
            v = saw_from_phase(ph) * 0.6 + np.sin(ph) * 0.8
            lfo = 0.6 + 0.4 * np.sin(TAU * (2 / D) * t + lfo_ph * TAU)
            drone += v * amp * lfo
    drone = circ(drone, lambda y: lowpass(y, 420, 2))
    drone *= 0.42

    # --- Ruzgar / hava akimi ---
    wind_src = rng.uniform(-1, 1, N)
    w1 = circ(wind_src, lambda y: bandpass(y, 180, 800, 2)) * (0.45 + 0.55 * np.sin(TAU * (2 / D) * t + 1.0) ** 2)
    w2 = circ(rng.uniform(-1, 1, N), lambda y: bandpass(y, 900, 2600, 2)) * (0.12 + 0.12 * np.sin(TAU * (3 / D) * t + 2.1))
    wind = (w1 * 0.55 + w2 * 0.35)

    # --- Uzak makine / kalp atisi gibi derin darbeler ---
    pulses = np.zeros(2 * N)
    for k, (st, g) in enumerate([(0.0, 1.0), (3.0, 0.7), (6.0, 0.9), (9.0, 0.6)]):
        place(pulses, thump(62, 36, 9, 1.2, 3.4), st, g * 0.5)
    # --- Su damlalari (yanki yuklu) ---
    drips = np.zeros(2 * N)
    for st, f, g in [(1.7, 1175, 0.9), (4.4, 880, 0.8), (4.9, 1318, 0.35), (8.3, 784, 0.9), (10.6, 1047, 0.7)]:
        td = tt(0.3)
        fr = f * (1 + 0.55 * (1 - np.exp(-td * 90)))  # damlada yukselen perde
        d = np.sin(phase_of(fr)) * np.exp(-td * 32) * np.minimum(td / 0.001, 1)
        place(drips, d, st, g * 0.35)
    drips = cave_reverb(drips, 0.65, 2.4, 3500)[: 2 * N]
    pulses = lowpass(pulses, 180, 2)

    def fold(x):
        x = np.concatenate([x, np.zeros(max(0, 2 * N - len(x)))])[: 2 * N]
        return x[:N] + x[N:]

    mix = drone + wind * 0.5 + fold(pulses) + fold(drips)
    mix = soft_clip(mix, 1.2)
    mix = mix - np.mean(mix)
    mix = mix / np.max(np.abs(mix)) * 0.55
    return mix  # finish() KULLANILMAZ: fade/trim dongu bozar


# --------------------------------------------------------------------------
def main():
    out_dir = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sounds"))
    os.makedirs(out_dir, exist_ok=True)

    sfx = {
        "dig.wav": gen_dig,
        "shoot_pistol.wav": gen_pistol,
        "shoot_rifle.wav": gen_rifle,
        "shoot_shotgun.wav": gen_shotgun,
        "shoot_laser.wav": gen_laser,
        "shoot_rocket.wav": gen_rocket,
        "explosion.wav": gen_explosion,
        "gold_pickup.wav": gen_gold,
        "hit_enemy.wav": gen_hit,
        "enemy_roar.wav": gen_roar,
        "upgrade_success.wav": gen_upgrade,
        "stage_clear.wav": gen_stage_clear,
        "player_hurt.wav": gen_hurt,
        "button_click.wav": gen_click,
    }
    print("Yeralti Savaslari ses motoru basladi...")
    for name, fn in sfx.items():
        save(name, fn(), out_dir)
    save("cave_bgm.wav", gen_cave_bgm(), out_dir)
    print("Tum sesler uretildi ->", out_dir)


if __name__ == "__main__":
    main()
