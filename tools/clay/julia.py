"""A Júlia de massinha e quem mais usa o corpo dela.

O corpo é montado em Julia3D.gd a partir de peças soltas, para ela se equilibrar de verdade:
"julia" traz a cabeça, o cabelo e os rostos; "hat" o chapéu; e cada "outfit_*" traz tronco, braço e perna.
Origens: cabeça no pescoço, braço no ombro, perna no quadril (as mesmas de JOINTS em Julia3D.gd).
"""
import numpy as np

from props import ball, egg, slab, stick, WHITE, RED, YELLOW, GOLD
from sdf import *

SKIN, BLUSH, HAIR, HAIR_D = hexc('#f8b98a'), hexc('#f0926c'), hexc('#f7ae2f'), hexc('#d9851a')
INK, LINE, TONGUE = hexc('#2b1a12'), hexc('#5a3018'), hexc('#e5695c')
FELT, FELT_D, BAND = hexc('#cf9a58'), hexc('#a97439'), hexc('#5a3322')
COAT, COAT_D, COAT_L = hexc('#cb9b61'), hexc('#a87a45'), hexc('#dcb27b')
NAVY, NAVY_D, NAVY_L, SHIRT = hexc('#2b4a5e'), hexc('#1d3444'), hexc('#3b6079'), hexc('#fbf3e2')
SHOE, SOLE, BUTTON = hexc('#7b4526'), hexc('#4a2816'), hexc('#5a3322')
CORAL, JEANS, JEANS_L, WINE, GREEN = hexc('#fb7862'), hexc('#3a6d8f'), hexc('#6ea6c4'), hexc('#93485a'), hexc('#1f9079')
PAJAMA, PAJAMA_L, STAR = hexc('#4f9fd0'), hexc('#79bfe4'), hexc('#ffd047')

HIP, SHOULDER = .36, .575


# ---------------------------------------------------------------- cabeça

def skull(p):
    d = ellipsoid(mv(p, 0, .235, 0), .254, .240, .230)
    for s in (-1, 1):
        d = smin(d, sphere(mv(p, s * .086, .148, .045), .142), .08)
    return smin(d, ellipsoid(mv(p, 0, .075, .10), .10, .060, .09), .06)


def skin_at(x, y):
    """Ponto do rosto, visto de frente, em (x, y)."""
    a, b = 0., .5
    for _ in range(30):
        m = (a + b) / 2
        v = [np.array([t], 'f4') for t in (x, y, m)]
        a, b = (m, b) if skull(v)[0] < 0 else (a, m)
    return a


def on_face(p, x, y, out=0.):
    """Leva p para a pele em (x, y), virado para fora."""
    z, e = skin_at(x, y), .01
    turn = np.degrees(np.arctan2(skin_at(x - e, y) - skin_at(x + e, y), 2 * e))
    tip = np.degrees(np.arctan2(skin_at(x, y - e) - skin_at(x, y + e), 2 * e))
    return rot(rot(mv(p, x, y, z + out), 'y', turn), 'x', -tip)


def trace(points, out=.004):
    return [(x, y, skin_at(x, y) + out) for x, y in points]


def head():
    def tone(p):
        pink = sum(np.exp(-((p[0] - s * .165) ** 2 + (p[1] - .125) ** 2) / .0016) for s in (-1, 1)) * (p[2] > 0)
        return SKIN + (BLUSH - SKIN) * np.clip(pink * .75, 0, 1)[..., None]
    P = [(skull, tone, 0), (lambda p: capsule(p, (0, -.05, -.01), (0, .08, -.01), .075), SKIN, .03),
         egg(0, .165, skin_at(0, .165) + .010, .030, .026, .026, SKIN * np.array([1, .93, .88], 'f4'), .012)]
    for s in (-1, 1):
        P.append((lambda p, s=s: ellipsoid(rot(mv(p, s * .264, .190, .005), 'y', s * 30), .030, .068, .050), SKIN, .015))
    for s in (-1, 1):
        P.append((lambda p, s=s: ellipsoid(rot(mv(p, s * .285, .190, .030), 'y', s * 30), .018, .038, .026), BLUSH, 0))
    return mesh_split(P, (-.36, -.14, -.28), (.36, .50, .34), .0125, (.002, 8, 1), tris=5200, ground=False, ao_dist=.10)


