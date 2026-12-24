"""Everett's five cats as small sprite sheets, modelled from smooth capsules and lit like the figures.
python3 cats.py OUT_DIR [CELL]   writes ash.png, margot.png, magnus.png, chip.png, alice.png: 6 by 3 cells of 128 px (Envoy uses 96).
Cells: 0 sit, 1 sit tail flick, 2 sit yelling, 3-6 walk, 7 loaf, 8 loaf asleep, 9-10 rolling, 11 paw out, 12-15 round after its tail, 16 crouch, 17 sit looking up
"""
import sys
import numpy as np
from PIL import Image

CELL, SS = int(sys.argv[2]) if len(sys.argv) > 2 else 128, 2
SPAN = 2.05  # model units across a cell
rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
CATS = {
    "ash": dict(fur="#7b8794", dark="#66717f", light="#94a1ae", eye="#8fd06a"),
    "margot": dict(fur="#2a2833", dark="#201e28", light="#f6f2ea", eye="#e8c040"),
    "magnus": dict(fur="#ecdcc0", dark="#4a342a", light="#f4e8d2", eye="#5aa8f0"),
    "chip": dict(fur="#978b7e", dark="#54483e", light="#c79a6a", eye="#b8c850"),
    "alice": dict(fur="#25222e", dark="#1a1822", light="#2c2936", eye="#f0b030"),
}


def rot(v, yaw=0.0, pitch=0.0, roll=0.0):
    v = np.asarray(v, float)
    c, s = np.cos(roll), np.sin(roll); v = v @ np.array([[1, 0, 0], [0, c, s], [0, -s, c]])
    c, s = np.cos(pitch), np.sin(pitch); v = v @ np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]])
    c, s = np.cos(yaw), np.sin(yaw); return v @ np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])


def bezier(p, n=9):
    p = [np.array(q, float) for q in p]; out = []
    for t in np.linspace(0, 1, n):
        q = p
        while len(q) > 1:
            q = [a + (b - a) * t for a, b in zip(q, q[1:])]
        out.append(q[0])
    return out


class Cat:
    def __init__(self): self.parts = []; self.eyes = []; self.mouth = None; self.head_at = None

    def cap(self, a, b, ra, rb, kind, u0=0.0, u1=1.0, k=0.06):
        self.parts.append((np.array(a, float), np.array(b, float), ra, rb, kind, u0, u1, k))

    def chain(self, pts, r0, r1, kind, k=0.05):
        n = len(pts) - 1
        for i in range(n):
            self.cap(pts[i], pts[i + 1], r0 + (r1 - r0) * i / n, r0 + (r1 - r0) * (i + 1) / n, kind, i / n, (i + 1) / n, k)

    def head(self, at, yaw=0.75, pitch=0.0, roll=0.0, shut=False, yell=False):
        at = np.array(at, float); R = lambda v: at + rot(v, -yaw, pitch, roll)
        self.cap(R((-.03, 0, -.03)), R((-.03, 0, .03)), .215, .215, "head")
        self.cap(R((.10, -.07, -.05)), R((.10, -.07, .05)), .115, .115, "muzzle")
        for z in (-1, 1):
            self.cap(R((-.02, .13, z * .125)), R((-.03, .30, z * .165)), .085, .012, "ear", k=.03)
            self.eyes.append((R((.145, .035, z * .098)), at, shut))
        self.nose = R((.215, -.045, 0)); self.head_at = at
        if yell: self.mouth = R((.20, -.125, 0))

    def legs(self, tops, feet, r=.062, fwd=(.05, 0, 0)):
        for a, b in zip(tops, feet):
            m = (np.array(a) + np.array(b)) / 2
            self.cap(a, m, r * 1.35, r, "leg", 0, .5); self.cap(m, b, r, r * .9, "leg", .5, 1)
            self.cap(b, np.array(b) + np.array(fwd), r * 1.05, r, "paw", k=.03)


