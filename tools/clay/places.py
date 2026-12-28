"""Os outros lugares do Mundo 1: a casa da Didi, a casa da Gaia e as ruas, mais os objetos das cenas.

Cada lugar tem os seus obstáculos (dois modelos, o segundo com "_2"), que nunca aparecem como enfeite:
almofadas na Didi, castelos de blocos na Gaia, lixeiras e caixotes na rua.
"""
import numpy as np

import room as R
from friends import SACK, SACK_D, sack_cloth, patch
from julia import taper
from props import ball, egg, one, slab, stick
from room import split, star2, star_in_front, star_on_top, BLACK, BLUE, CREAM, GOLD, GREEN, NAVY, ORANGE, PINK, PURPLE, RED, TEAL, WHITE, WOOD, WOOD_D, WOOD_L, YELLOW
from sdf import *

IRON, IRON_L = hexc('#2f3a5a'), hexc('#4d5d8c')
# Meia largura da folha da porta (Room.gd usa o mesmo valor)
DOOR = .525
LEAF, LEAF_D = hexc('#4f9d5b'), hexc('#2f7550')


# ---------------------------------------------------------------- dentro de casa

def patch_shag(color, light):
    """Tapetinho felpudo: o chão que segura quem desliza, dentro de casa."""
    r = np.random.RandomState(4)
    P = [slab(0, .035, 0, .455, .035, .455, color, .03)]
    for i in range(6):
        for j in range(6):
            x, z = -.375 + .15 * i + r.uniform(-.02, .02), -.375 + .15 * j + r.uniform(-.02, .02)
            P.append(egg(x, .065 + r.uniform(0, .012), z, .088, .052, .088, light if (i + j) % 2 else color, .02))
    return {'Mesh': split(P, (-.52, -.03, -.52), (.52, .16, .52), .024, 1100)}


# ---------------------------------------------------------------- casa da Didi

def cushions(kind):
    """Obstáculo: pilha de almofadões redondos."""
    rows = [(.19, .43, ORANGE, YELLOW), (.52, .38, TEAL, WHITE), (.80, .27, PINK, WHITE)] if kind == 1 else [(.19, .43, hexc('#c04f8e'), WHITE), (.52, .38, YELLOW, ORANGE), (.80, .27, hexc('#4f7fd6'), WHITE)]
    P = []
    for i, (y, r, c, trim) in enumerate(rows):
        x = .03 * (-1) ** i
        P += [(lambda p, x=x, y=y, r=r: smax(length(p[0] - x, p[2]) - r, np.abs(p[1] - y) - .175 + .05 * (1 - np.clip(length(p[0] - x, p[2]) / r, 0, 1)) ** 2, .13) + .006 * np.cos(np.arctan2(p[0] - x, p[2]) * 10), c, 0),
              (lambda p, x=x, y=y, r=r: length(length(p[0] - x, p[2]) - r + .006, p[1] - y) - .026, trim, 0)]
    P.append(egg(rows[-1][1] * 0 + .03, .955, 0, .055, .035, .055, rows[-1][3]))
    return {'Mesh': split(P, (-.52, -.05, -.52), (.52, 1.05, .52), .020, 2600)}


def armchair():
    c, l = hexc('#e8793e'), hexc('#f5a262')
    P = [slab(0, .24, 0, .50, .17, .42, c, .09), slab(0, .60, -.30, .46, .40, .15, c, .12), slab(0, .44, .07, .34, .09, .34, l, .07)]
    for s in (-1, 1):
        P += [slab(s * .47, .42, .03, .11, .20, .38, c, .09), ball(s * .40, .05, .32, .055, WOOD_D), (lambda p, s=s: length(length(p[0] - s * .47, p[1] - .51) - .075, p[2] - .41) - .018, l, 0)]
    P.append(slab(.06, .66, -.10, .17, .16, .07, YELLOW, .06, 0, 12, 'z'))
    return {'Mesh': split(P, (-.66, -.05, -.52), (.66, 1.06, .50), .021, 3600)}


