"""Enfeites dos quatro mundos e as peças de jogo temáticas (blocos, chegada, vento).

São reunidos ao catálogo por models.py. Mesmas unidades: 1.0 = um tile, +Z para a câmera.
"""
import numpy as np

from sdf import *

WHITE, BLACK, SNOW = hexc('#f4f1ea'), hexc('#23242b'), hexc('#f3f7fb')
RED, ORANGE, YELLOW = hexc('#d8433b'), hexc('#f08a2c'), hexc('#ffd23c')
BLUE, TEAL, PINK, PURPLE = hexc('#2f8fe0'), hexc('#2bb5a6'), hexc('#ef5f9a'), hexc('#8a55c9')
GREEN, GREEN_D, GREEN_L = hexc('#3f9b45'), hexc('#2b7a43'), hexc('#7cc653')
WOOD, WOOD_D, WOOD_L = hexc('#9a663f'), hexc('#6b4228'), hexc('#c08a56')
STONE, STONE_D, STONE_L = hexc('#a8a69c'), hexc('#77776f'), hexc('#c9c6b8')
TERRA, SAND_D, BONE, GOLD = hexc('#c4633a'), hexc('#b9732f'), hexc('#efe6cf'), hexc('#f2b632')


def ball(x, y, z, r, c, k=0.0):
    return (lambda p: sphere(mv(p, x, y, z), r), c, k)


def egg(x, y, z, rx, ry, rz, c, k=0.0):
    return (lambda p: ellipsoid(mv(p, x, y, z), rx, ry, rz), c, k)


def stick(a, b, ra, c, k=0.0, rb=None):
    return (lambda p: capsule(p, a, b, ra, rb), c, k)


def slab(x, y, z, sx, sy, sz, c, r=.03, k=0.0, turn=0.0, axis='y'):
    return (lambda p: box(rot(mv(p, x, y, z), axis, turn), sx, sy, sz, r), c, k)


def one(parts, lo, hi, res, tris, lump=(.006, 7, 1), **kw):
    return {'Mesh': mesh(parts, lo, hi, res, lump, tris=tris, **kw)}


# ---------------------------------------------------------------- luzes e céu

def lights():
    """Varal de luzinhas: dois postes e uma corda com lâmpadas coloridas (3 tiles de largura)."""
    P = [stick((-1.35, 0, 0), (-1.35, 1.32, 0), .055, WOOD, 0, .045), stick((1.35, 0, 0), (1.35, 1.32, 0), .055, WOOD, 0, .045),
         egg(-1.35, .02, 0, .2, .09, .17, SNOW), egg(1.35, .02, 0, .2, .09, .17, SNOW), ball(-1.35, 1.36, 0, .075, SNOW), ball(1.35, 1.36, 0, .075, SNOW)]
    sag = lambda x: .92 + .36 * (x / 1.35) ** 2
    xs = np.linspace(-1.35, 1.35, 13)
    rope = [(x, sag(x), 0) for x in xs]
    P.append((lambda p: polyline(p, rope, .020), WOOD_D, 0))
    B = []
    for i, x in enumerate(np.linspace(-1.12, 1.12, 8)):
        B.append(egg(x, sag(x) - .10, .01, .062, .085, .062, [RED, YELLOW, hexc('#45b8ff'), hexc('#66d95c')][i % 4]))
    return {'Mesh': mesh(P, (-1.6, -.05, -.22), (1.6, 1.48, .22), .026, (.004, 7, 1), tris=2200),
            'Glow': mesh(B, (-1.3, .7, -.1), (1.3, 1.35, .12), .022, None, tris=900, ground=False)}


def moon():
    bite = lambda p: cylinder(rot(mv(p, .50, .22, 0), 'x', 90), .82, 2.0, .02)
    return one([(lambda p: smax(ellipsoid(p, 1.0, 1.0, .4), -bite(p), .08), hexc('#ffe9a8'), 0)],
               (-1.1, -1.1, -1.1), (1.1, 1.1, 1.1), .05, 1800, (.02, 3, 1), ground=False)


