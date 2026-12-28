"""Modela todas as peças 3D de massinha do jogo e grava em "game/models/*.glb".

Uso: python3 tools/clay/models.py [nome ...]
Unidade: 1.0 = um tile da fase. Y para cima, +Z apontando para a câmera.
"""
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import fast_simplification
import numpy as np
from scipy.spatial import cKDTree

from beach import BEACH
from circus import CIRCUS
from museum import MUSEUM
from friends import FRIENDS
from julia import JULIA
from places import PLACES
from props import PROPS
from sdf import *
from room import ROOM

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'models')

GREY, GREY_L, WHITE, BLACK = hexc('#8b8f98'), hexc('#b9bdc4'), hexc('#f4f1ea'), hexc('#23242b')
BLUE, YELLOW, PINK = hexc('#19b9ea'), hexc('#ffd23c'), hexc('#ef4f8f')
GREEN, GREEN_D, GREEN_L, BROWN = hexc('#3f9b45'), hexc('#2b7a43'), hexc('#7cc653'), hexc('#8a5a3a')
SNOW, STONE, STONE_D = hexc('#f3f7fb'), hexc('#a3a3a0'), hexc('#7b7c7f')


def rock(seed, base, light, lean=1.0, tris=900):
    r = np.random.RandomState(seed)

    def chunk(x, z, h, w, s):
        rr = np.random.RandomState(s)
        a0 = rr.rand() * 6
        pl = [(0, -1, 0, .1)]
        for i in range(6):
            a = a0 + i * np.pi / 3 + rr.uniform(-.25, .25)
            pl.append((np.cos(a), rr.uniform(.22, .45), np.sin(a), w * rr.uniform(.85, 1.1)))
        for i in range(3):
            a = rr.rand() * 6.28
            pl.append((np.cos(a) * .7, 1, np.sin(a) * .7, h * rr.uniform(.74, .84)))
        return lambda p: facets(mv(p, x, 0, z), pl, .035)

    def color(p):
        t = np.clip(p[1] * 1.3 - .12, 0, 1)[..., None]
        return base * (1 - t) + light * t
    parts = [(chunk(0, -.03, .98, .36, seed), color, 0), (chunk(.19, .13, .60, .25, seed + 1), color, .03),
             (chunk(-.21, .12, .52, .23, seed + 2), color, .03)]
    return {'Mesh': mesh(parts, (-.56, -.05, -.56), (.56, 1.15, .56), .028, (.012, 7, seed), tris=tris)}


def pebble():
    c = lambda p: STONE_D + (STONE - STONE_D) * np.clip(p[1] * 5, 0, 1)[..., None]
    return {'Mesh': mesh([(lambda p: ellipsoid(mv(p, 0, .08, 0), .27, .15, .18), c, 0),
                          (lambda p: ellipsoid(mv(p, .2, .05, .13), .12, .09, .1), c, 0)],
                         (-.4, -.05, -.4), (.4, .3, .4), .024, (.01, 8, 3), tris=500)}


def pebble_snow():
    m = pebble()['Mesh']
    snow = [(lambda p: ellipsoid(mv(p, 0, .08, 0), .27, .15, .18), STONE_D, 0),
            (lambda p: smax(ellipsoid(mv(p, 0, .095, 0), .28, .165, .19), -(p[1] - .12 - .02 * np.sin(p[0] * 22)), .03), SNOW, 0)]
    return {'Mesh': mesh(snow, (-.4, -.05, -.4), (.4, .35, .4), .022, (.008, 8, 3), tris=600)}


def tree(snow, h=1.75, seed=0):
    parts = [(lambda p: cone(p, .1, .08, .4), BROWN, 0)]
    n = 4
    for i in range(n):
        t = i / (n - 1)
        y0, r0, hh = .24 + t * h * .56, .46 * (1 - t) + .19 * t, h * .40 * (1 - .25 * t)

        def lay(p, y0=y0, r0=r0, hh=hh, i=i):
            q = mv(p, 0, y0, 0)
            a = np.arctan2(q[2], q[0])
            wav = 1 + .10 * np.cos(a * 7 + i * 1.7 + seed)
            rr = length(q[0], q[2]) / wav
            t2 = np.clip(q[1] / hh, -.3, 1)
            prof = r0 * (1 - t2) ** .85 + .012
            return smax(smax((rr - prof) * .68, q[1] - hh, .04), -(q[1] + .02), .05)
        c = GREEN_D * (.85 + .35 * t)
        parts.append((lay, c, 0))
        if snow:
            def cap(p, y0=y0, r0=r0, hh=hh, f=lay):
                q = mv(p, 0, y0, 0)
                a = np.arctan2(q[2], q[0])
                cut = hh * (.30 + .10 * np.sin(a * 5 + y0 * 9))
                return smax(f(p) - .028, cut - q[1], .04)
            parts.append((cap, SNOW, 0))
    return {'Mesh': mesh(parts, (-.62, -.05, -.62), (.62, h + .28, .62), .026, (.007, 7, seed), tris=2600)}