def plant():
    P = [(lambda p: cone(mv(p, 0, 0, 0), .17, .24, .34, .03), hexc('#d8633f'), 0), (lambda p: cylinder(mv(p, 0, .33, 0), .26, .045, .02), hexc('#ee8a5c'), 0), egg(0, .36, 0, .20, .04, .20, hexc('#4a2f22'))]
    for i in range(9):
        a, out, h = i * 2.4, .16 + .16 * (i % 3) / 2, 1.0 - .10 * (i % 4)
        tip = (np.cos(a) * (out + .14), h * .86, np.sin(a) * (out + .14))
        P.append((lambda p, a=a, out=out, h=h, tip=tip: taper([(0, .34, 0), (np.cos(a) * out * .5, h * .72, np.sin(a) * out * .5), (np.cos(a) * out, h, np.sin(a) * out), tip], [.030, .075, .080, .018])(p), LEAF if i % 2 else LEAF_D, 0))
    return {'Mesh': split(P, (-.46, -.05, -.46), (.46, 1.12, .46), .021, 3200)}


def door(c, light):
    """Porta encostada na parede (z = 0), com a origem no chão. "Panel" gira em torno da dobradiça, em x = -DOOR."""
    frame = [slab(s * .60, .98, .02, .075, 1.03, .06, WOOD_L, .03) for s in (-1, 1)] + [slab(0, 2.0, .02, .675, .075, .06, WOOD_L, .03), slab(0, .02, .02, .60, .03, .06, WOOD_L, .01),
             slab(0, .98, .015, .56, .98, .018, hexc('#26305e'), .005)]
    x = DOOR
    panel = [slab(x, .98, .05, .515, .95, .035, c, .03)]
    for y, h in ((1.42, .34), (.50, .36)):
        for z in (.085, .015):
            panel += [slab(x, y, z, .38, h, .018, light, .02), slab(x, y, z + (.012 if z > .05 else -.012), .31, h - .07, .016, c, .02)]
    panel += [ball(x + .40, .95, .130, .055, GOLD), egg(x + .40, .95, .095, .075, .075, .022, GOLD)]
    return {'Mesh': split(frame, (-.74, -.05, -.10), (.74, 2.12, .16), .022, 1200, ground=False), 'Panel': split(panel, (-.05, -.02, -.06), (1.1, 2.0, .22), .022, 1800, ground=False)}


# ---------------------------------------------------------------- casa da Gaia

def castle(kind):
    """Obstáculo: blocos empilhados com um telhado de triângulo."""
    base, mid, roof = (hexc('#d65aa8'), hexc('#5bc8e8'), YELLOW) if kind == 1 else (hexc('#4fb0e0'), hexc('#f0a03c'), hexc('#e0569a'))
    P = [slab(0, .22, 0, .39, .22, .39, base, .05, 0, 6), slab(0, .58, 0, .29, .15, .29, mid, .05, 0, -9)]
    for t, s, y in ((6, .39, .20), (-9, .29, .58)):
        for q in (0, 90):
            local = lambda p, t=t, q=q: rot(rot(p, 'y', t), 'y', q)
            P.append((lambda p, l=local, s=s, y=y: smax(np.where(l(p)[1] > y, length(l(p)[0], l(p)[1] - y) - s * .34, np.maximum(np.abs(l(p)[0]) - s * .34, y - s * .40 - l(p)[1])), np.abs(np.abs(l(p)[2]) - s) - .014, .008), WHITE, 0))
    P.append((lambda p: smax(np.abs(p[2]) - .25, np.maximum(.72 - p[1], (np.abs(p[0]) * .86 + (p[1] - 1.05) * .74)), .035), roof, 0))
    P.append(star_in_front(0, .83, .255, .070, WHITE, .016))
    return {'Mesh': split(P, (-.52, -.05, -.52), (.52, 1.14, .52), .020, 2800)}


