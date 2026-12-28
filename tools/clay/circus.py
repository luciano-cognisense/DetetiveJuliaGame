"""O Mundo 3, O Nariz que Sumiu: o picadeiro, os bastidores, o pátio de neve e o lago congelado, mais o palhaço, a mágica,
a trapezista, o coelho e o boneco de neve.

Cada lugar tem os seus obstáculos (dois modelos, o segundo com "_2"), que nunca aparecem como enfeite: pedestais e bolas no
picadeiro, caixas de chapéu e bumbos nos bastidores, lenha e barris no pátio, pedras com neve no lago.
Este mistério não existe na série: os personagens usam o corpo e o rosto dela para combinar com o resto.
"""
import numpy as np

import julia as J
from beach import striped
from friends import _hair_mesh, colors, curly_hair, person, straight_hair
from julia import INK, box, skull, taper
from props import ball, egg, slab, stick
from room import BLACK, GREEN, ORANGE, TEAL, WHITE, WOOD, WOOD_D, WOOD_L, split
from sdf import *

SNOW, SNOW_D = hexc('#f6faff'), hexc('#c9dcf0')
SHOW_RED, SHOW_D, SHOW_CREAM = hexc('#d63d38'), hexc('#a02a2c'), hexc('#fff0d2')
ROYAL, SUN = hexc('#2f6bd0'), hexc('#ffc935')
PURPLE, PURPLE_D, PURPLE_L = hexc('#6d43b8'), hexc('#4a2c86'), hexc('#a27be0')
CARROT, CARROT_D, LEAF, LEAF_D = hexc('#f5872a'), hexc('#d4661a'), hexc('#6fb544'), hexc('#3f8a3a')
MINT, ROSE, ROSE_L = hexc('#4fc7b4'), hexc('#f0709a'), hexc('#ffb3c9')
METAL, METAL_D = hexc('#b9bfca'), hexc('#7d8696')


def star2(u, v, r):
    """Estrela de pontas finas, como a das roupas da Júlia."""
    return J.star_at(u, v, r * 1.35) * .6


def star_on_top(x, y, z, r, c, thick=.014):
    return (lambda p: smax(star2(p[0] - x, z - p[2], r), np.abs(p[1] - y) - thick, .005), c, 0)


def star_in_front(x, y, z, r, c, thick=.014):
    return (lambda p: smax(star2(p[0] - x, p[1] - y, r), np.abs(p[2] - z) - thick, .005), c, 0)


def ring(R, y, r, c, squash=1.0):
    return (lambda p: length(length(p[0], p[2]) - R, (p[1] - y) * squash) - r, c, 0)


# ---------------------------------------------------------------- obstáculos

def tub():
    """Picadeiro: pedestal de circo, com gomos azuis e amarelos."""
    body = lambda p: cone(p, .43, .34, .56, .03)
    P = striped(body, lambda p: np.sin(np.arctan2(p[0], p[2]) * 4 + .8) * .09, ROYAL, SUN)
    P += [ring(.425, .06, .050, WHITE), ring(.345, .56, .050, WHITE), (lambda p: cylinder(mv(p, 0, .575, 0), .33, .03, .01), SHOW_RED, 0), star_on_top(0, .608, 0, .115, SUN, .016)]
    return {'Mesh': split(P, (-.52, -.05, -.52), (.52, .70, .52), .0195, 3400)}


def show_ball():
    """Picadeiro: a bola do equilibrista, em cima de um aro."""
    q = lambda p: rot(mv(p, 0, .47, 0), 'x', 28)
    P = striped(lambda p: sphere(mv(p, 0, .47, 0), .375), lambda p: np.sin(np.arctan2(q(p)[0], q(p)[2]) * 3) * .11, hexc('#ff8a3c'), SHOW_CREAM)
    P += [(lambda p: smax(sphere(mv(p, 0, .47, 0), .382), .355 - np.abs(q(p)[1]), .01), ROYAL, 0), ring(.30, .055, .075, WOOD)]
    return {'Mesh': split(P, (-.44, -.05, -.44), (.44, .92, .44), .0195, 3600)}


def hatboxes():
    """Bastidores: duas caixas de chapéu, com laço."""
    P = striped(lambda p: cylinder(mv(p, 0, .19, 0), .405, .19, .03), lambda p: np.sin(np.arctan2(p[0], p[2]) * 9) * .045, ROSE, SHOW_CREAM)
    P += [(lambda p: cylinder(mv(p, 0, .375, 0), .425, .055, .03), ROSE, 0), (lambda p: cylinder(mv(p, .03, .57, 0), .315, .15, .03), MINT, 0), (lambda p: cylinder(mv(p, .03, .72, 0), .335, .050, .03), hexc('#2f9f90'), 0)]
    P += [(lambda p: smax(cylinder(mv(p, .03, .60, 0), .342, .178, .03), np.abs(p[0] - .03) - .045, .01), SUN, 0)]
    P += [(lambda p, s=s: ellipsoid(rot(mv(p, .03 + s * .10, .82, 0), 'z', s * 24), .105, .055, .070), SUN, 0) for s in (-1, 1)] + [ball(.03, .80, 0, .050, ORANGE)]
    return {'Mesh': split(P, (-.50, -.05, -.50), (.50, .95, .50), .020, 4000)}


def drum():
    """Bastidores: o bumbo da banda, com as baquetas em cima."""
    P = [(lambda p: cylinder(mv(p, 0, .29, 0), .385, .25, .02), ROYAL, 0), (lambda p: cylinder(mv(p, 0, .555, 0), .375, .025, .02), SHOW_CREAM, 0), ring(.385, .055, .050, SUN), ring(.385, .535, .050, SUN)]
    n = 8
    for i in range(n):
        a, b = 2 * np.pi * i / n, 2 * np.pi * (i + .5) / n
        c = 2 * np.pi * (i + 1) / n
        top, low, end = [(np.sin(t) * .392, y, np.cos(t) * .392) for t, y in ((a, .50), (b, .09), (c, .50))]
        P += [stick(top, low, .017, WHITE), stick(low, end, .017, WHITE)]
    P += [stick((-.22, .605, .10), (.16, .605, -.10), .022, WOOD_L), ball(.18, .615, -.11, .055, SHOW_RED), stick((.22, .605, .16), (-.12, .605, -.06), .022, WOOD_L), ball(-.14, .615, -.07, .055, SHOW_RED)]
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, .72, .48), .0195, 4200)}


def logs():
    """Pátio: pilha de lenha com neve."""
    P, r = [], .135
    bark = lambda p: WOOD_D + (WOOD - WOOD_D) * (.5 + .5 * np.sin(p[1] * 60 + p[2] * 50 + 3 * np.sin(p[0] * 9)))[..., None]
    spots = [(-.27, r), (0, r), (.27, r), (-.135, r + .235), (.135, r + .235), (0, r + .47)]
    for i, (x, y) in enumerate(spots):
        turned = lambda p, x=x, y=y: rot(mv(p, x, y, .01 * (i % 3)), 'x', 90)
        P += [(lambda p, t=turned: cylinder(t(p), r, .40, .02), bark, 0), (lambda p, t=turned: cylinder(t(p), r - .032, .412, .01), hexc('#e0ae72'), 0), (lambda p, t=turned: cylinder(t(p), r - .085, .418, .006), hexc('#b97f45'), 0)]
    for x, y, w in ((0, r + .47 + .11, .13), (-.225, r + .235 + .085, .075), (.225, r + .235 + .085, .075), (-.355, r + .085, .06), (.355, r + .085, .06)):
        P.append((lambda p, x=x, y=y, w=w: box(mv(p, x, y, 0), w, .045, .37 + .02 * np.sin(p[0] * 30), .043), SNOW, 0))
    return {'Mesh': split(P, (-.48, -.05, -.46), (.48, .86, .46), .020, 4200)}


def snow_barrel():
    """Pátio: barril de madeira com neve na tampa."""
    side = lambda p: smax(length(p[0], p[2]) - .34 - .075 * (1 - ((p[1] - .40) / .40) ** 2), np.abs(p[1] - .40) - .40, .03)
    staves = lambda p: hexc('#a4562c') + (hexc('#c4743c') - hexc('#a4562c')) * (np.floor((np.arctan2(p[0], p[2]) / (2 * np.pi) + .5) * 14) % 2)[..., None]
    P = [(side, staves, 0)] + [(lambda p, y=y: smax(side(p) - .016, np.abs(p[1] - y) - .042, .012), METAL_D, 0) for y in (.16, .62)]
    P += [(lambda p: ellipsoid(mv(p, 0, .80, 0), .355, .115, .355) + .012 * np.sin(np.arctan2(p[0], p[2]) * 5), SNOW, 0)]
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, .98, .48), .020, 3000)}


