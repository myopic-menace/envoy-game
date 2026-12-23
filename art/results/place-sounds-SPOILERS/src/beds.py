# The sound of each kind of place: twelve beds that go round without a seam, and the
# small sounds that happen in them now and then. usage: beds.py outdir [names]
import numpy as np, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
R = 44100
OUT = sys.argv[1].rstrip('/') + '/' if len(sys.argv) > 1 else './'
D = 36.0
N = int(D * R)
X = np.arange(N) / R

def rng(s): return np.random.default_rng(s)

def shaped(g, curve):
    """Noise with a given loudness at each pitch, which joins up with itself."""
    f = np.fft.rfftfreq(N, 1 / R)
    a = curve(np.maximum(f, 1.0))
    s = np.fft.irfft(a * np.exp(2j * np.pi * g.random(len(f))), N)
    return s / s.std()

def band(lo, hi, tilt=0.0, soft=2.0):
    return lambda f: (f / 500.0) ** tilt / np.sqrt(1 + (lo / f) ** (2 * soft)) / np.sqrt(1 + (f / hi) ** (2 * soft))

def wander(g, slow=6, lo=0.0, hi=1.0):
    """A slow curve between lo and hi that ends where it began."""
    y = sum(g.normal() * np.sin(2 * np.pi * (k * X / D + g.random())) / np.sqrt(k) for k in range(1, slow + 1))
    y = (y - y.min()) / (y.max() - y.min())
    return lo + (hi - lo) * y

def two(g, make, same=0.5):
    """Left and right, partly alike."""
    m, a, b = make(g), make(g), make(g)
    return np.stack([same * m + (1 - same) * a, same * m + (1 - same) * b])

def put(y, at, s, pan=0.0, amp=1.0):
    """A small sound laid in at a time, going round the end if it must."""
    i = (int(at * R) + np.arange(len(s))) % N
    y[0][i] += s * amp * np.cos((pan + 1) * np.pi / 4)
    y[1][i] += s * amp * np.sin((pan + 1) * np.pi / 4)

def env(n, a, r):
    t = np.arange(n) / R
    return np.minimum(1, t / a) * np.exp(-np.maximum(0, t - a) / r)

def drop(g, f0, d=0.09):
    t = np.arange(int(d * R)) / R
    return np.sin(2 * np.pi * (f0 * t + f0 * 2.2 * t * t)) * env(len(t), 0.002, d / 4)

def tick(g, lo, hi, d=0.02):
    n = int(d * R)
    s = np.fft.irfft(np.fft.rfft(g.normal(size=n)) * band(lo, hi)(np.maximum(np.fft.rfftfreq(n, 1 / R), 1.0)), n)
    return s / np.abs(s).max() * env(n, 0.0005, d / 5)

# --- the beds -------------------------------------------------------------------

def air(g):        # a mild day: a little wind, leaves
    y = two(g, lambda g: shaped(g, band(120, 700, -0.6)) * wander(g, 7, 0.3, 1.0), 0.5)
    y += 0.30 * two(g, lambda g: shaped(g, band(2200, 6500)) * wander(g, 14, 0.0, 1.0) ** 2, 0.3)
    return y

def wind(g):       # nothing in the way of it
    y = np.zeros((2, N))
    for lo, hi, a, k in ((90, 320, 1.0, 5), (300, 700, 0.55, 8), (700, 1300, 0.22, 11)):
        y += a * two(g, lambda g: shaped(g, band(lo, hi, 0, 3)) * wander(g, k, 0.15, 1.0) ** 1.5, 0.45)
    return y

def rain(g):
    y = two(g, lambda g: shaped(g, band(700, 7000, -0.35)) * wander(g, 5, 0.75, 1.0), 0.25)
    y += 0.5 * two(g, lambda g: shaped(g, band(120, 500)), 0.5)
    for _ in range(620):
        put(y, g.random() * D, tick(g, 1200, 6000), g.uniform(-1, 1), g.uniform(0.4, 1.8))
    for _ in range(110):
        put(y, g.random() * D, drop(g, g.uniform(500, 1300), 0.06), g.uniform(-1, 1), g.uniform(0.3, 1.0))
    return y