def moon_lamp():
    """Abajur de parede em forma de lua (z = 0 na parede)."""
    bite = lambda p: length(p[0] - .24, p[1] - .16) - .40
    moon = lambda p: smax(smax(length(p[0], p[1]) - .50, -bite(p), .05), np.abs(p[2] - .09) - .085, .05)
    P = [ball(-.30, 0, 0, .05, WOOD_D)]
    G = [(moon, hexc('#ffb3ee'), 0), egg(-.30, .10, .17, .060, .055, .02, hexc('#f58fdc')), egg(-.24, -.24, .17, .045, .045, .02, hexc('#f58fdc')), egg(-.36, -.08, .17, .035, .035, .02, hexc('#f58fdc'))]
    return {'Mesh': one(P, (-.4, -.1, -.1), (-.2, .1, .1), .03, 100, ground=False)['Mesh'], 'Glow': split(G, (-.6, -.6, -.05), (.6, .6, .25), .018, 1600, ground=False)}


def bunny():
    c, l = hexc('#f0a35e'), hexc('#fbd9b0')
    P = [egg(0, .24, 0, .18, .21, .16, c), egg(0, .23, .09, .11, .14, .09, l), egg(0, .53, .02, .165, .150, .145, c, .03), egg(0, .49, .150, .062, .045, .04, l), egg(0, .515, .192, .024, .018, .015, hexc('#c4524a')),
         ball(-.062, .565, .145, .020, BLACK), ball(.062, .565, .145, .020, BLACK)]
    for s in (-1, 1):
        ear = [(s * .07, .64, 0), (s * .11, .80, -.01), (s * (.10 if s < 0 else .22), .93, .01)]
        P += [(lambda p, e=ear: taper(e, [.045, .062, .040])(p), c, .02), (lambda p, e=[(x, y, z + .042) for x, y, z in ear]: taper(e, [.012, .034, .018])(p), PINK, 0),
              stick((s * .15, .35, .02), (s * .22, .21, .10), .052, c), stick((s * .10, .08, .05), (s * .15, .075, .25), .068, c), egg(s * .155, .080, .305, .045, .045, .022, l)]
    return {'Mesh': split(P, (-.36, -.05, -.24), (.36, 1.02, .38), .017, 3800)}


def rocket():
    body = lambda p: ellipsoid(mv(p, 0, .52, 0), .20, .50, .20)
    P = [(lambda p: smax(body(p), .14 - p[1], .02), WHITE, 0), (lambda p: smax(body(p) - .008, .74 - p[1], .01), RED, 0), (lambda p: smax(body(p) - .010, np.abs(p[1] - .24) - .035, .01), RED, 0),
         (lambda p: length(length(p[0], p[1] - .55) - .085, p[2] - .195) - .024, GOLD, 0), egg(0, .55, .185, .078, .078, .024, hexc('#6fd0f0'))]
    for i in range(4):
        P.append((lambda p, i=i: smax(np.abs(rot(p, 'y', 45 + 90 * i)[0]) - .030, np.maximum(np.maximum(-rot(p, 'y', 45 + 90 * i)[2] + .08, p[1] + rot(p, 'y', 45 + 90 * i)[2] * 1.05 - .50), .42 * rot(p, 'y', 45 + 90 * i)[2] - p[1] * .0 - .14), .02), ORANGE, 0))
    return {'Mesh': split(P, (-.38, -.05, -.38), (.38, 1.08, .38), .019, 2400)}


# ---------------------------------------------------------------- ruas