def star():
    def d(p):
        k = np.pi / 5
        a = np.abs((np.arctan2(p[0], p[1]) + k) % (2 * k) - k)
        # cinco pontas: a borda é a reta que liga cada ponta ao vão seguinte
        r = length(p[0], p[1])
        edge = (r * np.cos(a) - .80) * np.sin(1.10) + r * np.sin(a) * np.cos(1.10) * 1.9
        return smax(edge * .8, np.abs(p[2]) - .14, .06)
    return one([(d, hexc('#ffe28a'), 0)], (-.95, -.95, -.25), (.95, .95, .25), .03, 900, None, ground=False)


# ------------------------------------------------------------ Ancient Ruins

def _stone(p):
    t = np.clip(p[1] * .6 + .1 * np.sin(p[0] * 9 + p[1] * 7), 0, 1)[..., None]
    moss = np.clip((np.sin(p[0] * 7.3 + 1) * np.sin(p[1] * 6.1) * np.sin(p[2] * 8.2 + 2) - .28) * 5, 0, 1)[..., None]
    return (STONE_D * (1 - t) + STONE_L * t) * (1 - moss) + GREEN * .95 * moss


def _shaft(p, h):
    a = np.arctan2(p[2], p[0])
    return cylinder(mv(p, 0, h / 2, 0), .23, h / 2, .03) + .014 * np.cos(a * 9)


def column(h, fallen=False):
    def shaft(p):
        # topo quebrado na diagonal
        return smax(_shaft(p, h), p[1] + p[0] * .55 + .06 * np.sin(p[2] * 15) - h + .14, .02)
    P = [slab(0, .07, 0, .34, .08, .34, _stone, .04), (shaft, _stone, 0),
         (lambda p: torus(rot(mv(p, 0, .19, 0), 'x', 90), .235, .05), _stone, 0)]
    if fallen:
        P.append((lambda p: _shaft(rot(rot(mv(p, .42, .20, .30), 'z', 90), 'x', 24), .62), _stone, 0))
    return one(P, (-.45, -.05, -.45), (.75 if fallen else .45, h + .12, .75 if fallen else .45), .027, 2400, (.010, 7, 3))


def arch():
    P = []
    for s in (-1, 1):
        for i in range(4):
            w = .23 + .015 * np.sin(i * 2.4 + s)
            P.append(slab(s * .82 + .012 * np.sin(i * 4 + s), .20 + i * .37, 0, w, .175, .24, _stone, .05, turn=5 * np.sin(i * 3.1 + s)))
    for i, a in enumerate(np.linspace(12, 168, 7)):
        c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
        if i == 1:
            continue  # uma pedra caída
        P.append(slab(c * .82, 1.52 + s * .50, 0, .20, .165, .23, _stone, .05, turn=np.degrees(np.arctan2(s * .82, c * .62)), axis='z'))
    P.append(slab(1.28, .15, .30, .20, .16, .2, _stone, .05, turn=30))
    # cipós
    for x, y, n, z in ((-.62, 1.86, .85, .25), (-.28, 2.05, .55, .26), (.12, 2.08, .72, .26), (-.92, 1.55, .9, .26)):
        pts = [(x + .035 * np.sin(j * 1.9 + x * 5), y - n * j / 5, z) for j in range(6)]
        P.append((lambda p, q=pts: polyline(p, q, .026), GREEN_D, 0))
        for j in range(1, 6):
            q = pts[j]
            P.append(egg(q[0] + (.06 if j % 2 else -.06), q[1], z + .02, .07, .05, .03, GREEN_L if j % 2 else GREEN))
    return one(P, (-1.2, -.05, -.35), (1.6, 2.35, .6), .036, 4000, (.010, 6, 2))


