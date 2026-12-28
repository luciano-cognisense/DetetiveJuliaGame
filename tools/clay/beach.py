"""O Mundo 2, O Mistério da Bota: o deque, as pedras, o calçadão e a praia, mais o cachorro, o pai, a mulher e o vendedor.

Cada lugar tem os seus obstáculos (dois modelos, o segundo com "_2"), que nunca aparecem como enfeite: barris e cordas no
deque, pedras escuras nas pedras, vasos no calçadão, castelos de areia e boias na praia.
As cores e as formas vêm dos desenhos do episódio.
"""
import numpy as np

import julia as J
from friends import _hair_mesh, colors, person, straight_hair
from julia import INK, box, skull, taper
from props import ball, egg, one, slab, stick
from room import _sole, split, star_in_front, star_on_top, BLACK, BLUE, CREAM, GOLD, GREEN, NAVY, ORANGE, PINK, RED, TEAL, WHITE, WOOD, WOOD_D, WOOD_L, YELLOW
from sdf import *

SAND, SAND_D, SAND_L = hexc('#eebd6e'), hexc('#c98d45'), hexc('#fbdc9c')
STONE, STONE_D, STONE_L = hexc('#b9824c'), hexc('#8a5a31'), hexc('#dba768')
SLATE, SLATE_D, SLATE_L = hexc('#5f6f86'), hexc('#3f4c63'), hexc('#8b9bb0')
LEATHER, LEATHER_D, SOLE = hexc('#99492a'), hexc('#652c17'), hexc('#35190f')
FUR, FUR_D, FUR_L, SADDLE = hexc('#c9803a'), hexc('#9a5a24'), hexc('#eab36c'), hexc('#5c3a22')
CONCRETE, CONCRETE_D = hexc('#d9cdb8'), hexc('#b3a68f')
LEAF, LEAF_D, LEAF_L = hexc('#6da83a'), hexc('#3f7f35'), hexc('#9ccb4f')
ROPE, ROPE_D = hexc('#e6c48a'), hexc('#b98d50')
SEA_L, FOAM = hexc('#8fdcea'), hexc('#f4fdff')


def striped(d, side, a, b):
    """A mesma forma em gomos de duas cores, cada cor uma peça, para a emenda ficar nítida. side(p) > 0 é a cor b."""
    return [(lambda p: np.maximum(d(p), side(p)), a, 0), (lambda p: np.maximum(d(p), -side(p)), b, 0)]


# ---------------------------------------------------------------- obstáculos

def barrel():
    """Deque: barril de peixe com aros."""
    side = lambda p: smax(length(p[0], p[2]) - .34 - .075 * (1 - ((p[1] - .42) / .42) ** 2), np.abs(p[1] - .42) - .42, .03)
    staves = lambda p: hexc('#1f7f92') + (hexc('#36a3b0') - hexc('#1f7f92')) * (np.floor((np.arctan2(p[0], p[2]) / (2 * np.pi) + .5) * 14) % 2)[..., None]
    P = [(side, staves, 0)] + [(lambda p, y=y: smax(side(p) - .016, np.abs(p[1] - y) - .042, .012), hexc('#f2c14a'), 0) for y in (.16, .68)]
    P += [(lambda p: cylinder(mv(p, 0, .845, 0), .295, .02, .01), hexc('#d99a58'), 0), (lambda p: cylinder(mv(p, 0, .872, 0), .06, .02, .01), WOOD_D, 0)]
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, .95, .48), .020, 2600)}


def bollard():
    """Deque: cabeço de amarração, com a corda enrolada."""
    P = [(lambda p: cylinder(mv(p, 0, .06, 0), .40, .06, .03), SLATE_D, 0), (lambda p: cylinder(mv(p, 0, .40, 0), .21, .38, .04), hexc('#d8483c'), 0), (lambda p: smax(length(p[0], p[2]) - .315, np.abs(p[1] - .80) - .085, .06), hexc('#d8483c'), 0),
         (lambda p: cylinder(mv(p, 0, .895, 0), .18, .02, .01), WHITE, 0)]
    for i, y in enumerate((.20, .31, .42, .53)):
        P.append((lambda p, y=y, i=i: length(length(p[0], p[2]) - .245, p[1] - y - .03 * np.sin(np.arctan2(p[0], p[2]) + i)) - .058, lambda p: ROPE + (ROPE_D - ROPE) * (np.sin(np.arctan2(p[0], p[2]) * 26 + p[1] * 60) > .3)[..., None], 0))
    P.append((lambda p: taper([(.24, .20, .10), (.36, .10, .20), (.26, .13, .34), (.06, .14, .38)], [.055, .052, .050, .045])(p), ROPE, 0))
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, 1.0, .48), .020, 2800)}


def boulder(kind):
    """Pedras: rocha escura e molhada, com cracas. A cor separa do platô, que é cor de areia."""
    r = np.random.RandomState(kind)
    lumps_ = [(0, .30, 0, .42, .38, .40), (.10, .58, -.03, .27, .24, .26), (-.20, .22, .14, .24, .24, .24)] if kind == 1 else [(0, .26, 0, .43, .32, .41), (-.10, .56, -.02, .25, .27, .24), (.20, .24, .13, .23, .28, .24)]

    def wet(p):
        t = np.clip(p[1] * 1.15 + .12 * np.sin(p[0] * 9 + p[2] * 7), 0, 1)[..., None]
        moss = np.clip((np.sin(p[0] * 6.3 + kind) * np.sin(p[2] * 7.1 + 1) + p[1] * .3 - .62) * 3, 0, .55)[..., None]
        return (SLATE_D * (1 - t) + SLATE_L * t) * (1 - moss) + hexc('#5f9a4c') * moss
    P = [(lambda p, e=e: ellipsoid(mv(p, *e[:3]), *e[3:]), wet, .07 if i else 0) for i, e in enumerate(lumps_)]
    # Cracas em dois montinhos, um de cada lado, para a pedra não ganhar cara
    for side, count in ((-1, 5), (1, 3)):
        for i in range(count):
            a, y = side * .95 + r.uniform(-.28, .28), .16 + .05 * i + r.uniform(-.04, .04)
            k = r.uniform(.026, .044)
            out = np.sqrt(max(.1, 1 - ((y - .28) / .4) ** 2))
            P.append(egg(np.sin(a) * .42 * out, y, np.cos(a) * .40 * out, k, k, k, hexc('#efe6d2')))
    return {'Mesh': split(P, (-.54, -.05, -.54), (.54, .95, .54), .022, 2600, (.014, 6, kind))}


def planter(kind):
    """Calçadão: vaso de concreto com flores, ou com uma bola podada."""
    pot = lambda p: smax(cone(p, .30, .40, .44, .04), -cylinder(mv(p, 0, .46, 0), .33, .08, .02), .02)
    P = [(pot, CONCRETE, 0), (lambda p: length(length(p[0], p[2]) - .385, p[1] - .43) - .050, CONCRETE_D, 0), egg(0, .42, 0, .33, .06, .33, hexc('#5a3a24'))]
    if kind == 1:
        P += [egg(0, .56, 0, .30, .20, .30, LEAF_D), egg(-.16, .60, .10, .17, .15, .16, LEAF, .03), egg(.17, .60, .08, .17, .16, .16, LEAF, .03)]
        for x, y, z in ((-.20, .74, .14), (.0, .76, .20), (.21, .74, .12), (-.06, .82, -.05), (.14, .82, -.08), (-.28, .62, .20), (.27, .60, .21), (.04, .62, .31)):
            P += [egg(x, y, z, .068, .055, .068, hexc('#f2543f')), ball(x, y + .03, z + .035, .026, YELLOW)]
    else:
        P += [stick((0, .42, 0), (0, .60, 0), .05, WOOD_D), (lambda p: sphere(mv(p, 0, .74, 0), .285) + .012 * np.sin(p[0] * 26) * np.sin(p[1] * 24) * np.sin(p[2] * 25), lambda p: LEAF_D + (LEAF_L - LEAF_D) * np.clip((p[1] - .5) * 1.7, 0, 1)[..., None], 0)]
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, 1.08, .48), .020, 2800)}