def water(g):      # still water, and boats on it
    y = 0.5 * two(g, lambda g: shaped(g, band(150, 600, -0.4)) * wander(g, 6, 0.3, 1.0), 0.5)
    for k in range(13):          # laps
        at, d = k * D / 13 + g.uniform(-0.6, 0.6), g.uniform(1.2, 2.0)
        n = int(d * R); t = np.arange(n) / R
        s = np.fft.irfft(np.fft.rfft(g.normal(size=n)) * band(300, 1500)(np.maximum(np.fft.rfftfreq(n, 1 / R), 1.0)), n)
        put(y, at, s / s.std() * np.sin(np.pi * t / d) ** 2, g.uniform(-0.7, 0.7), g.uniform(0.25, 0.55))
        for _ in range(7):
            put(y, at + g.uniform(0.2, d), drop(g, g.uniform(320, 850), g.uniform(0.05, 0.1)), g.uniform(-0.8, 0.8), g.uniform(0.2, 0.7))
    return y

def sea(g):        # long waves, and what they leave behind
    y = 0.35 * two(g, lambda g: shaped(g, band(60, 350)), 0.6)
    for k in range(5):
        at, d = k * D / 5 + g.uniform(-0.5, 0.5), g.uniform(7.5, 9.0)
        n = int(d * R); t = np.arange(n) / R; f = np.maximum(np.fft.rfftfreq(n, 1 / R), 1.0)
        shape = np.where(t < d * 0.38, (t / (d * 0.38)) ** 2, np.exp(-(t - d * 0.38) / (d * 0.17))) * np.minimum(1, (d - t) / 0.5)
        for ch, pan in ((0, -0.6), (1, 0.6)):
            low = np.fft.irfft(np.fft.rfft(g.normal(size=n)) * band(180, 900)(f), n)
            top = np.fft.irfft(np.fft.rfft(g.normal(size=n)) * band(1500, 6000)(f), n)
            put(y, at, (low / low.std() + 0.45 * top / top.std() * shape) * shape, pan, g.uniform(0.8, 1.1))
    return y

def hum(g):        # a ship, minding its own business
    y = 0.5 * two(g, lambda g: shaped(g, band(60, 420, -0.5)), 0.6)
    y += 0.10 * two(g, lambda g: shaped(g, band(900, 2600)) * wander(g, 4, 0.5, 1.0), 0.4)
    for f, a in ((55, 0.55), (82.5, 0.32), (110, 0.30), (165, 0.12), (220, 0.05)):
        f = round(f * D) / D
        for ch, df in ((0, 0), (1, 2 / D)):
            y[ch] += a * np.sin(2 * np.pi * (f + df) * X + g.random() * 6) * wander(g, 3, 0.7, 1.0)
    return y

def room(g):       # indoors, with the door shut
    return two(g, lambda g: shaped(g, band(60, 260, -0.5)) * wander(g, 4, 0.7, 1.0), 0.6) + 0.06 * two(g, lambda g: shaped(g, band(700, 2500)), 0.3)