def trash_can():
    """Obstáculo da rua."""
    c, d = hexc('#46b39a'), hexc('#2c8673')
    side = lambda p: cone(mv(p, 0, .02, 0), .30, .37, .72, .03) + .010 * np.cos(np.arctan2(p[0], p[2]) * 14)
    P = [(side, c, 0), (lambda p: cylinder(mv(p, 0, .74, 0), .41, .045, .02), d, 0), egg(0, .77, 0, .37, .13, .37, c), (lambda p: length(length(p[0], p[1] - .885) - .085, p[2]) - .026, d, 0),
         (lambda p: cylinder(mv(p, 0, .07, 0), .325, .04, .02), d, 0), star_in_front(0, .42, .345, .105, WHITE, .03)]
    return {'Mesh': split(P, (-.5, -.05, -.5), (.5, 1.06, .5), .020, 2600)}


def crate():
    """Obstáculo da rua: dois caixotes de feira."""
    P = []
    for x, y, s, turn in ((0, .31, .37, 8), (.03, .80, .22, -16)):
        local = lambda p, x=x, y=y, turn=turn: rot(mv(p, x, y, 0), 'y', turn)
        h = .30 if s > .3 else .19
        P.append((lambda p, l=local, s=s, h=h: box(l(p), s - .03, h - .02, s - .03, .02), hexc('#8a4f28'), 0))
        for k in (-1, 0, 1):
            P.append((lambda p, l=local, s=s, h=h, k=k: smax(box(l(p), s, h * .27, s, .02) if False else box(mv(l(p), 0, k * h * .66, 0), s, h * .27, s, .025), 0 * p[0] - 1, .01), hexc('#e0a25c') if k else hexc('#eab673'), 0))
        for a in (-1, 1):
            for b in (-1, 1):
                P.append((lambda p, l=local, s=s, h=h, a=a, b=b: box(mv(l(p), a * s * .90, 0, b * s * .90), .055, h, .055, .02), hexc('#c07c3c'), 0))
    return {'Mesh': split(P, (-.54, -.05, -.54), (.54, 1.06, .54), .020, 3000)}


def streetlamp():
    P = [(lambda p: cylinder(mv(p, 0, .06, 0), .20, .07, .03), IRON, 0), (lambda p: cone(mv(p, 0, .10, 0), .13, .07, .30, .03), IRON_L, 0), stick((0, .1, 0), (0, 1.72, 0), .048, IRON), ball(0, .95, 0, .072, IRON_L),
         (lambda p: cylinder(mv(p, 0, 1.70, 0), .13, .035, .015), IRON_L, 0), (lambda p: cone(mv(p, 0, 2.10, 0), .25, .05, .18, .03), IRON, 0), ball(0, 2.32, 0, .055, IRON_L)]
    for i in range(4):
        a = np.pi / 4 + i * np.pi / 2
        P.append(stick((np.cos(a) * .115, 1.72, np.sin(a) * .115), (np.cos(a) * .185, 2.12, np.sin(a) * .185), .020, IRON))
    G = [(lambda p: cone(mv(p, 0, 1.73, 0), .105, .175, .37, .03), hexc('#ffcf6b'), 0)]
    return {'Mesh': split(P, (-.32, -.05, -.32), (.32, 2.42, .32), .022, 2600), 'Glow': split(G, (-.24, 1.6, -.24), (.24, 2.2, .24), .025, 500, ground=False)}