def sandcastle():
    """Praia: castelo de areia com bandeirinha."""
    tone = lambda p: hexc('#e9ae52') + (hexc('#ffdc8c') - hexc('#e9ae52')) * np.clip(p[1] * 1.2, 0, 1)[..., None]
    P = [(lambda p: smax(cone(p, .46, .38, .26, .05), -1 + 0 * p[0], .01), tone, 0), (lambda p: cone(mv(p, 0, .22, 0), .25, .20, .40, .03), tone, .03)]
    for i in range(4):
        a = np.pi / 4 + i * np.pi / 2
        x, z = np.cos(a) * .31, np.sin(a) * .31
        P += [(lambda p, x=x, z=z: cone(mv(p, x, .1, z), .135, .11, .34, .02), tone, .02), (lambda p, x=x, z=z: cone(mv(p, x, .43, z), .135, .01, .17, .02), hexc('#e8604a'), 0)]
    for i in range(6):
        a = i * np.pi / 3
        P.append(slab(np.cos(a) * .185, .655, np.sin(a) * .185, .050, .045, .050, hexc('#ffdc8c'), .015, 0, -np.degrees(a)))
    P += [(lambda p: smax(np.where(p[1] > .15, length(p[0], p[1] - .15) - .085, np.abs(p[0]) - .085), np.abs(p[2] - .41) - .05, .01), hexc('#6b431d'), 0), stick((0, .6, 0), (0, 1.0, 0), .018, WHITE),
          (lambda p: smax(np.maximum(-p[0], np.abs(p[1] - .92) * 1.0 + p[0] * .45 - .085), np.abs(p[2]) - .018, .006), BLUE, 0)]
    return {'Mesh': split(P, (-.52, -.05, -.52), (.52, 1.06, .52), .019, 3400)}


def floats():
    """Praia: boias empilhadas."""
    P = []
    for i, (y, R, r, a, b) in enumerate(((.15, .30, .155, RED, WHITE), (.43, .28, .145, YELLOW, BLUE), (.69, .25, .130, TEAL, WHITE))):
        x = (.0, .03, -.02)[i]
        P += striped(lambda p, x=x, y=y, R=R, r=r: length(length(p[0] - x, p[2]) - R, p[1] - y) - r, lambda p, i=i: np.sin(np.arctan2(p[0], p[2]) * 4 + i * 1.6) * .07, a, b)
    return {'Mesh': split(P, (-.52, -.05, -.52), (.52, .90, .52), .020, 3600)}


def cooler():
    """Caixa de isopor: o bloco que a Júlia empurra."""
    P = [slab(0, .30, 0, .40, .30, .40, hexc('#3f9fe0'), .06), slab(0, .30, 0, .412, .075, .412, WHITE, .03), slab(0, .67, 0, .425, .085, .425, WHITE, .05), slab(0, .765, 0, .27, .025, .27, hexc('#d6e6f2'), .02)]
    for s in (-1, 1):
        P += [slab(s * .415, .50, 0, .028, .035, .15, hexc('#d6e6f2'), .02)]
    P += [(lambda p: smax(np.abs(length(p[0], p[1] - .30) - .0) - .055, np.abs(p[2] - .415) - .015, .006), hexc('#3f9fe0'), 0)]
    return {'Mesh': split(P, (-.5, -.05, -.5), (.5, .86, .5), .021, 2600)}


# ---------------------------------------------------------------- chão que segura

def patch_mat():
    """Deque: tapete de sisal."""
    P = [(lambda p: box(mv(p, 0, .03, 0), .455, .035, .455, .03), lambda p: hexc('#c98a3e') + (hexc('#f0c878') - hexc('#c98a3e')) * (.5 + .5 * np.sin(p[0] * 52) * np.sin(p[2] * 52))[..., None], 0)]
    for s in (-1, 1):
        P += [slab(0, .055, s * .34, .455, .030, .045, TEAL, .015), slab(s * .455, .03, 0, .03, .035, .44, TEAL, .02)]
    return {'Mesh': split(P, (-.52, -.03, -.52), (.52, .13, .52), .018, 1600)}


def patch_sand():
    """Pedras: um banquinho de areia seca."""
    a = lambda p: np.arctan2(p[2], p[0])
    rake = lambda p: .5 + .5 * np.sin(p[2] * 42 + 1.6 * np.sin(p[0] * 7))
    P = [(lambda p: smax((length(p[0], p[2]) - .465 - .022 * np.sin(a(p) * 5 + .6) - .014 * np.sin(a(p) * 9)) * .5, p[1] - .10 + .20 * (p[0] ** 2 + p[2] ** 2) - .008 * rake(p), .04), lambda p: SAND_L + (hexc('#eec77c') - SAND_L) * (1 - rake(p))[..., None] * .8, 0)]
    P += [egg(.22, .085, .16, .060, .035, .055, hexc('#f58a78')), egg(-.20, .09, -.14, .045, .03, .045, WHITE)]
    return {'Mesh': split(P, (-.54, -.03, -.54), (.54, .18, .54), .022, 1100)}


def patch_towel():
    """Praia: toalha listrada."""
    P = striped(lambda p: box(mv(p, 0, .035 + .010 * np.sin(p[0] * 9) * np.cos(p[2] * 7), 0), .46, .032, .43, .025), lambda p: np.sin(p[0] * np.pi / .153 + np.pi / 2) * .045, hexc('#f0604c'), WHITE)
    P += [stick((-.42 + .105 * i, .025, s * .43), (-.42 + .105 * i, .015, s * .50), .018, WHITE) for i in range(9) for s in (-1, 1)]
    return {'Mesh': split(P, (-.52, -.03, -.54), (.52, .12, .54), .017, 1500)}


# ---------------------------------------------------------------- enfeites

def bike():
    """A bicicleta rosa da Júlia, com cestinha e rodinhas. A frente aponta para +X."""
    pink, dark, tire = hexc('#f0708c'), hexc('#c94a68'), hexc('#3c2c2a')
    P = []
    for x in (-.36, .36):
        P += [(lambda p, x=x: length(length(p[0] - x, p[1] - .23) - .185, p[2]) - .036, tire, 0), (lambda p, x=x: length(length(p[0] - x, p[1] - .23) - .150, p[2]) - .014, pink, 0), ball(x, .23, 0, .032, dark)]
        P += [stick((x, .23, 0), (x + .15 * np.cos(k * np.pi / 4), .23 + .15 * np.sin(k * np.pi / 4), 0), .0075, CREAM) for k in range(8)]
    P += [stick(a, b, .025, pink) for a, b in (((-.36, .23, 0), (-.05, .24, 0)), ((-.36, .23, 0), (-.15, .47, 0)), ((-.05, .24, 0), (-.17, .56, 0)), ((-.05, .24, 0), (.24, .52, 0)), ((-.13, .43, 0), (.24, .55, 0)), ((.36, .23, 0), (.22, .66, 0)))]
    P += [egg(-.19, .60, 0, .115, .035, .070, hexc('#b8743c')), stick((.22, .66, 0), (.19, .74, 0), .022, pink), stick((.18, .75, -.17), (.18, .75, .17), .019, hexc('#b9b4b0')), stick((.18, .75, .12), (.15, .75, .20), .027, dark), stick((.18, .75, -.12), (.15, .75, -.20), .027, dark),
          (lambda p: cylinder(rot(mv(p, -.05, .24, 0), 'x', 90), .055, .022, .01), dark, 0), stick((-.05, .24, .03), (.01, .16, .07), .014, tire), slab(.01, .155, .095, .04, .012, .035, tire, .01), stick((-.05, .24, -.03), (-.11, .32, -.07), .014, tire), slab(-.11, .325, -.095, .04, .012, .035, tire, .01)]
    basket = lambda p: smax(box(mv(p, .36, .60, 0), .095, .085, .115, .02), -box(mv(p, .36, .65, 0), .075, .10, .095, .02), .008)
    P += [(basket, hexc('#f7a0b0'), 0), slab(.36, .60, .117, .05, .012, .006, WHITE, .004), slab(.457, .60, 0, .006, .012, .06, WHITE, .004)]
    for s in (-1, 1):
        P += [stick((-.36, .23, s * .03), (-.36, .10, s * .15), .013, hexc('#b9b4b0')), (lambda p, s=s: cylinder(rot(mv(p, -.36, .072, s * .17), 'x', 90), .072, .022, .012), tire, 0)]
    return {'Mesh': split(P, (-.62, -.05, -.24), (.62, .84, .24), .0125, 9000, None)}