def moai():
    c = lambda p: STONE_D * .9 + (STONE - STONE_D * .9) * np.clip(p[1] * .55, 0, 1)[..., None]
    P = [(lambda p: box(mv(p, 0, .75, 0), .34 - .05 * np.clip(p[1] / 1.6, 0, 1), .82, .27, .11), c, 0),
         (lambda p: box(mv(p, 0, 1.28, .22), .33, .085, .13, .06), c, .06),
         (lambda p: capsule(p, (0, 1.24, .30), (0, .86, .40), .055, .10), c, .05),
         (lambda p: box(mv(p, 0, .60, .29), .20, .055, .07, .045), c, .03),
         (lambda p: box(mv(p, 0, .47, .29), .19, .05, .06, .045), c, .03),
         (lambda p: box(mv(p, 0, .28, .22), .24, .1, .1, .07), c, .06),
         (lambda p: box(mv(p, -.36, .98, 0), .05, .3, .09, .045), c, .03),
         (lambda p: box(mv(p, .36, .98, 0), .05, .3, .09, .045), c, .03)]

    def eyes(p):
        return np.minimum(ellipsoid(mv(p, -.16, 1.12, .29), .1, .075, .07), ellipsoid(mv(p, .16, 1.12, .29), .1, .075, .07))
    base = list(P)
    allp = [(lambda p: smax(evaluate(base, p, None)[0], -eyes(p), .03), c, 0)]
    return {'Mesh': mesh(allp, (-.5, -.05, -.42), (.5, 1.7, .6), .026, (.010, 6, 4), tris=3000)}


def flower(petal, center):
    P = [(lambda p: polyline(p, [(0, 0, 0), (.02, .25, 0), (0, .48, 0)], .036), GREEN, 0),
         (lambda p: ellipsoid(rot(mv(p, .11, .13, .02), 'z', 28), .13, .03, .06), GREEN_L * .9, .02)]
    for i in range(5):
        a = i * 2 * np.pi / 5 + .3
        P.append((lambda p, a=a: ellipsoid(rot(rot(mv(p, 0, .54, .03), 'x', 52), 'z', np.degrees(a)) if False else _petal(p, a), .125, .10, .042), petal, 0))
    P.append((lambda p: ellipsoid(_petal0(p), .085, .085, .06), center, 0))
    return {'Mesh': mesh(P, (-.36, -.05, -.32), (.36, .9, .36), .019, (.005, 9, 5), tris=1500)}


def _petal0(p):
    q = rot(mv(p, 0, .53, .03), 'x', -38)
    return mv(q, 0, 0, .035)


def _petal(p, a):
    q = rot(mv(p, 0, .53, .03), 'x', -38)
    q = rot(q, 'z', np.degrees(a))
    return mv(q, .15, 0, 0)


def grass(c0, c1, seed=0):
    r = np.random.RandomState(seed)
    P = [(lambda p: ellipsoid(p, .26, .06, .16), c0, 0)]
    for i in range(9):
        t = (i - 4) / 4
        x, z = t * .17, r.uniform(-.07, .07)
        h, lean = .62 - .24 * abs(t) + r.uniform(-.06, .06), t * .24 + r.uniform(-.04, .04)
        pts = [(x, 0, z), (x + lean * .3, h * .5, z), (x + lean, h, z + .02)]
        col = c0 if i % 2 else c1
        P.append((lambda p, q=pts: polyline(p, q, .043, .016), col, .012))
    return {'Mesh': mesh(P, (-.5, -.05, -.25), (.5, .75, .25), .019, None, tris=1300)}