def sit(tail=0, yell=False, paw=False, up=False):
    c = Cat()
    c.chain([(-.26, .24, 0), (-.18, .40, 0), (-.02, .56, 0), (.08, .68, 0)], .25, .165, "torso", .1)
    c.cap((.08, .68, 0), (.14, .84, 0), .15, .14, "neck")
    for z in (-1, 1):
        c.cap((-.20, .20, z * .15), (-.02, .16, z * .17), .17, .11, "thigh")
        c.cap((.02, .05, z * .18), (.14, .05, z * .19), .058, .055, "paw")
    if paw:
        c.legs([(.12, .50, -.09)], [(.20, .05, -.09)]); c.cap((.12, .52, .09), (.36, .50, .10), .08, .06, "leg"); c.cap((.36, .50, .10), (.52, .60, .11), .06, .055, "leg", .5, 1); c.cap((.52, .60, .11), (.56, .61, .11), .065, .06, "paw")
    else:
        c.legs([(.12, .50, -.085), (.12, .50, .085)], [(.20, .05, -.085), (.20, .05, .085)])
    c.head((.20, .98, 0), .8, .38 if (yell or up) else (-.12 if paw else 0.0), yell=yell)
    t = [(-.42, .10, 0), (-.72, .06, .10), (-.66, .06, .48), (-.20, .06, .42)] if tail == 0 else [(-.42, .10, 0), (-.80, .05, .05), (-.92, .30, .20), (-.72, .52, .22)]
    c.chain(bezier(t), .062, .048, "tail"); return c


def walk(f):
    c = Cat(); s = np.sin(f * np.pi / 2); q = np.cos(f * np.pi / 2); b = .02 * abs(q)
    c.chain([(-.42, .53 + b, 0), (-.15, .51 + b, 0), (.15, .52 + b, 0), (.38, .56 + b, 0)], .195, .185, "torso", .1)
    c.cap((.38, .58 + b, 0), (.56, .76 + b, 0), .145, .13, "neck")
    for z, sg in ((-1, 1), (1, -1)):
        c.legs([(.36, .48 + b, z * .09)], [(.36 + .20 * s * sg, .05 + .07 * max(0, q * sg), z * .09)])
        c.cap((-.40, .50 + b, z * .09), (-.42, .34 + b, z * .11), .15, .10, "thigh")
        c.legs([(-.42, .34 + b, z * .11)], [(-.46 - .20 * s * sg, .05 + .07 * max(0, -q * sg), z * .11)])
    c.head((.66, .87 + b, 0), .55)
    c.chain(bezier([(-.58, .58 + b, 0), (-.85, .62, 0), (-.98, .95, .04 * s), (-.80, 1.16 + .03 * s, .08 * s)]), .058, .046, "tail"); return c


def loaf(asleep=False):
    c = Cat()
    c.chain([(-.40, .25, 0), (-.12, .29, 0), (.16, .27, 0), (.34, .30, 0)], .245, .19, "torso", .12)
    for z in (-1, 1):
        c.cap((-.34, .18, z * .15), (-.14, .14, z * .17), .16, .11, "thigh"); c.cap((.30, .10, z * .10), (.50, .055, z * .08), .08, .055, "paw")
    if asleep: c.head((.52, .27, .06), .8, -.25, .15, shut=True)
    else: c.cap((.34, .34, 0), (.42, .48, 0), .15, .13, "neck"); c.head((.47, .60, 0), .8)
    c.chain(bezier([(-.60, .16, 0), (-.80, .06, .20), (-.45, .06, .50), (.0, .06, .40)]), .06, .048, "tail"); return c