def railing():
    """Guarda-corpo do deque, com 2 unidades de largura; emenda com o vizinho."""
    P = [slab(0, .74, 0, 1.03, .050, .085, hexc('#b9743a'), .025), slab(0, .44, 0, 1.03, .045, .030, hexc('#9a5a2a'), .015), slab(0, .20, 0, 1.03, .045, .030, hexc('#9a5a2a'), .015)]
    P += [slab(-1.0, .36, 0, .070, .38, .070, hexc('#a8652f'), .025)]
    return {'Mesh': split(P, (-1.12, -.05, -.12), (1.08, .84, .12), .022, 1300)}


def ring_stand():
    """Boia salva-vidas em um poste."""
    P = [stick((0, 0, -.05), (0, 1.12, -.05), .050, WHITE), egg(0, .02, -.05, .16, .07, .14, WOOD_D), ball(0, 1.15, -.05, .062, RED),
         *striped(lambda p: length(length(p[0], p[1] - .72) - .24, p[2] - .05) - .082, lambda p: np.cos(np.arctan2(p[0], p[1] - .72) * 4) * .06, WHITE, RED)]
    return {'Mesh': split(P, (-.36, -.05, -.24), (.36, 1.24, .20), .018, 2600)}


def seagull():
    P = [egg(0, .33, -.02, .135, .130, .215, WHITE), egg(0, .36, -.20, .07, .05, .13, hexc('#51606f'), .03), egg(0, .56, .12, .098, .098, .098, WHITE, .05), stick((0, .40, .06), (0, .54, .11), .075, WHITE, .04),
         (lambda p: taper([(0, .545, .20), (0, .54, .30), (0, .515, .345)], [.034, .024, .010])(p), ORANGE, 0), ball(-.050, .590, .195, .0195, BLACK), ball(.050, .590, .195, .0195, BLACK)]
    for s in (-1, 1):
        P += [(lambda p, s=s: ellipsoid(rot(mv(p, s * .125, .35, -.05), 'x', -10), .035, .085, .19), hexc('#a9bccb'), 0), egg(s * .115, .34, -.235, .025, .035, .07, hexc('#51606f')),
              stick((s * .055, .22, 0), (s * .06, .03, .02), .015, ORANGE), egg(s * .06, .015, .055, .042, .014, .055, ORANGE)]
    return {'Mesh': split(P, (-.22, -.03, -.38), (.22, .70, .38), .0135, 3400)}


def gull_fly():
    P = [egg(0, 0, 0, .055, .05, .125, WHITE), ball(0, .02, .125, .045, WHITE, .02), (lambda p: capsule(p, (0, .015, .16), (0, .005, .205), .014, .005), ORANGE, 0), egg(0, .005, -.13, .04, .014, .06, hexc('#d5dfe8'), .02)]
    W = [(lambda p: taper([(0, 0, .01), (.16, .02, .03), (.34, .0, -.05)], [.05, .042, .012])((p[0], p[1] * 2.6, p[2])) * .6, WHITE, 0), (lambda p: capsule((p[0], p[1] * 2.0, p[2]), (.27, .012, -.01), (.36, 0, -.055), .032, .012) * .6, hexc('#51606f'), 0)]
    return {'Mesh': split(P, (-.08, -.08, -.22), (.08, .09, .24), .011, 500, None, ground=False, ao_dist=.05), 'Wing': split(W, (-.07, -.06, -.12), (.42, .07, .12), .011, 420, None, ground=False, ao_dist=.05)}


def crab():
    c, d = hexc('#ef5a3c'), hexc('#c23c28')
    P = [egg(0, .20, 0, .235, .145, .165, c), egg(0, .17, .10, .15, .07, .085, hexc('#ffb08c'))]
    for s in (-1, 1):
        P += [stick((s * .075, .30, .06), (s * .085, .42, .08), .020, c), ball(s * .087, .45, .085, .052, WHITE), ball(s * .083, .455, .125, .026, BLACK)]
        P += [(lambda p, s=s: taper([(s * .20, .22, .06), (s * .33, .26, .12), (s * .36, .40, .14)], [.036, .036, .05])(p), c, 0)]
        P += [(lambda p, s=s: smax(ellipsoid(mv(p, s * .36, .50, .15), .095, .115, .06), -capsule(p, (s * .33, .53, .15), (s * .29, .68, .15), .018, .05), .01), c, 0)]
        P += [(lambda p, s=s, k=k: taper([(s * .19, .15, -.05 * k), (s * .32, .17, .02 - .09 * k), (s * .37, .015, .04 - .11 * k)], [.028, .024, .012])(p), d, 0) for k in (0, 1, 2)]
    P.append((lambda p: capsule(p, (-.05, .20, .178), (.05, .20, .178), .012), INK, 0))
    return {'Mesh': split(P, (-.50, -.03, -.30), (.50, .66, .28), .0145, 3800)}


def starfish():
    P = [(lambda p: smax((length(p[0], p[2]) - .195 - .105 * np.cos(np.arctan2(p[0], p[2]) * 5)) * .7, np.abs(p[1] - .02) - .055 + .16 * length(p[0], p[2]), .03), hexc('#f2734c'), 0)]
    P += [ball(np.sin(a) * r, .075 - .16 * r, np.cos(a) * r, .017, hexc('#ffd6a6')) for a in np.arange(5) * 2 * np.pi / 5 for r in (.06, .13, .20)] + [ball(0, .078, 0, .020, hexc('#ffd6a6'))]
    return {'Mesh': split(P, (-.40, -.03, -.40), (.40, .12, .40), .0145, 1400)}


def shells():
    def fan(x, z, r, c, l):
        q = lambda p: mv(p, x, 0, z)
        ang = lambda p: np.arctan2(q(p)[0], q(p)[2] + r * .6)
        return (lambda p: smax(ellipsoid(q(p), r, r * .62, r * .92), -.0 - p[1], .01) + .010 * np.cos(ang(p) * 15), lambda p: c + (l - c) * (np.cos(ang(p) * 15) > .1)[..., None], 0)
    P = [fan(-.10, .02, .17, hexc('#f58a9c'), hexc('#ffd3d6')), fan(.17, .10, .105, hexc('#f2b04e'), hexc('#fff0cf')), (lambda p: taper([(.10, .045, -.17), (.0, .055, -.20), (-.13, .03, -.21)], [.062, .040, .010])(p), hexc('#e9d9f0'), 0)]
    return {'Mesh': split(P, (-.32, -.03, -.30), (.32, .16, .26), .0125, 1600)}