def torch():
    P = [(lambda p: cone(p, .20, .13, .22), _stone, 0), stick((0, .1, 0), (0, .86, 0), .06, WOOD), (lambda p: cone(mv(p, 0, .80, 0), .08, .17, .20), STONE_D * .7, .02),
         (lambda p: torus(rot(mv(p, 0, .99, 0), 'x', 90), .15, .035), STONE_D * .6, 0)]

    def fire(p):
        t = np.clip(p[1] / .46, 0, 1)[..., None]
        return hexc('#ffe45c') * (1 - t) + hexc('#ff7a1f') * t
    F = [(lambda p: smin(ellipsoid(mv(p, 0, .13, 0), .13, .15, .13), capsule(p, (0, .15, 0), (.03, .42, 0), .085, .012), .05), fire, 0),
         (lambda p: capsule(p, (.06, .10, .04), (.11, .28, .03), .06, .012), fire, .03)]
    return {'Mesh': mesh(P, (-.28, -.05, -.28), (.28, 1.08, .28), .024, (.007, 8, 3), tris=1500),
            'Flame': mesh(F, (-.2, -.06, -.2), (.22, .5, .2), .021, (.005, 9, 1), tris=700, ground=False)}


def fern():
    P = [ball(0, .05, 0, .09, GREEN_D)]
    for i in range(9):
        a = i * 2 * np.pi / 9 + .2
        r, h = .40 + .06 * np.sin(i * 2.7), .30 + .09 * np.sin(i * 1.9)
        c, s = np.cos(a), np.sin(a)
        pts = [(0, .05, 0), (c * r * .35, h, s * r * .35), (c * r * .75, h * .95, s * r * .75), (c * r, h * .45, s * r)]
        P.append((lambda p, q=pts: polyline(p, q, .055, .022), GREEN if i % 2 else GREEN_L * .92, .012))
    return one(P, (-.55, -.05, -.55), (.55, .5, .55), .023, 1700, (.006, 14, 1), ao_dist=.2)


def butterfly():
    P = [stick((0, 0, -.10), (0, 0, .10), .028, BLACK, 0, .022), ball(0, .01, .12, .032, BLACK)]
    W = [egg(.13, 0, .055, .125, .016, .10, WHITE), egg(.10, 0, -.085, .09, .016, .075, WHITE, .02), ball(.16, .008, .06, .035, YELLOW)]
    return {'Mesh': mesh(P, (-.06, -.06, -.16), (.06, .08, .18), .013, None, tris=240, ground=False, ao_dist=.05),
            'Wing': mesh(W, (-.02, -.05, -.2), (.29, .06, .18), .013, None, tris=420, ground=False, ao_dist=.05)}


def puddle(edge, water, light):
    """Poça rasa: borda em rolinho e água de massa lisa."""
    def blob(p, s):
        a = np.arctan2(p[2], p[0])
        return length(p[0] / 1.3, p[2]) - s * (1 + .13 * np.sin(a * 3 + 1) + .07 * np.sin(a * 5))

    def wet(p):
        t = np.clip(np.sin(length(p[0] / 1.3 + .1, p[2] - .05) * 26) * 1.6 - .9, 0, 1)[..., None]
        return water * (1 - t * .5) + light * t * .5
    P = [(lambda p: smax(blob(p, .56) * .8, np.abs(p[1]) - .03, .02), wet, 0),
         (lambda p: length(blob(p, .57) * .8, p[1]) - .062, edge, 0)]
    return one(P, (-1.0, -.05, -.78), (1.0, .1, .78), .03, 1500, (.004, 8, 2), ao_dist=.1)


# ------------------------------------------------------------- Crystal Caves