def roll(f):
    c = Cat(); w = .10 if f else -.10
    c.chain([(-.40, .20, 0), (-.12, .20, .02), (.14, .20, .02), (.34, .20, 0)], .20, .175, "belly", .1)
    for z in (-1, 1):
        c.cap((.26, .28, z * .09), (.30 + w, .52, z * .12 + .05), .075, .058, "leg"); c.cap((.30 + w, .52, z * .12 + .05), (.42 + w, .50 - z * .04, z * .12 + .09), .055, .055, "paw")
        c.cap((-.34, .28, z * .11), (-.44 - w, .50, z * .17 + .03), .12, .07, "thigh"); c.cap((-.44 - w, .50, z * .17 + .03), (-.60 - w, .60 + z * .04, z * .17 + .06), .06, .052, "paw")
    c.head((.58, .24, .05), .95 if f else 1.2, .15, 2.5 if f else -2.4, shut=bool(f))
    c.chain(bezier([(-.58, .16, 0), (-.80, .10, .05), (-.95, .08, .25 if f else -.2), (-.78, .10, .48 if f else -.42)]), .06, .048, "tail"); return c


def spin(f):
    c = Cat(); a0 = f * np.pi / 2; P = lambda a, r, y: (np.cos(a0 + a) * r, y, np.sin(a0 + a) * r)
    c.chain([P(a, .34, .42) for a in np.linspace(0, 2.5, 6)], .18, .17, "torso", .1)
    for a in (.15, 2.3):
        for r in (.26, .43): c.legs([P(a, r, .36)], [P(a - .12 if (r > .3) == (a > 1) else a + .16, r, .05)], fwd=np.array(P(a + .2, r, 0)) - np.array(P(a, r, 0)))
    at = P(3.25, .37, .50); yaw = a0 + 3.25 + np.pi / 2 + .55
    c.cap(P(2.5, .34, .46), P(2.95, .35, .52), .15, .13, "neck"); c.head(at, yaw, -.15)
    c.chain([P(a, .36 + .10 * np.sin(-a * 1.3), .44 + .06 * np.sin(-a * 2)) for a in np.linspace(-.3, -1.9, 9)], .058, .046, "tail"); return c


def crouch():
    c = Cat()
    c.chain([(-.42, .42, 0), (-.16, .33, 0), (.10, .25, 0), (.34, .24, 0)], .20, .165, "torso", .1)
    for z in (-1, 1):
        c.cap((-.40, .38, z * .11), (-.30, .20, z * .14), .15, .09, "thigh"); c.legs([(-.32, .20, z * .13)], [(-.44, .05, z * .13)])
        c.legs([(.32, .20, z * .11)], [(.52, .05, z * .11)])
    c.cap((.34, .27, 0), (.48, .35, 0), .14, .13, "neck"); c.head((.56, .42, 0), .6, -.05)
    c.chain(bezier([(-.56, .48, 0), (-.80, .60, 0), (-1.0, .62, .10), (-.92, .88, .16)]), .058, .046, "tail"); return c


POSES = [lambda: sit(0), lambda: sit(1), lambda: sit(0, yell=True)] + [lambda f=f: walk(f) for f in range(4)] + [loaf, lambda: loaf(True), lambda: roll(0), lambda: roll(1), lambda: sit(1, paw=True)] + [lambda f=f: spin(f) for f in range(4)] + [crouch, lambda: sit(1, up=True)]
KINDS = ["torso", "belly", "neck", "head", "muzzle", "ear", "thigh", "leg", "paw", "tail"]


def field(c, p, detail=False):
    """Distance to the cat at each point; with detail also which part, and how far along it."""
    ds = np.full(len(p), 9.0); near = np.full(len(p), 9.0); kind = np.zeros(len(p), int); u = np.zeros(len(p))
    for a, b, ra, rb, kd, u0, u1, k in c.parts:
        ab = b - a; t = np.clip(((p - a) @ ab) / max(ab @ ab, 1e-9), 0, 1)
        d = np.linalg.norm(p - a - t[:, None] * ab, axis=1) - (ra + (rb - ra) * t)
        if kd == "ear": d *= .8
        h = np.clip(.5 + .5 * (ds - d) / k, 0, 1); ds = ds + (d - ds) * h - k * h * (1 - h)
        if detail:
            m = d < near; near[m] = d[m]; kind[m] = KINDS.index(kd); u[m] = (u0 + (u1 - u0) * t)[m]
    return (ds, kind, u) if detail else ds