EYE_X, EYE_Y = .108, .232


def eyes():
    P = []
    for s in (-1, 1):
        q = lambda p, x=0, y=0, out=0., s=s: on_face(p, s * EYE_X - s * x, EYE_Y + y, out)
        P += [(lambda p, q=q: ellipsoid(q(p, 0, 0, -.004), .062, .079, .020), WHITE, 0),
              (lambda p, q=q: ellipsoid(q(p, .010, -.002, .006), .041, .054, .014), INK, 0),
              (lambda p, q=q, s=s: ellipsoid(mv(q(p, .010, -.002, .006), .013, .023, .012), .014, .015, .006), np.ones(3, 'f4'), 0),
              (lambda p, q=q, s=s: ellipsoid(mv(q(p, .010, -.002, .006), -.014, -.025, .011), .008, .008, .005), np.ones(3, 'f4'), 0)]
        lid = [(s * (EYE_X + .066 * np.cos(a)), EYE_Y + .082 * np.sin(a)) for a in np.linspace(.12, np.pi - .30, 9)]
        P.append((lambda p, e=trace(lid, .010): polyline(p, e, .0125, .0085), INK, 0))
        for y0, y1, x1 in ((.018, .034, .096), (.040, .066, .088)):
            lash = trace([(s * (EYE_X + .058), EYE_Y + y0), (s * (EYE_X + x1), EYE_Y + y1)], .012)
            P.append((lambda p, e=lash: polyline(p, e, .0095, .005), INK, .004))
    return _face(P)


def eyes_shut(happy=True):
    P = []
    for s in (-1, 1):
        k = 1 if happy else -1
        lid = [(s * (EYE_X + .062 * np.cos(a)), EYE_Y - .012 * k + .040 * k * np.sin(a)) for a in np.linspace(.05, np.pi - .05, 9)]
        P.append((lambda p, e=trace(lid, .006): polyline(p, e, .0125), INK, 0))
        for i in (0, 1):
            x, y = lid[i]
            lash = trace([(x, y), (x + s * .030, y + (.022 if happy else -.012) + .014 * i)], .008)
            P.append((lambda p, e=lash: polyline(p, e, .009, .005), INK, 0))
    return _face(P)


def brows(inner, outer):
    P = []
    for s in (-1, 1):
        line = [(s * .062, .352 + inner), (s * .108, .368 + (inner + outer) / 2), (s * .158, .350 + outer)]
        P.append((lambda p, e=trace(line, .004): polyline(p, e, .0155, .010), LINE, 0))
    return _face(P)


def _face(P, box=((-.26, .02, .02), (.26, .42, .32)), res=.0056, tris=3600):
    return mesh_split(P, *box, res, None, tris=tris, ground=False, ao_dist=.04)


def mouth(kind):
    y = .088
    if kind in ('Smile', 'Sad'):
        k = 1 if kind == 'Smile' else -1
        line = trace([(x, y - .010 * k + 5.2 * k * x * x) for x in np.linspace(-.062, .062, 9)], .003)
        P = [(lambda p: polyline(p, line, .0092), LINE, 0)]
    else:
        rx, ry = (.064, .046) if kind == 'Open' else (.030, .040)
        q = lambda p: on_face(p, 0, y - (.004 if kind == 'Open' else .0), .001)

        def shape(p, grow=0., out=0.):
            d = ellipsoid(mv(q(p), 0, 0, out), rx + grow, ry + grow, .012)
            return smax(d, q(p)[1] - .020 - grow, .008) if kind == 'Open' else d
        P = [(lambda p: shape(p, .008), LINE, 0), (lambda p: shape(p, 0, .004), hexc('#5c1d1c'), 0),
             (lambda p: smax(shape(p, -.004, .007), length(q(p)[0] / .042, (q(p)[1] + ry * .85) / (ry * .8)) * .03 - .03, .003), TONGUE, 0)]
        if kind == 'Open':
            P.append((lambda p: smax(shape(p, -.004, .009), .006 - q(p)[1], .003), WHITE, 0))
    return _face(P, ((-.10, .015, .12), (.10, .16, .32)), .005, 1800)