def mushroom(cap, glow):
    P, G = [], []
    for x, z, h, r in ((0, 0, .52, .27), (.27, .12, .30, .17), (-.24, .14, .22, .13)):
        P.append(stick((x * .8, 0, z), (x, h, z), .085 * r / .2, WHITE * .93, 0, .05 * r / .2))
        G.append((lambda p, x=x, z=z, h=h, r=r: smax(ellipsoid(mv(p, x, h, z), r, r * .82, r), h - .02 - p[1], .045), cap, 0))
        for i in range(5):
            a = i * 2.4
            q = .62 * r if i else 0
            G.append(ball(x + np.cos(a) * q, h + r * (.80 if i == 0 else .60), z + np.sin(a) * q, r * .17, glow))
    return {'Mesh': mesh(P, (-.45, -.05, -.25), (.5, .6, .35), .024, (.004, 8, 1), tris=700),
            'Glow': mesh(G, (-.45, .1, -.35), (.5, .85, .35), .023, (.005, 7, 1), tris=1700, ground=False)}


def cart():
    iron = hexc('#59606e')

    def tub(p):
        q = mv(p, 0, .50, 0)
        w = 1 - .20 * np.clip(.27 - q[1], 0, .55)
        d = box((q[0] / w, q[1], q[2] / w), .46, .27, .33, .06) * .9
        return smax(d, -box(mv(q, 0, .2, 0), .38, .27, .25, .05), .03)
    P = [(tub, WOOD, 0), slab(0, .74, .32, .48, .045, .035, iron, .02), slab(0, .74, -.32, .48, .045, .035, iron, .02),
         slab(.45, .74, 0, .035, .045, .34, iron, .02), slab(-.45, .74, 0, .035, .045, .34, iron, .02), slab(0, .48, .315, .05, .26, .03, iron, .02)]
    for x in (-.27, .27):
        for z in (-.33, .33):
            P += [(lambda p, x=x, z=z: cylinder(rot(mv(p, x, .17, z), 'x', 90), .165, .05, .03), iron * .8, 0), ball(x, .17, z * 1.14, .05, GOLD)]
    # trilho
    for z in (-.33, .33):
        P.append(slab(0, .015, z, .92, .03, .035, iron * 1.2, .015))
    for x in (-.75, -.25, .25, .75):
        P.append(slab(x, -.005, 0, .075, .025, .46, WOOD_D, .015))

    G = []
    for i, (x, z, h, tx, tz) in enumerate(((-.2, 0, .55, 14, 8), (.05, -.08, .72, -6, -8), (.24, .06, .50, -20, 10), (0, .14, .46, 6, 24))):
        def f(p, x=x, z=z, h=h, tx=tx, tz=tz):
            q = rot(rot(mv(p, x, .55, z), 'z', -tx), 'x', tz)
            pl = [(np.cos(k * np.pi / 3), 0, np.sin(k * np.pi / 3), .10) for k in range(6)]
            pl += [(np.cos(k * 2.1 + .4), .75, np.sin(k * 2.1 + .4), h * .55) for k in range(3)] + [(0, -1, 0, .1)]
            return facets(q, pl, .015)
        G.append((f, [hexc('#6de3f5'), hexc('#f58be0'), hexc('#a99bff'), hexc('#8af0d0')][i], 0))
    return {'Mesh': mesh(P, (-1.0, -.05, -.52), (1.0, .85, .52), .031, (.006, 7, 1), tris=3000),
            'Glow': mesh(G, (-.45, .5, -.35), (.5, 1.2, .4), .026, None, tris=900, ground=False)}


def bat():
    c = hexc('#5b4377')
    P = [egg(0, 0, 0, .10, .115, .09, c), stick((-.05, .08, 0), (-.075, .18, 0), .034, c, 0, .012), stick((.05, .08, 0), (.075, .18, 0), .034, c, 0, .012),
         ball(-.035, .03, .083, .022, WHITE), ball(.035, .03, .083, .022, WHITE), ball(-.035, .03, .103, .010, BLACK), ball(.035, .03, .103, .010, BLACK)]

    def wing(p):
        d = ellipsoid(mv(p, .17, .01, 0), .20, .12, .018)
        for x in (.10, .22, .33):
            d = smax(d, -sphere(mv(p, x, -.13, 0), .072), .012)
        return d
    return {'Mesh': mesh(P, (-.16, -.16, -.14), (.16, .24, .16), .016, None, tris=600, ground=False, ao_dist=.08),
            'Wing': mesh([(wing, c * 1.25, 0)], (-.05, -.16, -.05), (.4, .16, .05), .014, None, tris=420, ground=False, ao_dist=.05)}


