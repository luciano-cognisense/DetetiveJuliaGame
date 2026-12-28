"""O quarto da Júlia: móveis, brinquedos (os obstáculos são os blocos de montar), pistas e objetos das cenas.

São reunidos ao catálogo por models.py. Mesmas unidades: 1.0 = um tile, +Z para a câmera.
"""
import numpy as np

from props import ball, egg, one, slab, stick
from sdf import *

WOOD, WOOD_D, WOOD_L = hexc('#a8683a'), hexc('#77431f'), hexc('#c98a52')
WHITE, CREAM, BLACK = hexc('#f6f1e6'), hexc('#f0dfbd'), hexc('#23242b')
RED, ORANGE, YELLOW, GOLD = hexc('#e0483f'), hexc('#f28a2e'), hexc('#ffd23c'), hexc('#f5b733')
BLUE, BLUE_D, NAVY, TEAL = hexc('#3d7fd9'), hexc('#2a5cae'), hexc('#26376b'), hexc('#2bb5a6')
GREEN, PINK, PURPLE, LILAC = hexc('#4bb05a'), hexc('#ef7fae'), hexc('#7a55b8'), hexc('#d9ccff')
FUR, FUR_L = hexc('#9a6238'), hexc('#d9a878')


def star2(u, v, r):
    """Distância até uma estrela plana de cinco pontas."""
    k = np.pi / 5
    a = np.abs((np.arctan2(u, v) + k) % (2 * k) - k)
    d = length(u, v)
    return ((d * np.cos(a) - r) * np.sin(1.10) + d * np.sin(a) * np.cos(1.10) * 1.9) * .8


def star_on_top(x, y, z, r, c=GOLD, thick=.014):
    return (lambda p: smax(star2(p[0] - x, z - p[2], r), np.abs(p[1] - y) - thick, .008), c, 0)


def star_in_front(x, y, z, r, c=GOLD, thick=.014):
    return (lambda p: smax(star2(p[0] - x, p[1] - y, r), np.abs(p[2] - z) - thick, .008), c, 0)


def split(parts, lo, hi, res, tris, lump=(.004, 7, 1), **kw):
    return mesh_split(parts, lo, hi, res, lump, tris=tris, ground=kw.pop('ground', True), **kw)


# ---------------------------------------------------------------- móveis

def _quilt_stars(y):
    return [star_on_top(x, y(x, z), z, r) for x, z, r in
            ((-.30, -.10, .085), (.12, .02, .070), (.34, .24, .085), (-.10, .32, .095), (-.36, .52, .065), (.20, .60, .085), (.38, -.18, .055))]


def bed(quilt=BLUE, fold=hexc('#8fc0f2'), pillow=hexc('#6fa8ea')):
    def board(p, top, z, h=.055):
        arch = p[1] - top * np.sqrt(np.clip(1 - (p[0] / .80) ** 2, .05, 1))
        return smax(smax(np.abs(p[0]) - .58, arch, .05), np.abs(p[2] - z) - h, .035)
    P = [(lambda p: board(p, 1.00, -.92), WOOD, 0), (lambda p: board(p, .52, .92), WOOD, 0),
         (lambda p: smax(board(p, .86, -.86, .02), .30 - p[1], .03) + .06 * (np.abs(p[0]) > .47), WOOD_L, 0),
         slab(0, .22, 0, .54, .10, .90, WOOD_D, .03), slab(0, .36, 0, .50, .11, .85, CREAM, .07)]
    for s in (-1, 1):
        P += [ball(s * .56, .74, -.92, .075, WOOD_L), ball(s * .56, .48, .92, .07, WOOD_L)]
    P.append(egg(0, .52, -.62, .36, .105, .20, pillow))
    Q = [(lambda p: box(mv(p, 0, .37, .22), .555, .145, .66, .08), quilt, 0), slab(0, .455, -.37, .555, .085, .10, fold, .06)] + _quilt_stars(lambda x, z: .515)

    def lump_(p):
        return smin(box(mv(p, 0, .37, .22), .555, .145, .66, .08), ellipsoid(mv(p, 0, .50, .22), .30, .22, .62), .12)
    # O contorno de quem dorme: as estrelas acompanham a altura da colcha
    high = lambda x, z: max(.515, .50 + .22 * np.sqrt(max(0, 1 - (x / .30) ** 2 - ((z - .22) / .62) ** 2)) + .02)
    C = [(lump_, quilt, 0), slab(0, .50, -.37, .555, .13, .09, fold, .08)] + _quilt_stars(high)
    lo, hi = (-.68, -.05, -1.05), (.68, 1.1, 1.05)
    return {'Mesh': split(P, lo, hi, .024, 5200, ao_dist=.2), 'Quilt': split(Q, (-.62, .1, -.56), (.62, .62, .98), .018, 3200, ground=False, ao_dist=.12),
            'Covered': split(C, (-.62, .1, -.56), (.62, .95, .98), .018, 4200, ground=False, ao_dist=.12)}