def house(kind):
    """Casinha com as janelas acesas."""
    wall, roof, w, h = (hexc('#6a78b8'), hexc('#c4573f'), .82, .98) if kind == 1 else (hexc('#b06a8e'), hexc('#3f6fa8'), .70, 1.28)
    P = [slab(0, h / 2, 0, w, h / 2, .55, wall, .04), (lambda p: smax(np.abs(p[2]) - .68, np.maximum(h - .06 - p[1], np.abs(p[0]) * .76 + (p[1] - h) * .65 - w * .86), .05), roof, 0),
         (lambda p: smax(np.abs(p[2]) - .56, np.maximum(h - .2 - p[1], np.abs(p[0]) * .76 + (p[1] - h) * .65 - w * .70), .03), wall, 0), slab(w * .52, h + .52, -.1, .10, .28, .10, hexc('#8a5a4a'), .02),
         slab(-w * .42 if kind == 1 else 0, .27, .56, .17, .28, .035, hexc('#e08a3c'), .03), ball((-w * .42 if kind == 1 else 0) + .10, .27, .61, .028, GOLD), slab(0, .025, .62, w * .9, .035, .12, hexc('#b9b4d8'), .02)]
    spots = [(w * .40, .50), (0, h + .22)] if kind == 1 else [(-w * .50, .92), (w * .50, .92), (0, h + .20)]
    G = []
    for x, y in spots:
        P += [slab(x, y, .57, .165, .185, .03, WHITE, .02)]
        G += [slab(x + a * .068, y + b * .078, .60, .055, .065, .02, hexc('#ffd06a'), .012) for a in (-1, 1) for b in (-1, 1)]
    return {'Mesh': split(P, (-1.05, -.05, -.75), (1.05, h + 1.0, .80), .030, 4200, ao_dist=.2), 'Glow': split(G, (-.8, .2, .5), (.8, h + .6, .7), .016, 1200, ground=False)}


def bush():
    P = [egg(0, .24, 0, .34, .27, .28, LEAF_D), egg(-.26, .17, .04, .22, .19, .20, LEAF, .03), egg(.27, .19, .02, .23, .21, .21, LEAF, .03), egg(.05, .34, .08, .22, .18, .18, LEAF, .03)]
    for x, y, z in ((-.18, .30, .22), (.12, .42, .22), (.32, .26, .20), (.0, .22, .29), (-.32, .22, .16)):
        P.append(ball(x, y, z, .040, hexc('#ffe9b0')))
    return {'Mesh': split(P, (-.56, -.05, -.36), (.56, .60, .40), .021, 2200, (.012, 9, 1))}


def bench():
    P = [slab(0, .36, .10 * k, .62, .030, .042, WOOD_L, .015) for k in (-1, 0, 1)] + [slab(0, .56 + .13 * k, -.20 - .03 * k, .62, .045, .025, WOOD_L, .015) for k in (0, 1)]
    for s in (-1, 1):
        P += [stick((s * .48, 0, .14), (s * .48, .34, .12), .035, IRON), stick((s * .48, 0, -.18), (s * .48, .74, -.27), .035, IRON), stick((s * .48, .33, .14), (s * .48, .33, -.18), .032, IRON)]
    return {'Mesh': split(P, (-.70, -.05, -.36), (.70, .82, .26), .018, 2200)}


def fence():
    P = [slab(0, y, -.02, .96, .040, .022, hexc('#d9d3ee'), .015) for y in (.20, .46)]
    for i in range(6):
        x = -.80 + .32 * i
        P.append((lambda p, x=x: smax(np.maximum(np.abs(p[0] - x) - .085, np.abs(p[2] - .02) - .028), np.maximum(-p[1], np.abs(p[0] - x) + p[1] - .72), .015), WHITE, 0))
    return {'Mesh': split(P, (-1.02, -.05, -.10), (1.02, .76, .10), .018, 2000)}


def mailbox():
    P = [stick((0, 0, 0), (0, .55, 0), .040, WOOD_D), (lambda p: smax(np.where(p[1] > .68, length(p[0], p[1] - .68) - .15, np.maximum(np.abs(p[0]) - .15, .54 - p[1])), np.abs(p[2]) - .22, .03), hexc('#e0523f'), 0),
         slab(0, .66, .222, .09, .018, .012, WHITE, .008), slab(.165, .78, -.02, .014, .085, .03, YELLOW, .01)]
    return {'Mesh': split(P, (-.24, -.05, -.28), (.24, .92, .28), .018, 1300)}