def tide_pool():
    """Pocinha entre as pedras, com uma estrela no fundo."""
    a = lambda p: np.arctan2(p[2], p[0])
    blob = lambda p, s: (length(p[0] / 1.25, p[2]) - s * (1 + .10 * np.sin(a(p) * 3 + 1))) * .8
    P = [(lambda p: smax(blob(p, .50), np.abs(p[1]) - .028, .015), lambda p: hexc('#35b3c9') + (SEA_L - hexc('#35b3c9')) * np.clip(np.sin(length(p[0] / 1.2, p[2]) * 24) * 2 - 1, 0, 1)[..., None], 0)]
    for i in range(13):
        t = i * 2 * np.pi / 13
        k = .50 * (1 + .10 * np.sin(t * 3 + 1)) + .05
        P.append(egg(np.cos(t) * k * 1.25, .045, np.sin(t) * k, .115 + .02 * np.sin(i * 2.1), .085, .10, STONE_D if i % 3 else STONE_L))
    P.append((star_on_top(.12, .035, .05, .10, hexc('#ff8a5c'), .012)))
    return {'Mesh': split(P, (-.88, -.03, -.72), (.88, .16, .72), .022, 2400)}


def seaweed():
    P = []
    for i in range(9):
        t, h = i * 2.4, .30 + .16 * (i % 3) / 2
        x, z = np.cos(t) * .14, np.sin(t) * .10
        P.append((lambda p, x=x, z=z, h=h, i=i: taper([(x, 0, z), (x * 1.3 + .05 * np.sin(i), h * .45, z * 1.2), (x * 1.5 - .05 * np.sin(i), h * .8, z * 1.3), (x * 2.0 + .03, h, z * 1.6)], [.036, .046, .036, .010])(p), hexc('#3f8f5a') if i % 2 else hexc('#6fb65a'), 0))
    return {'Mesh': split(P, (-.36, -.03, -.30), (.38, .56, .30), .017, 1700)}


def coco_cart():
    """O carrinho de coco do calçadão."""
    P = [slab(0, .50, 0, .48, .20, .27, hexc('#f0b440'), .03), slab(0, .72, 0, .52, .030, .31, WOOD_L, .015), slab(0, .50, .275, .30, .085, .012, WHITE, .01), stick((-.30, .72, -.12), (-.30, 1.62, -.12), .026, WHITE),
         (lambda p: smax(smax(sphere(mv(p, -.12, .86, -.05), .80), 1.36 - p[1], .02), -sphere(mv(p, -.12, .80, -.05), .80), .012), hexc('#4fa04a'), 0), ball(-.12, 1.69, -.05, .040, WHITE)]
    for x in (-.32, .32):
        P += [(lambda p, x=x, z=z: length(length(p[0] - x, p[1] - .20) - .155, p[2] - z) - .032, BLACK, 0) for z in (.28,)] + [ball(x, .20, .28, .035, hexc('#b9b4b0'))] + [stick((x - .14 * np.cos(k), .20 - .14 * np.sin(k), .28), (x + .14 * np.cos(k), .20 + .14 * np.sin(k), .28), .010, hexc('#b9b4b0')) for k in (0, np.pi / 3, 2 * np.pi / 3)]
    for x, z in ((.0, .08), (.22, .12), (.38, -.05), (.12, -.12)):
        P += [ball(x, .85, z, .115, hexc('#6fb03c')), (lambda p, x=x, z=z: smax(sphere(mv(p, x, .85, z), .118), .915 - p[1], .01), hexc('#fbf3dc'), 0)]
    P[4:5] = striped(P[4][0], lambda p: np.sin(np.arctan2(p[0] + .12, p[2] + .05) * 5) * .08, hexc('#4fa04a'), hexc('#b9dd6c'))
    # A letra não: um coco pintado na placa
    P += [ball(0, .50, .275, .060, hexc('#6fb03c')), egg(0, .535, .310, .035, .020, .02, WHITE)]
    return {'Mesh': split(P, (-.80, -.05, -.62), (.62, 1.76, .60), .025, 6000, ao_dist=.2)}


def parasol():
    P = [stick((0, 0, 0), (0, 1.42, 0), .030, WHITE), egg(0, .02, 0, .20, .07, .20, SAND_L), ball(0, 1.50, 0, .045, WHITE)]
    dome = lambda p: smax(smax(sphere(mv(p, 0, .72, 0), .78), 1.12 - p[1] - .02 * np.cos(np.arctan2(p[0], p[2]) * 8), .02), -sphere(mv(p, 0, .66, 0), .78), .015)
    P += striped(dome, lambda p: np.sin(np.arctan2(p[0], p[2]) * 4) * .10, hexc('#f0604c'), hexc('#fff3dc'))
    return {'Mesh': split(P, (-.76, -.05, -.76), (.76, 1.58, .76), .025, 4200, ao_dist=.2)}


def beach_ball():
    q = lambda p: rot(mv(p, 0, .27, 0), 'x', 35)
    ang = lambda p: np.arctan2(q(p)[0], q(p)[2])
    whole = lambda p: sphere(mv(p, 0, .27, 0), .28)
    P = [(lambda p: np.maximum(whole(p), np.minimum(-np.sin(ang(p) * 3) * .09, .256 - np.abs(q(p)[1]))), WHITE, 0)]
    for i, c in enumerate((RED, YELLOW, BLUE)):
        far = lambda p, i=i: np.abs((ang(p) - np.pi / 2 - i * np.pi * 2 / 3 + np.pi) % (2 * np.pi) - np.pi) - np.pi / 3
        P.append((lambda p, far=far: np.maximum(whole(p), np.maximum(np.maximum(np.sin(ang(p) * 3) * .09, far(p) * .2), np.abs(q(p)[1]) - .256)), c, 0))
    return {'Mesh': split(P, (-.34, -.05, -.34), (.34, .6, .34), .0135, 4200)}


def surfboard():
    """Prancha fincada na areia."""
    q = lambda p: rot(mv(p, 0, .62, 0), 'z', 7)
    flat = lambda p: smax((length(q(p)[0] / .22, q(p)[1] / .66) - 1) * .19, np.abs(q(p)[2] - .10 * q(p)[1] ** 2) - .022, .022)
    P = [(flat, hexc('#38b6c4'), 0), (lambda p: smax(flat(p) - .006, np.abs(q(p)[0]) - .022, .005), WHITE, 0), (lambda p: smax(flat(p) - .006, np.abs(q(p)[1] - .28 - .5 * np.abs(q(p)[0])) - .045, .005), YELLOW, 0), egg(0, .02, 0, .26, .08, .18, SAND_L)]
    return {'Mesh': split(P, (-.36, -.05, -.24), (.36, 1.32, .24), .018, 2400)}


def bucket():
    P = [(lambda p: smax(cone(p, .13, .19, .28, .02), -cone(mv(p, 0, .05, 0), .11, .175, .30, .02), .01), hexc('#ef5a7c'), 0), (lambda p: length(length(p[0], p[2]) - .190, p[1] - .275) - .020, hexc('#ffb0c0'), 0), star_in_front(0, .15, .165, .060, YELLOW, .02), egg(0, .25, 0, .15, .05, .15, SAND),
         (lambda p: polyline(p, [(-.19, .27, 0), (-.17, .36, .10), (0, .40, .15), (.17, .36, .10), (.19, .27, 0)], .014), WHITE, 0), stick((.30, .03, .16), (.24, .045, -.10), .022, BLUE), (lambda p: ellipsoid(rot(mv(p, .32, .035, .22), 'y', 13), .07, .025, .095), BLUE, 0)]
    return {'Mesh': split(P, (-.26, -.03, -.24), (.42, .44, .34), .0145, 2600)}