def nightstand():
    P = [slab(0, .27, 0, .29, .25, .24, WOOD, .04), slab(0, .53, 0, .33, .035, .28, WOOD_L, .025), slab(0, .35, .235, .22, .085, .02, WOOD_L, .015),
         slab(0, .15, .235, .22, .085, .02, WOOD_L, .015), ball(0, .35, .27, .03, GOLD), ball(0, .15, .27, .03, GOLD),
         star_in_front(0, .69, 0, .13, GOLD, .045), stick((0, .72, 0), (0, .92, 0), .022, WOOD_D)]
    shade = lambda p: cone(mv(p, 0, .84, 0), .23, .13, .28, .03)
    return {'Mesh': split(P, (-.42, -.05, -.34), (.42, 1.0, .34), .019, 2800), 'Glow': mesh([(shade, hexc('#ffd66b'), 0)], (-.28, .8, -.28), (.28, 1.18, .28), .024, (.004, 7, 1), tris=700, ground=False)}


def shelf():
    w, h = .74, 1.12
    P = [slab(0, h / 2, -.12, w, h / 2, .03, WOOD_D, .02), slab(-w, h / 2, 0, .04, h / 2, .17, WOOD, .02), slab(w, h / 2, 0, .04, h / 2, .17, WOOD, .02)]
    P += [slab(0, y, 0, w + .02, .035, .18, WOOD_L, .02) for y in (.05, .42, .78, h)]
    r = np.random.RandomState(5)
    colors = [RED, YELLOW, BLUE, GREEN, PINK, ORANGE, TEAL, PURPLE, WHITE]
    for row, y in enumerate((.085, .455)):
        x = -.64
        while x < .60:
            t, tall = r.uniform(.035, .055), r.uniform(.20, .29)
            if row == 1 and .05 < x < .40:
                x += .1
                continue
            P.append(slab(x + t, y + tall / 2, .02, t, tall / 2, .12, colors[r.randint(9)], .015, turn=0))
            x += 2 * t + .008
    # Na prateleira do meio, um globo; em cima, uma estrela
    P += [ball(.23, .61, .03, .12, hexc('#4fb4e6')), egg(.20, .64, .10, .05, .06, .04, GREEN), egg(.28, .57, .10, .045, .035, .04, GREEN), slab(.23, .475, .03, .09, .02, .07, GOLD, .015),
          ball(-.45, .90, .02, .09, hexc('#f28a6a')), slab(-.10, .87, .02, .16, .055, .11, NAVY, .02), slab(-.08, .96, .02, .14, .035, .10, YELLOW, .02), star_in_front(.42, .94, .03, .12, GOLD, .035)]
    return {'Mesh': split(P, (-.86, -.05, -.24), (.86, 1.2, .26), .021, 6500, ao_dist=.15)}


def rug(colors=(hexc('#3f8fb8'), CREAM, hexc('#e8785e'), CREAM, hexc('#3f8fb8'))):
    rings = list(zip((.92, .74, .58, .40, .24), colors))
    P = [((lambda p, r=r, i=i: smax(length(p[0], p[2] * 1.18) - r, np.abs(p[1]) - .028 - .007 * i, .02)), c, 0) for i, (r, c) in enumerate(rings)]
    return {'Mesh': split(P, (-1.0, -.04, -.9), (1.0, .1, .9), .022, 5200, ao_dist=.08)}