def noise(p, f, s=0):
    q = p * f; return (np.sin(q[:, 0] * 1.7 + q[:, 1] * 2.3 + s) * np.sin(q[:, 1] * 1.9 - q[:, 2] * 2.7 + s * 2) + np.sin(q[:, 2] * 3.1 + q[:, 0] * 2.9 + s * 3) * .5) / 1.5


def colour(name, c, p, n, kind, u):
    C = {k: rgb(v) for k, v in CATS[name].items()}; K = lambda *ks: np.isin(kind, [KINDS.index(k) for k in ks])
    col = np.tile(C["fur"], (len(p), 1)); put = lambda m, x, a=1.0: col.__setitem__(slice(None), col + (x - col) * (np.asarray(m, float) * a)[:, None])
    low = np.clip(-n[:, 1], 0, 1)
    if name == "ash": put(low, C["dark"], .5); put(np.clip(n[:, 1], 0, 1) ** 2, C["light"], .45); put(K("muzzle"), C["light"], .25)
    if name == "alice": put(np.clip(n[:, 1], 0, 1) ** 2, C["light"], .7)
    if name == "margot":
        front = np.clip((n[:, 0] * .8 - n[:, 1] * .55 - .12) * 5, 0, 1)
        put(K("torso", "neck") * front, C["light"]); put(K("belly") * np.clip((n[:, 1] - .15) * 5, 0, 1), C["light"]); put(K("paw"), C["light"]); put(K("leg") * (u > .72), C["light"]); put(K("muzzle"), C["light"])
        d = np.linalg.norm(p - c.nose, axis=1); put(K("head") * np.clip((.17 - d) * 14, 0, 1), C["light"])
    if name == "magnus":
        put(K("torso", "belly") * low, C["light"], .8); put(K("thigh"), C["dark"], .10); put(K("ear", "tail"), C["dark"], .95); put(K("leg") * np.clip(u * 1.5 - .3, 0, 1), C["dark"], .9); put(K("paw"), C["dark"], .95)
        d = np.linalg.norm(p - c.nose, axis=1); put(K("head", "muzzle") * np.clip((.27 - d) * 7, 0, 1), C["dark"], .92)
    if name == "chip":
        s = np.sin(u * 30 + noise(p, 5) * 1.6)
        put(K("torso") * np.clip(s * 2.2 - .5, 0, 1) * np.clip(n[:, 1] + .75, 0, 1), C["dark"], .85); put(K("tail", "leg") * np.clip(np.sin(u * 19) * 3 - .8, 0, 1), C["dark"], .8); put(K("thigh") * np.clip(np.sin(p[:, 1] * 42 + p[:, 0] * 10) * 2 - .6, 0, 1), C["dark"], .7)
        put(K("torso", "thigh", "belly", "neck", "head") * np.clip(noise(p, 6.5, 2) * 5 - 1.7, 0, 1), C["light"], .9); put(K("belly") * .8, rgb("#cdbda6")); put(K("muzzle"), rgb("#ddd2c2"), .75); put(K("paw"), rgb("#cbbda9"), .6)
        rel = p - c.head_at; put(K("head") * (rel[:, 1] > .10) * np.clip(np.sin(rel[:, 2] * 55 - rel[:, 0] * 45) * 3 - .6, 0, 1), C["dark"], .8)
    put(K("ear") * np.clip(n[:, 0] * .6 + n[:, 2] * .8 - .55, 0, 1) * 1.6, rgb("#d99a94") if name != "alice" else rgb("#6a4a55"), .5)
    return np.clip(col, 0, 1)