def crackle(g, y, n, amp):
    for _ in range(n // 6):       # fires crackle in handfuls
        at, pan = g.random() * D, g.uniform(-0.4, 0.4)
        for _ in range(g.integers(2, 11)):
            put(y, at + g.exponential(0.12), tick(g, 900, g.uniform(3000, 7500), g.uniform(0.006, 0.03)), pan, amp * g.uniform(0.2, 1.0) ** 2)

def fire(g):       # a room with a fire in it
    y = 0.55 * room(g) + 0.5 * two(g, lambda g: shaped(g, band(90, 380)) * wander(g, 30, 0.4, 1.0), 0.8)
    crackle(g, y, 480, 3.2)
    return y

def lava(g):       # the ground, not quite asleep
    y = two(g, lambda g: shaped(g, band(35, 130, 0, 3)) * wander(g, 8, 0.3, 1.0), 0.7) + 0.35 * two(g, lambda g: shaped(g, band(200, 800)) * wander(g, 9, 0.1, 1.0), 0.4)
    crackle(g, y, 260, 1.6)
    for _ in range(16):
        put(y, g.random() * D, drop(g, g.uniform(70, 130), 0.35), g.uniform(-0.7, 0.7), g.uniform(0.8, 1.8))
    return y

def night(g):      # leaves, and a great many small things with something to say
    y = 0.45 * air(g)
    for k in range(9):
        f, pan, rate = g.uniform(2300, 4300), g.uniform(-1, 1), g.uniform(11, 23)
        gate = (wander(g, 9) > g.uniform(0.35, 0.6)).astype(float)
        gate = np.convolve(gate, np.hanning(4001) / np.hanning(4001).sum(), 'same')
        rate = round(rate * D) / D
        s = np.sin(2 * np.pi * (round(f * D) / D) * X) * np.clip(np.sin(2 * np.pi * rate * X), 0, 1) ** 3 * gate
        a = g.uniform(0.03, 0.11)
        y[0] += a * s * np.cos((pan + 1) * np.pi / 4); y[1] += a * s * np.sin((pan + 1) * np.pi / 4)
    return y

def deep(g):       # a long way down
    y = two(g, lambda g: shaped(g, band(30, 170, 0, 3)) * wander(g, 5, 0.5, 1.0), 0.6) + 0.12 * two(g, lambda g: shaped(g, band(300, 900)) * wander(g, 7, 0.0, 1.0), 0.3)
    for _ in range(9):
        at, pan = g.random() * D, g.uniform(-0.8, 0.8)
        for j in range(g.integers(4, 13)):
            put(y, at + 0.07 * j + g.uniform(0, 0.05), drop(g, g.uniform(240, 620) * (1 + 0.03 * j), g.uniform(0.05, 0.12)), pan, g.uniform(0.15, 0.45))
    return y

def crowd(g):      # people, too far off to be made out
    y = 0.25 * room(g)
    for v in range(26):
        pan, f0 = g.uniform(-1, 1), g.uniform(95, 235)
        at = g.random() * D
        left = D * g.uniform(0.35, 0.6)
        a = g.uniform(0.3, 1.0)
        while left > 0:
            for _ in range(g.integers(3, 11)):         # a phrase, syllable by syllable
                d = g.uniform(0.09, 0.24); n = int(d * R); t = np.arange(n) / R
                f = f0 * g.uniform(0.88, 1.2) * (1 - 0.12 * t / d)
                p = np.cumsum(f) / R
                s = 2 * (p % 1) - 1
                q = np.fft.rfft(s, 2 * n); fr = np.maximum(np.fft.rfftfreq(2 * n, 1 / R), 1.0)
                f1, f2 = g.uniform(300, 750), g.uniform(850, 2000)
                form = np.exp(-((fr - f1) / 110) ** 2) + 0.45 * np.exp(-((fr - f2) / 170) ** 2)
                s = np.fft.irfft(q * form / np.sqrt(1 + (fr / 1300) ** 4), 2 * n)[:n]
                s *= np.sin(np.pi * t / d) ** 0.8
                put(y, at, s / (np.abs(s).max() + 1e-9), pan, 0.5 * a)
                at += d * g.uniform(0.9, 1.2); left -= d
            gap = g.uniform(0.4, 2.2); at += gap; left -= gap
    return y

BEDS = dict(air=air, wind=wind, rain=rain, water=water, sea=sea, hum=hum, room=room, fire=fire, lava=lava, night=night, deep=deep, crowd=crowd)

def echo(y):       # the crowd is in a big place; so is the deep
    h = np.zeros(N); g = rng(5); n = int(1.6 * R)
    h[:n] = g.normal(size=n) * np.exp(-np.arange(n) / R / 0.35); h[0] = 14
    H = np.fft.rfft(h)
    return np.stack([np.fft.irfft(np.fft.rfft(c) * H, N) for c in y])

def bed(k):
    y = BEDS[k](rng(sum(map(ord, k))))
    if k in ('crowd', 'deep', 'lava'):
        y = echo(y)
    f = np.maximum(np.fft.rfftfreq(N, 1 / R), 1.0)
    y = np.stack([np.fft.irfft(np.fft.rfft(c) / np.sqrt(1 + (35 / f) ** 6), N) for c in y])
    w = 1 / np.sqrt(1 + (90 / f) ** 4) * (1 + 0.58 / (1 + (1500 / f) ** 4))   # roughly how loud it sounds
    loud = np.sqrt(np.mean([np.mean(np.fft.irfft(np.fft.rfft(c) * w, N) ** 2) for c in y]))
    y *= 10 ** (-21 / 20) / loud / 1.41
    y = np.tanh(y / 0.8) * 0.8
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', '2', OUT + 'amb_%s.ogg' % k],
                   input=y.T.astype('f4').tobytes(), check=True)
    return k