def window():
    """Janela da parede, com a noite lá fora. A origem fica no meio, encostada na parede (z = 0)."""
    def arch(p, w, h):
        return np.where(p[1] > h - w, length(p[0], p[1] - (h - w)) - w, np.maximum(np.abs(p[0]) - w, -p[1] - h))
    frame = lambda p: smax(np.maximum(arch(p, .80, 1.0), -arch(p, .66, .86)), np.abs(p[2]) - .10, .04)
    P = [(frame, WOOD_L, 0), slab(0, -1.0, .06, .92, .07, .16, WOOD, .04), slab(0, 0, 0, .035, .92, .05, WOOD_L, .02), slab(0, -.05, 0, .72, .035, .05, WOOD_L, .02)]
    bite = lambda p: length(p[0] - .47, p[1] - .53) - .20
    G = [(lambda p: smax(arch(p, .70, .90), np.abs(p[2] + .03) - .03, .01), hexc('#24407e'), 0),
         (lambda p: smax(smax(length(p[0] - .36, p[1] - .45) - .22, -bite(p), .02), np.abs(p[2]) - .035, .012), hexc('#fff0b8'), 0)]
    G += [star_in_front(x, y, .005, r, hexc('#ffe9a0'), .02) for x, y, r in ((-.40, .35, .07), (-.25, -.35, .055), (.45, -.40, .06), (-.10, .62, .05), (-.5, -.62, .05), (.18, -.7, .045))]
    return {'Mesh': split(P, (-1.0, -1.15, -.2), (1.0, 1.1, .3), .03, 3000, ground=False), 'Glow': split(G, (-.8, -1.0, -.1), (.8, 1.0, .1), .019, 2600, ground=False)}


# ---------------------------------------------------------------- brinquedos

def teddy():
    P = [egg(0, .27, 0, .22, .24, .19, FUR), egg(0, .26, .10, .14, .16, .12, FUR_L), egg(0, .60, .02, .20, .175, .17, FUR, .03),
         egg(0, .555, .165, .085, .065, .06, FUR_L), egg(0, .585, .222, .032, .024, .02, BLACK), ball(-.075, .635, .165, .024, BLACK), ball(.075, .635, .165, .024, BLACK)]
    for s in (-1, 1):
        P += [ball(s * .155, .755, 0, .072, FUR), ball(s * .155, .755, .045, .042, FUR_L), stick((s * .19, .38, .02), (s * .27, .22, .13), .065, FUR), stick((s * .13, .09, .06), (s * .19, .08, .26), .080, FUR),
              ball(s * .195, .085, .325, .052, FUR_L)]
    P += [slab(-.055, .455, .165, .05, .035, .02, RED, .015, 0, -22, 'z'), slab(.055, .455, .165, .05, .035, .02, RED, .015, 0, 22, 'z'), ball(0, .455, .175, .025, RED)]
    return {'Mesh': split(P, (-.42, -.05, -.26), (.42, .88, .44), .018, 4200)}


def ball_star():
    def stars(p):
        c = np.broadcast_to(BLUE, p[0].shape + (3,)).copy()
        for a, b in ((.5, .35), (2.1, .5), (3.6, .2), (5.0, .55), (1.2, 1.2), (4.2, 1.25), (0, -.4), (2.8, -.4)):
            n = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)])
            u = np.array([np.cos(a), 0, -np.sin(a)])
            w = np.cross(n, u)
            q = [p[0], p[1] - .27, p[2]]
            f = star2(sum(q[i] * u[i] for i in range(3)), sum(q[i] * w[i] for i in range(3)), .095)
            m = (f < 0) & (sum(q[i] * n[i] for i in range(3)) > .1)
            c[m] = YELLOW
        return c
    return {'Mesh': mesh([(lambda p: sphere(mv(p, 0, .27, 0), .28), stars, 0)], (-.34, -.05, -.34), (.34, .6, .34), .0125, (.004, 7, 1), tris=6000)}