def hair():
    line = lambda x: np.interp(x, [-.27, -.215, -.14, -.05, .055, .085, .15, .225, .27], [.265, .315, .372, .408, .428, .415, .388, .320, .265])

    def strands(p):
        a = np.arctan2(p[0] - .06, -(p[2] + .03) + .001)
        return np.sin(a * 13 + p[1] * 5) * np.clip((.50 - p[1]) * 6, 0, 1)

    def cap(p):
        d = ellipsoid(mv(p, 0, .250, -.018), .292, .262, .268) + .005 * strands(p)
        return smax(d, np.minimum(line(p[0]) - p[1] + .02 * np.sin(p[0] * 30), p[2] - np.interp(p[1], [.18, .34], [-.035, .02])), .022) * .9

    def tone(p):
        return HAIR + (HAIR_D - HAIR) * np.clip(.50 - .5 * strands(p) + (.12 - p[1]) * .9, 0, 1)[..., None] * .8
    P = [(cap, tone, 0)]
    # Franja de lado, da risca até a têmpora
    P.append((lambda p: polyline(p, [(.065, .435, .185), (-.03, .428, .205), (-.13, .388, .190), (-.212, .318, .125)], .036, .024), tone, .018))
    P.append((lambda p: polyline(p, [(.070, .435, .185), (.13, .415, .180), (.195, .360, .135), (.240, .290, .075)], .030, .020), tone, .018))
    # Volume atrás e mechas onduladas, com a ponta virada para fora
    P.append((lambda p: ellipsoid(mv(p, 0, .090, -.150), .272, .225, .135) + .006 * strands(p), tone, .05))
    locks = []
    for s in (-1, 1):
        locks += [[(s * .245, .20, -.080), (s * .285, .09, -.070), (s * .272, .01, -.045), (s * .310, -.055, -.015), (s * .365, -.050, -.005)],
                  [(s * .215, .10, -.140), (s * .255, -.02, -.115), (s * .245, -.09, -.085), (s * .280, -.150, -.060), (s * .330, -.145, -.050)]]
    for x in (-.15, -.05, .06, .16):
        locks.append([(x, .08, -.220), (x * 1.10, -.03, -.225), (x * 1.05 + .015, -.10, -.215), (x * 1.2 + .02, -.160, -.225), (x * 1.3 + .055, -.175, -.250)])
    for e in locks:
        P.append((lambda p, e=e: polyline(p, e, .075, .020), tone, .035))
    return mesh_split(P, (-.44, -.24, -.38), (.44, .54, .30), .0135, (.002, 9, 2), tris=8000, ground=False, ao_dist=.10)


def julia():
    return {'Head': head(), 'Hair': hair(), 'Eyes': eyes(), 'EyesShut': eyes_shut(), 'EyesSleep': eyes_shut(False),
            'Brows': brows(0, 0), 'BrowsUp': brows(.022, .012), 'BrowsSad': brows(.022, -.016), 'BrowsBrave': brows(-.022, .020),
            'Smile': mouth('Smile'), 'Open': mouth('Open'), 'Ooh': mouth('Ooh'), 'Sad': mouth('Sad')}


def hat():
    """Chapéu de feltro, inclinado para trás: a câmera da fase olha do alto e precisa ver o rosto."""
    tilt = lambda p: rot(mv(p, 0, .395, -.035), 'x', -15)

    def brim(p):
        x, y, z = tilt(p)
        r = length(x / .435, z / .375)
        drop = -.62 * np.clip(np.abs(x) - .20, 0, 1) ** 1.35 + .05 * np.clip(-z - .2, 0, 1)
        return smax((np.abs(y - drop) - .019), (r - 1) * .37, .02) * .82

    def crown(p):
        x, y, z = tilt(p)
        t = np.clip(y / .27, 0, 1)
        side = (length(x / 1.04, z) - (.268 - .062 * t ** 1.4)) * .95
        d = smax(side, y - .265 - .015 * np.cos(z * 9), .07)
        d = smax(d, -ellipsoid(mv((x, y, z), 0, .315, -.02), .050, .080, .20), .05)
        for s in (-1, 1):
            d = smax(d, -ellipsoid(mv((x, y, z), s * .175, .225, .185), .070, .085, .060), .05)
        return smax(d, -y - .02, .02)
    P = [(brim, FELT, 0), (crown, FELT, .02),
         (lambda p: smax(crown(p) - .013, np.abs(tilt(p)[1] - .062) - .042, .01), BAND, 0)]
    return {'Mesh': mesh_split(P, (-.50, .20, -.50), (.50, .76, .46), .0135, (.003, 8, 3), tris=5200, ground=False, ao_dist=.10)}