# ------------------------------------------------------------- Sandy Deserts

def barrel_cactus():
    P = []
    for x, z, r in ((0, 0, .27), (.29, .14, .17), (-.25, .18, .13)):
        P.append((lambda p, x=x, z=z, r=r: ellipsoid(mv(p, x, r * .85, z), r, r * 1.02, r) + .055 * r / .27 * .3 * np.cos(np.arctan2(p[2] - z, p[0] - x) * 10), GREEN * 1.02, .01))
        for i in range(5):
            a = i * 2 * np.pi / 5
            P.append(egg(x + np.cos(a) * r * .24, r * 1.88, z + np.sin(a) * r * .24, r * .24, r * .15, r * .24, PINK, 0))
        P.append(ball(x, r * 1.94, z, r * .15, YELLOW))
    return one(P, (-.45, -.05, -.32), (.52, .68, .4), .021, 2200, (.003, 7, 1), ao_dist=.2)


def tent():
    def stripes(p):
        a = np.arctan2(p[2], p[0]) * 6 / np.pi
        t = (np.floor(a) % 2)[..., None]
        return hexc('#d9483f') * t + WHITE * (1 - t)

    def cloth(p):
        a = np.arctan2(p[2], p[0])
        r = length(p[0], p[2])
        roof = (r - (.96 - (p[1] - .62) * 1.12) - .02 * np.cos(a * 12)) * .62
        roof = smax(roof, .60 - p[1], .04)
        wall = smax(r - .84 - .015 * np.cos(a * 12), p[1] - .66, .04)
        d = np.minimum(roof, wall)
        return smax(d, -capsule(p, (0, .10, .5), (0, .10, 1.4), .30, .30), .03)
    P = [(cloth, stripes, 0), slab(0, .22, .62, .3, .34, .03, hexc('#5c2a2a'), .02), stick((0, 1.35, 0), (0, 1.62, 0), .03, WOOD), ball(0, 1.64, 0, .065, GOLD),
         egg(0, .02, 1.02, .34, .035, .26, TEAL), egg(0, .035, 1.02, .22, .03, .16, YELLOW)]
    return one(P, (-1.1, -.05, -1.1), (1.1, 1.75, 1.32), .036, 5200, (.008, 5, 1), ao_dist=.35)


def bones():
    P = [stick((-.62, .13, -.08), (.12, .17, -.08), .042, BONE)]
    for i, x in enumerate((-.52, -.34, -.16, .02)):
        h = .36 + .08 * np.sin(1 + i)
        for s in (-1, 1):
            pts = [(x, .16, -.08), (x, h, -.08 + s * .14), (x + .02, h * .7, -.08 + s * .27), (x + .03, .02, -.08 + s * .24)]
            P.append((lambda p, q=pts: polyline(p, q, .034, .022), BONE, .015))
    # crânio de boi
    P += [egg(.42, .19, .02, .17, .15, .15, BONE), egg(.58, .12, .06, .13, .10, .10, BONE, .06),
          (lambda p: polyline(p, [(.38, .30, .12), (.36, .40, .27), (.44, .52, .32)], .042, .016), BONE, .02),
          (lambda p: polyline(p, [(.38, .30, -.08), (.36, .40, -.23), (.44, .52, -.28)], .042, .016), BONE, .02),
          ball(.46, .22, .155, .042, BLACK), ball(.50, .27, .11, .036, BLACK), ball(.70, .14, .09, .018, BLACK)]
    return one(P, (-.75, -.05, -.46), (.78, .6, .42), .021, 3400, (.004, 8, 1), ao_dist=.2)