def crystal(dark, light, n=5, seed=0, spread=.2, h=.95, tris=1100):
    r = np.random.RandomState(seed)
    P = [(lambda p: ellipsoid(p, .36, .1, .3), dark * .75, 0)]
    for i in range(n):
        a = i * 2 * np.pi / max(n - 1, 1) + .5
        rad = 0 if i == 0 else spread
        hh, w = (h, .165) if i == 0 else (h * r.uniform(.42, .68), .115)
        tx, tz = (3, -3) if i == 0 else (np.degrees(np.cos(a)) * .42, np.degrees(np.sin(a)) * .42)

        def f(p, a=a, rad=rad, hh=hh, w=w, tx=tx, tz=tz):
            q = mv(p, np.cos(a) * rad, 0, np.sin(a) * rad)
            q = rot(rot(q, 'z', -tx), 'x', tz)
            pl = [(np.cos(k * np.pi / 3), .0, np.sin(k * np.pi / 3), w) for k in range(6)]
            pl += [(np.cos(k * 2 * np.pi / 3 + .4), .75, np.sin(k * 2 * np.pi / 3 + .4), hh * .6) for k in range(3)] + [(0, -1, 0, .1)]
            return facets(q, pl, .018)

        def c(p, hh=hh):
            t = np.clip(p[1] / hh, 0, 1)[..., None]
            return dark * (1 - t) + light * t
        P.append((f, c, 0))
    return {'Mesh': mesh(P, (-.6, -.05, -.6), (.6, h + .2, .6), .025, (.004, 7, seed), tris=tris)}


def pad(c0, c1):
    """Marca de início/fim: um disco quadrado com borda em rolinho."""
    def sq(p, s):
        q = np.abs(p[0]) - s + .16, np.abs(p[2]) - s + .16
        return length(np.maximum(q[0], 0), np.maximum(q[1], 0)) + np.minimum(np.maximum(*q), 0) - .16
    P = [(lambda p: smax(sq(p, .37), np.abs(p[1]) - .035, .03), c0, 0),
         (lambda p: length(sq(p, .40), p[1] - .02) - .055, c1, 0)]
    return {'Mesh': mesh(P, (-.5, -.05, -.5), (.5, .12, .5), .024, (.005, 9, 6), tris=1300)}


def patch(kind, c0, c1):
    def sq(p):
        q = np.abs(p[0]) - .29, np.abs(p[2]) - .29
        a = np.arctan2(p[2], p[0])
        return length(np.maximum(q[0], 0), np.maximum(q[1], 0)) + np.minimum(np.maximum(*q), 0) - .17 - .02 * np.sin(a * 11)
    P = [(lambda p: smax(sq(p), np.abs(p[1]) - .055, .06), c0, 0)]
    r = np.random.RandomState(4)
    if kind == 'grass':
        for x in np.linspace(-.34, .34, 5):
            for z in np.linspace(-.34, .34, 5):
                x1, z1 = x + r.uniform(-.05, .05), z + r.uniform(-.05, .05)
                lx, lz, h = r.uniform(-.07, .07), r.uniform(-.03, .07), r.uniform(.13, .2)
                col = c0 * .85 + (c1 - c0 * .85) * r.rand()
                P.append((lambda p, a=(x1, .03, z1), b=(x1 + lx, h, z1 + lz): capsule(p, a, b, .046, .016), col, .02))
    else:
        for i in range(12):
            x, z, s = r.uniform(-.32, .32), r.uniform(-.32, .32), r.uniform(.05, .11)
            P.append((lambda p, x=x, z=z, s=s: ellipsoid(mv(p, x, .045, z), s, s * .5, s), c1, .03))
    return {'Mesh': mesh(P, (-.55, -.05, -.55), (.55, .27, .55), .024, None, tris=2200 if kind == 'grass' else 1200, ao_dist=.12)}


def hole():
    """Borda do buraco (o fundo é desenhado pelo shader)."""
    def f(p):
        return length(length(p[0], p[2]) - .40, (p[1] - .0) * 1.1) - .075
    white = np.ones(3, np.float32)
    return {'Mesh': mesh([(f, white, 0)], (-.55, -.05, -.55), (.55, .14, .55), .026, (.010, 8, 2), tris=900)}


