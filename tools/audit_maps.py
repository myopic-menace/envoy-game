#!/usr/bin/env python3
"""Envoy map audit (1.3.1). Reads maps.json and reports, for every map in the game:

  GATE LEAK     a gate that can be walked around (opening it reaches nothing new)
  DEAD FLOOR    open, unobstructed floor that cannot be walked onto from any way in
                (the library strip behind the bookcases was one of these)
  SPAWN ON YOU  a person who appears or stands where the player can be standing
                when a scene or door brings them in (the engine now steps the player out,
                but these are still worth moving)
  BLOCKED       a door arrival point that is inside something

    python3 -I audit_maps.py /path/to/game [--map id]

Collision is the engine's: feet box 12 x 6 units, room floors, rectangles, solid tiles,
people and closed gates. Positions are checked on a quarter-tile grid.
"""
import argparse
import json
import os
from collections import deque

parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
parser.add_argument('game_dir', nargs='?', default='.', help='directory containing maps.json')
parser.add_argument('--map', dest='map_id', help='audit only this map ID')
parser.add_argument('--all', action='store_true', help='include thin strips as well as shortcuts')
args = parser.parse_args()
G = args.game_dir
only = args.map_id
T = 24.0
try:
    with open(os.path.join(G, 'maps.json'), encoding='utf-8') as map_file:
        maps = json.load(map_file)['maps']
except (OSError, ValueError, KeyError, TypeError) as exc:
    parser.error(f'cannot load maps.json: {exc}')
if not isinstance(maps, dict) or not maps:
    parser.error('maps.json must contain a non-empty maps object')
if only is not None and only not in maps:
    parser.error('unknown map ID supplied to --map')

Q = 4  # cells per tile

def npc_zone(e):
    x, y = float(e['x']) * T, float(e['y']) * T
    return (x - 8, y - 10, x + 8, y)

def ent_zone(e):
    if e['kind'] == 'npc':
        return npc_zone(e)
    x, y = float(e['x']) * T, float(e['y']) * T
    return (x, y, x + float(e.get('w', 1)) * T, y + float(e.get('h', 1)) * T)

def hit(a, b):
    return a[0] < b[2] and a[2] > b[0] and a[1] < b[3] and a[3] > b[1]