def pots():
    def pot(x, z, s, c, band):
        def f(p):
            q = [v / s for v in mv(p, x, 0, z)]
            d = smin(ellipsoid(mv(q, 0, .26, 0), .24, .27, .24), cylinder(mv(q, 0, .53, 0), .12, .08, .03), .06)
            d = smin(d, torus(rot(mv(q, 0, .60, 0), 'x', 90), .125, .035), .02)
            return smax(d, -cylinder(mv(q, 0, .62, 0), .085, .14, .02), .015) * s

        def col(p):
            y = p[1] / s
            a = np.arctan2(p[2] - z, p[0] - x)
            t = ((np.abs(y - .30 - .035 * np.sign(np.sin(a * 7)) * np.abs(np.sin(a * 7)) ** .5) < .035) | (np.abs(y - .44) < .018) | (np.abs(y - .14) < .018))[..., None]
            return np.where(t, band, c)
        return (f, col, 0)
    return one([pot(-.12, -.05, 1.05, TERRA, WHITE), pot(.28, .10, .72, hexc('#d98a45'), TEAL),
                (lambda p: capsule(p, (-.30, .05, .27), (-.16, .06, .33), .05), TERRA, 0)],
               (-.45, -.05, -.38), (.52, .74, .42), .021, 2400, (.004, 7, 1), ao_dist=.25)


def camel():
    c, d = hexc('#d59a55'), hexc('#a86f38')
    P = [egg(0, .74, 0, .43, .25, .23, c), egg(-.17, .98, 0, .15, .19, .14, c, .08), egg(.15, .98, 0, .15, .19, .14, c, .08),
         (lambda p: polyline(p, [(.36, .76, 0), (.58, .82, 0), (.66, 1.16, 0)], .115, .085), c, .06),
         egg(.74, 1.24, 0, .15, .105, .10, c, .05), egg(.86, 1.20, 0, .085, .075, .082, hexc('#e8bb80'), .03),
         ball(.75, 1.29, .092, .020, BLACK), ball(.75, 1.29, -.092, .020, BLACK), ball(.66, 1.36, .07, .035, d, .01), ball(.66, 1.36, -.07, .035, d, .01),
         (lambda p: polyline(p, [(-.41, .80, 0), (-.52, .62, 0), (-.50, .46, 0)], .028), d, .02), ball(-.50, .43, 0, .048, WOOD_D)]
    for x in (-.27, .27):
        for z in (-.12, .12):
            P += [stick((x, .62, z), (x, .06, z), .078, c, .05, .055), egg(x + .02, .035, z, .08, .05, .07, d)]
    # manta
    P += [(lambda p: smax(ellipsoid(mv(p, 0, .76, 0), .45, .275, .26), np.abs(p[0]) - .20, .02), TEAL, 0),
          (lambda p: smax(ellipsoid(mv(p, 0, .76, 0), .46, .285, .27), np.abs(np.abs(p[0]) - .17) - .025, .01), YELLOW, 0)]
    return one(P, (-.65, -.05, -.36), (1.0, 1.48, .36), .027, 3400, (.006, 7, 1))


def palm():
    P = []
    pts = [(.14 * np.sin(t * 1.5), 1.45 * t, 0) for t in np.linspace(0, 1, 8)]
    for i in range(7):
        P.append(stick(pts[i], pts[i + 1], .105 - .006 * i, WOOD_L if i % 2 else WOOD, 0, .085 - .006 * i))
    tx, ty = pts[-1][0], pts[-1][1]
    for i in range(8):
        a = i * np.pi / 4 + .2
        c, s = np.cos(a), np.sin(a)
        r = .72 + .06 * np.sin(i * 2.3)
        q = [(tx, ty, 0), (tx + c * r * .4, ty + .20, s * r * .4), (tx + c * r * .8, ty + .08, s * r * .8), (tx + c * r, ty - .22, s * r)]
        P.append((lambda p, q=q: polyline(p, q, .085, .03), GREEN if i % 2 else GREEN_L * .88, .015))
    P += [ball(tx + .10, ty - .08, .09, .075, WOOD_D), ball(tx - .10, ty - .09, .07, .075, WOOD_D), ball(tx, ty - .1, -.11, .075, WOOD_D)]
    return one(P, (-.75, -.05, -.88), (1.05, 1.82, .88), .034, 2800, (.007, 9, 1))