def stall():
    """A barraca de brinquedos da praia, com as galinhas de borracha penduradas. O vendedor fica em (0, 0, -0,25)."""
    stripes = [hexc('#7fae3c'), hexc('#ffc838'), hexc('#7fae3c'), hexc('#ffc838'), hexc('#e8653a'), hexc('#3f9fc0')]
    P = [slab(0, .36, .30, 1.15, .36, .05, WOOD_D, .02), slab(0, .75, .26, 1.25, .045, .22, WOOD_L, .02), slab(0, 1.1, -.72, 1.15, 1.1, .03, hexc('#7cc4cc'), .02)]
    P += [slab(-1.0 + .4 * i, .36, .345, .192, .34, .03, stripes[i], .015) for i in range(6)]
    P += [slab(s * 1.16, h, z, .050, h, .050, WOOD, .02) for s in (-1, 1) for z, h in ((.28, 1.0), (-.68, 1.17))]
    slope = lambda p: (p[1] - 2.42) + .42 * (p[2] + .72) * .9
    for i in range(7):
        x = -1.17 + .39 * i
        c = stripes[(i * 1) % 2] if i < 5 else (hexc('#e8653a') if i % 2 else hexc('#ffc838'))
        P.append((lambda p, x=x: smax(smax(np.abs(slope(p)) - .035, np.abs(p[0] - x) - .195, .012), np.maximum(-p[2] - .80, p[2] - .62), .02) * .9, c, 0))
        P.append((lambda p, x=x: smax(np.where(p[1] > 1.82, np.abs(p[0] - x) - .195, length(p[0] - x, p[1] - 1.82) - .195), np.maximum(np.abs(p[2] - .63) - .025, p[1] - 1.96), .012), c, 0))
    # Brinquedos no balcão
    P += [ball(-.92, .93, .22, .13, hexc('#ef5a3c')), (lambda p: smax(sphere(mv(p, -.92, .93, .22), .134), np.abs(p[0] + .92) - .035, .01), WHITE, 0), (lambda p: cone(mv(p, .86, .79, .22), .085, .125, .20, .02), BLUE, 0), (lambda p: cone(mv(p, .60, .79, .26), .070, .105, .17, .02), hexc('#ef7fae'), 0),
          *striped(lambda p: length(length(p[0] - .98, p[1] - .42) - .15, p[2] - .42) - .060, lambda p: np.sin(np.arctan2(p[0] - .98, p[1] - .42) * 4) * .04, RED, WHITE)]
    return {'Mesh': split(P, (-1.45, -.05, -.86), (1.45, 2.52, .74), .030, 11000, (.004, 6, 1), ao_dist=.25)}


def hills():
    """Morros no horizonte. Largura 10."""
    P = [egg(x, -.05, 0, w, h, .5, hexc('#5f9fb0') if i % 2 else hexc('#6fb0bd'), 0) for i, (x, w, h) in enumerate(((-3.6, 1.7, .75), (-1.7, 1.9, 1.05), (.4, 1.6, .65), (2.0, 2.1, .95), (3.9, 1.2, .55)))]
    return {'Mesh': split(P, (-5.4, -.05, -.55), (5.4, 1.1, .55), .07, 1600, (.02, 2, 1), ground=True)}


# ---------------------------------------------------------------- objetos da história

def boot(bitten=False):
    """A bota da mulher: cano curto, bico redondo e salto. O bico aponta para +Z."""
    shaft = lambda p: smax(length(p[0] / .112, (p[2] + .075) / .122) - 1, np.maximum(p[1] - .43 - .02 * np.sin(p[2] * 12), .06 - p[1]) * 8, .1) * .105
    foot = lambda p: smax(smin(ellipsoid(mv(p, 0, .115, .105), .115, .095, .165), ellipsoid(mv(p, 0, .13, -.075), .115, .12, .125), .06), .05 - p[1], .01)
    whole = lambda p: smin(shaft(p), foot(p), .06)
    P = [(lambda p: smax(whole(p), -capsule(p, (0, .34, -.075), (0, .60, -.075), .085, .095), .012), lambda p: LEATHER + (LEATHER_D - LEATHER) * np.clip(.6 - p[1] * 2.2, 0, .8)[..., None], 0), (lambda p: length(length(p[0] / 1.0, (p[2] + .075) * .93) - .104, p[1] - .425) - .017, LEATHER_D, 0),
         (lambda p: smax(foot(p) - .014, np.maximum(p[1] - .070, .018 - p[1]), .006), SOLE, 0), slab(0, .030, -.110, .088, .046, .070, SOLE, .012), egg(0, .36, -.075, .080, .02, .088, hexc('#2e1a10')),
         (lambda p: smax(whole(p) - .005, np.abs(p[2] - .125 + .25 * np.abs(p[0])) - .006, .003), LEATHER_D, 0), stick((0, .39, -.200), (0, .46, -.215), .018, LEATHER_D)]
    if bitten:
        # Marcas de dentes no cano, em meia-lua
        for i in range(5):
            a = np.pi * (.15 + .175 * i)
            for s, y0 in ((-1, .30), (1, .25)):
                x, y = .078 * np.cos(a), y0 + s * .055 * np.sin(a)
                z = -.075 + .122 * np.sqrt(max(.05, 1 - (x / .112) ** 2))
                P.append(egg(x, y, z, .016, .018, .014, hexc('#3a1f10')))
    return {'Mesh': split(P, (-.17, -.02, -.26), (.17, .52, .32), .0098, 5200, (.002, 9, 1), ao_dist=.08)}


def chicken():
    """A galinha de borracha. A origem fica no pescoço, por onde se pega."""
    y0, d, r = hexc('#ffd22e'), hexc('#f0a81e'), hexc('#e8432e')
    P = [(lambda p: taper([(0, .10, 0), (0, -.08, 0), (0, -.24, 0), (0, -.36, 0)], [.050, .052, .105, .090])(p), y0, 0), egg(0, .16, .01, .078, .080, .075, y0, .03), egg(0, -.27, .03, .105, .115, .085, y0, .03),
         (lambda p: smax(taper([(0, .15, .075), (0, .145, .165)], [.044, .014])(p), .148 - p[1], .004), hexc('#f58a1e'), 0), (lambda p: smax(taper([(0, .135, .07), (0, .098, .135)], [.040, .012])(p), p[1] - .134, .004), hexc('#f58a1e'), 0), egg(0, .075, .085, .024, .042, .016, r)]
    P += [ball(x, y, z, k, r) for x, y, z, k in ((0, .245, .045, .032), (0, .262, .0, .036), (0, .240, -.045, .030))]
    for s in (-1, 1):
        P += [ball(s * .045, .195, .060, .033, WHITE), ball(s * .040, .197, .088, .014, BLACK), (lambda p, s=s: ellipsoid(rot(mv(p, s * .105, -.24, .0), 'z', s * 14), .028, .095, .065), d, 0),
              stick((s * .045, -.36, .01), (s * .055, -.52, .03), .015, hexc('#f58a1e'))]
        P += [stick((s * .055, -.52, .03), (s * .055 + k * .034, -.575, .065), .012, hexc('#f58a1e')) for k in (-1, 0, 1)]
    return {'Mesh': split(P, (-.17, -.62, -.12), (.17, .32, .20), .0105, 5200, (.0015, 9, 1), ground=False, ao_dist=.06)}


def _paw(u, v, k=1.0):
    d = smin(length((u - .040 * k) / 1.0, v + .045 * k) - .055 * k, length((u + .040 * k) / 1.0, v + .045 * k) - .055 * k, .05 * k)
    d = np.minimum(d, length(u, v + .015 * k) - .062 * k)
    for x, y in ((-.115, .045), (-.045, .115), (.045, .115), (.115, .045)):
        d = np.minimum(d, length((u - x * k) * 1.15, v - y * k) - .038 * k)
    return d


def pawprint():
    """Marca de pata no chão."""
    return {'Mesh': mesh([(lambda p: smax(_paw(p[0], p[2], 1.25), np.abs(p[1]) - .009, .006), hexc('#6b4526'), 0)], (-.24, -.03, -.20), (.24, .03, .24), .0085, None, tris=1200, ground=False, ao_dist=.04)}


def fur_tuft():
    """Tufo de pelo do cachorro."""
    r = np.random.RandomState(5)
    P = []
    for i in range(16):
        a, l = r.uniform(-1.1, 1.1), r.uniform(.14, .24)
        z = r.uniform(-.04, .04)
        P.append((lambda p, a=a, l=l, z=z: taper([(.02 * a, .0, z), (np.sin(a) * l * .5, np.cos(a) * l * .55, z * 1.5), (np.sin(a * 1.35) * l, np.cos(a * 1.1) * l, z * 2)], [.026, .020, .005])(p), [FUR, FUR_L, FUR_D, FUR][i % 4], 0))
    return {'Mesh': split(P, (-.28, -.04, -.14), (.28, .30, .14), .0105, 2600, None, ground=False)}


