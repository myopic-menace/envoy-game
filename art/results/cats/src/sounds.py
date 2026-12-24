"""A purr and two small cat voices, from nothing. python3 sounds.py OUT_DIR"""
import sys, wave
import numpy as np
SR = 44100
def save(n, y):
    y = y / np.abs(y).max() * .8
    with wave.open(f"{sys.argv[1]}/{n}.wav", "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((y * 32767).astype("<i2").tobytes())
def low(x, fc):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(X / (1 + (f / fc) ** 4), len(x))
def fade(n, a, r):
    e = np.ones(n); i, o = int(a * SR), int(r * SR); e[:i] = np.linspace(0, 1, i) ** 1.5; e[-o:] *= np.linspace(1, 0, o) ** 1.5; return e
def voice(f, open_, amp):
    """A glottal buzz through a mouth that opens: f pitch, open_ 0..1."""
    ph = 2 * np.pi * np.cumsum(f) / SR; y = np.zeros(len(f))
    f1, f2 = 700 + 650 * open_, 1900 + 500 * open_
    for k in range(1, 13):
        fk = f * k; g = 1 / (1 + ((fk - f1) / 260) ** 2) + .55 / (1 + ((fk - f2) / 380) ** 2) + .05
        y += np.sin(ph * k + k) * g / k ** .6
    return y * amp
g = np.random.default_rng(5); t = np.arange(int(1.9 * SR)) / SR
beat = np.maximum(0, np.sin(2 * np.pi * (25 * t + .15 * np.sin(2 * np.pi * 1.1 * t)))) ** 2
save("cat_purr", low(g.standard_normal(len(t)), 420) * (.12 + beat) * (.75 + .25 * np.sin(2 * np.pi * .8 * t)) * fade(len(t), .25, .5))
t = np.arange(int(.34 * SR)) / SR; q = t / t[-1]
save("cat_mrrp", voice(420 + 330 * q ** 1.6, .25 + .3 * q, np.sin(np.pi * q) ** .8) * (.62 + .38 * np.sin(2 * np.pi * 34 * t) * (1 - q)) * fade(len(t), .03, .08))
t = np.arange(int(.72 * SR)) / SR; q = t / t[-1]
save("cat_yell", voice(560 + 260 * np.sin(np.pi * q ** .7) - 90 * q + 9 * np.sin(2 * np.pi * 6 * t), np.sin(np.pi * q ** .8), np.sin(np.pi * q ** .75) ** .6) * fade(len(t), .04, .16))