def snow_rock(kind):
    """Lago: pedra escura com um gorro de neve."""
    lumps_ = [(0, .28, 0, .42, .36, .39), (.12, .54, -.03, .25, .22, .24), (-.21, .20, .13, .23, .22, .23)] if kind == 1 else [(0, .24, 0, .43, .30, .40), (-.12, .50, -.02, .24, .25, .23), (.21, .22, .12, .22, .26, .23)]

    def whole(p):
        d = None
        for e in lumps_:
            k = ellipsoid(mv(p, *e[:3]), *e[3:])
            d = k if d is None else smin(d, k, .07)
        return d
    tone = lambda p: hexc('#3b3f5e') + (hexc('#6c7296') - hexc('#3b3f5e')) * np.clip(p[1] * 1.6, 0, 1)[..., None]
    line = lambda p: .60 + .05 * np.sin(p[0] * 9 + kind) + .05 * np.sin(p[2] * 11)
    P = [(whole, tone, 0), (lambda p: smax(whole(p) - .040, (line(p) - p[1]) * .8, .035), SNOW, 0)]
    return {'Mesh': split(P, (-.54, -.05, -.54), (.54, .90, .54), .022, 3000, (.012, 6, kind))}


def magic_box():
    """A caixa da mágica: o bloco que a Júlia empurra."""
    P = [slab(0, .38, 0, .40, .37, .40, PURPLE, .04)]
    for a in (-1, 1):
        for b in (-1, 1):
            P += [slab(a * .385, .38, b * .385, .045, .39, .045, SUN, .02), slab(0, .38 + a * .355, b * .385, .40, .042, .045, SUN, .02), slab(a * .385, .38 + b * .355, 0, .045, .042, .40, SUN, .02)]
    P += [star_in_front(0, .38, .405, .115, SHOW_CREAM, .018), star_on_top(0, .757, 0, .115, SHOW_CREAM, .018)]
    P += [(lambda p, s=s: smax(star2(p[2], p[1] - .38, .115), np.abs(p[0] - s * .405) - .018, .008), SHOW_CREAM, 0) for s in (-1, 1)]
    return {'Mesh': split(P, (-.5, -.05, -.5), (.5, .86, .5), .020, 3800)}


# ---------------------------------------------------------------- chão que segura e passagens

def patch_sawdust():
    """Picadeiro: serragem espalhada."""
    a = lambda p: np.arctan2(p[2], p[0])
    c0, c1 = hexc('#e9a94a'), hexc('#ffd98a')
    P = [(lambda p: smax((length(p[0], p[2]) - .455 - .025 * np.sin(a(p) * 6 + .6) - .015 * np.sin(a(p) * 11)) * .5, p[1] - .095 + .18 * (p[0] ** 2 + p[2] ** 2), .04), c0, 0)]
    r = np.random.RandomState(3)
    for i in range(26):
        t, d = r.uniform(0, 2 * np.pi), .40 * np.sqrt(r.rand())
        x, z, u = np.cos(t) * d, np.sin(t) * d, r.uniform(0, np.pi)
        y = .095 - .18 * d * d
        P.append(stick((x - .035 * np.cos(u), y, z - .035 * np.sin(u)), (x + .035 * np.cos(u), y + .012, z + .035 * np.sin(u)), .019, c1 if i % 3 else hexc('#c98330')))
    return {'Mesh': split(P, (-.54, -.03, -.54), (.54, .16, .54), .018, 2000)}


def patch_rug():
    """Bastidores: tapetinho vermelho com franja."""
    P = [slab(0, .035, 0, .44, .035, .40, SHOW_RED, .025), slab(0, .055, 0, .37, .028, .33, SUN, .015), slab(0, .062, 0, .33, .030, .29, SHOW_D, .015), star_on_top(0, .095, 0, .115, SUN, .012)]
    P += [stick((s * .43, .025, -.36 + .09 * i), (s * .50, .015, -.36 + .09 * i), .018, SHOW_CREAM) for i in range(9) for s in (-1, 1)]
    return {'Mesh': split(P, (-.54, -.03, -.46), (.54, .14, .46), .0165, 1700)}


def hat_hole():
    """A passagem do Mundo 3: uma cartola da mágica, de boca para cima, afundada no gelo. "Band" é a fita, que ganha a cor do par."""
    brim = lambda p: smax(np.abs(p[1] - .045 - .10 * np.clip(length(p[0], p[2]) - .38, 0, 1)) - .028, np.maximum(length(p[0], p[2]) - .505, .315 - length(p[0], p[2])), .02)
    band = lambda p: length(length(p[0], p[2]) - .345, (p[1] - .075) * .9) - .052
    return {'Mesh': mesh([(brim, hexc('#2a2440'), 0)], (-.56, -.04, -.56), (.56, .16, .56), .020, (.003, 8, 2), tris=1200), 'Band': mesh([(band, np.ones(3, 'f4'), 0)], (-.46, -.04, -.46), (.46, .18, .46), .020, (.003, 8, 2), tris=1100)}


# ---------------------------------------------------------------- enfeites do circo

def popcorn():
    """Carrinho de pipoca."""
    P = [slab(0, .44, 0, .40, .20, .27, SHOW_RED, .03), slab(0, .65, 0, .44, .025, .31, SUN, .012), slab(0, .88, 0, .34, .20, .22, hexc('#cfeef7'), .02)]
    P += [slab(a * .355, .90, b * .235, .022, .24, .022, SUN, .01) for a in (-1, 1) for b in (-1, 1)]
    r = np.random.RandomState(8)
    P += [ball(r.uniform(-.27, .27), .74 + .13 * r.rand(), .222 + r.uniform(-.01, .02), .050, [hexc('#fff3c9'), hexc('#ffe08a'), WHITE][i % 3]) for i in range(22)]
    roof = lambda p: smax(box(mv(p, 0, 1.20, 0), .47, .085, .35, .05) + .16 * np.clip(p[1] - 1.18, 0, 1), -p[1] + 1.10, .01)
    P += striped(roof, lambda p: np.sin(p[0] * np.pi / .134) * .042, SHOW_RED, SHOW_CREAM)
    P += [ball(0, 1.32, 0, .055, SUN)]
    for x in (-.24, .24):
        P += [(lambda p, x=x: length(length(p[0] - x, p[1] - .19) - .145, p[2] - .29) - .030, SUN, 0), ball(x, .19, .29, .035, SHOW_D)] + [stick((x - .13 * np.cos(k), .19 - .13 * np.sin(k), .29), (x + .13 * np.cos(k), .19 + .13 * np.sin(k), .29), .011, SUN) for k in (0, np.pi / 3, 2 * np.pi / 3)]
    P += [stick((.40, .58, 0), (.60, .66, 0), .026, WOOD), star_in_front(0, .44, .275, .085, SUN, .014)]
    return {'Mesh': split(P, (-.52, -.05, -.38), (.64, 1.40, .38), .022, 6500, ao_dist=.2)}


def balloons():
    """Cacho de balões amarrado em um saquinho."""
    P = [egg(0, .07, 0, .11, .08, .10, WOOD_L), ball(0, .15, 0, .035, SHOW_RED)]
    for x, y, z, c in ((-.24, 1.10, .02, SHOW_RED), (.24, 1.14, .04, ROYAL), (0, 1.02, .16, SUN), (-.10, 1.38, -.04, GREEN), (.14, 1.42, -.02, ROSE)):
        P += [stick((0, .15, 0), (x, y - .18, z), .009, SHOW_CREAM), (lambda p, x=x, y=y, z=z: ellipsoid(mv(p, x, y, z), .165, .195, .165), c, 0), ball(x, y - .195, z, .026, c), egg(x - .055, y + .08, z + .135, .030, .042, .018, WHITE)]
    return {'Mesh': split(P, (-.44, -.05, -.24), (.44, 1.66, .36), .021, 4600)}


def pins():
    """Malabares: três claves e uma bolinha."""
    P = []
    for x, z, h, c in ((-.18, -.05, 0, SHOW_RED), (.17, -.08, 0, ROYAL), (0, .13, 0, GREEN)):
        P += [(lambda p, x=x, z=z: taper([(x, .03, z), (x, .24, z), (x, .40, z), (x, .56, z)], [.055, .095, .040, .034])(p), WHITE, 0), (lambda p, x=x, z=z: smax(taper([(x, .03, z), (x, .24, z), (x, .40, z), (x, .56, z)], [.061, .101, .046, .040])(p), np.abs(p[1] - .24) - .055, .008), c, 0), ball(x, .60, z, .047, c)]
    P += [ball(.27, .075, .16, .078, SUN)]
    return {'Mesh': split(P, (-.32, -.05, -.22), (.38, .70, .28), .0155, 3200)}


def unicycle():
    """Monociclo encostado no seu descanso."""
    P = [(lambda p: length(length(p[0], p[1] - .26) - .215, p[2]) - .036, hexc('#33303e'), 0), (lambda p: length(length(p[0], p[1] - .26) - .176, p[2]) - .014, METAL, 0), ball(0, .26, 0, .038, SUN)]
    P += [stick((.18 * np.cos(k), .26 + .18 * np.sin(k), 0), (-.18 * np.cos(k), .26 - .18 * np.sin(k), 0), .008, METAL) for k in np.arange(5) * np.pi / 5]
    P += [stick((0, .26, s * .06), (0, .56, s * .05), .020, SHOW_RED) for s in (-1, 1)] + [stick((0, .55, 0), (0, .80, 0), .026, SHOW_RED), slab(0, .555, 0, .030, .028, .075, SHOW_RED, .012), egg(.01, .84, 0, .145, .045, .080, ROYAL), slab(.03, .15, .09, .05, .014, .045, SUN, .01), slab(-.03, .37, -.09, .05, .014, .045, SUN, .01),
          stick((-.02, .72, 0), (-.34, .02, 0), .018, METAL_D), stick((-.34, .02, -.16), (-.34, .02, .16), .022, METAL_D)]
    return {'Mesh': split(P, (-.42, -.05, -.22), (.30, .94, .22), .0135, 4200)}