def cactus():
    def col(p):
        return GREEN_D * 1.05 + (GREEN - GREEN_D) * np.clip(p[1], 0, 1)[..., None]

    def ribs(f):
        return lambda p: f(p) + .012 * np.cos(np.arctan2(p[2], p[0]) * 9)
    P = [(ribs(lambda p: capsule(p, (0, .1, 0), (0, 1.15, 0), .19, .17)), col, 0),
         (lambda p: polyline(p, [(.1, .5, 0), (.36, .52, 0), (.40, .85, 0)], .095), col, .04),
         (lambda p: polyline(p, [(-.1, .7, 0), (-.34, .74, 0), (-.37, 1.02, 0)], .085), col, .04),
         (lambda p: sphere(mv(p, 0, 1.34, .03), .07), PINK, .01)]
    return {'Mesh': mesh(P, (-.6, -.05, -.35), (.65, 1.5, .35), .026, (.004, 8, 1), tris=2200)}


def cloud():
    r = [(0, .3, 0, .42), (.5, .22, .02, .30), (-.52, .2, 0, .30), (.24, .5, -.02, .30), (-.22, .46, .02, .28), (.86, .12, 0, .17), (-.86, .1, 0, .16)]
    P = [(lambda p, q=q: ellipsoid(mv(p, *q[:3]), q[3] * 1.05, q[3] * .9, q[3] * .75), WHITE, .05) for q in r]
    return {'Mesh': mesh(P, (-1.2, -.3, -.5), (1.2, 1, .5), .04, (.012, 5, 2), tris=2400, ground=False, ao_dist=.4)}


def pyramid():
    def col(p):
        t = (np.floor(p[1] / .22) % 2)[..., None]
        return hexc('#e2a458') * (1 - t * .13)

    def f(p):
        y = np.floor(np.clip(p[1], 0, 1.7) / .22) * .22
        half = 1.05 - y * .60
        return smax(np.maximum(np.abs(p[0]), np.abs(p[2])) - half, p[1] - 1.72, .03) * .8
    return {'Mesh': mesh([(f, col, 0)], (-1.2, -.05, -1.2), (1.2, 1.85, 1.2), .045, (.014, 5, 2), tris=3000)}


def terrain():
    """Peças de terreno (dual grid): cada tile cobre o encontro de 4 células da fase.

    Cor: R = topo do platô, G = parede do penhasco, B = 1 (livre), A = oclusão.
    """
    H, N = .62, 11
    R = .30

    def quarter(x, z):  # platô só no canto (-x, -z), com o canto arredondado
        qx, qz = x + R, z + R
        return length(np.maximum(qx, 0), np.maximum(qz, 0)) + np.minimum(np.maximum(qx, qz), 0) - R
    shapes = {
        'Corner': lambda x, z: quarter(x, z),
        'Edge': lambda x, z: z,
        'Inner': lambda x, z: -quarter(-x, -z),
        'Diagonal': lambda x, z: np.minimum(quarter(x, z), quarter(-x, -z)),
    }
    out = {}
    for name, sd in shapes.items():
        def dist(p, sd=sd):
            s = sd(p[0], p[2])
            # leve barriga na parede e borda superior bem redonda
            wall = s - .07 * np.sin(np.clip(p[1] / H, 0, 1) * np.pi) + .02
            return smin(smax(wall, p[1] - H, .17), p[1], .10)
        ax = np.linspace(-.5, .5, N, dtype=np.float32)
        st = ax[1] - ax[0]
        ay = np.arange(-st * 1.5, H + st * 3, st, dtype=np.float32)
        g = np.meshgrid(ax, ay, ax, indexing='ij')
        v, f, _, _ = marching_cubes(dist(g), 0.0, spacing=(st,) * 3)
        v = (v + np.array([ax[0], ay[0], ax[0]])).astype(np.float32)
        tup = lambda q: tuple(q[:, i] for i in range(3))
        n = np.zeros_like(v)
        for i in range(3):
            o = np.zeros(3, np.float32)
            o[i] = .02
            n[:, i] = dist(tup(v + o)) - dist(tup(v - o))
        n /= np.linalg.norm(n, axis=1, keepdims=True)
        fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        if (fn * n[f[:, 0]]).sum() < 0:
            f = f[:, ::-1]
        occ, tot, w = 0, 0, 1.
        for i in range(1, 7):
            s = .5 * i / 6
            occ = occ + w * np.clip((s - dist(tup(v + n * s))) / s, 0, 1)
            tot += w
            w *= .8
        ao = np.clip(1 - 1.5 * occ / tot, .25, 1)
        s = sd(v[:, 0], v[:, 2])
        top = np.clip((v[:, 1] - H * .80) / (H * .12), 0, 1)
        cliff = np.clip(1 - np.abs(s) / .36, 0, 1) ** .6
        c = np.stack([top, cliff, np.ones_like(top), ao], 1)
        out[name] = (v, n, c, f)
    return out