def clue_photo(kind):
    P = [slab(0, 0, 0, .36, .43, .022, WHITE, .02), slab(0, .055, .016, .30, .31, .014, hexc('#2f86a8'), .01)]
    flat = lambda p, d, z=.030: smax(d, np.abs(p[2] - z) - .024, .01)
    if kind == 'bite':
        P += [(lambda p: flat(p, np.minimum(box((p[0] + .05, p[1] - .11, 0 * p[2]), .085, .15, 1, .02), smin(length((p[0] - .05) / 1.5, p[1] + .08) - .085, box((p[0] + .04, p[1] + .08, 0 * p[2]), .095, .085, 1, .03), .03))), hexc('#c47a3e'), 0),
              (lambda p: flat(p, box((p[0] - .03, p[1] + .165, 0 * p[2]), .175, .022, 1, .01), .036), SOLE, 0)]
        P += [ball(-.105 + .036 * i, .13 + s * .030 * np.sin(np.pi * (i + .5) / 4), .056, .014, hexc('#3a1f10')) for i in range(4) for s in (-1, 1)]
    elif kind == 'paw':
        P.append((lambda p: flat(p, _paw(p[0], p[1] - .05, 1.7)), SAND_L, 0))
    else:
        for i in range(7):
            a = -.9 + .3 * i
            P.append((lambda p, a=a: flat(p, taper([(0, -.10, 0), (np.sin(a) * .10, -.10 + np.cos(a) * .15, 0), (np.sin(a * 1.3) * .22, -.10 + np.cos(a * 1.1) * .30, 0)], [.034, .032, .010])((p[0], p[1], 0 * p[2]))), FUR if i % 2 else FUR_L, 0))
    return {'Mesh': split(P, (-.42, -.5, -.06), (.42, .5, .09), .015, 1900, None, ground=False)}


def flag_sea():
    """Bandeirinha da chegada do Mundo 2, com a lupa."""
    P = [egg(0, .02, 0, .15, .08, .15, WOOD_D), stick((0, 0, 0), (0, 1.22, 0), .038, WHITE, 0, .032), ball(0, 1.27, 0, .062, GOLD)]
    cloth = lambda p: box(mv(p, .30, 0, .03 * np.sin(p[0] * 11)), .29, .19 - .10 * np.clip(p[0], 0, .6), .024, .02) * .85

    def color(p):
        u, v = p[0] - .20, p[1] - .02
        m = np.minimum(np.abs(length(u, v) - .070) - .019, capsule((u, v, 0 * u), (.055, -.055, 0), (.115, -.105, 0), .020)) < 0
        return np.where(m[..., None], WHITE, hexc('#ef5a3c'))
    return {'Mesh': mesh(P, (-.2, -.05, -.2), (.2, 1.38, .2), .023, (.004, 8, 1), tris=700), 'Cloth': mesh([(cloth, color, 0)], (-.03, -.24, -.1), (.64, .24, .1), .0125, (.003, 8, 1), tris=3400, ground=False, ao_dist=.06)}


def hat_straw():
    """Chapéu de palha com fita coral: aba larga e reta, bem diferente do de feltro."""
    tilt = lambda p: rot(mv(p, 0, .500, -.030), 'x', -8)
    straw = lambda p: hexc('#f3cf7a') + (hexc('#d9a848') - hexc('#f3cf7a')) * (np.sin(length(tilt(p)[0], tilt(p)[2]) * 95 + tilt(p)[1] * 60) > .35)[..., None]
    wave = lambda x, z: .022 * np.sin(np.arctan2(x, z) * 3 + 1) * np.clip(length(x, z) - .3, 0, 1) * 3
    brim = lambda p: smax((np.abs(tilt(p)[1] - wave(tilt(p)[0], tilt(p)[2])) - .020), length(tilt(p)[0], tilt(p)[2]) - .600, .02) * .8
    crown = lambda p: smax(ellipsoid(mv(tilt(p), 0, .02, 0), .335, .300, .325), -tilt(p)[1] - .004, .012)
    P = [(brim, straw, 0), (crown, straw, 0), (lambda p: smax(crown(p) - .014, np.abs(tilt(p)[1] - .070) - .045, .008), hexc('#f0604c'), 0)]
    P += [(lambda p, s=s: ellipsoid(rot(mv(p, .30 + s * .055, .585 - .02 * s, .10), 'z', 30 * s), .070, .045, .04), hexc('#f0604c'), 0) for s in (-1, 1)] + [ball(.31, .590, .13, .030, hexc('#ffb09c'))]
    return {'Mesh': J._small(mesh_split(P, (-.66, .30, -.70), (.66, .90, .66), .0135, (.0015, 8, 3), tris=8000, ground=False, ao_dist=.10))}


def hand_magnifier():
    """A lupa, na mão: o vidro fica para a frente e para cima."""
    turn = lambda p: rot(p, 'x', -35)
    P = [(lambda p: capsule(turn(p), (0, -.06, 0), (0, .10, 0), .024, .020), hexc('#8a4a26'), 0), (lambda p: cylinder(mv(turn(p), 0, .115, 0), .022, .018, .006), GOLD, 0), (lambda p: torus(mv(turn(p), 0, .235, 0), .100, .017), GOLD, 0),
         (lambda p: smax(length(turn(p)[0], turn(p)[1] - .235) - .095, np.abs(turn(p)[2]) - .008, .004), hexc('#bfe8f7'), 0), (lambda p: capsule(turn(p), (-.045, .26, .010), (-.015, .29, .010), .009), WHITE, 0)]
    return {'Mesh': split(P, (-.14, -.12, -.20), (.14, .34, .28), .0085, 2200, None, ground=False)}


def in_hand(nodes, size, offset, raised=False):
    """A mesma peça, no tamanho e no lugar da mão de quem a segura. raised: fica em pé quando o braço está estendido."""
    turn = (lambda a: np.stack([a[:, 0], -a[:, 2], a[:, 1]], 1)) if raised else (lambda a: a)
    return {part: (turn(v) * size + np.array(offset, 'f4'), turn(n), c, f) for part, (v, n, c, f) in nodes.items()}


# ---------------------------------------------------------------- o cachorro