def cannon():
    """O canhão do homem-bala: azul, com estrelas."""
    axis = lambda p: rot(mv(p, 0, .50, 0), 'z', -58)
    tube = lambda p: smax(cone(mv(axis(p), 0, -.42, 0), .235, .20, .98, .05), -cylinder(mv(axis(p), 0, .60, 0), .150, .30, .01), .012)
    P = [(tube, ROYAL, 0)] + [(lambda p, y=y, R=R: length(length(axis(p)[0], axis(p)[2]) - R, axis(p)[1] - y) - .040, SUN, 0) for y, R in ((.555, .195), (-.02, .215), (-.40, .200))]
    P += [(lambda p: sphere(mv(axis(p), 0, -.44, 0), .175), SHOW_RED, 0), (lambda p: smax(star2(axis(p)[0], axis(p)[1] - .27, .085), np.abs(axis(p)[2] - .205) - .022, .008), SHOW_CREAM, 0)]
    for s in (-1, 1):
        P += [(lambda p, s=s: length(length(p[0], p[1] - .27) - .215, p[2] - s * .30) - .048, SHOW_RED, 0), ball(0, .27, s * .32, .060, SUN)] + [stick((.20 * np.cos(k), .27 + .20 * np.sin(k), s * .30), (-.20 * np.cos(k), .27 - .20 * np.sin(k), s * .30), .020, SUN) for k in np.arange(3) * np.pi / 3]
    P += [stick((0, .27, -.30), (0, .27, .30), .05, WOOD_D), stick((0, .30, 0), (-.55, .06, 0), .055, WOOD_D)]
    return {'Mesh': split(P, (-.68, -.05, -.42), (.62, 1.02, .42), .021, 5600, ao_dist=.2)}


def spotlight():
    """Refletor em um tripé."""
    head = lambda p: rot(rot(mv(p, 0, .98, 0), 'y', 20), 'x', 62)
    P = [stick((0, .60, 0), (0, .92, 0), .032, METAL_D), (lambda p: cone(mv(head(p), 0, -.16, 0), .13, .20, .32, .03), hexc('#3c3852'), 0), (lambda p: length(length(head(p)[0], head(p)[2]) - .195, head(p)[1] - .155) - .026, SUN, 0)]
    P += [stick((0, .62, 0), (.26 * np.sin(a), .02, .26 * np.cos(a)), .024, METAL_D) for a in (.5, 2.6, 4.7)]
    return {'Mesh': split(P, (-.34, -.05, -.34), (.34, 1.24, .36), .020, 2400), 'Glow': split([(lambda p: ellipsoid(mv(head(p), 0, .155, 0), .178, .045, .178), hexc('#fff0b4'), 0)], (-.3, .7, -.1), (.3, 1.3, .4), .016, 500, None, ground=False)}


def bleachers():
    """Arquibancada cheia: pessoinhas redondas, de costas para nada e de frente para o show. Largura 2,5."""
    P = []
    for i in range(3):
        P += [slab(0, .13 + .23 * i, -.34 * i + .30, 1.22, .13 + (.0 if i == 0 else .0), .18, [ROYAL, SHOW_RED, ROYAL][i], .03), slab(0, .27 + .23 * i, -.34 * i + .30, 1.24, .025, .19, SUN, .012)]
        if i:
            P.append(slab(0, .115 * i, -.34 * i + .30, 1.20, .115 * i, .16, WOOD_D, .02))
    r = np.random.RandomState(12)
    coats = [SHOW_RED, TEAL, SUN, PURPLE_L, GREEN, ORANGE, ROSE, hexc('#5aa9e6')]
    skins, hairs = [hexc('#f7c08a'), hexc('#a8623a'), hexc('#e0a06a'), hexc('#ffd3a3')], [hexc('#4a2c1a'), hexc('#2a1a16'), hexc('#d98a2a'), hexc('#8a4a26')]
    n = 0
    for i in range(3):
        for k in range(6 - i % 2):
            x = -1.0 + .4 * k + .2 * (i % 2) + r.uniform(-.03, .03)
            y, z, s = .30 + .23 * i, -.34 * i + .29, r.uniform(.9, 1.1)
            c, sk, h = coats[(n * 3 + i) % 8], skins[(n * 5 + i) % 4], hairs[(n * 3 + 2 * i) % 4]
            P += [egg(x, y + .10, z, .105 * s, .135 * s, .090, c), ball(x, y + .29 * s, z + .01, .088, sk), (lambda p, x=x, y=y, z=z, s=s: smax(sphere(mv(p, x, y + .305 * s, z - .008), .098), .30 * s + y - p[1] + .5 * (p[2] - z), .01), h, 0),
                  ball(x - .032, y + .295 * s, z + .088, .023, BLACK), ball(x + .032, y + .295 * s, z + .088, .023, BLACK)]
            n += 1
    return {'Mesh': split(P, (-1.32, -.05, -.62), (1.32, 1.22, .54), .024, 11000, (.003, 7, 1), ao_dist=.15)}


def mirror():
    """Penteadeira do camarim, com o espelho cheio de luzinhas."""
    P = [slab(0, .40, 0, .52, .035, .24, SHOW_CREAM, .02), slab(0, .30, .02, .48, .075, .20, ROSE, .02), ball(-.2, .30, .23, .024, SUN), ball(.2, .30, .23, .024, SUN)]
    P += [slab(s * .44, .15, z, .035, .15, .035, SHOW_CREAM, .012) for s in (-1, 1) for z in (-.16, .16)]
    face = lambda p, k: (length(p[0] / .40, (p[1] - .86) / .44) - 1) * .40 - k
    P += [(lambda p: smax(face(p, .055), np.abs(p[2] + .13) - .035, .02), SUN, 0), (lambda p: smax(face(p, -.02), np.abs(p[2] + .10) - .018, .01), hexc('#bfe3f2'), 0), stick((-.16, .78, -.080), (.08, 1.04, -.080), .012, WHITE), stick((-.06, .74, -.080), (.17, .98, -.080), .008, WHITE)]
    P += [slab(.30, .47, .04, .055, .045, .055, MINT, .02), ball(.30, .54, .04, .035, WHITE), slab(-.30, .47, .06, .050, .05, .05, PURPLE_L, .02), stick((-.30, .5, .06), (-.27, .64, .05), .014, WOOD), egg(-.265, .665, .05, .025, .04, .025, SHOW_RED), egg(0, .452, .09, .075, .025, .05, ROSE_L)]
    B = [ball(np.cos(a) * .425, .86 + np.sin(a) * .465, -.085, .042, hexc('#fff0b0')) for a in np.linspace(-.6, np.pi + .6, 11)]
    return {'Mesh': split(P, (-.58, -.05, -.28), (.58, 1.40, .28), .020, 5000, ao_dist=.2), 'Glow': split(B, (-.54, .5, -.15), (.54, 1.42, 0), .014, 1400, None, ground=False)}


def rack():
    """Arara de fantasias."""
    P = [stick((s * .56, .06, 0), (s * .56, 1.18, 0), .028, METAL) for s in (-1, 1)] + [stick((-.60, 1.18, 0), (.60, 1.18, 0), .028, METAL)]
    P += [stick((s * .56, .06, -.20), (s * .56, .06, .20), .028, METAL) for s in (-1, 1)] + [ball(s * .56, .045, z, .045, METAL_D) for s in (-1, 1) for z in (-.2, .2)]
    for i, (x, c, d, low) in enumerate(((-.40, SHOW_RED, SUN, .40), (-.20, SUN, SHOW_RED, .55), (.0, ROYAL, WHITE, .34), (.20, ROSE, WHITE, .62), (.40, GREEN, SUN, .44))):
        cloth = lambda p, x=x, low=low: box(mv(p, x, (low + 1.08) / 2, 0), .055 + .045 * np.clip((1.05 - p[1]), 0, 1), (1.08 - low) / 2, .16 + .06 * np.clip(1.05 - p[1], 0, 1), .05) + .012 * np.sin(p[2] * 38)
        P += [(cloth, c, 0), (lambda p, f=cloth, low=low: smax(f(p) - .010, np.abs(p[1] - low - .05) - .026, .008), d, 0), stick((x, 1.06, 0), (x, 1.21, 0), .012, METAL_D)]
        P += [ball(x + .02, y, .175 + .05 * (1.05 - y), .024, d) for y in (.95, .82, .70)]
    return {'Mesh': split(P, (-.68, -.05, -.28), (.68, 1.28, .28), .020, 6000, ao_dist=.2)}