def duck():
    P = [egg(0, .19, 0, .20, .16, .26, YELLOW), egg(0, .26, -.22, .10, .10, .10, YELLOW, .06), ball(0, .43, .12, .145, YELLOW, .03), egg(0, .405, .275, .075, .032, .075, ORANGE),
         ball(-.065, .475, .235, .024, BLACK), ball(.065, .475, .235, .024, BLACK), egg(-.19, .22, -.02, .045, .09, .14, hexc('#f5bb22')), egg(.19, .22, -.02, .045, .09, .14, hexc('#f5bb22'))]
    return {'Mesh': split(P, (-.28, -.05, -.38), (.28, .62, .4), .017, 2400)}


def toy_car():
    P = [slab(0, .20, 0, .38, .10, .20, ORANGE, .06), slab(-.03, .35, 0, .21, .10, .175, hexc('#f6a04a'), .06), slab(-.03, .355, 0, .165, .065, .185, hexc('#bfe6f5'), .03), slab(-.03, .355, 0, .22, .06, .13, hexc('#bfe6f5'), .03),
         ball(.375, .22, .11, .035, YELLOW), ball(.375, .22, -.11, .035, YELLOW)]
    for x in (-.22, .22):
        for z in (-.19, .19):
            P += [(lambda p, x=x, z=z: cylinder(rot(mv(p, x, .10, z), 'x', 90), .105, .045, .02), BLACK, 0), (lambda p, x=x, z=z: cylinder(rot(mv(p, x, .10, z * 1.12), 'x', 90), .045, .04, .01), YELLOW, 0)]
    return {'Mesh': split(P, (-.45, -.05, -.3), (.45, .5, .3), .018, 3000)}


def books():
    P = []
    for i, (c, t, w) in enumerate(((RED, 6, .27), (TEAL, -14, .25), (YELLOW, 10, .22))):
        y = .055 + .105 * i
        P += [slab(0, y, 0, w, .050, w * .74, c, .02, 0, t), slab(.018, y, .018, w, .030, w * .74, WHITE, .01, 0, t)]
    return {'Mesh': split(P, (-.36, -.05, -.32), (.36, .36, .34), .017, 1800)}


def toy_blocks(kind):
    """Obstáculo: blocos grandes de montar. Só eles ficam no chão, e nunca aparecem como enfeite."""
    if kind == 1:
        cubes = [(0, .30, 0, .37, 8, RED, YELLOW), (.02, .78, -.02, .22, -20, BLUE, WHITE)]
    else:
        cubes = [(0, .30, 0, .37, -9, GREEN, YELLOW), (-.03, .77, 0, .21, 24, ORANGE, WHITE)]
    P = []
    for x, y, z, s, turn, c, mark in cubes:
        local = lambda p, x=x, y=y, z=z, turn=turn: rot(mv(p, x, y, z), 'y', turn)
        P.append((lambda p, l=local, s=s: box(l(p), s, s if s < .3 else .32, s, .06), c, 0))
        tall = s if s < .3 else .32
        P.append((lambda p, l=local, s=s, t=tall: smax(star2(l(p)[0], l(p)[1], s * .52), np.abs(l(p)[2] - s) - .016, .008), mark, 0))
        for side in (-1, 1):
            P.append((lambda p, l=local, s=s, side=side: smax(length(l(p)[1], l(p)[2]) - s * .5, np.abs(l(p)[0] - side * s) - .016, .008), mark, 0))
        P.append((lambda p, l=local, s=s, t=tall: smax(np.abs(length(l(p)[0], l(p)[2]) - s * .5) - .035, np.abs(l(p)[1] - t) - .016, .008), mark, 0))
    return {'Mesh': split(P, (-.56, -.05, -.56), (.56, 1.12, .56), .021, 2600)}


# ---------------------------------------------------------------- pistas e objetos da história

def _sole(p, grow=0.):
    """Contorno de uma pantufa grande, no chão, com a ponta para +Z."""
    return smin(ellipsoid(mv(p, 0, 0, .13), .155 + grow, .25, .215 + grow), ellipsoid(mv(p, 0, 0, -.17), .115 + grow, .25, .135 + grow), .10)