def hoop():
    """Cesta de basquete da rua: a bola de basquete vai parar aqui, e não no bandido."""
    P = [(lambda p: cylinder(mv(p, 0, .05, -.10), .18, .05, .02), IRON, 0), stick((0, 0, -.10), (0, 1.55, -.10), .050, IRON), slab(0, 1.68, 0, .44, .31, .030, WHITE, .02), slab(0, 1.58, .035, .15, .11, .010, RED, .01), slab(0, 1.58, .042, .115, .078, .010, WHITE, .01),
         (lambda p: length(length(p[0], p[2] - .24) - .185, p[1] - 1.47) - .024, ORANGE, 0)]
    for i in range(9):
        a = i * 2 * np.pi / 9
        for t in (-1, 1):
            P.append(stick((.18 * np.cos(a), 1.46, .24 + .18 * np.sin(a)), (.12 * np.cos(a + t * .7), 1.20, .24 + .12 * np.sin(a + t * .7)), .013, WHITE))
    return {'Mesh': split(P, (-.52, -.05, -.32), (.52, 2.06, .50), .019, 4600)}


# ---------------------------------------------------------------- objetos das cenas e das pistas

def basketball():
    def color(p):
        n = length(*p) + 1e-6
        x, y, z = p[0] / n, p[1] / n, p[2] / n
        seam = np.minimum(np.minimum(np.abs(x), np.abs(y)), np.minimum(np.abs(length(x - .95, y) - .72), np.abs(length(x + .95, y) - .72)))
        return np.where((seam < .045)[..., None], hexc('#4a2415'), hexc('#ee7b2c'))
    return {'Mesh': mesh([(lambda p: sphere(p, .16), color, 0)], (-.2, -.2, -.2), (.2, .2, .2), .0085, (.002, 9, 1), tris=5000, ground=False)}


def mug():
    """Caneca vazia, com o restinho de leite no fundo e a gota escorrida."""
    c = hexc('#6fc3d8')
    wall = lambda p: smax(np.abs(length(p[0], p[2]) - .155) - .020, np.abs(p[1] - .17) - .17, .015)
    P = [(wall, c, 0), (lambda p: cylinder(mv(p, 0, .03, 0), .155, .03, .012), c, 0), (lambda p: cylinder(mv(p, 0, .075, 0), .137, .012, .006), WHITE, 0), (lambda p: length(length(p[0] - .20, p[1] - .17) - .080, p[2]) - .024, c, 0),
         star_in_front(0, .17, .170, .070, YELLOW, .014), (lambda p: capsule(p, (-.10, .33, .145), (-.105, .20, .148), .016, .022), WHITE, 0)]
    return {'Mesh': split(P, (-.22, -.02, -.22), (.34, .40, .22), .0115, 2600)}


def pillow():
    P = [(lambda p: ellipsoid(mv(p, 0, .13, 0), .40, .13, .28) + .10 * np.clip(.0 - np.abs(np.abs(p[0]) - np.abs(p[2]) * 1.4), -.2, 0) * 0 - .02 * (np.abs(p[0]) > .30) * (np.abs(p[2]) > .19), hexc('#a9c7f5'), 0)]
    P += [star_on_top(-.12, .255, .04, .065, YELLOW, .02), star_on_top(.15, .250, -.05, .055, YELLOW, .02)]
    return {'Mesh': split(P, (-.46, -.05, -.34), (.46, .32, .34), .017, 1800)}