# ---------------------------------------------------------------- roupas

def _tube(p, table):
    """Tronco de seção oval; table: [(y, meia largura, meia profundidade)] de baixo para cima."""
    ys, xs, zs = zip(*table)
    rx, rz = np.interp(p[1], ys, xs), np.interp(p[1], ys, zs)
    d = (length(p[0] / rx, p[2] / rz) - 1) * np.minimum(rx, rz) * .92
    return smax(d, np.maximum(p[1] - ys[-1], ys[0] - p[1]), .045)


BODY = [(.27, .165, .125), (.38, .168, .130), (.50, .165, .125), (.58, .150, .110), (.645, .085, .080)]
COAT_CUT = [(.235, .262, .205), (.38, .222, .180), (.50, .192, .160), (.575, .178, .140), (.640, .105, .095)]


def _surface(shape, x, y, back=False):
    a, b = 0., .6
    for _ in range(26):
        m = (a + b) / 2
        a, b = (m, b) if shape([np.array([t], 'f4') for t in (x, y, -m if back else m)])[0] < 0 else (a, m)
    return -a if back else a


def star_at(x, y, r):
    a = np.arctan2(x, y)
    k = np.abs(((a * 5 / (2 * np.pi)) % 1) - .5) * 2
    return length(x, y) - r * (.48 + .52 * k ** 1.3)


def stars(shape, points):
    """Estrelas de massa coladas na roupa: (x, y, raio, na frente?)."""
    def flat(p):
        d = np.full(p[0].shape, 1., 'f4')
        for x, y, r, front in points:
            d = np.minimum(d, np.where((p[2] > 0) == front, star_at(p[0] - x, p[1] - y, r), 1))
        return d
    return [(lambda p: smax(shape(p) - .006, flat(p) * .7, .003), STAR, 0)]


def torso_detective():
    coat = lambda p: _tube(p, COAT_CUT)
    # Aberto na frente: um V no peito e uma fresta até a barra
    gap = lambda y: np.interp(y, [.23, .30, .43, .60, .66], [.080, .060, .050, .098, .110])

    def cloth(p):
        return smax(coat(p), np.where(p[2] > 0, gap(p[1]) - np.abs(p[0]), -1), .016)

    vest = lambda p: smax(_tube(p, BODY) - .006, np.where(p[2] > 0, p[1] - .500 - 1.25 * np.abs(p[0]), -1) * .6, .006)
    P = [(lambda p: _tube(p, BODY), SHIRT, 0), (vest, NAVY, 0), (cloth, COAT, 0)]
    # Lapela e gola
    # Começa no peito e abre para os ombros
    fold = lambda p: np.maximum(gap(p[1]) - np.abs(p[0]), np.abs(p[0]) - gap(p[1]) - .30 * np.clip(p[1] - .405, 0, .16) - .004)
    lapel = lambda p: smax(coat(p) - .015, np.maximum(np.maximum(fold(p), .400 - p[1]), -p[2]), .010)
    P.append((lapel, COAT_L, 0))
    P.append((lambda p: smax(length(length(p[0] / 1.12, p[2] + .012) - .098, (p[1] - .622 - .10 * p[2] * -1) * .8) - .027, p[2] - .055, .02), COAT_L, 0))
    for s in (-1, 1):
        P.append((lambda p, s=s: box(rot(rot(mv(p, s * .043, .596, .118), 'z', s * 32), 'x', -25), .036, .022, .010, .008), SHIRT, 0))
    z = lambda x, y: _surface(lambda p: _tube(p, BODY), x, y)
    P += [(lambda p: ellipsoid(mv(p, 0, .575, z(0, .575) + .012), .026, .024, .020), NAVY_L, 0),
          stick((0, .555, z(0, .555) + .008), (0, .490, z(0, .49) + .006), .017, NAVY_L, .004, .024),
          ball(.0, .420, z(0, .42) + .004, .013, BUTTON), ball(.0, .350, z(0, .35) + .004, .013, BUTTON)]
    c = lambda x, y, back=False: _surface(coat, x, y, back)
    for y in (.405, .320):
        P.append(ball(-.098, y, c(-.098, y) + .004, .018, BUTTON))
    for s in (-1, 1):
        turn = s * 32
        P += [(lambda p, s=s: box(rot(mv(p, s * .160, .318, c(s * .160, .318) - .002), 'y', turn if s > 0 else -32), .048, .045, .012, .01), COAT * .96, 0),
              (lambda p, s=s: box(rot(mv(p, s * .160, .362, c(s * .160, .362) + .002), 'y', turn if s > 0 else -32), .054, .017, .014, .01), COAT_D, 0)]
    P += [slab(0, .405, c(0, .405, True) - .004, .105, .024, .014, COAT_D, .012)] + [ball(s * .082, .405, c(s * .082, .405, True) - .014, .014, BUTTON) for s in (-1, 1)]
    return _torso(P)