# --- the small sounds -------------------------------------------------------------

def tone(d, f, parts, a=0.005, r=0.2):
    t = np.arange(int(d * R)) / R
    f = f(t) if callable(f) else np.full(len(t), float(f))
    p = 2 * np.pi * np.cumsum(f) / R
    return sum(k * np.sin(m * p) * np.exp(-t * (m - 1) * 2) for m, k in parts) * env(len(t), a, r) * np.minimum(1, (d - t) / 0.02)

def seq(*bits):
    n = max(int(at * R) + len(s) for at, s in bits); y = np.zeros(n)
    for at, s in bits: y[int(at * R):int(at * R) + len(s)] += s
    return y

def hall(y, wet=0.35, tail=0.9, seed=3):
    n = int(tail * 1.6 * R); g = rng(seed)
    h = g.normal(size=n) * np.exp(-np.arange(n) / R / (tail / 3)); m = len(y) + n
    f = np.maximum(np.fft.rfftfreq(m, 1 / R), 1.0)
    w = np.fft.irfft(np.fft.rfft(y, m) * np.fft.rfft(h, m) / np.sqrt(1 + (f / 2600) ** 2), m)
    o = np.zeros(m); o[:len(y)] = y
    return o + w / np.abs(w).max() * np.abs(y).max() * wet

def chirp(f0, f1, d, w=0.0):
    return tone(d, lambda t: f0 + (f1 - f0) * (t / d) + w * np.sin(2 * np.pi * 32 * t), ((1, 1.0), (2, 0.12)), 0.012, d * 0.6)

def noise(g, d, lo, hi):
    n = int(d * R); s = np.fft.irfft(np.fft.rfft(g.normal(size=n)) * band(lo, hi)(np.maximum(np.fft.rfftfreq(n, 1 / R), 1.0)), n)
    return s / np.abs(s).max()