def scrap():
    """O pedaço rasgado do saco: fronha listrada com um remendo costurado. Deitado no chão."""
    r = np.random.RandomState(3)
    edge = [(.34 + r.uniform(-.075, .06)) for _ in range(15)]

    def flat(p):
        a = (np.arctan2(p[2], p[0]) / (2 * np.pi) % 1) * 15
        i = np.floor(a).astype(int) % 15
        e = np.array(edge)
        out = e[i] + (e[(i + 1) % 15] - e[i]) * (a - np.floor(a))
        wave = .018 * np.sin(p[0] * 13) * np.cos(p[2] * 9)
        return smax((length(p[0], p[2]) - out) * .8, np.abs(p[1] - .035 - wave) - .015, .01)
    stripes = lambda p: SACK + (hexc('#aab0ea') - SACK) * (np.sin((p[0] + p[2] * .25) * 26) > .25)[..., None]
    up = lambda p: (p[0], -p[2], p[1])
    P = [(flat, stripes, 0)]
    for f, c, k in patch((.02, .02, .060), 0, .135, .115, .016, .014):
        P.append((lambda p, f=f: f(up(p)), c, k))
    # A linha solta e o botão da fronha
    P += [(lambda p: polyline(p, [(.14, .06, -.10), (.24, .05, -.17), (.27, .04, -.27), (.35, .03, -.30)], .011), WHITE, 0), (lambda p: cylinder(mv(p, -.20, .06, .16), .045, .016, .008), WHITE, 0)]
    return {'Mesh': split(P, (-.46, -.03, -.46), (.46, .12, .46), .0115, 4200, None, ground=False)}


def cat():
    c, d, l = hexc('#e8924a'), hexc('#b9632a'), hexc('#fbe3c4')
    band = lambda p: c + (d - c) * (np.sin(p[1] * 26 + 2.2 * np.cos(p[0] * 7)) > .55)[..., None]
    P = [egg(0, .30, -.02, .23, .29, .21, band), egg(0, .27, .13, .13, .20, .08, l), egg(0, .68, .04, .235, .195, .195, band), egg(0, .61, .20, .095, .065, .055, l), egg(0, .640, .255, .026, .020, .015, hexc('#d8605c')),
         (lambda p: taper([(.15, .10, -.15), (.36, .09, -.10), (.44, .24, -.05), (.38, .40, -.03)], [.060, .058, .052, .044])(p), band, 0)]
    for s in (-1, 1):
        P += [(lambda p, s=s: smax(np.abs(p[2] - .02) - .035, np.maximum(np.abs(p[0] - s * .150) * .85 + (p[1] - .965) * .5, .74 - p[1]), .02), d, 0), egg(s * .090, .705, .205, .048, .056, .026, WHITE), egg(s * .090, .702, .226, .020, .044, .014, BLACK),
              stick((s * .11, .22, .13), (s * .11, .06, .17), .062, c), egg(s * .11, .045, .200, .070, .045, .070, l)]
        P += [stick((s * .10, .610 - .020 * k, .225), (s * .28, .625 - .045 * k, .200), .009, WHITE) for k in (0, 1)]
    return {'Mesh': split(P, (-.36, -.05, -.28), (.52, 1.0, .32), .0145, 5200)}


def sheep():
    """O carneirinho que o bandido conta, sem conseguir dormir. Vai dentro do balão."""
    wool, face = hexc('#fffaf0'), hexc('#5a4a5e')
    P = [egg(0, .02, 0, .25, .18, .12, wool)]
    for i in range(11):
        a = i * 2 * np.pi / 11
        P.append(ball(np.cos(a) * .24, .02 + np.sin(a) * .16, .02, .085, wool, .02))
    P += [ball(x, y, .10, .08, wool, .03) for x, y in ((-.12, .08), (.02, .10), (.10, -.03), (-.04, -.05))]
    P += [stick((x, -.12, .02), (x, -.30, .02), .034, face) for x in (-.15, -.05, .08, .18)]
    P += [egg(.31, .10, .07, .095, .115, .085, face), egg(.31, .21, .07, .10, .055, .08, wool, .02), egg(.21, .12, .08, .055, .028, .03, face), egg(.41, .12, .08, .055, .028, .03, face),
          ball(.285, .12, .155, .020, WHITE), ball(.345, .12, .155, .020, WHITE)]
    return {'Mesh': split(P, (-.36, -.36, -.16), (.50, .32, .22), .013, 2400, ground=False)}