def _torso(P, z0=-.28, tris=10500):
    return mesh_split(P, (-.34, .19, z0), (.34, .72, .28), .0085, (.002, 9, 1), tris=tris, ground=False, ao_dist=.09)


def arm(sleeve, cuff=None, short=False, print_on=None):
    end = -.120 if short else -.205
    cloth = lambda p: smax(capsule(p, (0, 0, 0), (0, end - .05, 0), .064, .070 if not short else .068), end - p[1], .012)
    P = [stick((0, 0, 0), (0, -.24, 0), .040, SKIN, 0, .038), egg(0, -.268, .004, .044, .055, .038, SKIN, .015), stick((0, -.25, .02), (.002, -.275, .052), .018, SKIN, .012),
         (cloth, sleeve, 0)]
    if print_on:
        P += print_on(cloth)
    if cuff is not None:
        P.append((lambda p: cylinder(mv(p, 0, end + .014, 0), .078, .027, .016), cuff, 0))
    return mesh_split(P, (-.12, -.36, -.12), (.12, .09, .12), .0095, (.002, 9, 2), tris=2600, ground=False, ao_dist=.07)


def leg(cloth, cuff, shoe, sole, laces=None, bare=False, print_on=None):
    pants = lambda p: smax(capsule(p, (0, -.01, 0), (0, -.30, 0), .080, .074), -.262 - p[1], .015)
    P = [(pants, cloth, 0), (lambda p: cylinder(mv(p, 0, -.245, 0), .086, .028, .016), cuff, 0)]
    if print_on:
        P += print_on(pants)
    foot = lambda p: smax(ellipsoid(mv(p, 0, -.315, .035), .074, .062, .118), -.352 - p[1], .012)
    if bare:
        P += [stick((0, -.24, 0), (0, -.30, 0), .046, SKIN), (lambda p: smax(ellipsoid(mv(p, 0, -.325, .035), .066, .042, .105), -.352 - p[1], .012), SKIN, .03)]
        P += [ball(-.044 + .022 * i, -.334, .128 - .006 * abs(i - 1.5), .018, SKIN, .006) for i in range(5)]
    else:
        P += [(foot, shoe, 0), (lambda p: smax(foot(p) - .007, p[1] + .330, .006), sole, 0)]
        if laces is not None:
            P += [stick((-.030, -.268 - .013 * i, .062 + .026 * i), (.030, -.268 - .013 * i, .062 + .026 * i), .010, laces) for i in range(3)]
    return mesh_split(P, (-.13, -.38, -.13), (.13, .10, .19), .0095, (.002, 9, 3), tris=2600, ground=False, ao_dist=.08)