def poster():
    """Cartaz do circo em um cavalete."""
    q = lambda p: rot(mv(p, 0, .66, 0), 'x', -8)
    flat = lambda p, d, z: smax(d, np.abs(q(p)[2] - z) - .014, .006)
    P = [stick((s * .20, 1.12, -.08), (s * .34, .02, .10), .026, WOOD) for s in (-1, 1)] + [stick((0, 1.10, -.10), (0, .02, -.32), .026, WOOD_D)]
    P += [(lambda p: box(q(p), .34, .43, .024, .015), SUN, 0), (lambda p: flat(p, box((q(p)[0], q(p)[1], 0 * p[0]), .30, .39, 1, .01), .018), SHOW_D, 0)]
    # A lona desenhada, com a estrela em cima
    P += [(lambda p: flat(p, np.maximum(np.abs(q(p)[0]) - .20 + .75 * np.clip(q(p)[1] + .04, 0, 1), np.abs(q(p)[1] + .06) - .21), .034), SHOW_CREAM, 0), (lambda p: flat(p, np.maximum(np.abs(q(p)[0]) - .055, np.abs(q(p)[1] + .19) - .08), .046), ROYAL, 0), (lambda p: flat(p, star2(q(p)[0], q(p)[1] - .26, .060), .034), SUN, 0)]
    return {'Mesh': split(P, (-.42, -.05, -.38), (.42, 1.20, .22), .0165, 3800)}


def wagon():
    """Carroção do circo, com a janela acesa e neve no teto. A frente é o lado comprido."""
    P = [slab(0, .74, 0, .92, .38, .46, SHOW_RED, .04), slab(0, .38, 0, .98, .045, .50, SUN, .02), slab(0, 1.10, 0, .98, .040, .52, SUN, .02)]
    roof = lambda p: smax(length(p[2] / 1.25, p[1] - .86) - .42, np.maximum(np.abs(p[0]) - 1.0, 1.12 - p[1]), .02)
    P += [(roof, ROYAL, 0), (lambda p: smax(roof(p) - .035, np.maximum(1.205 + .03 * np.sin(p[0] * 9) - p[1], np.abs(p[0]) - 1.01), .03), SNOW, 0)]
    for x in (-.62, .62):
        P += [(lambda p, x=x: length(length(p[0] - x, p[1] - .24) - .195, p[2] - .50) - .045, SUN, 0), ball(x, .24, .52, .055, SHOW_D)] + [stick((x - .18 * np.cos(k), .24 - .18 * np.sin(k), .50), (x + .18 * np.cos(k), .24 + .18 * np.sin(k), .50), .018, SUN) for k in np.arange(4) * np.pi / 4]
        P += [(lambda p, x=x: length(length(p[0] - x, p[1] - .24) - .195, p[2] + .50) - .045, SUN, 0)]
    P += [slab(-.38, .80, .455, .24, .21, .03, SHOW_CREAM, .02), slab(.42, .70, .455, .19, .31, .03, SHOW_CREAM, .02), slab(.42, .69, .475, .155, .28, .025, hexc('#7a3a24'), .02), ball(.52, .68, .51, .026, SUN), star_in_front(.42, .84, .505, .055, SUN, .012), slab(.42, .30, .58, .20, .03, .10, WOOD, .012), slab(.42, .16, .68, .20, .03, .10, WOOD, .012)]
    G = [slab(-.38 + a * .108, .80 + b * .093, .485, .092, .080, .018, hexc('#ffd06a'), .012) for a in (-1, 1) for b in (-1, 1)]
    return {'Mesh': split(P, (-1.10, -.05, -.60), (1.10, 1.38, .82), .028, 7500, ao_dist=.25), 'Glow': split(G, (-.7, .5, .44), (0, 1.1, .54), .014, 700, ground=False)}


def sled():
    P = []
    for s in (-1, 1):
        P += [(lambda p, s=s: polyline(p, [(-.46, .04, s * .17), (.30, .04, s * .17), (.46, .10, s * .17), (.52, .22, s * .17), (.44, .28, s * .17)], .026), SHOW_RED, 0)] + [stick((x, .04, s * .17), (x, .18, s * .15), .022, SHOW_RED) for x in (-.30, .18)]
    P += [slab(-.05, .20, -.15 + .10 * i, .42, .020, .043, WOOD_L if i % 2 else WOOD, .012) for i in range(4)] + [(lambda p: polyline(p, [(.46, .26, -.15), (.70, .10, 0), (.46, .26, .15)], .012), SHOW_CREAM, 0), egg(-.25, .24, 0, .16, .05, .15, SNOW)]
    return {'Mesh': split(P, (-.54, -.05, -.24), (.76, .36, .24), .0165, 2800)}


def snow_bush():
    P = [egg(0, .22, 0, .34, .26, .28, hexc('#2f6f55')), egg(-.26, .16, .04, .22, .19, .20, hexc('#3f8a63'), .03), egg(.27, .18, .02, .23, .20, .21, hexc('#3f8a63'), .03)]
    P += [egg(0, .40, -.02, .27, .115, .22, SNOW), egg(-.27, .29, .02, .18, .085, .16, SNOW, .03), egg(.28, .32, .0, .19, .085, .17, SNOW, .03)] + [ball(x, y, z, .034, SHOW_RED) for x, y, z in ((-.16, .22, .25), (.10, .17, .28), (.34, .15, .20), (-.36, .13, .18), (.02, .27, .265))]
    return {'Mesh': split(P, (-.56, -.05, -.36), (.56, .60, .36), .021, 2400, (.010, 9, 1))}


def reeds():
    """Taboas secas na beira do lago."""
    P = [egg(0, .01, 0, .26, .07, .20, SNOW)]
    for i in range(7):
        t, h = i * 2.4, .46 + .22 * ((i * 5) % 7) / 7
        x, z = np.cos(t) * .13, np.sin(t) * .09
        lean = .10 * np.cos(t)
        P.append(stick((x, 0, z), (x + lean, h, z), .013, hexc('#b98f4e')))
        if i % 2 == 0:
            P += [stick((x + lean * .78, h * .78, z), (x + lean, h, z), .036, hexc('#7a4526'))]
        else:
            P.append((lambda p, x=x, z=z, h=h, l=lean: taper([(x, 0, z), (x + l * 1.2, h * .55, z + .02), (x + l * 2.6, h * .72, z + .03)], [.018, .022, .005])(p), hexc('#d6b06a'), 0))
    return {'Mesh': split(P, (-.42, -.05, -.24), (.42, .80, .24), .0165, 2000)}


# ---------------------------------------------------------------- palco

def curtain():
    """Cortina do picadeiro, com 2 unidades de largura; emenda com a vizinha."""
    wave = lambda p: .075 * np.cos(p[0] * np.pi * 4) + .02 * np.cos(p[0] * np.pi * 2)
    cloth = lambda p: (np.abs(p[2] - wave(p)) - .05) * .7
    tone = lambda p: SHOW_D + (hexc('#e04a42') - SHOW_D) * (.5 + .5 * np.cos(p[0] * np.pi * 4))[..., None]
    P = [(lambda p: np.maximum(cloth(p), np.maximum(np.abs(p[0]) - 1.0, p[1] - 3.6)), tone, 0), (lambda p: np.maximum(cloth(p) - .018, np.maximum(np.abs(p[0]) - 1.0, np.abs(p[1] - .13) - .065)), SUN, 0)]
    # O babado de cima
    drop = lambda p: 3.05 + .22 * np.abs(np.cos(p[0] * np.pi)) ** .7 * -1
    P += [(lambda p: np.maximum(np.maximum(np.abs(p[2] - .20) - .05, np.abs(p[0]) - 1.0), np.maximum(drop(p) - p[1], p[1] - 3.6) * .7), ROYAL, 0), (lambda p: np.maximum(np.maximum(np.abs(p[2] - .20) - .066, np.abs(p[0]) - 1.0), np.abs(p[1] - drop(p) - .04) * .7 - .035), SUN, 0)]
    return {'Mesh': split(P, (-1.05, -.05, -.22), (1.05, 3.7, .34), .036, 5200, None)}


def curb():
    """A mureta do picadeiro, em arco visto de frente: 1 unidade, emenda com a vizinha."""
    P = [slab(0, .17, 0, .485, .17, .16, SHOW_RED, .03), slab(0, .36, 0, .50, .040, .20, SHOW_CREAM, .025), star_in_front(0, .17, .165, .080, SUN, .014)]
    return {'Mesh': split(P, (-.56, -.05, -.24), (.56, .44, .24), .020, 1200)}


def trapeze():
    """O trapézio. A origem é no meio da barra; as cordas sobem 3 unidades."""
    P = [stick((-.34, 0, 0), (.34, 0, 0), .026, SUN)] + [stick((s * .30, 0, 0), (s * .30, 3.0, 0), .015, SHOW_CREAM) for s in (-1, 1)] + [ball(s * .34, 0, 0, .040, SHOW_RED) for s in (-1, 1)]
    return {'Mesh': split(P, (-.42, -.08, -.08), (.42, 3.0, .08), .0175, 1600, None, ground=False)}


# ---------------------------------------------------------------- objetos da história