ICE, ICE_L = hexc('#6fb9ea'), hexc('#f2f9ff')
MODELS = {
    'terrain': terrain,
    'rock_ice': lambda: rock(11, ICE, ICE_L),
    'rock_stone': lambda: rock(21, STONE_D, hexc('#c4c3bd')),
    'rock_sand': lambda: rock(31, hexc('#a85f2f'), hexc('#e09a55')),
    'rock_crystal': lambda: crystal(hexc('#2c9cc4'), hexc('#a9ecf7'), 5, 7, .19, .98),
    'crystal_blue': lambda: crystal(hexc('#3b3fc0'), hexc('#a7a9ff'), 6, 3, .21, .92),
    'crystal_pink': lambda: crystal(hexc('#9b3fae'), hexc('#f5b4f3'), 6, 9, .22, 1.25),
    'pebble': pebble, 'pebble_snow': pebble_snow,
    'tree': lambda: tree(False, 1.75, 0), 'tree_snow': lambda: tree(True, 1.75, 2),
    'moai': moai, 'cactus': cactus, 'cloud': cloud, 'pyramid': pyramid,
    'flower': lambda: flower(PINK, YELLOW), 'flower_winter': lambda: flower(YELLOW, WHITE),
    'grass': lambda: grass(GREEN_D, GREEN_L * .9), 'grass_frozen': lambda: grass(hexc('#9cc9b4'), hexc('#eef4fb')),
    'pad_start': lambda: pad(hexc('#b8343a'), hexc('#ef6a62')), 'pad_end': lambda: pad(hexc('#2f9e4d'), hexc('#8be36b')),
    'patch_snow': lambda: patch('lump', hexc('#e4eef7'), hexc('#ffffff')),
    'patch_grass': lambda: patch('grass', hexc('#3e9a3c'), hexc('#8fd455')),
    'patch_crystal': lambda: patch('lump', hexc('#c39ccb'), hexc('#e3c8e8')),
    'hole': hole,
    # Segunda forma de cada pedra, para as fases não repetirem sempre a mesma
    'rock_ice_2': lambda: rock(14, ICE, ICE_L),
    'rock_stone_2': lambda: rock(25, STONE_D, hexc('#c4c3bd')),
    'rock_sand_2': lambda: rock(37, hexc('#a85f2f'), hexc('#e09a55')),
    'rock_crystal_2': lambda: crystal(hexc('#2c9cc4'), hexc('#a9ecf7'), 6, 12, .20, .90),
    **PROPS,
    **ROOM,
    **JULIA,
    **FRIENDS,
    **PLACES,
    **BEACH,
    **CIRCUS, **MUSEUM,
}


# Peças chatas ou com desenho fino, que perderiam a pintura na malha leve
KEEP = ('head', 'back', 'lasso', 'rope', 'scrap', 'basketball', 'moon_lamp', 'terrain', 'puddle', 'oasis', 'pinwheel', 'flag', 'pad', 'patch', 'hole', 'cube', 'tent', 'julia', 'hat', 'outfit', 'clue', 'footprint', 'hand', 'sleep', 'thought', 'cross', 'rug', 'nightstand', 'toy_blocks', 'cat', 'owl', 'phone')

# O bandido aparece nas fases junto com a Júlia: ganha a versão leve, para o celular não carregar dois personagens pesados
SMALL = ('head_bandit', 'outfit_bandit', 'back_sack')


def with_low(nodes):
    """Junta a cada parte pesada uma versão "Low", usada nas fases, onde tudo aparece pequeno."""
    result = dict(nodes)
    for part, (v, n, c, f) in nodes.items():
        if len(f) < 1000:
            continue
        lv, lf = fast_simplification.simplify(v, f.astype(np.int32), target_count=max(700, int(len(f) * .42)))
        near = cKDTree(v).query(lv)[1]
        result[part + 'Low'] = (lv.astype(np.float32), n[near], c[near], lf.astype(np.int32))
    return result


def build(name):
    nodes = MODELS[name]()
    return name, write_glb(os.path.join(OUT, name + '.glb'), nodes if name.startswith(KEEP) and name not in SMALL else with_low(nodes))


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor() as ex:
        for name, tris in ex.map(build, sys.argv[1:] or list(MODELS)):
            print(f'{name}: {tris} triângulos')