def dog():
    """Pastor cor de caramelo com a sela escura. Olha para +Z. Montado em Dog3D.gd: cabeça no pescoço, patas no quadril e no ombro."""
    coat = lambda p: FUR + (FUR_L - FUR) * np.clip((.36 - p[1]) * 5 + (p[2] - .15) * 1.2, 0, 1)[..., None]
    back = lambda p: smin(smin(ellipsoid(mv(p, 0, .47, .15), .155, .165, .17), ellipsoid(mv(p, 0, .47, -.20), .140, .145, .18), .12), capsule(p, (0, .53, .20), (0, .68, .30), .115, .098), .07)
    P = [(back, coat, 0), (lambda p: smax(back(p) - .007, np.maximum(.485 + .30 * np.abs(p[2] + .05) + .05 * np.sin(p[2] * 40) * .3 - p[1], p[2] - .20), .006), SADDLE, 0)]
    for x, y in ((-.05, .44), (.05, .44), (0, .38)):
        P.append((lambda p, x=x, y=y: taper([(x, y + .10, .27), (x * 1.2, y, .32), (x * 1.1, y - .07, .31)], [.055, .042, .008])(p), FUR_L, .02))

    # A cabeça, com a origem na nuca
    face = lambda p: smin(ellipsoid(mv(p, 0, .135, .055), .172, .160, .155), ellipsoid(mv(p, 0, .065, .205), .086, .070, .110), .055)
    H = [(face, lambda p: FUR + (FUR_L - FUR) * np.clip((.10 - p[1]) * 7, 0, 1)[..., None] * (p[2] > .02)[..., None], 0), egg(0, .108, .300, .046, .036, .034, hexc('#2b1a14')), egg(-.012, .122, .325, .014, .009, .008, hexc('#7a5a4c'))]
    for s in (-1, 1):
        ear = lambda p, s=s, k=0.: smax(taper([(s * .100, .230, .02), (s * .135, .345, .015), (s * .150, .470, .02)], [.074 - k, .064 - k, .012])(p), np.abs(p[2] - .02 - k) - .030, .015)
        H += [(ear, FUR_D, .012), (lambda p, e=ear: smax(e(p, k=.024), .034 - p[2], .004), FUR_L, 0)]
        H += [(lambda p, s=s, y=y, l=l: taper([(s * .135, y + .03, .04), (s * (.165 + l * .5), y - .01, .035), (s * (.165 + l), y - .055, .03)], [.050, .032, .006])(p), FUR, .02) for y, l in ((.115, .045), (.055, .035))]
        H.append((lambda p, s=s: taper([(s * .040, .278, .162), (s * .075, .284, .160), (s * .108, .262, .152)], [.009, .012, .006])(p), hexc('#6b3c18'), 0))
    HB = (-.26, -.13, -.16), (.26, .50, .36)

    def on(p, x, y):
        a, b = 0., .5
        for _ in range(26):
            m = (a + b) / 2
            a, b = (m, b) if face([np.array([t], 'f4') for t in (x, y, m)])[0] < 0 else (a, m)
        return a
    E, S = [], []
    for s in (-1, 1):
        z = on(None, s * .070, .175)
        E += [egg(s * .070, .180, z - .004, .046, .054, .020, hexc('#fffaf0')), egg(s * .062, .174, z + .011, .026, .036, .014, INK), egg(s * .062 + .008, .190, z + .024, .008, .010, .005, WHITE)]
        S.append((taper([(s * (.070 + .046 * np.cos(a)), .168 + .030 * np.sin(a), on(None, s * (.070 + .046 * np.cos(a)), .168 + .030 * np.sin(a)) + .004) for a in np.linspace(0, np.pi, 8)], [.006, .010, .011, .011, .011, .011, .010, .006]), INK, 0))
    # Boca fechada: o W embaixo do focinho. Aberta: a mandíbula com a língua
    line = lambda pts: [(x, y, on(None, x, y) + .003) for x, y in pts]
    M = [(taper(line([(s * .004, .070), (s * .030, .036), (s * .058, .042), (s * .078, .066)]), [.006, .008, .008, .004]), INK, 0) for s in (-1, 1)]
    jaw = lambda p: ellipsoid(rot(mv(p, 0, -.018, .180), 'x', 22), .064, .034, .095)
    O = [(jaw, FUR_L, 0), (lambda p: smax(ellipsoid(rot(mv(p, 0, .012, .185), 'x', 16), .062, .036, .092), jaw(p) * -1 - .03, .004), hexc('#5e1f16'), 0), (lambda p: ellipsoid(rot(mv(p, .008, -.002, .235), 'x', 30), .036, .016, .085), hexc('#ef7d68'), 0)]

    def limb(hind):
        k = -1 if hind else 1
        path = [(0, .02, 0), (0, -.16, -.035 if hind else .0), (0, -.27, -.075 if hind else .0), (0, -.385, -.03 if hind else .008)]
        rad = [.098 if hind else .078, .068 if hind else .055, .042 if hind else .044, .042]
        L = [(taper(path, rad), FUR, 0), (lambda p: smax(ellipsoid(mv(p, 0, -.405, .025 if hind else .035), .056, .040, .072), -.436 - p[1], .008), FUR_L, .015)]
        L += [stick((x, -.40, .098 - (.01 if hind else 0)), (x, -.422, .100 - (.01 if hind else 0)), .006, FUR_D) for x in (-.017, .017)]
        return mesh_split(L, (-.12, -.45, -.18), (.12, .14, .13), .0095, (.001, 9, 2), tris=1700, ground=False, ao_dist=.06)
    T = [(lambda p: taper([(0, 0, 0), (0, .06, -.10), (0, .17, -.17), (0, .30, -.17), (0, .40, -.11)], [.040, .055, .066, .052, .006])(p), lambda p: FUR + (SADDLE - FUR) * np.clip((p[1] - .17) * 9 - (p[2] + .16) * 12, 0, 1)[..., None], 0)]
    T += [(lambda p, y=y: taper([(0, y, -.17), (0, y + .04, -.235), (0, y + .10, -.25)], [.045, .026, .005])(p), SADDLE, .015) for y in (.14, .22)]
    body = (-.22, .18, -.44), (.22, .84, .44)
    m = lambda parts, b, res, tris, lump=(.001, 9, 2): mesh_split(parts, *b, res, lump, tris=tris, ground=False, ao_dist=.07)
    return {'Body': m(P, body, .0115, 5000), 'Head': m(H, HB, .0095, 7500), 'Eyes': m(E, ((-.14, .10, .08), (.14, .26, .30)), .006, 1700, None), 'EyesShut': m(S, ((-.14, .10, .06), (.14, .26, .30)), .006, 700, None),
            'Smile': m(M, ((-.12, .0, .10), (.12, .10, .34)), .006, 500, None), 'Open': m(O, ((-.10, -.10, .04), (.10, .08, .36)), .007, 1500, None), 'Leg': limb(False), 'HindLeg': limb(True), 'Tail': m(T, ((-.10, -.06, -.30), (.10, .46, .06)), .0105, 1300)}


# ---------------------------------------------------------------- gente grande

DAD = dict(SKIN=hexc('#f7bd85'), SKIN_D=hexc('#dd9058'), LINE=hexc('#3a2012'))
LADY = dict(SKIN=hexc('#e9a76c'), SKIN_D=hexc('#c97a45'), LINE=hexc('#3a1e10'))
VENDOR = dict(SKIN=hexc('#9a5a34'), SKIN_D=hexc('#733f22'), LINE=hexc('#231009'))
DAD_HAIR, DAD_HAIR_D = hexc('#4a2c1a'), hexc('#2a170d')


def short_hair(base=DAD_HAIR, dark=DAD_HAIR_D, beard=True, cap_hat=False):
    """Cabelo curto com topete e, no pai, a barba."""
    strands = lambda p: np.sin(np.arctan2(p[0] - .05, -(p[2] + .03) + .001) * 14 + p[1] * 9)
    tone = lambda p: base + (dark - base) * np.clip(.35 - .5 * strands(p) + (.25 - p[1]) * .9, 0, 1)[..., None] * .8
    line = lambda x: np.interp(x, [-.33, -.245, -.215, -.14, .0, .14, .215, .245, .33], [.26, .33, .44, .492, .520, .500, .44, .33, .26])

    def cap(p):
        d = ellipsoid(mv(p, 0, .385, -.030), .292, .300, .285) + .006 * strands(p)
        low = np.interp(p[2], [-.12, -.02], [.06, .25])
        return smax(d, np.maximum(np.minimum(line(p[0]) - p[1], p[2] - np.interp(p[1], [.27, .37], [-.045, .045])), low - p[1]), .018) * .9
    P = [(cap, tone, 0)]
    if not cap_hat:
        for pts, r0 in (([(.12, .600, .18), (.02, .585, .235), (-.09, .560, .235), (-.17, .520, .20)], .055), ([(.16, .600, .12), (.05, .640, .18), (-.06, .640, .20), (-.14, .610, .17)], .060), ([(.05, .56, .22), (.13, .545, .22), (.20, .500, .17)], .042)):
            P.append((lambda p, e=pts, r0=r0: polyline(p, e, r0, .018), tone, .02))
    if beard:
        def fuzz(p):
            # Do lado das orelhas até o queixo, com a boca livre
            top = np.interp(np.abs(p[0]), [0, .05, .09, .15, .205, .26], [.158, .160, .150, .140, .185, .30])
            mouth = -(length(p[0] / .098, (p[1] - .118) / .036) - 1) * .036
            return smax(skull(p) - .016 - .003 * np.sin(p[0] * 60 + p[1] * 40), np.maximum(np.maximum(p[1] - top, mouth), -.07 - p[2]), .012)
        P.append((fuzz, tone, 0))
    return _hair_mesh(P, 8000)