def carrot_shape(bitten=False):
    """Cenoura deitada ao longo de +Y: a ponta em baixo, as folhas em cima."""
    body = lambda p: taper([(0, .16, 0), (0, .02, 0), (0, -.16, 0), (0, -.30, 0)], [.085, .080, .050, .012])(p)
    if bitten:
        bites = lambda p: np.minimum(np.minimum(sphere(mv(p, .075, -.13, .03), .075), sphere(mv(p, -.05, -.17, .02), .085)), sphere(mv(p, .02, -.21, -.03), .085))
        P = [(lambda p: smax(body(p), -bites(p), .006), lambda p: np.where((bites(p) < .016)[..., None], hexc('#ffc46b'), CARROT), 0)]
    else:
        P = [(body, CARROT, 0)]
    for y, a in ((.10, .3), (.02, 2.2), (-.05, .9), (.13, 3.6), (.05, 4.6), (-.08, 5.3)):
        R = float(np.interp(y, [-.16, .02, .16], [.050, .080, .085]))
        P.append((lambda p, y=y, a=a, R=R: capsule(p, (np.cos(a - .4) * R, y, np.sin(a - .4) * R), (np.cos(a + .4) * R, y + .006, np.sin(a + .4) * R), .0075), CARROT_D, 0))
    for i in range(6):
        t = i * np.pi / 3
        P.append((lambda p, t=t, i=i: taper([(0, .22, 0), (np.cos(t) * .06, .33, np.sin(t) * .06), (np.cos(t) * .12, .43 - .03 * (i % 2), np.sin(t) * .12)], [.024, .030, .007])(p), LEAF if i % 2 else LEAF_D, 0))
    return P


def carrot(bitten=False):
    return {'Mesh': split(carrot_shape(bitten), (-.18, -.34, -.18), (.18, .48, .18), .0105, 3000, (.0015, 9, 1), ground=False, ao_dist=.06)}


def clown_nose():
    """O nariz do palhaço, solto. A origem é o centro."""
    return {'Mesh': split([ball(0, 0, 0, .10, hexc('#e8262c')), egg(-.035, .040, .078, .026, .020, .012, hexc('#ffb0a8'))], (-.13, -.13, -.13), (.13, .13, .13), .0095, 1200, None, ground=False)}


def nose_on():
    """O mesmo nariz, no lugar dele no rosto do palhaço."""
    z = J.skin_at(0, .186) + .045
    return {'Mesh': J._small(split([ball(0, .190, z, .066, hexc('#e8262c')), egg(-.022, .216, z + .053, .017, .013, .008, hexc('#ffb0a8'))], (-.10, .08, .10), (.10, .30, .42), .0075, 1100, None, ground=False))}


def knit(p, along):
    """Listras do cachecol."""
    return np.where((np.floor(along / .085) % 2 == 0)[..., None], hexc('#f0b429'), hexc('#d8433b'))


def scarf():
    """O cachecol caído no chão, em S."""
    pts = [(-.44, .045, .14), (-.26, .05, .20), (-.10, .05, .06), (.0, .06, -.12), (.18, .05, -.14), (.26, .05, .04), (.46, .045, .12)]
    along = lambda p: p[0] * 1.15 + .4
    band = lambda p: smax(polyline((p[0], p[1] * 1.9, p[2]), [(x, y * 1.9, z) for x, y, z in pts], .098) * .7, -p[1] - .01, .01)
    P = [(band, lambda p: knit(p, along(p)), 0)]
    for (x, y, z), d in ((pts[0], -1), (pts[-1], 1)):
        P += [stick((x + d * .07, .035, z + k * .045), (x + d * .17, .022, z + k * .060), .016, hexc('#f0b429')) for k in (-1.5, -.5, .5, 1.5)]
    return {'Mesh': split(P, (-.68, -.03, -.30), (.70, .16, .36), .0135, 3400, (.003, 9, 1))}


def scarf_on():
    """O cachecol em volta do pescoço, com uma ponta para a frente."""
    loop = lambda p: length(length(p[0], p[2] + .004) - .083, (p[1] - .800 + .12 * p[2]) * .80) - .036
    turn = lambda p: np.arctan2(p[0], p[2]) * .17 + 2
    P = [(loop, lambda p: knit(p, turn(p)), 0)]
    for x0, x1, low in ((.045, .075, .56), (.015, -.010, .62)):
        P += [(lambda p, x0=x0, x1=x1, low=low: smax(capsule((p[0], p[1], (p[2] - .125) * 1.7), (x0, .79, 0), (x1, low, 0), .038) * .8, low - p[1], .006), lambda p: knit(p, p[1] + .02), 0)]
        P += [stick((x1 + k * .020, low + .005, .125), (x1 + k * .024, low - .035, .128), .0085, hexc('#f0b429')) for k in (-1, 0, 1)]
    return {'Mesh': split(P, (-.16, .48, -.16), (.16, .88, .20), .0085, 3600, None, ground=False, ao_dist=.05)}


def _slip(u, v, k=1.0):
    """Sola de sapatilha: a ponta para +v e o calcanhar pequeno, separados."""
    toe = smin(length(u / 1.0, v - .055 * k) - .070 * k, length(u, v - .125 * k) - .048 * k, .05 * k)
    return np.minimum(toe, length(u, v + .115 * k) - .042 * k)


def slipperprint():
    return {'Mesh': mesh([(lambda p: smax(_slip(p[0], p[2], 1.35), np.abs(p[1]) - .009, .006), hexc('#6f97c9'), 0)], (-.14, -.03, -.26), (.14, .03, .28), .0085, None, tris=900, ground=False, ao_dist=.04)}


def bunnyprint():
    """Marca de coelho: as duas patas compridas na frente e as duas pequenas atrás."""
    def d(p):
        long_ = np.minimum(*[length((p[0] - s * .085) / 1.0, (p[2] - .09) / 2.1) - .048 for s in (-1, 1)])
        return np.minimum(long_, np.minimum(length(p[0] - .035, p[2] + .11) - .038, length(p[0] + .035, p[2] + .19) - .038))
    return {'Mesh': mesh([(lambda p: smax(d(p), np.abs(p[1]) - .009, .006), hexc('#6f97c9'), 0)], (-.18, -.03, -.26), (.18, .03, .24), .0085, None, tris=1000, ground=False, ao_dist=.04)}


def clue_photo(kind):
    P = [slab(0, 0, 0, .36, .43, .022, WHITE, .02), slab(0, .055, .016, .30, .31, .014, hexc('#3b63b0'), .01)]
    flat = lambda p, d, z=.030: smax(d, np.abs(p[2] - z) - .024, .01)
    if kind == 'carrot':
        t = lambda p: rot(mv(p, .01, .02, 0), 'z', 35)
        uv = lambda p: (t(p)[0], t(p)[1], 0 * p[2])
        bites = lambda p: np.minimum(length(uv(p)[0] - .085, uv(p)[1] + .15) - .075, length(uv(p)[0] + .055, uv(p)[1] + .19) - .085)
        P += [(lambda p: flat(p, smax(taper([(0, .10, 0), (0, -.24, 0)], [.095, .045])(uv(p)), -bites(p), .005)), CARROT, 0)]
        P += [(lambda p, a=a: flat(p, taper([(0, .17, 0), (a, .28, 0)], [.030, .014])(uv(p))), LEAF, 0) for a in (-.09, 0, .09)]
        P += [(lambda p, y=y, x=x: flat(p, capsule(uv(p), (x, y, 0), (x + .06, y, 0), .008), .044), CARROT_D, 0) for x, y in ((-.08, .10), (.0, .03), (-.06, -.05))]
    elif kind == 'slipper':
        P += [(lambda p, s=s: flat(p, _slip(rot(mv(p, s * .105, .05 + s * .045, 0), 'z', -8 * s)[0], rot(mv(p, s * .105, .05 + s * .045, 0), 'z', -8 * s)[1], 1.05)), SNOW, 0) for s in (-1, 1)]
    else:
        pts = [(-.20, .20, 0), (-.05, .22, 0), (.10, .14, 0), (-.02, .03, 0), (-.12, -.06, 0), (.04, -.13, 0), (.19, -.10, 0)]
        P += [(lambda p: flat(p, polyline((p[0], p[1], 0 * p[2]), pts, .062)), lambda p: knit(p, p[0] - p[1] * .9 + 2), 0)]
    return {'Mesh': split(P, (-.42, -.5, -.06), (.42, .5, .09), .013, 2300, None, ground=False)}


def flag_circus():
    """Bandeirinha da chegada do Mundo 3, com o nariz vermelho."""
    P = [egg(0, .02, 0, .15, .08, .15, SNOW), stick((0, 0, 0), (0, 1.22, 0), .038, WOOD, 0, .032), ball(0, 1.27, 0, .062, SHOW_RED)]
    cloth = lambda p: box(mv(p, .30, 0, .03 * np.sin(p[0] * 11)), .29, .19 - .10 * np.clip(p[0], 0, .6), .024, .02) * .85
    color = lambda p: np.where((length(p[0] - .24, p[1]) < .092)[..., None], hexc('#e8262c'), SUN)
    return {'Mesh': mesh(P, (-.2, -.05, -.2), (.2, 1.38, .2), .023, (.004, 8, 1), tris=700), 'Cloth': mesh([(cloth, color, 0)], (-.03, -.24, -.1), (.64, .24, .1), .0125, (.003, 8, 1), tris=3400, ground=False, ao_dist=.06)}