def footprint():
    """Marca de pantufa no pó de sono: chata, com as listras da sola e a estrela do calcanhar."""
    def tread(p):
        z = (p[2] - .02) / .085
        gap = np.where(p[2] > -.03, .008 - np.abs(z - np.round(z)) * .085, -1)
        star = .03 - np.maximum(star2(p[0], p[2] + .185, .055), -.03)
        return np.maximum(gap, np.where(p[2] < -.05, star - .03, -1))
    flat = lambda p: smax(smax(_sole(p), tread(p), .008), np.abs(p[1]) - .009, .006)
    return {'Mesh': mesh([(flat, hexc('#d6c8ff'), 0)], (-.22, -.03, -.36), (.22, .03, .40), .0075, None, tris=1500, ground=False, ao_dist=.04)}


def clue(kind='footprint'):
    """A foto de pista: uma instantânea com a pegada, a caneca com o soninho ou o retalho do saco."""
    P = [slab(0, 0, 0, .36, .43, .022, WHITE, .02), slab(0, .055, .016, .30, .31, .014, NAVY, .01)]
    flat = lambda p, d, z=.030: smax(d, np.abs(p[2] - z) - .024, .01)
    if kind == 'footprint':
        up = lambda p: (p[0] * 1.5, p[2], (p[1] - .04) * 1.5)
        P += [(lambda p: flat(p, _sole(up(p), .02) / 1.5), hexc('#ffd86b'), 0), star_in_front(0, .15, .046, .060, NAVY, .010)]
    elif kind == 'mug':
        P += [(lambda p: flat(p, np.maximum(np.abs(p[0] + .05) - .125, np.abs(p[1] + .07) - .125)), hexc('#6fc3d8'), 0), (lambda p: flat(p, np.abs(length(p[0] - .09, p[1] + .07) - .065) - .020), hexc('#6fc3d8'), 0),
              star_in_front(-.05, -.07, .046, .060, YELLOW, .010), (lambda p: flat(p, np.minimum(np.minimum(length(p[0] - .08, p[1] - .20) - .090, length(p[0] - .16, p[1] - .19) - .060), length(p[0], p[1] - .18) - .060)), LILAC, 0)]
    else:
        zig = lambda p: .215 + .025 * np.sign(np.sin(np.arctan2(p[1] - .05, p[0]) * 8))
        P += [(lambda p: flat(p, (length(p[0], p[1] - .05) - zig(p)) * .7), hexc('#7078d0'), 0), (lambda p: flat(p, np.maximum(np.abs(p[0]) - .095, np.abs(p[1] - .05) - .085), .044), ORANGE, 0)]
        P += [stick((x, .05 + s * .060, .062), (x, .05 + s * .125, .062), .012, WHITE) for x in (-.05, .05) for s in (-1, 1)]
        P += [stick((s * .070, y, .062), (s * .135, y, .062), .012, WHITE) for y in (.01, .09) for s in (-1, 1)]
    return {'Mesh': split(P, (-.42, -.5, -.06), (.42, .5, .09), .015, 1700, None, ground=False)}


def sleep():
    """Um soninho: a bolha de sono que o bandido deixou cair. É o prêmio de cada fase."""
    bite = lambda p: length(p[0] - .105, p[1] - .07) - .125
    P = [ball(0, 0, 0, .26, LILAC), egg(-.17, -.13, .02, .14, .12, .13, LILAC, .05), egg(.18, -.12, .02, .13, .11, .13, LILAC, .05), egg(0, -.17, .04, .15, .11, .13, LILAC, .05),
         (lambda p: smax(smax(length(p[0], p[1]) - .165, -bite(p), .02), np.abs(p[2] - .235) - .035, .02), YELLOW, 0),
         star_in_front(.105, .085, .245, .055, YELLOW, .03), ball(.27, -.29, .02, .060, LILAC), ball(.36, -.39, .02, .036, LILAC)]
    return {'Mesh': split(P, (-.36, -.46, -.32), (.44, .32, .34), .017, 2600, None, ground=False, ao_dist=.12)}