def sun_hat():
    """O chapéu listrado do vendedor, por cima do cabelo curto."""
    v = short_hair(hexc('#2a1a14'), hexc('#160d09'), False, True)
    bands = lambda p: np.array([hexc('#f0a03c'), hexc('#4f9fd0'), hexc('#fff0cf'), hexc('#e8653a')])[(np.floor((p[1] - .40) / .075) % 4).astype(int)]
    crown = lambda p: smax(ellipsoid(mv(p, 0, .440, -.02), .310, .285, .305), .445 - p[1] - .10 * p[2], .015)
    brim = lambda p: smax(np.abs(p[1] + .10 * p[2] - .450 + .35 * np.clip(length(p[0], p[2] + .02) - .30, 0, 1)) - .018, length(p[0], p[2] + .02) - .430, .015) * .8
    h = mesh_split([(brim, hexc('#e8653a'), 0), (crown, bands, 0)], (-.5, .30, -.5), (.5, .80, .5), .0135, (.0015, 9, 2), tris=5000, ground=False, ao_dist=.10)
    n = len(v[0])
    return tuple(np.concatenate([v[i], h[i]]) for i in range(3)) + (np.concatenate([v[3], h[3] + n]),)


def lady_clothes():
    """Camiseta laranja, calça escura e botas. "LegBare" é o pé descalço, e "Sit" as pernas de quem está sentada."""
    pants, pants_l, tee = hexc('#33444c'), hexc('#46606a'), hexc('#e8743c')
    cut = lambda p: J._tube(p, J.SHIRT_CUT)
    with colors(**{k: LADY[k] for k in ('SKIN', 'SKIN_D')}):
        torso = J._torso([(lambda p: J._tube(p, J.BODY), pants, 0), (cut, tee, 0)] + J._neck(tee * .88))
        sleeve = J.arm(tee, short=True)
        bare = J.leg(pants, pants_l, J.SKIN, J.SKIN, bare=True)
        ground = -J.HIP
        turn = lambda p: rot(p, 'y', 12)
        shoe = lambda p, o=(0, 0, 0): smax(smin(ellipsoid(mv(turn(mv(p, *o)), 0, ground + .050, .050), .062, .056, .094), capsule(turn(mv(p, *o)), (0, ground + .20, -.006), (0, ground + .045, -.006), .072, .062), .03), np.maximum(ground + .002 - p[1] + o[1], p[1] - o[1] - ground - .205), .010)

        def booted(o=(0, 0, 0)):
            return [(lambda p: shoe(p, o), LEATHER, 0), (lambda p: smax(shoe(p, o) - .006, p[1] - o[1] - ground - .024, .005), SOLE, 0), (lambda p: length(length(turn(mv(p, *o))[0], turn(mv(p, *o))[2] + .006) - .070, p[1] - o[1] - ground - .20) - .011, LEATHER_D, 0)]

        def feet(o):
            t = lambda p: turn(mv(p, *o))
            return [(lambda p: capsule(mv(p, *o), (0, -.30, 0), (0, ground + .04, 0), .040), J.SKIN, 0), (lambda p: smax(ellipsoid(mv(t(p), 0, ground + .032, .036), .054, .036, .080), ground + .002 - p[1] + o[1], .010), J.SKIN, .03)] + \
                   [(lambda p, i=i: sphere(mv(t(p), .034 - .017 * i, ground + .020, .112 - .004 * abs(i - 1.2)), .0145 if i else .018), J.SKIN, .005) for i in range(5)]
        straight = (lambda p: smax(capsule(p, (0, -.01, 0), (0, -.36, 0), .064, .055), -.30 - p[1], .012), pants, 0)
        # Sentada: a coxa para a frente e a canela para baixo; o banco tem 0,30 de altura no tamanho dela
        o = (0, .195, .245)
        thigh = (lambda p: smin(capsule(p, (0, .0, .0), (0, -.012, .235), .072, .062), smax(capsule(p, (0, -.012, .245), (0, -.16, .245), .060, .052), -.115 - p[1], .012), .03), pants, 0)
        lo, hi = (-.12, -.49, -.10), (.12, .09, .18)
        lo2, hi2 = (-.13, -.30, -.10), (.13, .10, .42)
        m = lambda P, a, b: mesh_split(P, a, b, .0078, (.001, 9, 3), tris=3000, ground=False, ao_dist=.06)
        return {'Torso': torso, 'Arm': sleeve, 'Leg': m([straight] + booted(), lo, hi), 'LegBare': bare, 'LegSit': m([thigh] + booted(o), lo2, hi2), 'LegSitBare': m([thigh] + feet(o), lo2, hi2)}


def dad_clothes():
    with colors(**{k: DAD[k] for k in ('SKIN', 'SKIN_D')}):
        return J.casual(hexc('#f5bd35'), hexc('#4f7a4a'), hexc('#7a4a26'), hexc('#4a2a16'), hexc('#d2b48a'))


def vendor_clothes():
    with colors(**{k: VENDOR[k] for k in ('SKIN', 'SKIN_D')}):
        cut = lambda p: J._tube(p, J.SHIRT_CUT)
        tee = hexc('#f08a2e')
        return {'Torso': J._torso([(lambda p: J._tube(p, J.BODY), J.JEANS, 0), (cut, tee, 0)] + J._neck(tee * .88)), 'Arm': J.arm(tee, short=True), 'Leg': J.leg(J.JEANS, J.JEANS_L, hexc('#7a4a26'), hexc('#4a2a16'))}


BEACH = {
    'barrel': barrel, 'barrel_2': bollard, 'boulder': lambda: boulder(1), 'boulder_2': lambda: boulder(2), 'planter': lambda: planter(1), 'planter_2': lambda: planter(2), 'sandcastle': sandcastle, 'sandcastle_2': floats, 'cube_cooler': cooler,
    'patch_mat': patch_mat, 'patch_sand': patch_sand, 'patch_towel': patch_towel,
    'bike': bike, 'railing': railing, 'ring_stand': ring_stand, 'seagull': seagull, 'gull_fly': gull_fly, 'crab': crab, 'starfish': starfish, 'shells': shells, 'tide_pool': tide_pool, 'seaweed': seaweed,
    'coco_cart': coco_cart, 'parasol': parasol, 'beach_ball': beach_ball, 'surfboard': surfboard, 'bucket': bucket, 'stall': stall, 'hills': hills,
    'boot': boot, 'boot_bitten': lambda: boot(True), 'chicken': chicken, 'pawprint': pawprint, 'fur_tuft': fur_tuft, 'clue_bite': lambda: clue_photo('bite'), 'clue_paw': lambda: clue_photo('paw'), 'clue_fur': lambda: clue_photo('fur'),
    'flag_sea': flag_sea, 'hat_straw': hat_straw, 'hand_magnifier': hand_magnifier, 'hand_chicken': lambda: in_hand(chicken(), .80, (0, -.02, .10), True), 'hand_boot': lambda: in_hand(boot(), .80, (0, -.36, .06)), 'dog': dog,
    'head_dad': lambda: person(DAD, short_hair, lashes=False), 'head_lady': lambda: person(LADY, lambda: straight_hair(hexc('#5a3320'), hexc('#2f1a10'))), 'head_vendor': lambda: person(VENDOR, sun_hat, lashes=False),
    'outfit_dad': dad_clothes, 'outfit_lady': lady_clothes, 'outfit_vendor': vendor_clothes}