def top_hat():
    """A cartola da mágica, com fita roxa e uma estrela."""
    tilt = lambda p: rot(mv(p, 0, .530, -.030), 'x', -7)
    felt = hexc('#2f2850')
    r = lambda p: length(tilt(p)[0], tilt(p)[2])
    brim = lambda p: smax(np.abs(tilt(p)[1] - .55 * np.clip(np.abs(tilt(p)[0]) - .24, 0, 1) ** 1.5) - .020, r(p) - .425, .02) * .85
    crown = lambda p: smax(r(p) - .285 - .10 * np.clip(tilt(p)[1] - .10, 0, 1), np.maximum(tilt(p)[1] - .43, -tilt(p)[1]), .025)
    P = [(brim, felt, 0), (crown, felt, 0), (lambda p: smax(crown(p) - .013, np.abs(tilt(p)[1] - .075) - .050, .008), PURPLE_L, 0), (lambda p: smax(star2(tilt(p)[0] - .0, tilt(p)[1] - .085, .058), np.abs(tilt(p)[2] - .292) - .028, .008), SUN, 0)]
    return {'Mesh': J._small(mesh_split(P, (-.50, .36, -.52), (.50, 1.08, .46), .0135, (.0015, 8, 3), tris=8000, ground=False, ao_dist=.10))}


def held_carrot(bitten):
    """A cenoura na mão, com a ponta para a frente."""
    v, n, c, f = carrot(bitten)['Mesh']
    turn = lambda a: np.stack([a[:, 0], a[:, 2], -a[:, 1]], 1)
    return {'Mesh': (turn(v) * .62 + np.array((0, -.01, .02), 'f4'), turn(n), c, f)}


def held_nose():
    v, n, c, f = clown_nose()['Mesh']
    return {'Mesh': (v * .62 + np.array((0, -.02, .05), 'f4'), n, c, f)}


# ---------------------------------------------------------------- o boneco de neve

# Onde fica o nariz dele (o mesmo ponto de CircusScene.gd)
SNOW_NOSE = (0, 1.050, .205)


def snowman():
    P = [egg(0, .31, 0, .385, .345, .375, SNOW), egg(0, .73, .01, .275, .245, .265, SNOW, .02), egg(0, 1.075, .02, .215, .205, .205, SNOW, .02)]
    P += [ball(0, y, z, .028, hexc('#3b3350')) for y, z in ((.82, .262), (.70, .280), (.58, .262))]
    # Os galhos dos braços
    for s in (-1, 1):
        P += [(lambda p, s=s: taper([(s * .24, .78, .02), (s * .44, .88, .05), (s * .60, 1.00, .06)], [.026, .021, .012])(p), WOOD_D, 0), stick((s * .50, .925, .055), (s * .60, .90, .07), .012, WOOD_D), stick((s * .47, .90, .05), (s * .50, 1.03, .05), .012, WOOD_D)]
    # Um baldinho de chapéu
    q = lambda p: rot(mv(p, .03, 1.225, .0), 'z', -9)
    P += [(lambda p: cone(q(p), .185, .135, .22, .02), hexc('#3f9fd0'), 0), (lambda p: length(length(q(p)[0], q(p)[2]) - .185, q(p)[1] - .015) - .024, hexc('#8fd0ee'), 0)]
    P += [egg(s * .078, 1.125, .205, .026, .034, .018, hexc('#2f2a44')) for s in (-1, 1)] + [ball(s * .078 + .008, 1.138, .218, .0145, WHITE) for s in (-1, 1)] + [egg(s * .125, 1.055, .175, .034, .022, .02, hexc('#ffc4cf')) for s in (-1, 1)]

    def mouth(k):
        return [ball(x, .985 + k * (x * x * 5 - .018), .205 - x * x * 1.4, .0135, hexc('#2f2a44')) for x in np.linspace(-.085, .085, 6)]
    m = lambda parts, lo, hi, res, tris: split(parts, lo, hi, res, tris, (.003, 7, 1))
    return {'Mesh': m(P, (-.66, -.05, -.42), (.66, 1.50, .42), .020, 8000), 'Smile': mesh_split(mouth(1), (-.12, .9, .12), (.12, 1.05, .24), .007, None, tris=700, ao_dist=.03), 'Sad': mesh_split(mouth(-1), (-.12, .9, .12), (.12, 1.05, .24), .007, None, tris=700, ao_dist=.03)}


# ---------------------------------------------------------------- o coelho

BUNNY, BUNNY_D, VEST = hexc('#fbf7ff'), hexc('#d9d0ea'), PURPLE


def rabbit():
    """O coelho da mágica, de colete e gravata-borboleta. Olha para +Z. Montado em Rabbit3D.gd: cabeça no pescoço, orelhas na cabeça, patas no corpo."""
    trunk = lambda p: smin(ellipsoid(mv(p, 0, .185, -.045), .165, .170, .175), ellipsoid(mv(p, 0, .335, .025), .115, .145, .110), .08)
    fur = lambda p: BUNNY_D + (BUNNY - BUNNY_D) * np.clip(p[1] * 4 + .15, 0, 1)[..., None]
    P = [(trunk, fur, 0), (lambda p: smax(trunk(p) - .012, np.maximum(np.maximum(.235 - p[1], p[1] - .425), np.where(p[2] > 0, .030 + .30 * np.clip(p[1] - .27, 0, 1) - np.abs(p[0]), -1)), .008), VEST, 0), ball(0, .175, -.225, .070, WHITE)]
    P += [egg(s * .115, .110, -.02, .075, .105, .120, fur, .02) for s in (-1, 1)]
    P += [(lambda p, s=s: smax(ellipsoid(mv(p, s * .100, .032, .105), .050, .038, .115), -p[1] - .002, .008), BUNNY, 0) for s in (-1, 1)]
    P += [(lambda p, s=s: ellipsoid(rot(mv(p, s * .052, .438, .125), 'z', s * 14), .052, .036, .026), SUN, 0) for s in (-1, 1)] + [ball(0, .437, .138, .022, ORANGE)]

    # A cabeça, com a origem no pescoço
    face = lambda p: smin(smin(ellipsoid(mv(p, 0, .125, .015), .148, .135, .130), ellipsoid(mv(p, -.045, .072, .105), .058, .046, .048), .03), ellipsoid(mv(p, .045, .072, .105), .058, .046, .048), .03)
    H = [(face, BUNNY, 0), (lambda p: ellipsoid(mv(p, 0, .108, .148), .025, .018, .016), hexc('#ef7a94'), 0)]
    H += [(lambda p, s=s: ellipsoid(mv(p, s * .108, .085, .085), .024, .016, .018), hexc('#ffc9d6'), 0) for s in (-1, 1)]
    H += [slab(s * .0135, .022, .128, .0125, .024, .008, WHITE, .005) for s in (-1, 1)]
    H += [(lambda p: ellipsoid(mv(p, 0, .245, .035), .035, .040, .030), BUNNY, .02)]

    def on(x, y):
        a, b = 0., .5
        for _ in range(26):
            m = (a + b) / 2
            a, b = (m, b) if face([np.array([t], 'f4') for t in (x, y, m)])[0] < 0 else (a, m)
        return a
    E, S = [], []
    for s in (-1, 1):
        z = on(s * .064, .155)
        E += [egg(s * .064, .158, z - .003, .034, .044, .015, hexc('#fffaf0')), egg(s * .058, .154, z + .008, .021, .032, .011, INK), egg(s * .058 + .007, .167, z + .018, .007, .009, .005, WHITE)]
        S.append((taper([(s * (.064 + .036 * np.cos(a)), .148 + .026 * np.sin(a), on(s * (.064 + .036 * np.cos(a)), .148 + .026 * np.sin(a)) + .003) for a in np.linspace(0, np.pi, 8)], [.005, .008, .009, .010, .010, .009, .008, .005]), INK, 0))
    B = [(taper([(s * a, y, on(s * a, y) + .004) for a, y in ((.040, .212 + d), (.066, .224), (.092, .212))], [.006, .008, .004]), hexc('#8a7aa8'), 0) for s in (-1, 1) for d in (.0,)]
    # A orelha direita; a esquerda é espelhada
    ear = lambda p, k=0.: smax(taper([(0, -.02, 0), (.012, .12, 0), (.022, .27, -.01), (.026, .345, -.015)], [.036 - k, .052 - k, .046 - k, .020])(p), np.abs(p[2] + .02 * p[1] - k) - .024, .012)
    R = [(ear, BUNNY, 0), (lambda p: smax(ear(p, .020), .010 - p[2], .004), hexc('#ff9db6'), 0)]
    # A patinha da frente, presa no ombro
    A = [(lambda p: taper([(0, .01, 0), (0, -.09, .01), (0, -.145, .03)], [.044, .036, .040])(p), BUNNY, 0)]
    m = lambda parts, lo, hi, res, tris: mesh_split(parts, lo, hi, res, (.001, 9, 2), tris=tris, ground=False, ao_dist=.06)
    HB = (-.17, -.03, -.14), (.17, .31, .20)
    return {'Body': m(P, (-.24, -.02, -.32), (.24, .52, .26), .0095, 5200), 'Head': m(H, *HB, .0080, 4600), 'Eyes': mesh_split(E, (-.12, .09, .06), (.12, .22, .19), .0052, None, tris=1500, ao_dist=.04), 'EyesShut': mesh_split(S, (-.12, .09, .06), (.12, .22, .19), .0052, None, tris=700, ao_dist=.04),
            'BrowsUp': mesh_split(B, (-.12, .18, .04), (.12, .26, .19), .0052, None, tris=400, ao_dist=.04), 'Ear': m(R, (-.07, -.07, -.06), (.10, .39, .06), .0075, 1500), 'Arm': m(A, (-.06, -.20, -.06), (.06, .07, .09), .0080, 800)}