def flag():
    """Bandeirinha da chegada, com a pegada. O pano é uma malha à parte, para balançar."""
    P = [egg(0, .02, 0, .15, .08, .15, WOOD_D), stick((0, 0, 0), (0, 1.22, 0), .038, WHITE, 0, .032), ball(0, 1.27, 0, .062, GOLD)]
    cloth = lambda p: box(mv(p, .30, 0, .03 * np.sin(p[0] * 11)), .29, .19 - .10 * np.clip(p[0], 0, .6), .024, .02) * .85

    def color(p):
        q = (p[1] * 1.6, 0 * p[0], (p[0] - .24) * 1.6)
        m = (_sole(q) < 0)[..., None]
        return np.where(m, WHITE, hexc('#2fae57'))
    return {'Mesh': mesh(P, (-.2, -.05, -.2), (.2, 1.38, .2), .023, (.004, 8, 1), tris=700),
            'Cloth': mesh([(cloth, color, 0)], (-.03, -.24, -.1), (.64, .24, .1), .0125, (.003, 8, 1), tris=3400, ground=False, ao_dist=.06)}


def magnifier():
    P = [(lambda p: torus(p, .30, .05), GOLD, 0), (lambda p: smax(length(p[0], p[1]) - .28, np.abs(p[2]) - .022, .01), hexc('#bfe8f7'), 0),
         stick((.235, -.235, 0), (.30, -.30, 0), .045, GOLD), stick((.31, -.31, 0), (.56, -.56, 0), .068, hexc('#8a4a26'), 0, .075),
         (lambda p: capsule(p, (-.14, .06, .022), (-.05, .15, .022), .022), WHITE, 0)]
    return {'Mesh': split(P, (-.4, -.68, -.12), (.68, .4, .12), .017, 2600, None, ground=False)}


def lantern():
    """A lanterna especial, na mão: aponta para +Z."""
    turned = lambda p, z: rot(mv(p, 0, 0, z), 'x', 90)
    P = [(lambda p: cylinder(turned(p, .02), .042, .13, .02), hexc('#2f7fd6'), 0), (lambda p: cylinder(turned(p, .17), .075, .045, .02), GOLD, 0), (lambda p: cylinder(turned(p, -.105), .048, .02, .01), GOLD, 0),
         ball(0, .045, .06, .020, RED)]
    glow = lambda p: smax(star2(p[0], p[1], .062), np.abs(p[2] - .215) - .014, .008)
    lens = lambda p: cylinder(turned(p, .20), .066, .018, .01)
    return {'Mesh': split(P, (-.1, -.1, -.16), (.1, .1, .26), .0095, 1500, None, ground=False), 'Glow': split([(lens, hexc('#fff3c0'), 0), (glow, hexc('#ffc52e'), 0)], (-.1, -.1, .16), (.1, .1, .26), .0085, 700, None, ground=False)}


def thought():
    """Balão de pensamento, de frente. O desenho vai na frente dele (z = 0,12)."""
    blobs = [(0, 0, .42), (-.36, .05, .27), (.36, .05, .27), (-.2, .26, .25), (.2, .26, .25), (-.2, -.2, .25), (.2, -.2, .25)]
    P = [((lambda p, b=b: ellipsoid(mv(p, b[0], b[1], 0), b[2], b[2], .10)), WHITE, .06) for b in blobs]
    P += [(lambda p: ellipsoid(mv(p, -.42, -.46, 0), .10, .10, .07), WHITE, 0), (lambda p: ellipsoid(mv(p, -.56, -.62, 0), .06, .06, .05), WHITE, 0)]
    return one(P, (-.75, -.75, -.2), (.75, .65, .2), .026, 2400, (.006, 6, 1), ground=False)


def cross():
    return one([stick((-.26, -.26, 0), (.26, .26, 0), .038, RED), stick((-.26, .26, 0), (.26, -.26, 0), .038, RED)], (-.36, -.36, -.1), (.36, .36, .1), .02, 700, (.004, 8, 1), ground=False)


ROOM = {'bed': bed, 'nightstand': nightstand, 'shelf': shelf, 'rug': rug, 'window': window, 'teddy': teddy, 'ball_star': ball_star, 'duck': duck, 'toy_car': toy_car, 'books': books,
        'toy_blocks': lambda: toy_blocks(1), 'toy_blocks_2': lambda: toy_blocks(2), 'footprint': footprint, 'clue': clue, 'clue_mug': lambda: clue('mug'), 'clue_scrap': lambda: clue('scrap'), 'sleep': sleep, 'flag': flag, 'magnifier': magnifier,
        'hand_lantern': lantern, 'thought': thought, 'cross': cross}