def draw(name, c):
    N = CELL * SS; g = (np.arange(N) + .5) / N * SPAN; X, Y = np.meshgrid(g - SPAN / 2, SPAN - .32 - g)
    el = np.radians(24); back = np.array([0, np.sin(el), np.cos(el)]); up = np.array([0, np.cos(el), -np.sin(el)])
    turn = lambda v: rot(v, .22)
    o = (X[..., None] * np.array([1., 0, 0]) + Y[..., None] * up).reshape(-1, 3); p = o + back * 1.8; ray = -back
    p, r = turn(p), turn(ray); side = turn(np.array([1., 0, 0])); uv, bk = turn(up), turn(back)
    live = np.ones(len(p), bool); hit = np.zeros(len(p), bool); far = np.zeros(len(p))
    for _ in range(56):
        i = np.where(live)[0]
        if not len(i): break
        d = field(c, p[i]); p[i] += r * d[:, None] * .85; far[i] += d * .85; h = d < .004; hit[i[h]] = True; live[i[h]] = False; live[i[far[i] > 4.2]] = False
    i = np.where(hit)[0]; q = p[i]; _, kind, u = field(c, q, True); e = .012
    n = np.stack([field(c, q + e * a) - field(c, q - e * a) for a in np.eye(3)], 1); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
    col = colour(name, c, q, n, kind, u); L = turn(np.array([-.45, .78, .45])); L /= np.linalg.norm(L)
    lit = np.clip(n @ L, 0, 1); fac = np.clip(n @ bk, 0, 1); ao = np.clip(field(c, q + n * .12) / .12, 0, 1); rim = (1 - fac) ** 2.2 * np.clip(n @ uv + .35, 0, 1)
    shade = (.44 + .72 * lit) * (.6 + .4 * ao); shade *= .985 + .03 * (noise(q, 23) + noise(q, 61, 4))
    out = col * shade[:, None] * np.array([1.0, .99, 1.02]) + np.array([.62, .68, .80]) * (rim * (.30 if name in ("alice", "margot") else .16))[:, None]
    E = rgb(CATS[name]["eye"])
    for at, mid, shut in c.eyes:
        w = (at - mid) / np.linalg.norm(at - mid)
        d = q - at; du, dv = d @ side, d @ uv; ok = ((n @ w) > .1) & (np.linalg.norm(d, axis=1) < .13)
        if shut: m = ok & (abs(dv + .5 * (du * du) * 12 - .01) < .013) & (abs(du) < .055); out[m] = rgb("#1b1518"); continue
        rr = np.hypot(du / .062, dv / .066); m = ok & (rr < 1.18); out[m] = rgb("#15121a"); m = ok & (rr < .95); out[m] = E * (.85 + .3 * np.clip(-dv[m] * 8 + .3, 0, 1))[:, None]
        m = ok & (np.hypot(du / .024, dv / .055) < 1); out[m] = rgb("#100d14"); m = ok & (np.hypot(du + .02, dv - .025) < .015); out[m] = 1.0
    d = np.linalg.norm(q - c.nose, axis=1); out[d < .036] = rgb("#c98a86") if name in ("margot", "chip") else rgb("#3a2f38")
    if c.mouth is not None: d = q - c.mouth; m = np.hypot((d @ side) / .062, (d @ uv) / .066) < 1; out[m & (np.linalg.norm(d, axis=1) < .12)] = rgb("#a8485a")
    im = np.zeros((N * N, 4)); im[i, :3] = np.clip(out, 0, 1); im[i, 3] = 1; im = im.reshape(N, N, 4)
    im[..., :3] *= im[..., 3:]; im = im.reshape(CELL, SS, CELL, SS, 4).mean((1, 3)); a = im[..., 3:]; im[..., :3] = np.where(a > 0, im[..., :3] / np.maximum(a, 1e-6), 0)
    solid = np.pad(a[..., 0], 1); ring = np.minimum.reduce([solid[:-2, 1:-1], solid[2:, 1:-1], solid[1:-1, :-2], solid[1:-1, 2:]]); im[..., :3] *= (1 - .38 * np.clip(1 - ring, 0, 1))[..., None]
    return (im * 255 + .5).astype(np.uint8)


if __name__ == "__main__":
    for name in CATS:
        sheet = np.zeros((3 * CELL, 6 * CELL, 4), np.uint8)
        for j, f in enumerate(POSES): sheet[j // 6 * CELL:(j // 6 + 1) * CELL, j % 6 * CELL:(j % 6 + 1) * CELL] = draw(name, f())
        Image.fromarray(sheet).save(f"{sys.argv[1]}/{name}.png")