# ---------------------------------------------------------------- gente do circo

CLOWN = dict(SKIN=hexc('#ffd2a0'), SKIN_D=hexc('#eba070'), LINE=hexc('#b5442a'))
MAGE = dict(SKIN=hexc('#b06a3e'), SKIN_D=hexc('#85492a'), LINE=hexc('#2c1622'))
ACROBAT = dict(SKIN=hexc('#fcc08c'), SKIN_D=hexc('#e59562'), LINE=hexc('#7a3316'))


def clown_hair():
    """Dois tufos laranja dos lados, um chapeuzinho no alto e a maquiagem branca em volta da boca e dos olhos."""
    base, dark = hexc('#ff8126'), hexc('#d9530f')
    tone = lambda p: base + (dark - base) * np.clip(.35 + .6 * np.sin(p[0] * 38 + 2 * np.sin(p[1] * 31)) * np.sin(p[1] * 36 + p[2] * 30), 0, 1)[..., None]
    r = np.random.RandomState(6)
    puffs = []
    for s in (-1, 1):
        for i in range(34):
            t, u = i * 2.39996, 1 - 2 * (i + .5) / 34
            k = np.sqrt(1 - u * u)
            puffs.append((s * .335 + k * np.cos(t) * .115, .370 + u * .165, -.045 + k * np.sin(t) * .130, r.uniform(.058, .078)))
        puffs += [(s * x, y, z, .070) for x, y, z in ((.24, .50, -.08), (.20, .42, -.20), (.12, .36, -.27), (.26, .28, -.16), (.05, .42, -.27))]

    def balls(p):
        d = None
        for x, y, z, k in puffs:
            e = sphere(mv(p, x, y, z), k)
            d = e if d is None else np.minimum(d, e)
        return d
    paint = lambda d: (lambda p: smax(skull(p) - .0075, np.maximum(d(p), -p[2]), .004))
    lips = lambda p: (length(p[0] / .150, (p[1] - .112) / .078) - 1) * .078
    # Do nariz para baixo, sem cobrir o nariz
    P = [(balls, tone, 0), (paint(lambda p: np.maximum(lips(p), .052 - length(p[0], (p[1] - .186)))), WHITE, 0)]
    for s in (-1, 1):
        P += [(paint(lambda p, s=s: (length((p[0] - s * .122) / .080, (p[1] - .305) / .118) - 1) * .080), WHITE, 0), (paint(lambda p, s=s: length(p[0] - s * .188, p[1] - .165) - .036), hexc('#ff8f86'), 0)]
    q = lambda p: rot(mv(p, .075, .640, .02), 'z', -14)
    P += [(lambda p: cylinder(q(p), .165, .018, .012), ROYAL, 0), (lambda p: cone(q(p), .112, .098, .165, .02), ROYAL, 0), (lambda p: smax(cone(q(p), .122, .112, .165, .02), np.abs(q(p)[1] - .040) - .024, .006), SUN, 0),
          (lambda p: polyline(q(p), [(.07, .08, .08), (.09, .20, .09), (.10, .245, .10)], .011), GREEN, 0), (lambda p: sphere(mv(q(p), .10, .265, .105), .040), ROSE, 0), (lambda p: sphere(mv(q(p), .10, .265, .135), .020), SUN, 0)]
    return _hair_mesh(P, 12000, (-.56, -.10, -.46), (.56, 1.00, .36))


def clown_head():
    with colors(LIFT=.008):
        return person(CLOWN, clown_hair, lift=.008, lashes=False)


def clown_clothes():
    """Camisa amarela de bolas, gola de babado, suspensórios, calça larga e sapatões."""
    shirt = lambda p: J._tube(p, [(.455, .176, .150), (.56, .172, .146), (.68, .145, .112), (.745, .122, .094), (.785, .088, .076), (.812, .060, .058)])
    pants = lambda p: smax(J._tube(p, [(.385, .200, .165), (.47, .196, .166), (.56, .182, .155), (.62, .172, .146)]), p[1] - .575, .02)
    dots = lambda shape, pts: [(lambda p: smax(shape(p) - .005, np.minimum.reduce([np.where((p[2] > 0) == f, length(p[0] - x, p[1] - y) - r, 1) for x, y, r, f in pts]) * .8, .003), SHOW_RED, 0)]
    P = [(lambda p: J._tube(p, J.BODY), hexc('#2fa58f'), 0), (shirt, SUN, 0)] + dots(shirt, [(-.020, .70, .026, True), (.112, .665, .026, True), (-.110, .635, .024, True), (.030, .615, .026, True), (-.07, .68, .028, False), (.07, .66, .028, False), (0, .61, .028, False)]) + [(pants, hexc('#2fa58f'), 0)]
    for s in (-1, 1):
        P += [(lambda p, s=s: smax(shirt(p) - .011, np.maximum(np.abs(np.abs(p[0]) - .070) - .015, .55 - p[1]), .004), ROYAL, 0)] if s > 0 else []
        P += [ball(s * .072, .560, J._surface(pants, s * .072, .555) + .006, .022, SHOW_CREAM)]
    # O babado: um disco ondulado em volta do pescoço
    a = lambda p: np.arctan2(p[0], p[2])
    ruff = lambda y, R, k: (lambda p: smax(np.abs(p[1] - y - .020 * np.sin(a(p) * 11 + k) * np.clip((length(p[0], p[2]) - .06) * 9, 0, 1)) - .013, length(p[0], p[2]) - R, .01) * .7)
    P += [(ruff(.785, .175, 0), WHITE, 0), (ruff(.812, .135, 1.5), hexc('#ffe3ea'), 0), stick((0, .78, 0), (0, .85, -.01), .050, CLOWN['SKIN'])]
    with colors(**{k: CLOWN[k] for k in ('SKIN', 'SKIN_D')}):
        sleeve = J.arm(SUN, WHITE, print_on=lambda c: dots(c, [(.0, -.07, .022, True), (.012, -.17, .022, True), (.0, -.12, .024, False)]))
    ground = -J.HIP
    turn = lambda p: rot(p, 'y', 16)
    leg = lambda p: smax(capsule(p, (0, .02, 0), (0, -.36, 0), .088, .100), -.345 - p[1], .02)
    foot = lambda p: smax(smin(ellipsoid(mv(turn(p), 0, ground + .062, .100), .092, .078, .115), ellipsoid(mv(turn(p), 0, ground + .055, -.005), .066, .066, .080), .05), ground + .002 - p[1], .012)
    L = [(leg, hexc('#2fa58f'), 0), (lambda p: smax(leg(p) - .012, np.abs(p[1] + .325) - .026, .008), SUN, 0), (foot, SHOW_RED, 0), (lambda p: smax(foot(p) - .008, p[1] - ground - .024, .005), WHITE, 0)] + [(lambda p, i=i: capsule(turn(p), (-.028, ground + .124 - .010 * i, .050 + .026 * i), (.028, ground + .124 - .010 * i, .050 + .026 * i), .009), WHITE, 0) for i in range(3)]
    return {'Torso': mesh_split(P, (-.25, .33, -.22), (.25, .88, .22), .0075, (.001, 9, 1), tris=12000, ground=False, ao_dist=.07), 'Arm': sleeve, 'Leg': mesh_split(L, (-.16, -.49, -.14), (.18, .12, .25), .0085, (.001, 9, 3), tris=3600, ground=False, ao_dist=.06)}


def mage_clothes():
    """Fraque roxo com lapela dourada, camisa branca e gravata-borboleta."""
    coat = lambda p: J._tube(p, [(.335, .178, .136), (.44, .160, .124), (.55, .140, .110), (.67, .138, .106), (.745, .122, .095), (.790, .090, .078), (.820, .060, .060)])
    body = lambda p: J._tube(p, J.BODY)
    # Curto na frente e comprido atrás
    open_ = lambda p: np.where(p[2] > 0, np.interp(p[1], [.45, .53, .62, .76, .82], [.200, .055, .020, .062, .046]) - np.abs(p[0]), -1)
    cloth = lambda p: smax(coat(p), open_(p), .012)
    P = [(body, hexc('#2f2850'), 0), (lambda p: smax(body(p) - .006, np.maximum(.545 - p[1], -p[2]), .004), WHITE, 0), (cloth, PURPLE, 0), (lambda p: smax(coat(p) - .012, np.maximum(np.maximum(open_(p), np.abs(p[0]) - np.interp(p[1], [.45, .53, .62, .72, .80], [.0, .072, .058, .118, .080])), np.maximum(.545 - p[1], -p[2])), .006), SUN, 0)]
    z = J._surface(body, 0, .765)
    P += [(lambda p, s=s: ellipsoid(rot(mv(p, s * .034, .775, z + .020), 'z', s * 14), .034, .023, .016), SHOW_RED, 0) for s in (-1, 1)] + [ball(0, .775, z + .028, .014, SHOW_D)] + [ball(0, y, J._surface(body, 0, y) + .012, .010, SUN) for y in (.70, .645, .59)]
    P += [stick((0, .78, 0), (0, .85, -.01), .050, MAGE['SKIN'])]
    with colors(**{k: MAGE[k] for k in ('SKIN', 'SKIN_D')}):
        return {'Torso': J._torso(P), 'Arm': J.arm(PURPLE, WHITE, button=SUN), 'Leg': J.leg(hexc('#2f2850'), hexc('#2f2850'), hexc('#1f1a34'), hexc('#120e22'))}