def owl():
    c, d, l = hexc('#8a6aa8'), hexc('#66488a'), hexc('#ead9f5')
    P = [egg(0, .42, 0, .27, .40, .23, c), egg(0, .34, .12, .18, .26, .13, l), egg(0, .055, .06, .17, .05, .13, ORANGE)]
    for k in range(3):
        for i in range(3 - k % 2):
            P.append(egg((i - (2 - k % 2) / 2) * .105, .46 - .10 * k, .232 - .012 * k, .040, .034, .016, d))
    P.append((lambda p: taper([(0, .60, .235), (0, .53, .275)], [.036, .014])(p), ORANGE, 0))
    for s in (-1, 1):
        P += [egg(s * .100, .650, .165, .112, .112, .050, l), egg(s * .095, .650, .205, .070, .072, .028, YELLOW), egg(s * .088, .650, .226, .036, .040, .018, BLACK), ball(s * .088 + .012, .668, .240, .011, WHITE),
              (lambda p, s=s: taper([(s * .10, .74, .05), (s * .215, .925, .03)], [.070, .014])(p), d, 0), (lambda p, s=s: ellipsoid(rot(mv(p, s * .265, .40, -.01), 'z', s * 10), .062, .230, .150), d, 0)]
    return {'Mesh': split(P, (-.42, -.05, -.28), (.42, 1.0, .32), .0145, 5000)}


def phone():
    """Telefone de disco da Didi."""
    c = hexc('#e0483f')
    P = [(lambda p: smax(cone(p, .26, .15, .26, .04), -1 + 0 * p[0], .01), c, 0), (lambda p: cylinder(rot(mv(p, 0, .16, .155), 'x', 62), .105, .020, .010), WHITE, 0), (lambda p: cylinder(rot(mv(p, 0, .165, .165), 'x', 62), .045, .024, .010), c, 0),
         (lambda p: taper([(-.24, .30, 0), (-.16, .355, 0), (.16, .355, 0), (.24, .30, 0)], [.068, .040, .040, .068])(p), hexc('#b8322c'), 0)]
    return {'Mesh': split(P, (-.34, -.03, -.30), (.34, .44, .32), .0145, 2400)}


PLACES = {
    'patch_shag': lambda: patch_shag(hexc('#e9b93c'), hexc('#f7d977')),
    'cushions': lambda: cushions(1), 'cushions_2': lambda: cushions(2), 'armchair': armchair, 'plant': plant,
    'bed_didi': lambda: R.bed(hexc('#e8793e'), hexc('#ffd08a'), hexc('#f7b25c')), 'rug_didi': lambda: R.rug((hexc('#e0683c'), hexc('#2f8f9a'), hexc('#f2b84a'), hexc('#2f8f9a'), hexc('#e0683c'))),
    'door': lambda: door(hexc('#e8642c'), hexc('#f58a4c')), 'door_gaia': lambda: door(hexc('#7a5ad0'), hexc('#a088ea')),
    'castle': lambda: castle(1), 'castle_2': lambda: castle(2), 'moon_lamp': moon_lamp, 'bunny': bunny, 'rocket': rocket,
    'bed_gaia': lambda: R.bed(hexc('#c667b8'), hexc('#f0a8dc'), hexc('#e08ad0')), 'rug_gaia': lambda: R.rug((hexc('#6a4bc4'), hexc('#e08ad0'), hexc('#8a6ae0'), hexc('#f0b8e4'), hexc('#6a4bc4'))),
    'trash_can': trash_can, 'trash_can_2': crate, 'streetlamp': streetlamp, 'house': lambda: house(1), 'house_2': lambda: house(2), 'bush': bush, 'bench': bench, 'fence': fence, 'mailbox': mailbox, 'hoop': hoop,
    'basketball': basketball, 'mug': mug, 'pillow': pillow, 'scrap': scrap, 'cat': cat, 'owl': owl, 'sheep': sheep, 'phone': phone}