def detective():
    return {'Torso': torso_detective(), 'Arm': arm(COAT, COAT_D), 'Leg': leg(NAVY, NAVY_L, SHOE, SOLE)}


SHIRT_CUT = [(.300, .192, .150), (.40, .180, .142), (.52, .172, .134), (.585, .158, .118), (.640, .088, .082)]


def _backpack(color):
    dark = color * .78
    P = [slab(0, .47, -.205, .135, .145, .075, color, .06), slab(0, .405, -.285, .098, .070, .035, dark, .03), slab(0, .585, -.215, .115, .035, .075, dark, .03),
         ball(0, .405, -.322, .014, GOLD)]
    for s in (-1, 1):
        path = [(s * .115, .600, -.13), (s * .122, .648, -.02), (s * .124, .600, .095), (s * .128, .50, .138), (s * .150, .40, .115), (s * .185, .345, .0), (s * .13, .36, -.14)]
        P.append((lambda p, e=path: polyline(p, e, .021), dark, 0))
    return P


def casual(shirt, pack, shoe, sole, laces, bands=None):
    cut = lambda p: _tube(p, SHIRT_CUT)
    P = [(lambda p: _tube(p, BODY), JEANS, 0), (cut, shirt, 0)]
    if bands:
        P += bands(cut)
    P += [(lambda p: length(length(p[0], p[2]) - .088, p[1] - .622) - .016, shirt * .86, 0), stick((0, .60, 0), (0, .68, 0), .070, SKIN)]
    return {'Torso': _torso(P + _backpack(pack), -.36, 11000), 'Arm': arm(shirt, short=True, print_on=bands and (lambda c: bands(c, SHOULDER))),
            'Leg': leg(JEANS, JEANS_L, shoe, sole, laces=laces)}


def coral():
    return casual(CORAL, WINE, hexc('#f4ead6'), hexc('#d8c8ab'), hexc('#cdbb9a'))


def stripes():
    def bands(shape, dy=0.):
        return [(lambda p: smax(shape(p) - .005, .022 - np.abs(((p[1] + dy - .335) / .094) % 1 - .5) * .094, .003), STAR, 0)]
    return casual(CORAL, GREEN, hexc('#ef5a3c'), WHITE, WHITE, bands)


def pajama():
    table = [(.285, .205, .160), (.40, .186, .148), (.52, .174, .136), (.585, .160, .120), (.640, .088, .082)]
    shirt = lambda p: _tube(p, table)
    dots = [(-.095, .52, .042, True), (.092, .455, .040, True), (-.085, .375, .046, True), (.105, .345, .030, True), (.075, .555, .022, True), (-.155, .445, .022, True),
            (-.10, .50, .046, False), (.08, .54, .034, False), (.09, .39, .048, False), (-.07, .36, .032, False)]
    P = [(lambda p: _tube(p, BODY), PAJAMA, 0), (shirt, PAJAMA, 0)] + stars(shirt, dots) + [stick((0, .60, 0), (0, .68, 0), .070, SKIN)]
    z = lambda x, y: _surface(shirt, x, y)
    for s in (-1, 1):
        P.append((lambda p, s=s: box(rot(rot(mv(p, s * .052, .588, .115), 'z', s * 38), 'x', -25), .052, .026, .012, .010), PAJAMA_L, 0))
    P += [ball(.0, y, z(0, y) + .003, .014, PAJAMA_L) for y in (.51, .42, .335)]
    on_sleeve = [(.0, -.07, .036, True), (.012, -.155, .024, True), (.0, -.10, .036, False)]
    on_leg = [(.012, -.085, .036, True), (-.026, -.175, .026, True), (.0, -.13, .036, False)]
    return {'Torso': _torso(P), 'Arm': arm(PAJAMA, PAJAMA_L, print_on=lambda c: stars(c, on_sleeve)),
            'Leg': leg(PAJAMA, PAJAMA_L, SKIN, SKIN, bare=True, print_on=lambda c: stars(c, on_leg))}


JULIA = {'julia': julia, 'hat': hat, 'outfit_detective': detective, 'outfit_coral': coral, 'outfit_stripes': stripes, 'outfit_pajama': pajama}