def cape():
    """Capa vermelha por dentro e escura por fora."""
    fold = lambda p: .016 * np.sin(p[0] * 42) * np.clip((.78 - p[1]) * 3, 0, 1)
    wide = lambda p: np.interp(p[1], [.12, .50, .76, .82], [.300, .225, .135, .085])
    back = lambda p: -(np.interp(p[1], [.12, .50, .76, .82], [.200, .170, .115, .080]) - .30 * p[0] ** 2 * 3) + fold(p)
    sheet = lambda p, z0: smax(np.abs(p[2] - back(p) - z0) - .009, np.maximum(np.abs(p[0]) - wide(p), np.maximum(.12 - p[1], p[1] - .825)), .008) * .75
    P = [(lambda p: sheet(p, 0.), hexc('#2f2850'), 0), (lambda p: sheet(p, .016), SHOW_RED, 0), (lambda p: smax(length(length(p[0], p[2] + .010) - .088, (p[1] - .805) * .7) - .020, p[2] - .055, .015), SUN, 0)]
    return {'Mesh': mesh_split(P, (-.33, .08, -.30), (.33, .86, .12), .0095, None, tris=5200, ground=False, ao_dist=.08)}


def bun_hair():
    """Trapezista: ruiva, com o cabelo puxado em dois coques e uma franjinha."""
    base, dark = hexc('#d9622a'), hexc('#9c3a14')
    strands = lambda p: np.sin(np.arctan2(p[0], p[1] - .30) * 17 + p[2] * 8)
    tone = lambda p: base + (dark - base) * np.clip(.35 - .5 * strands(p) + (.12 - p[1]) * .9, 0, 1)[..., None] * .8
    line = lambda x: np.interp(x, [-.33, -.245, -.17, -.06, .0, .06, .17, .245, .33], [.20, .34, .43, .480, .490, .480, .43, .34, .20])

    def cap(p):
        d = ellipsoid(mv(p, 0, .370, -.020), .312, .318, .318) + .006 * strands(p)
        return smax(d, np.minimum(line(p[0]) - p[1], p[2] - np.interp(p[1], [.20, .37], [-.10, .03])), .02) * .9
    P = [(cap, tone, 0), (lambda p: ellipsoid(mv(p, 0, .200, -.150), .265, .170, .140), tone, .05)]
    for s in (-1, 1):
        q = lambda p, s=s: mv(p, s * .205, .670, -.055)
        P += [(lambda p, q=q: sphere(q(p), .125) + .010 * np.sin(np.arctan2(q(p)[1], q(p)[0]) * 3 + length(*q(p)) * 60), tone, 0), (lambda p, s=s: ellipsoid(rot(mv(p, s * .165, .585, -.045), 'z', s * 38), .092, .030, .092), MINT, 0)]
        P.append((lambda p, s=s: taper([(s * .245, .37, .06), (s * .272, .27, .05), (s * .262, .17, .045), (s * .285, .11, .06)], [.030, .026, .018, .005])(p), tone, 0))
    near = lambda pts, out=.020: [(x, y, J.skin_at(x, y) + out) if y < .60 else (x, y, .20) for x, y in pts]
    for pts in ([(.02, .59), (-.03, .53), (-.08, .475), (-.125, .435)], [(.03, .59), (.045, .53), (.06, .475), (.045, .43)], [(.0, .59), (-.10, .54), (-.17, .47), (-.205, .41)], [(.05, .59), (.12, .54), (.17, .48), (.205, .41)]):
        P.append((lambda p, e=near(pts): taper(e, list(np.linspace(.042, .010, 4)))(p), tone, .012))
    return _hair_mesh(P, 9500, (-.46, -.10, -.46), (.46, .84, .36))


def acrobat_clothes():
    """Maiô turquesa com estrela, saia de tule rosa, meia-calça e sapatilhas."""
    suit = lambda p: J._tube(p, [(.430, .130, .104), (.50, .122, .098), (.58, .114, .090), (.68, .114, .086), (.745, .100, .080), (.775, .086, .070), (.800, .062, .056)])
    a = lambda p: np.arctan2(p[0], p[2])
    tulle = lambda y, R, k: (lambda p: smax(np.abs(p[1] - y + .32 * np.clip(length(p[0], p[2]) - .10, 0, 1) - .014 * np.sin(a(p) * 13 + k) * np.clip((length(p[0], p[2]) - .10) * 9, 0, 1)) - .010, np.maximum(length(p[0], p[2]) - R, .06 - length(p[0], p[2])), .008) * .7)
    P = [(lambda p: J._tube(p, J.BODY), ROSE_L, 0), (suit, MINT, 0), (tulle(.485, .225, 0), ROSE, 0), (tulle(.508, .195, 1.5), ROSE_L, 0), (lambda p: smax(suit(p) - .009, np.abs(p[1] - .515) - .015, .005), SUN, 0)]
    P += [(lambda p: smax(suit(p) - .009, np.maximum(star2(p[0], p[1] - .665, .042), -p[2]), .004), SUN, 0), stick((0, .77, 0), (0, .85, -.01), .050, ACROBAT['SKIN'])]
    with colors(**{k: ACROBAT[k] for k in ('SKIN', 'SKIN_D')}):
        sleeve = J.arm(MINT, short=True)
    ground = -J.HIP
    turn = lambda p: rot(p, 'y', 14)
    foot = lambda p: smax(smin(ellipsoid(mv(turn(p), 0, ground + .034, .038), .050, .040, .084), ellipsoid(mv(turn(p), 0, ground + .042, -.008), .044, .046, .050), .03), ground + .002 - p[1], .010)
    L = [(lambda p: capsule(p, (0, .0, 0), (0, ground + .05, 0), .056, .040), hexc('#ffe3ea'), 0), (foot, ROSE, 0), (lambda p: length(length(turn(p)[0], turn(p)[2]) - .046, p[1] - ground - .105 - .3 * turn(p)[2]) - .009, ROSE, 0), (lambda p: length(length(turn(p)[0], turn(p)[2]) - .047, p[1] - ground - .125 + .3 * turn(p)[2]) - .009, ROSE, 0)]
    return {'Torso': J._torso(P), 'Arm': sleeve, 'Leg': mesh_split(L, (-.12, -.49, -.10), (.12, .09, .18), .0075, (.001, 9, 3), tris=3000, ground=False, ao_dist=.06)}


CIRCUS = {
    'tub': tub, 'tub_2': show_ball, 'hatboxes': hatboxes, 'hatboxes_2': drum, 'logs': logs, 'logs_2': snow_barrel, 'snow_rock': lambda: snow_rock(1), 'snow_rock_2': lambda: snow_rock(2), 'cube_magic': magic_box,
    'patch_sawdust': patch_sawdust, 'patch_rug': patch_rug, 'hole_hat': hat_hole,
    'popcorn': popcorn, 'balloons': balloons, 'pins': pins, 'unicycle': unicycle, 'cannon': cannon, 'spotlight': spotlight, 'bleachers': bleachers, 'mirror': mirror, 'rack': rack, 'poster': poster, 'wagon': wagon, 'sled': sled, 'snow_bush': snow_bush, 'reeds': reeds,
    'curtain': curtain, 'curb': curb, 'trapeze': trapeze,
    'carrot': carrot, 'carrot_bitten': lambda: carrot(True), 'clown_nose': clown_nose, 'scarf': scarf, 'slipperprint': slipperprint, 'bunnyprint': bunnyprint, 'clue_carrot': lambda: clue_photo('carrot'), 'clue_slipper': lambda: clue_photo('slipper'), 'clue_scarf': lambda: clue_photo('scarf'),
    'flag_circus': flag_circus, 'hat_top': top_hat, 'hat_nose': nose_on, 'back_scarf': scarf_on, 'back_cape': cape, 'hand_carrot': lambda: held_carrot(False), 'hand_nose': held_nose, 'snowman': snowman, 'rabbit': rabbit,
    'head_clown': clown_head, 'head_mage': lambda: person(MAGE, lambda: straight_hair(hexc('#4a3566'), hexc('#241733'))), 'head_acrobat': lambda: person(ACROBAT, bun_hair),
    'outfit_clown': clown_clothes, 'outfit_mage': mage_clothes, 'outfit_acrobat': acrobat_clothes}