# ------------------------------------------------------------ Peças de jogo

def _cube(p, k=.10):
    return box(mv(p, 0, .41, 0), .425, .425, .425, k)


def cube_ruin():
    """Bloco esculpido: espiral em relevo no topo e moldura nas faces."""
    def glyph(u, v):
        r = length(u, v)
        a = np.arctan2(v, u)
        t = (r - .035 * a / np.pi * 1.0) / .07
        return np.where(r < .27, np.abs(t - np.round(t)) * .07 - .012, .05)

    def f(p):
        d = _cube(p, .08)
        q = mv(p, 0, .41, 0)
        frame = np.minimum(np.abs(np.maximum(np.abs(q[0]), np.abs(q[2])) - .33), 1)
        d = np.maximum(d, -np.maximum(np.maximum(frame - .02, .385 - q[1]), -.05 + 0 * d))
        d = np.maximum(d, -np.maximum(glyph(q[0], q[2]), .385 - q[1]))
        for m, n in ((q[0], q[2]), (q[2], q[0])):
            d = np.maximum(d, -np.maximum(np.abs(np.maximum(np.abs(m), np.abs(q[1])) - .24) - .02, .39 - np.abs(n)))
        return d

    def c(p):
        q = mv(p, 0, .41, 0)
        deep = np.clip((np.maximum(np.maximum(np.abs(q[0]), np.abs(q[1])), np.abs(q[2])) - .385) / .03, 0, 1)[..., None]
        return hexc('#6d6350') * (1 - deep) + (STONE + (STONE_L * 1.06 - STONE) * np.clip(p[1] * 1.2, 0, 1)[..., None]) * deep
    return one([(f, c, 0)], (-.5, -.05, -.5), (.5, .92, .5), .0225, 4200, (.007, 6, 3))


def cube_geode():
    """Casca de pedra com o miolo de cristal à mostra."""
    hollow = lambda p: ellipsoid(mv(p, .02, .86, .06), .33, .30, .30)
    shell = lambda p: smax(_cube(p, .12), -hollow(p), .03)

    def col(p):
        inner = np.clip(1 - (np.abs(hollow(p)) - .02) / .03, 0, 1)[..., None] * (p[1] > .4)[..., None]
        base = hexc('#8a6a9c') + (hexc('#b89ac6') - hexc('#8a6a9c')) * np.clip(p[1] * 1.2, 0, 1)[..., None]
        return base * (1 - inner) + hexc('#f0d9ff') * inner
    G = []
    r = np.random.RandomState(4)
    for i in range(9):
        a, q = i * 2.4, .21 * np.sqrt(i / 8)
        x, z, h = .02 + np.cos(a) * q, .06 + np.sin(a) * q * .9, r.uniform(.30, .38) - q * .35
        tx, tz = -np.cos(a) * q * 90, np.sin(a) * q * 90

        def f(p, x=x, z=z, h=h, tx=tx, tz=tz, a=a):
            m = rot(rot(mv(p, x, .56, z), 'z', tx), 'x', tz)
            pl = [(np.cos(k * np.pi / 3), 0, np.sin(k * np.pi / 3), .062) for k in range(6)] + [(np.cos(k * 2.1 + a), .8, np.sin(k * 2.1 + a), h * .68) for k in range(3)] + [(0, -1, 0, .05)]
            return facets(m, pl, .008)
        G.append((f, [hexc('#5fe6ff'), hexc('#ff8ee8'), hexc('#b69cff')][i % 3], 0))
    return {'Mesh': mesh([(shell, col, 0)], (-.5, -.05, -.5), (.5, .92, .5), .028, (.012, 6, 5), tris=2000),
            'Glow': mesh(G, (-.35, .5, -.3), (.4, 1.05, .42), .0185, None, tris=1500, ground=False, ao_dist=.12)}