class Coll:
    def __init__(s, m, gates_closed=True, people=True):
        s.m, s.w, s.h = m, int(m['w']), int(m['h'])
        s.floor = m.get('floor')
        s.solid = m.get('solid', '')
        s.rects = [(r[0] * T, r[1] * T, r[2] * T, r[3] * T) for r in m.get('rects', [])]
        s.obst = []
        for e in m.get('ents', []):
            if e['kind'] == 'gate' and gates_closed:
                s.obst.append(ent_zone(e))
            # people without a condition are always there; conditional ones are left out of the
            # flood (they may or may not be present), and are checked separately
            if e['kind'] == 'npc' and people and not e.get('if'):
                s.obst.append(npc_zone(e))
    def solid_at(s, tx, ty):
        if tx < 0 or ty < 0 or tx >= s.w or ty >= s.h:
            return True
        return s.solid[ty * s.w + tx] == '1' if s.solid else False
    def static_blocked(s, px, py):
        box = (px - 6, py - 6, px + 6, py)
        cs = ((box[0], box[1]), (box[2], box[1]), (box[0], box[3]), (box[2], box[3]))
        if s.floor:
            for cx, cy in cs:
                if not any(f[0] * T <= cx <= f[2] * T and f[1] * T <= cy <= f[3] * T for f in s.floor):
                    return True
        else:
            for cx, cy in cs:
                if s.solid_at(int(cx // T), int((cy - 0.01) // T)):
                    return True
        return any(hit(box, r) for r in s.rects)
    def blocked(s, px, py):
        if s.static_blocked(px, py):
            return True
        box = (px - 6, py - 6, px + 6, py)
        return any(hit(box, o) for o in s.obst)

def entries(mid):
    """points the player arrives at: doors from other maps, plus this map's exits pushed inwards"""
    pts = []
    for oid, om in maps.items():
        for e in om.get('ents', []):
            if e['kind'] == 'door' and e.get('to') == mid:
                pts.append((float(e['tx']) * T, float(e['ty']) * T, '%s:%s' % (oid, e['id'])))
    return pts

def flood(c, starts):
    seen = set()
    q = deque()
    for (x, y, _) in starts:
        k = (round(x / T * Q), round(y / T * Q))
        if not c.blocked(k[0] * T / Q, k[1] * T / Q):
            seen.add(k); q.append(k)
    while q:
        x, y = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n in seen:
                continue
            if not (0 <= n[0] <= c.w * Q and 0 <= n[1] <= c.h * Q):
                continue
            if not c.blocked(n[0] * T / Q, n[1] * T / Q):
                seen.add(n); q.append(n)
    return seen

def clusters(cells):
    cells = set(cells); out = []
    while cells:
        a = cells.pop(); grp = [a]; q = deque([a])
        while q:
            x, y = q.popleft()
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (x + dx, y + dy)
                if n in cells:
                    cells.remove(n); grp.append(n); q.append(n)
        out.append(grp)
    return out

report = []
for mid, m in sorted(maps.items()):
    if only and mid != only:
        continue
    starts = entries(mid)
    if not starts:
        continue
    c = Coll(m)
    for (x, y, src) in starts:
        if c.blocked(x, y):
            report.append((mid, 'BLOCKED', 'arrival from %s at %.1f, %.1f is inside something' % (src, x / T, y / T)))
    reach = flood(c, starts)
    # gates
    for e in m.get('ents', []):
        if e['kind'] != 'gate':
            continue
        c_open = Coll(m, gates_closed=False)
        gz = ent_zone(e)
        more = [k for k in flood(c_open, starts) - reach
                if not hit((k[0] * T / Q - 6, k[1] * T / Q - 6, k[0] * T / Q + 6, k[1] * T / Q), (gz[0] - T, gz[1] - T, gz[2] + T, gz[3] + T))]
        if len(more) < Q * Q:
            report.append((mid, 'GATE LEAK', 'gate %s at %.1f, %.1f: everything behind it can be reached without opening it' % (e.get('id', '?'), float(e['x']), float(e['y']))))
    # dead floor: cells where the feet box fits but which no way in reaches, even with gates open
    reach_all = flood(Coll(m, gates_closed=False), starts) if any(e['kind'] == 'gate' for e in m.get('ents', [])) else reach
    dead = []
    for y in range(0, c.h * Q + 1):
        for x in range(0, c.w * Q + 1):
            if (x, y) in reach_all:
                continue
            if not c.blocked(x * T / Q, y * T / Q):
                dead.append((x, y))
    for grp in clusters(dead):
        if len(grp) < 3:
            continue
        xs = [p[0] for p in grp]; ys = [p[1] for p in grp]
        # outdoors, small pockets walled in by trees are normal; report only sizeable ones
        if not m.get('floor') and len(grp) < 24:
            continue
        report.append((mid, 'DEAD FLOOR', '%d cells, tiles x %.1f-%.1f, y %.1f-%.1f' % (len(grp), min(xs) / Q, max(xs) / Q, min(ys) / Q, max(ys) / Q)))
    # thin strips: open floor (inside the floor, outside every obstacle) that no standing position
    # can cover, i.e. a gap narrower than the player. Found by a morphological opening with the
    # feet box, so plain walls and edges leave nothing behind.
    R = 16
    W, H = c.w * R, c.h * R
    def open_cell(x, y):
        px, py = (x + 0.5) * T / R, (y + 0.5) * T / R
        if c.floor:
            if not any(f[0] * T <= px <= f[2] * T and f[1] * T <= py <= f[3] * T for f in c.floor):
                return False
        elif c.solid_at(int(px // T), int(py // T)):
            return False
        pt = (px - 0.01, py - 0.01, px + 0.01, py + 0.01)
        return not any(hit(pt, r) for r in c.rects) and not any(hit(pt, o) for o in c.obst)
    op = [[open_cell(x, y) for x in range(W)] for y in range(H)]
    bw, bh = R // 2, R // 4   # feet box: half a tile wide, a quarter tile tall
    cov = [[False] * W for _ in range(H)]
    # row-wise run lengths make the box test cheap
    run = [[0] * (W + 1) for _ in range(H)]
    for y in range(H):
        for x in range(W - 1, -1, -1):
            run[y][x] = run[y][x + 1] + 1 if op[y][x] else 0
    for y in range(H - bh + 1):
        for x in range(W - bw + 1):
            if all(run[y + k][x] >= bw for k in range(bh)):
                for k in range(bh):
                    for j in range(bw):
                        cov[y + k][x + j] = True
    resid = [(x, y) for y in range(H) for x in range(W) if op[y][x] and not cov[y][x]]
    for grp in clusters(resid):
        xs = [p[0] for p in grp]; ys = [p[1] for p in grp]
        span = max(max(xs) - min(xs), max(ys) - min(ys)) / R
        if len(grp) < 0.15 * R * R or span < 1.0:
            continue
        # does widening it open a shortcut? compare walking round with walking along it
        horiz = (max(xs) - min(xs)) >= (max(ys) - min(ys))
        ends = []
        for pick in (min, max):
            e0 = pick(grp, key=(lambda p: p[0]) if horiz else (lambda p: p[1]))
            ex, ey = e0[0] / R, e0[1] / R
            best = None
            for (qx, qy) in reach:
                dd = abs(qx / Q - ex) + abs(qy / Q - ey)
                if dd < 0.9 and (best is None or dd < best[0]):
                    best = (dd, (qx, qy))
            ends.append(best)
        detour = None
        if ends[0] and ends[1]:
            a, b = ends[0][1], ends[1][1]
            dist = {a: 0}; dq = deque([a])
            while dq and b not in dist:
                cx_, cy_ = dq.popleft()
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    n = (cx_ + dx, cy_ + dy)
                    if n in reach and n not in dist:
                        dist[n] = dist[(cx_, cy_)] + 1; dq.append(n)
            detour = dist.get(b, 10 ** 6) / Q
        kind = 'SHORTCUT' if detour is not None and detour > span * 1.8 + 2.0 else 'THIN STRIP'
        if kind == 'THIN STRIP' and not args.all:
            continue
        report.append((mid, kind, 'open floor narrower than the player, %.1f tiles long%s, tiles x %.1f-%.1f, y %.1f-%.1f' % (span, (', walking round it takes %.0f tiles' % detour) if detour is not None and detour < 10 ** 5 else ', no way round', min(xs) / R, (max(xs) + 1) / R, min(ys) / R, (max(ys) + 1) / R)))
    # people who can appear on the player
    autos = [e for e in m.get('ents', []) if e.get('auto')]
    for e in m.get('ents', []):
        if e['kind'] != 'npc' or not e.get('if'):
            continue
        z = npc_zone(e)
        near = [(x, y) for (x, y) in reach if hit((x * T / Q - 6, y * T / Q - 6, x * T / Q + 6, y * T / Q), z)]
        why = []
        for a in autos:
            az = ent_zone(a)
            trig = [(x, y) for (x, y) in near if hit((x * T / Q - 6, y * T / Q - 7, x * T / Q + 6, y * T / Q + 1), az)]
            if trig:
                why.append('where scene %s starts' % a.get('node', a.get('id')))
        for (x, y, src) in starts:
            if hit((x - 6, y - 6, x + 6, y), z):
                why.append('on the arrival point from ' + src)
        if why:
            report.append((mid, 'SPAWN ON YOU', '%s (if %s) at %.1f, %.1f: %s' % (e['id'], e['if'], float(e['x']), float(e['y']), '; '.join(why))))

# scripted moves: every !warp:map,x,y,face in the story files must land somewhere free
import glob, re
for f in sorted(glob.glob(os.path.join(G, 'story*.gd'))):
    for mm in re.finditer(r'!warp:(\w+),([\d.]+),([\d.]+),(\w)', open(f).read()):
        wid, wx, wy = mm.group(1), float(mm.group(2)), float(mm.group(3))
        if only and wid != only:
            continue
        if wid not in maps:
            report.append((wid, 'BLOCKED', 'scripted move in %s goes to a map that does not exist' % os.path.basename(f)))
        elif Coll(maps[wid]).blocked(wx * T, wy * T):
            report.append((wid, 'BLOCKED', 'scripted move in %s lands inside something at %.1f, %.1f' % (os.path.basename(f), wx, wy)))

kinds = {}
for r in report:
    kinds[r[1]] = kinds.get(r[1], 0) + 1
    print('%-14s %-12s %s' % (r[0], r[1], r[2]))
print('maps checked: %d; findings: %s' % (len([1 for k in maps if not only or k == only]), kinds or 'none'))