def small():
    g = rng(8); o = {}
    o['bird_a'] = hall(seq((0, chirp(2500, 3100, .11)), (.16, chirp(3100, 2500, .13)), (.36, chirp(2700, 3300, .10)), (.50, chirp(3300, 2400, .18))), .10, .6)
    o['bird_b'] = hall(seq(*[(.11 * k, chirp(3500 - 60 * k, 3000 - 60 * k, .07) * (1 - .1 * k)) for k in range(7)]), .10, .6)
    o['bird_c'] = hall(seq((0, chirp(1700, 1750, .24, 40)), (.34, chirp(1350, 1330, .36, 30))), .15, .8)
    o['gull'] = hall(seq(*[(.42 * k, tone(.34, lambda t: 900 + 420 * np.sin(np.pi * np.minimum(1, t / .34)) ** .6, ((1, .7), (2, .8), (3, .5), (4, .2)), .03, .3) * (.6, 1, .7)[k]) for k in range(3)]), .14, 1.0)
    o['frog'] = hall(seq(*[(.23 * k, sum(tone(.15, 330 * m * (1 + .04 * k), ((1, 1.),), .01, .06) * a for m, a in ((1, 1), (1.5, .6), (2.02, .5))) * (.6 + .4 * np.sin(2 * np.pi * 42 * np.arange(int(.15 * R)) / R))) for k in range(3)]), .14, .6)
    o['chirr'] = hall(noise(g, .9, 2600, 5200) * np.clip(np.sin(2 * np.pi * 27 * np.arange(int(.9 * R)) / R), 0, 1) ** 2 * np.sin(np.pi * np.linspace(0, 1, int(.9 * R))), .12, .6)
    o['drip'] = hall(seq((0, drop(g, 760, .11)), (.13, drop(g, 1040, .07) * .35)), .55, 1.6)
    t = np.arange(int(.9 * R)) / R
    stick = np.zeros(len(t)); at = .02
    while at < .82:
        i = int(at * R); stick[i] = g.uniform(.5, 1); at += .011 + .02 * abs(at - .4) + g.uniform(0, .004)
    k = np.zeros(4000); q = np.arange(4000) / R
    for f, a in ((310, 1), (540, .7), (870, .4), (1430, .15)): k += a * np.sin(2 * np.pi * f * q) * np.exp(-q * 90)
    o['creak'] = hall(np.convolve(stick, k)[:len(t)] * np.sin(np.pi * t / .9), .18, .6)
    o['clank'] = hall(sum(a * tone(.9, f, ((1, 1.),), .001, r) for f, a, r in ((212, 1, .12), (387, .8, .16), (671, .5, .12), (1093, .3, .08), (1780, .12, .05))), .6, 1.8)
    d = 1.1; t = np.arange(int(d * R)) / R
    o['steam'] = hall(noise(g, d, 1400, 5200) * np.minimum(1, t / .06) * np.exp(-t / .38) * np.minimum(1, (d - t) / .1), .3)
    o['bell_far'] = hall(sum(a * tone(3.2, 392 * m, ((1, 1.),), .004, r) for m, a, r in ((.5, .5, 1.3), (1, 1, 1.0), (1.19, .4, .8), (1.5, .3, .6), (2, .45, .5), (2.74, .15, .25))), .5, 2.2)
    o['chime'] = hall(seq(*[(at, tone(1.6, f, ((1, 1.), (2.76, .25)), .002, .5) * a) for at, f, a in ((0, 1175, .8), (.17, 1568, .5), (.29, 1319, .7), (.62, 1760, .35))]), .4, 1.6)
    o['bubbles'] = hall(seq(*[(.075 * k + g.uniform(0, .03), drop(g, 300 + 34 * k, .1) * (.5 + .5 * np.sin(np.pi * k / 10))) for k in range(11)]), .4)
    o['blip'] = hall(seq((0, tone(.09, 880, ((1, 1.), (2, .1)), .01, .06)), (.14, tone(.12, 1175, ((1, 1.), (2, .1)), .01, .08))), .35)
    o['ice'] = hall(tone(1.3, lambda t: 210 + 900 * np.exp(-t * 22), ((1, 1.), (2, .4)), .001, .16) + .4 * np.pad(noise(g, .12, 900, 5000) * np.exp(-np.linspace(0, 6, int(.12 * R))), (0, int(1.3 * R) - int(.12 * R))), .7, 2.4)
    o['crockery'] = hall(seq((0, tone(.35, 2350, ((1, 1.), (1.53, .5), (2.31, .3)), .001, .06)), (.09, tone(.3, 2890, ((1, .6), (1.6, .3)), .001, .04)), (.4, tone(.25, 2120, ((1, .5), (1.48, .3)), .001, .05))), .35)
    for n, s in o.items():
        f = np.maximum(np.fft.rfftfreq(len(s), 1 / R), 1.0)
        s = np.fft.irfft(np.fft.rfft(s) / np.sqrt(1 + (70 / f) ** 4), len(s))
        s[-2000:] *= np.linspace(1, 0, 2000)
        w = np.fft.irfft(np.fft.rfft(s) * 1 / np.sqrt(1 + (90 / f) ** 4) * (1 + 0.58 / (1 + (1500 / f) ** 4)), len(s))
        k = int(.06 * R); c = np.cumsum(np.concatenate([[0], w ** 2]))
        s = s * 10 ** (-19 / 20) / np.sqrt(((c[k:] - c[:-k]) / k).max())
        s = np.clip(s, -.9, .9)
        subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', OUT + 'far_%s.wav' % n], input=s.astype('f4').tobytes(), check=True)
    return sorted(o)

if __name__ == '__main__':
    names = sys.argv[2:] or list(BEDS) + ['small']
    with ProcessPoolExecutor(4) as p:
        list(p.map(bed, [n for n in names if n in BEDS]))
    if 'small' in names:
        print(*small())