def cube_chest():
    """Baú do deserto: mesma pegada do bloco, com tampa levemente curva."""
    def wood(p):
        t = np.clip(np.abs(np.sin(p[1] * 21)) * 3, 0, 1)[..., None]
        return WOOD_D * (1 - t) + hexc('#a96a36') * t

    def lid(p):
        q = mv(p, 0, .60, 0)
        return smax(smax(length(q[1] * 1.55, q[2]) - .425, np.abs(q[0]) - .425, .05), .53 - p[1], .02)
    P = [slab(0, .28, 0, .415, .29, .40, wood, .05), (lid, wood, 0)]
    for x in (-.30, .30):
        P.append((lambda p, x=x: smax(np.minimum(lid(p), box(mv(p, 0, .28, 0), .415, .29, .40, .05)) - .028, np.abs(p[0] - x) - .055, .02), GOLD, 0))
    P += [(lambda p: smax(box(mv(p, 0, .54, 0), .44, .045, .425, .03), -box(mv(p, 0, .54, 0), .3, .2, .3, .02), .01), GOLD, 0),
          slab(0, .50, .42, .085, .10, .04, GOLD, .03), ball(0, .50, .462, .026, BLACK)]
    return one(P, (-.5, -.05, -.5), (.5, .95, .52), .024, 3000, (.005, 6, 5))


def pinwheel():
    """Cata-vento deitado no chão (o jogador passa por cima) e a seta que mostra a direção (+X)."""
    colors = [RED, YELLOW, TEAL, WHITE]
    P = []
    for i in range(4):
        def f(p, i=i):
            q = rot(p, 'y', i * 90)
            d = np.maximum(np.maximum(-q[2] - .005, q[0] + q[2] - .30), -q[0] * 1.0)
            return smax(d * .75, np.abs(q[1] - .035 - q[2] * .12) - .020, .015)
        P.append((f, colors[i], 0))
    P.append(egg(0, .06, 0, .055, .035, .055, GOLD))

    def arrow(p):
        a = capsule(p, (.02, .03, -.17), (.17, .03, 0), .042)
        return np.minimum(a, capsule(p, (.02, .03, .17), (.17, .03, 0), .042))
    return {'Mesh': mesh(P, (-.35, -.05, -.35), (.35, .12, .35), .0175, None, tris=1200, ao_dist=.08),
            'Arrow': mesh([(arrow, WHITE, 0)], (-.05, -.03, -.24), (.24, .1, .24), .018, None, tris=420, ao_dist=.08)}


PROPS = {
    'lights': lights, 'moon': moon, 'star': star,
    'column': lambda: column(1.35), 'column_broken': lambda: column(.72, True), 'arch': arch, 'torch': torch, 'fern': fern, 'butterfly': butterfly,
    'puddle': lambda: puddle(hexc('#6e5a3c'), hexc('#5aa9c9'), hexc('#cfeaf2')),
    'mushroom': lambda: mushroom(hexc('#28c7d9'), hexc('#d6fff6')), 'mushroom_pink': lambda: mushroom(hexc('#e65cc0'), hexc('#ffe3f7')),
    'cart': cart, 'bat': bat,
    'barrel_cactus': barrel_cactus, 'tent': tent, 'bones': bones, 'pots': pots, 'camel': camel, 'palm': palm,
    'oasis': lambda: puddle(hexc('#5fa044'), hexc('#2fb4c4'), hexc('#c2f4ee')),
    'cube_ruin': cube_ruin, 'cube_geode': cube_geode, 'cube_chest': cube_chest, 'pinwheel': pinwheel,
}
