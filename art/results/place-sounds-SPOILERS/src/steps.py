# Footsteps on boards and on deck plates. usage: steps.py outdir
import numpy as np, sys
from beds import R, noise, rng, subprocess
def knock(d, parts, hiss, lo, hi, g):
    t = np.arange(int(d * R)) / R
    y = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t / r) for f, a, r in parts)
    y += hiss * noise(g, d, lo, hi) * np.exp(-t / .008)
    return y * np.minimum(1, t / .0015) * np.minimum(1, (d - t) / .01)
g = rng(4)
o = {'step_wood': knock(.12, ((118, 1, .022), (236, .6, .014), (410, .25, .009)), .35, 500, 2600, g),
     'step_metal': knock(.14, ((165, .8, .014), (520, .35, .03), (815, .22, .026), (1370, .10, .018)), .30, 900, 4200, g)}
for n, y in o.items():
    k = int(.06 * R); y = y * 10 ** (-20.5 / 20) / np.sqrt((y[:k] ** 2).mean())
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', sys.argv[1] + '/%s.wav' % n], input=np.clip(y, -.9, .9).astype('f4').tobytes(), check=True)
