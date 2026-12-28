"""O Mundo 4, As Estátuas que Andam: o museu à noite (salão das estátuas, Egito, dinossauros e espaço), mais o vigia, a
restauradora e o robô de limpeza.

Cada sala tem os seus obstáculos (dois modelos, o segundo com "_2"), que nunca aparecem como enfeite: ânforas e tocos de
coluna no salão, pirâmides e jarros no Egito, ovos e crânios nos dinossauros, meteoros e cápsulas no espaço.
Nas fases só existe uma estátua: o bloco que a Júlia empurra. Nenhuma outra estátua, nem pedestal, serve de enfeite.
Este mistério não existe na série: os personagens usam o corpo e o rosto dela para combinar com o resto.
"""
import numpy as np

import julia as J
from beach import in_hand, short_hair, striped
from circus import ring, star2, star_in_front, star_on_top
from friends import colors, curly_hair, person
from julia import INK, box, skull, taper
from props import ball, egg, slab, stick
from room import BLACK, GREEN, ORANGE, TEAL, WHITE, WOOD, WOOD_D, WOOD_L, split
from sdf import *

MARBLE, MARBLE_D = hexc('#f3eee6'), hexc('#b9b3c4')
BRASS, BRASS_D = hexc('#f0b93a'), hexc('#b97f22')
VELVET, VELVET_D = hexc('#c23a4a'), hexc('#8c2438')
LAPIS, LAPIS_D = hexc('#2b62b8'), hexc('#1c3f7e')
SANDY, SANDY_D, TURQ = hexc('#ecc277'), hexc('#c9924a'), hexc('#2fb3a4')
BONE, BONE_D = hexc('#fbf0d4'), hexc('#d8bd8c')
LEAFY, LEAFY_D = hexc('#6fb04a'), hexc('#3f7f3c')
NIGHT, VIOLET, CYAN = hexc('#2a2f6e'), hexc('#7a5bd0'), hexc('#66e4ff')
METAL, METAL_D = hexc('#c5cbd8'), hexc('#7d8696')
SHELL, SHELL_D, SCREEN = hexc('#f4f7fb'), hexc('#aebcd0'), hexc('#1d2a48')


def veined(p):
    """Mármore: branco com veios cinza-lilás."""
    v = np.abs(np.sin(p[0] * 7 + 2.2 * np.sin(p[1] * 5 + p[2] * 3) + p[2] * 6))
    return MARBLE + (MARBLE_D - MARBLE) * (np.clip(1 - v * 5, 0, 1) * .8)[..., None]


def flat_z(p, d, z, t=.022):
    return smax(d, np.abs(p[2] - z) - t, .008)


# ---------------------------------------------------------------- obstáculos

def amphora():
    """Salão: ânfora grande, azul, com faixas de ouro."""
    r = lambda y: np.interp(y, [.0, .06, .12, .30, .48, .62, .70, .78, .86], [.20, .20, .15, .33, .385, .30, .175, .150, .225])
    body = lambda p: smax((length(p[0], p[2]) - r(p[1])) * .80, np.abs(p[1] - .43) - .43, .03)
    hole = lambda p: cylinder(mv(p, 0, .90, 0), .150, .12, .02)

    zig = lambda p: np.abs(p[1] - .465 - .055 * (2 / np.pi) * np.arcsin(np.sin(np.arctan2(p[0], p[2]) * 9))) * .8 - .016
    P = [(lambda p: smax(body(p), -hole(p), .015), LAPIS, 0), (lambda p: smax(body(p) - .013, zig(p), .006), MARBLE, 0)] + [(lambda p, y=y: smax(body(p) - .014, np.abs(p[1] - y) - .022, .008), BRASS, 0) for y in (.09, .335, .60, .825)]
    P += [(lambda p, s=s: polyline(p, [(s * .15, .77, 0), (s * .33, .775, 0), (s * .385, .66, 0), (s * .33, .54, 0)], .034), BRASS, 0) for s in (-1, 1)]
    return {'Mesh': split(P, (-.48, -.05, -.46), (.48, .95, .46), .0195, 4200)}


def column_stub():
    """Salão: toco de coluna de mármore rosa (o branco sumiria no chão), com caneluras."""
    a = lambda p: np.arctan2(p[0], p[2])
    shaft = lambda p: smax(length(p[0], p[2]) - .325 + .028 * np.abs(np.cos(a(p) * 6)), p[1] - .70 - .10 * p[0] - .03 * np.sin(p[0] * 13 + p[2] * 11), .03) * .85
    groove = lambda p: veined(p) * (.74 + .26 * np.clip(1.4 - np.abs(np.cos(a(p) * 6)) * .9, 0, 1))[..., None]
    pink = lambda f: (lambda p: f(p) * np.array((.98, .62, .54), 'f4'))
    P = [slab(0, .065, 0, .43, .065, .43, pink(veined), .03), ring(.345, .175, .055, BRASS), (shaft, pink(groove), 0)]
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, .82, .48), .0195, 3400)}


def pyramid_gold():
    """Egito: miniatura de pirâmide, com degraus e a ponta de ouro."""
    P = []
    for i, w in enumerate((.445, .350, .255, .165)):
        tone = lambda p, i=i: (SANDY + (SANDY_D - SANDY) * (.35 * (i % 2)))
        P.append(slab(0, .10 + i * .185, 0, w, .10, w, SANDY if i % 2 else SANDY_D * 1.08, .022))
    tip = lambda p: smax((np.maximum(np.abs(p[0]), np.abs(p[2])) + (p[1] - .98) * .52) * .85, .715 - p[1], .02)
    P.append((tip, BRASS, 0))
    P += [slab(0, .105, s * .440, .085, .080, .02, hexc('#7a4a26'), .01) for s in (1,)]
    P += [slab(-.26 + .52 * j, .285, .352, .052, .028, .014, TURQ, .006) for j in (0, 1)]
    return {'Mesh': split(P, (-.5, -.05, -.5), (.5, 1.02, .5), .0195, 3000)}


def canopic():
    """Egito: jarro listrado com tampa de escaravelho."""
    r = lambda y: np.interp(y, [0, .08, .30, .50, .60], [.26, .29, .375, .345, .270])
    body = lambda p: smax((length(p[0], p[2]) - r(p[1])) * .9, np.abs(p[1] - .30) - .30, .03)
    P = striped(body, lambda p: np.sin(p[1] * 31) * .03, SANDY, TURQ)
    P += [ring(.265, .60, .045, BRASS), (lambda p: ellipsoid(mv(p, 0, .66, 0), .255, .13, .275), LAPIS, 0)]
    P += [(lambda p: smax(ellipsoid(mv(p, 0, .66, 0), .268, .143, .288), np.abs(p[0]) - .016, .005), BRASS, 0), (lambda p: smax(ellipsoid(mv(p, 0, .66, 0), .268, .143, .288), np.abs(p[2] - .09) - .018, .005), BRASS, 0), egg(0, .68, .235, .125, .075, .085, LAPIS_D)]
    return {'Mesh': split(P, (-.46, -.05, -.46), (.46, .84, .46), .0195, 3400)}


def dino_egg():
    """Dinossauros: ovo pintado, no ninho de gravetos."""
    shape = lambda p: ellipsoid(mv(p, 0, .47, 0), .305 - .05 * np.clip(p[1] - .4, 0, 1), .43, .305 - .05 * np.clip(p[1] - .4, 0, 1))
    r = np.random.RandomState(4)
    dots = []
    for i in range(22):
        t, u = i * 2.39996, 1 - 2 * (i + .5) / 22
        k = np.sqrt(1 - u * u)
        dots.append((k * np.cos(t) * .30, .47 + u * .42, k * np.sin(t) * .30, r.uniform(.045, .080)))

    def tone(p):
        m = np.min([length(p[0] - x, p[1] - y, p[2] - z) - q for x, y, z, q in dots], 0) < 0
        return np.where(m[..., None], hexc('#3fa58e'), hexc('#fff0cf'))
    P = [(shape, tone, 0)]
    for i in range(20):
        a = 2 * np.pi * i / 20 + r.uniform(-.1, .1)
        b, y, R = a + r.uniform(.5, .9), .05 + .075 * (i % 3), .385 + .02 * (i % 2)
        P.append(stick((np.sin(a) * R, y, np.cos(a) * R), (np.sin(b) * R, y + r.uniform(-.02, .05), np.cos(b) * R), .040, [WOOD_D, WOOD, hexc('#a87a3c')][i % 3]))
    return {'Mesh': split(P, (-.50, -.05, -.50), (.50, .95, .50), .0195, 4600)}


def dino_skull():
    """Dinossauros: crânio de tiranossauro em cima de uma pedra."""
    q = lambda p: mv(p, 0, .52, -.04)
    top = lambda p: smin(ellipsoid(mv(q(p), 0, .02, -.10), .245, .225, .245), box(mv(q(p), 0, -.015, .19), .165, .120, .235, .08), .10)
    P = [slab(0, .11, 0, .42, .11, .42, hexc('#8c7a68'), .05), (lambda p: smax(top(p), -sphere(mv(q(p), 0, .02, .47), .03), .01), BONE, 0)]
    P += [(lambda p: box(rot(mv(q(p), 0, -.215, .13), 'x', 9), .150, .045, .255, .04), BONE_D, 0)]
    for s in (-1, 1):
        P += [(lambda p, s=s: ellipsoid(mv(q(p), s * .185, .055, .035), .075, .085, .085), INK, 0), (lambda p, s=s: ellipsoid(mv(q(p), s * .065, .055, .415), .026, .032, .026), INK, 0), (lambda p, s=s: ellipsoid(mv(q(p), s * .150, .185, .03), .070, .040, .100), BONE, 0)]
        P += [(lambda p, s=s, i=i: taper([(s * .125, -.105, .10 + i * .085), (s * .130, -.195, .11 + i * .085)], [.032, .010])(q(p)), WHITE, 0) for i in range(4)]
    P += [(lambda p, x=x: taper([(x, -.105, .405), (x, -.190, .41)], [.030, .010])(q(p)), WHITE, 0) for x in (-.065, .0, .065)]
    return {'Mesh': split(P, (-.46, -.05, -.46), (.46, .86, .50), .0165, 5200)}


def meteor():
    """Espaço: meteoro cheio de crateras, com cristais."""
    spots = [(.22, .62, .24, .11), (-.26, .50, .27, .13), (.05, .27, .40, .10), (-.05, .78, -.03, .12), (.38, .32, .02, .11), (-.38, .30, -.05, .10), (.02, .40, -.40, .13)]
    rock = lambda p: smin(ellipsoid(mv(p, 0, .36, 0), .40, .37, .385), ellipsoid(mv(p, -.05, .60, .02), .26, .20, .25), .10)

    def shape(p):
        d = rock(p)
        for x, y, z, r in spots:
            d = smax(d, -sphere(mv(p, x * 1.08, y * 1.04, z * 1.08), r), .03)
        return d

    def tone(p):
        m = np.min([sphere(mv(p, x * 1.08, y * 1.04, z * 1.08), r) for x, y, z, r in spots], 0)
        return np.where((m < .012)[..., None], hexc('#5f4f96'), hexc('#c0aeea'))
    P = [(shape, tone, 0)]
    P += [(lambda p, a=a, b=b, r=r: taper([a, b], [r, .012])(p), CYAN * .92, 0) for a, b, r in (((.20, .60, -.10), (.36, .86, -.14), .070), ((.13, .66, -.16), (.14, .93, -.24), .062), ((-.30, .15, .28), (-.42, .34, .40), .058))]
    return {'Mesh': split(P, (-.50, -.05, -.50), (.50, .97, .50), .0195, 4200, (.010, 7, 2))}


def capsule_pod():
    """Espaço: cápsula de astronauta que voltou da Lua."""
    a = lambda p: np.arctan2(p[0], p[2])
    body = lambda p: cone(mv(p, 0, .10, 0), .425, .185, .62, .05)
    P = [(lambda p: ellipsoid(mv(p, 0, .12, 0), .440, .115, .440), hexc('#4a3c4c'), 0), (body, lambda p: np.where((np.abs(np.sin(a(p) * 3)) < .10)[..., None], METAL_D, SHELL), 0)]
    P += [(lambda p: smax(body(p) - .014, np.abs(p[1] - .185) - .035, .01), ORANGE, 0), (lambda p: smax(body(p) - .014, np.abs(p[1] - .60) - .030, .01), ORANGE, 0), (lambda p: cylinder(mv(p, 0, .765, 0), .125, .055, .02), METAL_D, 0), ball(0, .83, 0, .055, VELVET)]
    w = lambda p: rot(mv(p, 0, .42, .325), 'x', -21)
    P += [(lambda p: torus(w(p), .105, .030), METAL_D, 0), (lambda p: smax(length(w(p)[0], w(p)[1]) - .10, np.abs(w(p)[2]) - .03, .01), CYAN, 0)]
    return {'Mesh': split(P, (-.48, -.05, -.48), (.48, .92, .48), .0195, 3800)}


# ---------------------------------------------------------------- o bloco: uma estátua de gato num carrinho

def _cat_statue(p0, scale=1.0, body=None, gold=BRASS, dark=hexc('#23262f')):
    """Gato egípcio sentado, com colar e brincos. p0: onde ficam os pés."""
    t = lambda f: (lambda p: f([v / scale for v in mv(p, *p0)]) * scale)
    trunk = lambda q: smin(smin(ellipsoid(mv(q, 0, .20, -.05), .165, .20, .19), capsule(q, (0, .28, .0), (0, .48, .05), .115, .085), .08), ellipsoid(mv(q, 0, .60, .075), .125, .110, .115), .05)
    P = [(t(trunk), dark, 0)]
    P += [(t(lambda q, s=s: taper([(s * .062, .38, .10), (s * .064, .15, .155), (s * .064, .03, .165)], [.052, .042, .044])(q)), dark, .03) for s in (-1, 1)]
    P += [(t(lambda q, s=s: ellipsoid(mv(q, s * .125, .10, .02), .070, .110, .125)), dark, .03) for s in (-1, 1)]
    P += [(t(lambda q, s=s: ellipsoid(mv(q, s * .066, .025, .205), .042, .028, .055)), dark, .02) for s in (-1, 1)]
    P += [(t(lambda q, s=s: smax(taper([(s * .070, .665, .06), (s * .098, .800, .05)], [.055, .012])(q), np.abs(q[2] - .055) - .030, .01)), dark, .012) for s in (-1, 1)]
    P += [(t(lambda q: ellipsoid(mv(q, 0, .572, .170), .055, .038, .042)), dark, .03)]
    P += [(t(lambda q: smax(length(length(q[0], q[2] - .045) - .105, (q[1] - .445 + .25 * (q[2] - .045)) * .8) - .032, -9 - q[1], .01)), gold, 0), (t(lambda q: sphere(mv(q, 0, .385, .175), .036)), TURQ, 0)]
    P += [(t(lambda q, s=s: ellipsoid(mv(q, s * .050, .620, .172), .030, .020, .016)), gold, 0) for s in (-1, 1)] + [(t(lambda q: ellipsoid(mv(q, 0, .588, .212), .024, .020, .020)), gold, 0)]
    return P


def statue_block():
    """O bloco do Mundo 4: a estátua do gato em cima de um caixote com rodinhas, do tamanho da casa."""
    P = [slab(0, .235, 0, .395, .145, .395, VELVET, .035), slab(0, .385, 0, .420, .032, .420, BRASS, .02), slab(0, .100, 0, .420, .030, .420, BRASS, .02)]
    P += [star_in_front(0, .240, .400, .090, BRASS, .016)] + [(lambda p, s=s: smax(star2(p[2], p[1] - .240, .090), np.abs(p[0] - s * .400) - .016, .008), BRASS, 0) for s in (-1, 1)]
    for a in (-1, 1):
        for b in (-1, 1):
            P.append((lambda p, a=a, b=b: cylinder(rot(mv(p, a * .315, .055, b * .315), 'z', 90), .058, .045, .015), METAL_D, 0))
    P += _cat_statue((0, .405, -.02), .82)
    return {'Mesh': split(P, (-.5, -.03, -.5), (.5, 1.10, .5), .0175, 6000)}


# ---------------------------------------------------------------- chão que segura, passagem e ventilador

def patch_velvet():
    """Salão: tapetinho azul redondo, com beirada dourada."""
    d = lambda p, r, y, h: cylinder(mv(p, 0, y, 0), r, h, .015)
    P = [(lambda p: d(p, .465, .035, .035), BRASS, 0), (lambda p: d(p, .405, .050, .035), LAPIS, 0), (lambda p: d(p, .275, .058, .034), hexc('#4f86d8'), 0), star_on_top(0, .095, 0, .125, BRASS, .012)]
    return {'Mesh': split(P, (-.52, -.03, -.52), (.52, .14, .52), .0165, 1700)}


def patch_reed():
    """Egito: esteira de palha com listras."""
    weave = lambda p: hexc('#e2b659') + (hexc('#b9803a') - hexc('#e2b659')) * (np.sin(p[0] * 62) * np.sin(p[2] * 40) > 0)[..., None] * .7
    P = [slab(0, .035, 0, .455, .035, .42, weave, .02)] + [slab(s * .33, .045, 0, .045, .034, .425, c, .01) for s, c in ((-1, TURQ), (1, TURQ))] + [slab(s * .23, .045, 0, .025, .034, .425, VELVET, .01) for s in (-1, 1)]
    return {'Mesh': split(P, (-.52, -.03, -.48), (.52, .12, .48), .0165, 1500)}


def patch_moss():
    """Dinossauros: tapete de folhas grandes."""
    P = [(lambda p: smax((length(p[0], p[2]) - .40 - .03 * np.sin(np.arctan2(p[2], p[0]) * 5)) * .6, np.abs(p[1] - .02) - .035, .02), LEAFY_D, 0)]
    for i in range(9):
        a = 2 * np.pi * i / 9 + .3 * (i % 2)
        R = .27 if i % 2 else .23
        q = lambda p, a=a, R=R: rot(mv(p, np.sin(a) * R, .055 + .012 * (i % 3), np.cos(a) * R), 'y', np.degrees(a))
        P += [(lambda p, q=q: smax(length(q(p)[0] / .55, q(p)[2]) - .20, np.abs(q(p)[1]) - .022, .012) * .7, [LEAFY, hexc('#8cc65a'), hexc('#57a04a')][i % 3], 0)]
    return {'Mesh': split(P, (-.52, -.04, -.52), (.52, .13, .52), .0165, 2400)}


def patch_moon():
    """Espaço: pedaço de chão da Lua, com craterinhas."""
    c = [(-.17, .12, .12), (.18, -.10, .15), (.10, .25, .08), (-.16, -.24, .09)]
    a = lambda p: np.arctan2(p[2], p[0])

    def top(p):
        h = 0.
        for x, z, r in c:
            t = length(p[0] - x, p[2] - z) / r
            h = h + .026 * np.exp(-((t - 1) * 4) ** 2) - .030 * np.clip(1 - t * t, 0, 1)
        return .075 + h
    P = [(lambda p: smax((length(p[0], p[2]) - .45 - .02 * np.sin(a(p) * 5)) * .7, np.maximum((p[1] - top(p)) * .8, -p[1] - .02), .025), lambda p: hexc('#d7d9ee') - (np.min([length(p[0] - x, p[2] - z) / r for x, z, r in c], 0) < .85)[..., None] * hexc('#38385a'), 0)]
    return {'Mesh': split(P, (-.52, -.04, -.52), (.52, .15, .52), .0165, 2200)}


def fan():
    """Ventilador de chão: a Júlia passa por cima, e a seta mostra para onde ele sopra (+X)."""
    blades = []
    for i in range(3):
        def f(p, i=i):
            q = rot(p, 'y', i * 120)
            return smax(length(q[0] / 1.5, q[2] - .02) - .098, np.abs(mv(q, .155, 0, 0)[1] - .045 - q[2] * .14) - .020, .012) if False else smax(length((q[0] - .150) / 1.45, q[2]) - .088, np.abs(q[1] - .045 - q[2] * .14) - .018, .012) * .8
        blades.append((f, CYAN * .9, 0))
    P = [ring(.325, .035, .034, METAL_D)] + blades + [egg(0, .06, 0, .070, .040, .070, ORANGE)]

    def arrow(p):
        a = capsule(p, (.02, .03, -.17), (.17, .03, 0), .042)
        return np.minimum(a, capsule(p, (.02, .03, .17), (.17, .03, 0), .042))
    return {'Mesh': split(P, (-.38, -.03, -.38), (.38, .13, .38), .0145, 2400, None), 'Arrow': mesh([(lambda p: arrow(mv(p, .16, .02, 0)), WHITE, 0)], (-.05, -.05, -.25), (.42, .13, .25), .017, None, tris=500)}


# ---------------------------------------------------------------- enfeites

def cordon():
    """Cordão de veludo entre dois postes de latão."""
    P = []
    for s in (-1, 1):
        P += [(lambda p, s=s: cylinder(mv(p, s * .52, .03, 0), .135, .03, .015), BRASS_D, 0), stick((s * .52, 0, 0), (s * .52, .70, 0), .030, BRASS), ball(s * .52, .76, 0, .062, BRASS)]
    P.append((lambda p: polyline(p, [(x, .66 - .19 * (1 - (x / .5) ** 2), .0) for x in np.linspace(-.5, .5, 9)], .036), VELVET, 0))
    return {'Mesh': split(P, (-.70, -.05, -.18), (.70, .86, .18), .0195, 2000)}


def easel():
    """Cavalete com um quadro de barquinho."""
    P = [stick((-.36, 0, .10), (-.05, 1.30, -.04), .032, WOOD), stick((.36, 0, .10), (.05, 1.30, -.04), .032, WOOD), stick((0, 0, -.36), (0, 1.22, -.06), .030, WOOD_D), slab(0, .46, .10, .40, .030, .060, WOOD_L, .015)]
    q = lambda p: rot(mv(p, 0, .84, .07), 'x', 8)
    sea = lambda p: np.where((q(p)[1] < -.06 + .02 * np.sin(p[0] * 22))[..., None], hexc('#2f8fc0'), np.where((q(p)[1] < .04)[..., None], hexc('#ff9a5a'), hexc('#ffd27a')))
    P += [(lambda p: box(q(p), .43, .345, .030, .02), BRASS, 0), (lambda p: box(mv(q(p), 0, 0, .016), .365, .280, .028, .01), sea, 0)]
    P += [(lambda p: flat_z(q(p), smax(length((q(p)[0] + .05) / 1.5, q(p)[1] + .055) - .085, q(p)[1] + .055, .01), .050, .016), VELVET, 0), (lambda p: flat_z(q(p), np.maximum(np.maximum(-.045 - q(p)[0], q(p)[1] + .035 - 0), 0) * 0 + np.maximum(np.maximum(-.035 - q(p)[0], -.04 - q(p)[1]), (q(p)[0] + .035) * .8 + (q(p)[1] + .04) * .62 - .135), .050, .016), WHITE, 0), (lambda p: flat_z(q(p), length(q(p)[0] - .20, q(p)[1] - .12) - .062, .050, .016), hexc('#fff1c0'), 0)]
    return {'Mesh': split(P, (-.50, -.05, -.42), (.50, 1.36, .24), .0195, 3400)}


def info_sign():
    """Placa de informação, com um "i" azul."""
    P = [(lambda p: cylinder(mv(p, 0, .035, 0), .20, .035, .02), METAL_D, 0), stick((0, 0, 0), (0, .72, 0), .034, METAL)]
    q = lambda p: rot(mv(p, 0, .86, .03), 'x', 22)
    P += [(lambda p: box(q(p), .27, .20, .030, .03), LAPIS, 0), (lambda p: flat_z(q(p), box((q(p)[0], q(p)[1] + .035, 0 * p[2]), .032, .085, 1, .02), .030, .018), WHITE, 0), (lambda p: flat_z(q(p), length(q(p)[0], q(p)[1] - .105) - .038, .030, .018), WHITE, 0)]
    return {'Mesh': split(P, (-.32, -.05, -.24), (.32, 1.10, .24), .0185, 1700)}


def mural():
    """Egito: parede de pedra com desenhos: o sol, o olho, o pássaro e a água."""
    P = [slab(0, .74, 0, .56, .74, .11, SANDY, .05), slab(0, .06, 0, .64, .06, .20, SANDY_D, .03), slab(0, 1.42, 0, .60, .06, .15, TURQ, .03)]
    f = lambda d, c: (lambda p: flat_z(p, d(p), .115, .020), c, 0)
    z = lambda p: 0 * p[2]
    P += [f(lambda p: length(p[0] + .28, p[1] - 1.13) - .115, VELVET), f(lambda p: np.abs(length(p[0] + .28, p[1] - 1.13) - .155) - .015, BRASS)]
    P += [f(lambda p: np.abs(np.maximum(length(p[0] - .22, p[1] - 1.05), length(p[0] - .22, p[1] - 1.21)) - .165) - .018, LAPIS), f(lambda p: length(p[0] - .22, p[1] - 1.13) - .050, LAPIS), f(lambda p: polyline((p[0], p[1], z(p)), [(.22, .97, 0), (.20, .87, 0), (.28, .84, 0)], .018), LAPIS)]
    P += [f(lambda p, i=i: np.abs(p[1] - .30 - i * .11 - .028 * np.sin(p[0] * 24)) * .8 - .016 + np.clip(np.abs(p[0] - .24) - .20, 0, 1), TURQ) for i in range(3)]
    P += [f(lambda p: smin(length((p[0] + .26) / 1.7, p[1] - .60) - .085, length(p[0] + .10, p[1] - .72) - .058, .05), LAPIS_D), f(lambda p: capsule((p[0], p[1], z(p)), (-.05, .72, 0), (.03, .70, 0), .018), BRASS), f(lambda p: capsule((p[0], p[1], z(p)), (-.24, .52, 0), (-.24, .30, 0), .018), BRASS), f(lambda p: capsule((p[0], p[1], z(p)), (-.24, .29, 0), (-.15, .29, 0), .018), BRASS)]
    return {'Mesh': split(P, (-.68, -.05, -.24), (.68, 1.52, .24), .0175, 5200)}


def sarcophagus():
    """Egito: sarcófago fechado, deitado, com listras azuis e douradas."""
    w = lambda x: np.interp(x, [-.85, -.70, -.45, .75], [.16, .27, .36, .20])
    d = lambda p, k=0.: smax((np.abs(p[2]) - w(p[0]) - k) * .9, np.abs(p[0] + .04) - .80 - k, .06)
    P = [(lambda p: smax(d(p), np.abs(p[1] - .17) - .17, .03), BRASS_D, 0)]
    lid = lambda p: smax(d(p, -.02), np.abs(p[1] - .39 - .10 * np.sqrt(np.clip(1 - (p[2] / .38) ** 2, 0, 1))) - .10, .05) * .9
    P += [(lid, lambda p: np.where((np.sin(p[0] * 26) > 0)[..., None], LAPIS, BRASS), 0), (lambda p: smax(d(p, .015), np.abs(p[1] - .335) - .030, .01), TURQ, 0), (lambda p: ellipsoid(mv(p, .10, .575, 0), .17, .035, .10), VELVET, 0), (lambda p: ellipsoid(mv(p, .10, .60, 0), .07, .035, .05), BRASS, 0)]
    return {'Mesh': split(P, (-.95, -.05, -.44), (.85, .70, .44), .0215, 3800)}


def dino():
    """Esqueleto inteiro de um pescoçudo, de perfil, virado para +X."""
    spine = [(-1.45, .30, 0), (-1.10, .48, 0), (-.72, .78, 0), (-.30, .98, 0), (.12, .98, 0), (.42, 1.02, 0), (.66, 1.30, 0), (.80, 1.66, 0), (1.02, 1.92, 0)]
    P = [slab(-.05, .05, 0, 1.18, .05, .38, WOOD_D, .03), slab(-.05, .11, 0, 1.12, .02, .33, hexc('#d9b06a'), .01), (lambda p: polyline(p, spine, .045), BONE, 0)]
    for i in range(len(spine) - 1):
        for t in (0, .33, .66):
            x, y = [spine[i][k] * (1 - t) + spine[i + 1][k] * t for k in (0, 1)]
            P.append(egg(x, y, 0, .058, .070, .058, BONE if (i * 3 + int(t * 3)) % 2 else BONE_D * 1.05))
    for x in (-.34, -.18, -.02, .14):
        for s in (-1, 1):
            P.append((lambda p, x=x, s=s: polyline(p, [(x, .96, 0), (x - .02, .84, s * .20), (x, .62, s * .22), (x + .05, .47, s * .10)], .030, .020), BONE, 0))
    for x, k in ((-.52, -.06), (.32, .06)):
        for s in (-1, 1):
            P.append((lambda p, x=x, k=k, s=s: polyline(p, [(x, .90, s * .10), (x - k, .52, s * .17), (x + k * .4, .14, s * .17)], .050, .040), BONE_D * 1.05, 0))
            P.append(egg(x + .05, .15, s * .17, .10, .045, .060, BONE))
    P += [(lambda p: smin(ellipsoid(mv(p, 1.08, 1.95, 0), .130, .115, .105), ellipsoid(mv(p, 1.24, 1.90, 0), .115, .065, .080), .05), BONE, 0)] + [ball(1.10, 1.985, s * .085, .038, INK) for s in (-1, 1)] + [(lambda p: capsule(p, (1.18, 1.855, .072), (1.33, 1.875, .055), .012), INK, 0)]
    return {'Mesh': split(P, (-1.56, -.05, -.42), (1.42, 2.12, .42), .0245, 9000)}


def big_fern():
    """Samambaia da sala dos dinossauros."""
    P = [ball(0, .05, 0, .10, LEAFY_D)]
    for i in range(10):
        a = 2 * np.pi * i / 10
        l, h = (.52, .42) if i % 2 else (.36, .62)
        path = [(np.sin(a) * l * t, .04 + h * np.sin(t * 2.3), np.cos(a) * l * t) for t in np.linspace(0, 1, 5)]
        P.append((lambda p, e=path: smin(polyline(p, e, .050, .018), polyline(p, e[1:4], .072, .050), .02), LEAFY if i % 2 else hexc('#8cc65a'), 0))
    return {'Mesh': split(P, (-.60, -.05, -.60), (.60, .78, .60), .021, 3000)}


def dig_kit():
    """Balde, peneira e pazinha de quem escava fósseis."""
    P = [(lambda p: smax(cone(mv(p, -.15, 0, 0), .15, .20, .30, .02), -cone(mv(p, -.15, .20, 0), .15, .18, .20, .01), .01), ORANGE, 0), (lambda p: polyline(p, [(-.34, .29, 0), (-.29, .47, 0), (-.15, .53, 0), (-.01, .47, 0), (.04, .29, 0)], .016), METAL_D, 0), (lambda p: ellipsoid(mv(p, -.15, .23, 0), .16, .06, .16), hexc('#c98f4e'), 0)]
    P += [stick((.12, .05, .16), (.36, .05, .02), .030, WOOD_L), (lambda p: smax(ellipsoid(rot(mv(p, .05, .05, .20), 'y', -30), .13, .030, .085), -p[1], .01), METAL, 0), stick((-.24, .24, .02), (-.30, .62, .05), .022, VELVET), egg(-.305, .66, .05, .045, .060, .028, BONE)]
    return {'Mesh': split(P, (-.42, -.05, -.28), (.45, .74, .34), .0175, 2200)}


def big_rocket():
    """Foguete de verdade, em exposição."""
    r = lambda y: np.interp(y, [.22, .45, .90, 1.30, 1.62, 1.86], [.20, .285, .300, .240, .125, .015])
    body = lambda p: smax((length(p[0], p[2]) - r(p[1])) * .9, np.abs(p[1] - 1.05) - .82, .03)
    P = [(body, lambda p: np.where((p[1] > 1.38)[..., None], VELVET, SHELL), 0), (lambda p: smax(body(p) - .012, np.abs(p[1] - .50) - .05, .01), LAPIS, 0), (lambda p: cone(mv(p, 0, .06, 0), .22, .15, .20), METAL_D, 0)]
    for i in range(4):
        q = lambda p, i=i: rot(p, 'y', 45 + 90 * i)
        P.append((lambda p, q=q: smax(np.maximum(np.maximum(.16 - q(p)[0], q(p)[0] - .52), np.maximum(q(p)[1] - .86 + (q(p)[0] - .20) * 1.35, .62 - q(p)[1] - .62 + (q(p)[0] - .5) * .5 - .0)) * .7, np.abs(q(p)[2]) - .035, .02), VELVET, 0))
    P += [(lambda p: torus(mv(p, 0, 1.02, .285), .105, .032), BRASS, 0), (lambda p: ellipsoid(mv(p, 0, 1.02, .275), .10, .10, .035), CYAN, 0)]
    return {'Mesh': split(P, (-.52, -.05, -.52), (.52, 1.92, .52), .0225, 4200)}


def saturn():
    """Planeta com anel, num suporte."""
    q = lambda p: rot(mv(p, 0, .84, 0), 'z', 20)
    tone = lambda p: np.array([hexc('#f3a552'), hexc('#ffd38a'), hexc('#e2813c')])[(np.floor((q(p)[1] + .05 * np.sin(p[0] * 7) + 1) / .095) % 3).astype(int)]
    P = [(lambda p: cylinder(mv(p, 0, .04, 0), .23, .04, .02), NIGHT, 0), stick((0, 0, 0), (0, .55, 0), .034, METAL), (lambda p: sphere(mv(p, 0, .84, 0), .305), tone, 0), (lambda p: smax(np.abs(q(p)[1]) - .020, np.maximum(length(q(p)[0], q(p)[2]) - .55, .40 - length(q(p)[0], q(p)[2])), .015), hexc('#c9b8ff'), 0)]
    return {'Mesh': split(P, (-.60, -.05, -.60), (.60, 1.20, .60), .0215, 3000)}


def telescope():
    """Luneta dourada num tripé."""
    P = [stick((0, .74, 0), (np.sin(a) * .32, 0, np.cos(a) * .32), .030, WOOD_D) for a in (.5, 2.6, 4.7)] + [ball(0, .78, 0, .075, METAL_D)]
    d = np.array((.55, .42, .40)) / np.linalg.norm((.55, .42, .40))
    at = lambda t: tuple(np.array((0, .88, 0)) + d * t)
    P += [stick(at(-.40), at(-.12), .058, BRASS_D), stick(at(-.16), at(.22), .082, LAPIS), stick(at(.18), at(.48), .108, BRASS), stick(at(.50), at(.515), .088, CYAN)]
    return {'Mesh': split(P, (-.45, -.05, -.45), (.58, 1.35, .52), .0195, 2300)}


def satellite():
    """Satélite com as asas abertas, num poste."""
    P = [(lambda p: cylinder(mv(p, 0, .04, 0), .21, .04, .02), NIGHT, 0), stick((0, 0, 0), (0, .75, 0), .032, METAL), slab(0, .92, 0, .155, .175, .150, BRASS, .03), (lambda p: smax(np.abs(sphere(mv(p, 0, 1.32, .02), .185)) - .018, p[1] - 1.24, .01), SHELL, 0), stick((0, 1.09, 0), (0, 1.36, .02), .018, METAL_D), ball(0, 1.37, .02, .036, VELVET)]
    cells = lambda p: np.where(((np.abs(np.sin(p[0] * 26)) < .20) | (np.abs(np.sin((p[1] - .92) * 22 + np.pi / 2)) < .20))[..., None], CYAN, LAPIS)
    P += [slab(s * .47, .92, 0, .260, .150, .024, cells, .01) for s in (-1, 1)] + [stick((-.25, .92, 0), (.25, .92, 0), .028, METAL_D)]
    return {'Mesh': split(P, (-.76, -.05, -.26), (.76, 1.44, .26), .0195, 3000)}


# ---------------------------------------------------------------- paredes do museu, só para as cenas e os menus

def arch_window():
    """Janelão em arco. "Glow" é o céu da noite atrás do vidro."""
    out = lambda p, k: np.where(p[1] > 1.35, length(p[0], p[1] - 1.35) - .62 - k, np.maximum(np.abs(p[0]) - .62 - k, -p[1] - k))
    frame = lambda p: smax(smax(out(p, .10), -out(p, -.03), .02), np.abs(p[2]) - .09, .02)
    P = [(frame, MARBLE, 0), slab(0, -.10, .06, .82, .075, .17, MARBLE_D, .03)]
    P += [(lambda p, x=x: smax(np.maximum(np.abs(p[0] - x) - .022, out(p, 0)), np.abs(p[2]) - .04, .01), WOOD_D, 0) for x in (-.21, .21)] + [(lambda p, y=y: smax(np.maximum(np.abs(p[1] - y) - .022, out(p, 0)), np.abs(p[2]) - .04, .01), WOOD_D, 0) for y in (.45, .90, 1.35)]
    glass = [(lambda p: smax(out(p, .02), np.abs(p[2] + .03) - .02, .01), hexc('#33489c'), 0)]
    glass += [(lambda p, x=x, y=y, r=r: smax(star2(p[0] - x, p[1] - y, r), np.abs(p[2] + .012) - .012, .003), hexc('#fff0b8'), 0) for x, y, r in ((-.40, 1.12, .060), (.42, .70, .052), (-.40, .26, .050), (.09, .24, .050), (-.02, 1.76, .050), (-.08, .68, .046))]
    glass.append((lambda p: smax(smax(length(p[0] - .06, p[1] - 1.20) - .15, .13 - length(p[0] - .13, p[1] - 1.25), .01), np.abs(p[2] + .012) - .014, .004), hexc('#fff0b8'), 0))
    return {'Mesh': split(P, (-.86, -.20, -.14), (.86, 2.12, .26), .024, 3400, None, ground=False), 'Glow': split(glass, (-.68, -.06, -.08), (.68, 2.03, .03), .0125, 3400, None, ground=False)}


def painting(kind):
    """Quadros da parede, de moldura dourada."""
    w, h = (.62, .46) if kind == 1 else (.44, .56)
    P = [slab(0, 0, 0, w, h, .05, BRASS, .03), slab(0, 0, .03, w - .06, h - .06, .035, BRASS_D, .015)]
    f = lambda d, c, z=.066: (lambda p: flat_z(p, d(p), z, .016), c, 0)
    if kind == 1:
        P += [slab(0, 0, .045, w - .10, h - .10, .028, hexc('#8fd0ee'), .01), f(lambda p: np.maximum(p[1] + .10 - .06 * np.sin(p[0] * 6), np.maximum(np.abs(p[0]) - w + .12, -h + .12 - p[1])), LEAFY), f(lambda p: length(p[0] - .28, p[1] - .19) - .075, hexc('#ffe07a'))]
        P += [f(lambda p: box((p[0] + .18, p[1] + .10, 0 * p[2]), .105, .085, 1, .01), hexc('#fff0d2'), .080), f(lambda p: np.maximum((p[1] - .10) * .8 + np.abs(p[0] + .18) * .6, -.02 - p[1]), VELVET, .082)]
    else:
        P += [slab(0, 0, .045, w - .10, h - .10, .028, hexc('#6d4a9c'), .01), f(lambda p: smin(length(p[0], (p[1] + .24) * 1.2) - .13, length(p[0], p[1] + .12) - .05, .05), TURQ)]
        P += [f(lambda p, s=s: capsule((p[0], p[1], 0 * p[2]), (0, -.10, 0), (s * .13, .14 + .06 * (s == 0), 0), .014), LEAFY) for s in (-1, 0, 1)]
        for s, c in ((-1, ORANGE), (0, hexc('#ff7f9a')), (1, hexc('#ffd24a'))):
            P += [f(lambda p, s=s: length(p[0] - s * .13, p[1] - .14 - .08 * (s == 0)) - .072 - .016 * np.sin(np.arctan2(p[1] - .14 - .08 * (s == 0), p[0] - s * .13) * 6), c, .080), f(lambda p, s=s: length(p[0] - s * .13, p[1] - .14 - .08 * (s == 0)) - .026, WHITE, .092)]
    return {'Mesh': split(P, (-w - .05, -h - .05, -.08), (w + .05, h + .05, .14), .0165, 4200, None, ground=False)}


def wall_column():
    """Coluna grande do salão."""
    a = lambda p: np.arctan2(p[0], p[2])
    shaft = lambda p: smax(length(p[0], p[2]) - .30 + .022 * np.abs(np.cos(a(p) * 7)) + .010 * p[1], np.abs(p[1] - 1.8) - 1.8, .02) * .9
    groove = lambda p: veined(p) * (.78 + .22 * np.clip(1.4 - np.abs(np.cos(a(p) * 7)) * .9, 0, 1))[..., None]
    P = [slab(0, .10, 0, .44, .10, .44, veined, .03), ring(.32, .25, .07, veined), (shaft, groove, 0), ring(.28, 3.32, .05, BRASS), (lambda p: cone(mv(p, 0, 3.36, 0), .28, .42, .20, .03), veined, 0), slab(0, 3.62, 0, .46, .07, .46, veined, .03)]
    return {'Mesh': split(P, (-.50, -.05, -.50), (.50, 3.74, .50), .031, 4600)}


# ---------------------------------------------------------------- as estátuas da história e o lugar de cada uma

def _base(h=.34):
    return [slab(0, h / 2 + .02, 0, .30, h / 2, .30, veined, .02), slab(0, .045, 0, .345, .045, .345, veined, .02), slab(0, h + .03, 0, .335, .035, .335, veined, .02), slab(0, h / 2 + .03, .300, .13, .055, .016, BRASS, .01)]


def statue_lady():
    """A dama de mármore, com uma estrela na mão. "Eyes" abre os dois olhos e "Wink" fecha um."""
    y0 = .40
    q = lambda p: mv(p, 0, y0, 0)
    fold = lambda p: .012 * np.sin(np.arctan2(p[0], p[2]) * 11 + p[1] * 3)
    dress = lambda p: smax(length(q(p)[0], q(p)[2] / .85) - np.interp(q(p)[1], [0, .10, .45, .58, .72, .82, .86], [.265, .245, .150, .125, .150, .120, .055]) + fold(p) * np.clip(1.3 - q(p)[1] * 1.8, 0, 1), np.abs(q(p)[1] - .43) - .43, .02) * .8
    stone = lambda p: veined(p) * (1 - .22 * np.clip(-np.sin(np.arctan2(p[0], p[2]) * 11 + p[1] * 3), 0, 1) * (p[1] < y0 + .60))[..., None]
    head = lambda p: smin(ellipsoid(mv(q(p), 0, 1.03, .01), .145, .165, .150), capsule(q(p), (0, .80, 0), (0, .95, 0), .055), .04)
    P = _base() + [(dress, stone, 0), (head, veined, 0), (lambda p: smax(dress(p) - .012, np.abs(q(p)[1] - .565) - .020, .008), BRASS, 0)]
    hair = lambda p: smax(ellipsoid(mv(q(p), 0, 1.065, -.015), .165, .170, .165), np.minimum(1.10 + .35 * np.abs(p[0]) * -1 - q(p)[1], q(p)[2] - .02 - .3 * (q(p)[1] - 1.0)), .015)
    P += [(hair, lambda p: MARBLE_D * (.95 + .12 * np.sin(p[0] * 60 + p[1] * 40))[..., None], 0), (lambda p: sphere(mv(q(p), 0, 1.23, -.08), .080), MARBLE_D, .02)]
    # Um braço na cintura e o outro com a estrela no alto
    P += [(lambda p: polyline(q(p), [(-.135, .77, 0), (-.245, .60, .02), (-.115, .50, .10)], .045, .036), veined, .01), (lambda p: polyline(q(p), [(.135, .77, 0), (.265, .86, .03), (.285, 1.08, .06)], .045, .036), veined, .01)]
    P += [(lambda p: smax(star2(p[0] - .29, p[1] - y0 - 1.225, .135), np.abs(p[2] - .06) - .030, .012), BRASS, 0)]
    P += [(lambda p: ellipsoid(mv(q(p), 0, 1.010, .158), .018, .026, .020), veined, .01)]
    grey = hexc('#6d6480')
    P += [(lambda p: taper([(-.042, y0 + .962, .142), (0, y0 + .944, .150), (.042, y0 + .962, .142)], [.007, .011, .007])(p), grey, 0)] + [(lambda p, s=s: taper([(s * .032, y0 + 1.100, .140), (s * .085, y0 + 1.098, .122)], [.008, .006])(p), grey, 0) for s in (-1, 1)]
    eye = lambda s: [egg(s * .058, y0 + 1.045, .137, .026, .032, .014, grey), egg(s * .058 + .008, y0 + 1.056, .150, .008, .010, .006, WHITE)]
    shut = lambda s: [(lambda p: taper([(s * .058 + x, y0 + 1.040 + y, .147 - abs(s * .058 + x) * .12) for x, y in ((-.034, -.004), (-.017, .014), (0, .020), (.017, .014), (.034, -.004))], [.006, .009, .010, .009, .006])(p), grey, 0)]
    e = lambda E: mesh_split(E, (-.12, y0 + .98, .08), (.12, y0 + 1.12, .19), .0052, None, tris=900, ground=False, ao_dist=.03)
    return {'Mesh': split(P, (-.38, -.05, -.38), (.46, 1.82, .38), .0165, 11000), 'Eyes': e(eye(-1) + eye(1)), 'Wink': e(eye(-1) + shut(1))}


def statue_cat():
    """O gato do Egito, na base dele."""
    return {'Mesh': split(_base() + _cat_statue((0, .40, -.03), 1.18), (-.38, -.05, -.38), (.38, 1.42, .38), .0165, 9000)}


def statue_sage():
    """Busto do sábio barbudo, em cima de uma coluna."""
    a = lambda p: np.arctan2(p[0], p[2])
    shaft = lambda p: smax(length(p[0], p[2]) - .225 + .018 * np.abs(np.cos(a(p) * 6)), np.abs(p[1] - .40) - .34, .02) * .9
    q = lambda p: mv(p, 0, .82, 0)
    P = [slab(0, .045, 0, .32, .045, .32, veined, .02), (shaft, lambda p: veined(p) * (.78 + .22 * np.clip(1.4 - np.abs(np.cos(a(p) * 6)) * .9, 0, 1))[..., None], 0), slab(0, .77, 0, .29, .05, .29, veined, .02), slab(0, .77, .285, .10, .032, .018, BRASS, .008)]
    P += [(lambda p: smax(ellipsoid(mv(q(p), 0, .10, -.01), .265, .22, .165), -q(p)[1], .02), veined, 0), (lambda p: capsule(q(p), (0, .25, 0), (0, .38, .01), .075), veined, .03), (lambda p: ellipsoid(mv(q(p), 0, .50, .02), .150, .180, .155), veined, .02), (lambda p: ellipsoid(mv(q(p), 0, .500, .180), .026, .045, .030), veined, .012)]
    curl = lambda x, y, z, r: (lambda p: sphere(mv(q(p), x, y, z), r), MARBLE_D, 0 if x == 0 and y < .3 else .012)
    P += [curl(0, .27, .15, .062)] + [curl(x, y, z, r) for x, y, z, r in ((-.055, .325, .150, .058), (.055, .325, .150, .058), (-.110, .375, .105, .056), (.110, .375, .105, .056), (0, .345, .165, .055), (-.140, .440, .060, .050), (.140, .440, .060, .050), (-.040, .425, .172, .030), (.040, .425, .172, .030))]
    P += [(lambda p: sphere(mv(q(p), 0, .67, .02), .065), MARBLE_D, 0)] + [curl(np.sin(t) * .135, .60 + .03 * np.cos(t * 2), np.cos(t) * .135 + .0, .058) for t in np.linspace(0, 2 * np.pi, 11)[:-1]] + [curl(np.sin(t) * .145, .48, np.cos(t) * .145 - .01, .056) for t in np.linspace(1.9, 4.4, 6)]
    grey = hexc('#6d6480')
    P += [(lambda p, s=s: ellipsoid(mv(q(p), s * .058, .525, .150), .028, .026, .016), grey, 0) for s in (-1, 1)] + [(lambda p, s=s: capsule(q(p), (s * .030, .578, .158), (s * .095, .572, .130), .016), MARBLE_D, 0) for s in (-1, 1)]
    return {'Mesh': split(P, (-.38, -.05, -.38), (.38, 1.60, .38), .0165, 9500)}


def spot():
    """O lugar de uma estátua: a marca redonda no chão, com a plaquinha na frente."""
    P = [(lambda p: cylinder(mv(p, 0, .022, 0), .50, .026, .015), LAPIS, 0), ring(.50, .035, .034, BRASS), slab(0, .055, .58, .17, .05, .05, BRASS, .02)]
    return {'Mesh': split(P, (-.58, -.03, -.58), (.58, .14, .68), .0185, 1700)}


def sticker():
    """A estrela que a Júlia cola no lugar de cada estátua."""
    return {'Mesh': split([(lambda p: smax(star2(p[0], -p[2], .300), np.abs(p[1]) - .020, .010), hexc('#fff3c4'), 0), (lambda p: smax(star2(p[0], -p[2], .235), np.abs(p[1] - .012) - .020, .010), hexc('#ffc22e'), 0)], (-.48, -.05, -.48), (.48, .06, .48), .0125, 1500, None, ground=False)}


# ---------------------------------------------------------------- pistas

def wheelprint():
    """Rastro do robô: um pedaço de ziguezague encerado, bem brilhante."""
    zig = [(-.16, 0, -.24), (.16, 0, -.12), (-.16, 0, .0), (.16, 0, .12), (-.16, 0, .24)]
    P = [(lambda p: smax(polyline((p[0], 0 * p[1], p[2]), zig, .042), np.abs(p[1]) - .010, .006), hexc('#fff4cf'), 0)]
    return {'Mesh': mesh(P, (-.24, -.03, -.32), (.24, .03, .32), .0095, None, tris=1200, ground=False, ao_dist=.04)}


def tuft():
    """Tufo de cerdas amarelas e azuis, da escova do robô."""
    r = np.random.RandomState(8)
    P = [egg(0, .0, 0, .075, .040, .045, METAL_D)]
    for i in range(18):
        a, l = -1.05 + 2.1 * i / 17, r.uniform(.20, .28)
        z = r.uniform(-.035, .035)
        P.append((lambda p, a=a, l=l, z=z: taper([(np.sin(a) * .03, .01, z), (np.sin(a) * l * .6, np.cos(a) * l * .6, z * 1.4), (np.sin(a * 1.1) * l, np.cos(a * 1.1) * l, z * 1.8)], [.017, .017, .013])(p), hexc('#ffcf3a') if i % 3 else hexc('#3aa0e8'), 0))
    return {'Mesh': split(P, (-.32, -.06, -.12), (.32, .32, .12), .0095, 3000, None, ground=False)}


def socket():
    """Tomada da parede, com o adesivo de um raio."""
    P = [slab(0, .24, 0, .19, .24, .045, WHITE, .04), slab(0, .20, .035, .125, .125, .020, hexc('#d6dde8'), .015)] + [(lambda p, s=s: capsule(p, (s * .045, .20, .02), (s * .045, .20, .075), .020), INK, 0) for s in (-1, 1)]
    bolt = lambda p: polyline((p[0], p[1], 0 * p[2]), [(.025, .435, 0), (-.018, .385, 0), (.020, .385, 0), (-.022, .335, 0)], .012)
    P += [(lambda p: flat_z(p, bolt(p), .050, .016), ORANGE, 0)]
    return {'Mesh': split(P, (-.24, -.04, -.08), (.24, .52, .10), .0125, 1600, None, ground=False)}


def clue_photo(kind):
    P = [slab(0, 0, 0, .36, .43, .022, WHITE, .02), slab(0, .055, .016, .30, .31, .014, hexc('#4a3f8c'), .01)]
    f = lambda d, c, z=.034: (lambda p: flat_z(p, d((p[0], p[1], 0 * p[2])), z, .022), c, 0)
    if kind == 'trail':
        P += [f(lambda p: polyline(p, [(-.14, -.17, 0), (.16, -.09, 0), (-.14, .01, 0), (.13, .09, 0), (-.10, .17, 0), (.09, .23, 0)], .038, .020), hexc('#ffe9a0'))]
        P += [f(lambda p, x=x, y=y: star2(p[0] - x, p[1] - y, .055), WHITE, .040) for x, y in ((.21, .22), (-.22, .10), (.22, -.17))]
    elif kind == 'brush':
        P += [f(lambda p, a=a: taper([(0, -.11, 0), (np.sin(a) * .13, -.11 + np.cos(a) * .17, 0), (np.sin(a * 1.15) * .24, -.11 + np.cos(a * 1.15) * .32, 0)], [.026, .024, .018])(p), hexc('#ffcf3a') if i % 3 else hexc('#3aa0e8')) for i, a in enumerate(np.linspace(-.95, .95, 9))]
        P += [f(lambda p: length(p[0] / 1.7, p[1] + .13) - .050, METAL, .046)]
    else:
        P += [f(lambda p: box(mv(p, .06, .13, 0), .125, .125, 1, .03), WHITE)] + [f(lambda p, s=s: length(p[0] - .06 - s * .045, p[1] - .13) - .022, INK, .050) for s in (-1, 1)]
        P += [f(lambda p, s=s: np.abs(p[0] + .02 * np.sin(p[1] * 12) + .05 + s * .085) * .9 - .022 + np.clip(np.abs(p[1] + .115) - .115, 0, 1), hexc('#ffe9a0')) for s in (-1, 1)]
    return {'Mesh': split(P, (-.42, -.5, -.06), (.42, .5, .09), .013, 2300, None, ground=False)}


def flag_museum():
    """Bandeirinha da chegada do Mundo 4, com uma coluna."""
    P = [egg(0, .02, 0, .15, .08, .15, BRASS_D), stick((0, 0, 0), (0, 1.22, 0), .038, WOOD_L, 0, .032), ball(0, 1.27, 0, .062, BRASS)]
    cloth = lambda p: box(mv(p, .30, 0, .03 * np.sin(p[0] * 11)), .29, .19 - .10 * np.clip(p[0], 0, .6), .024, .02) * .85

    def color(p):
        u, v = p[0] - .23, p[1]
        m = np.min([np.maximum(np.abs(u) - .115, np.abs(v + .10) - .018), np.maximum(np.abs(u - .065) - .018, np.abs(v + .02) - .075), np.maximum(np.abs(u) - .018, np.abs(v + .02) - .075), np.maximum(np.abs(u + .065) - .018, np.abs(v + .02) - .075), np.maximum(np.abs(u) * .55 + v - .125, .055 - v)], 0) < 0
        return np.where(m[..., None], hexc('#ffe7a8'), LAPIS)
    return {'Mesh': mesh(P, (-.2, -.05, -.2), (.2, 1.38, .2), .023, (.004, 8, 1), tris=700), 'Cloth': mesh([(cloth, color, 0)], (-.03, -.24, -.1), (.64, .24, .1), .0125, (.003, 8, 1), tris=3400, ground=False, ao_dist=.06)}


# ---------------------------------------------------------------- o robô de limpeza

def robot():
    """O robô de limpeza. Olha para +Z. Montado em Robot3D.gd: cabeça no pescoço, braços no ombro, escovas embaixo."""
    a = lambda p: np.arctan2(p[0], p[2])
    disc = lambda p: cylinder(mv(p, 0, .115, 0), .300, .065, .035)
    trunk = lambda p: smax(length(p[0], p[2]) - np.interp(p[1], [.15, .22, .32, .40], [.225, .215, .180, .120]), np.maximum(p[1] - .40, .12 - p[1]), .04) * .9
    P = [(disc, SHELL, 0), (lambda p: smax(disc(p) - .013, np.abs(p[1] - .095) - .028, .01), hexc('#3a4256'), 0), (trunk, hexc('#27b3a8'), 0), (lambda p: smax(trunk(p) - .010, np.abs(p[1] - .345) - .016, .006), SHELL, 0)]
    P += [(lambda p: smax(trunk(p) - .012, np.maximum(length(p[0], p[1] - .255) - .052, -p[2]), .005), hexc('#ffcf3a'), 0), (lambda p: smax(trunk(p) - .020, np.maximum(star2(p[0], p[1] - .255, .036), -p[2]), .003), WHITE, 0), stick((0, .38, 0), (0, .45, 0), .045, METAL_D)]
    # A cabeça, com a origem no pescoço: uma tela arredondada
    head = lambda p: box(mv(p, 0, .150, 0), .205, .150, .150, .085)
    H = [(head, SHELL, 0), (lambda p: box(mv(p, 0, .150, .105), .165, .112, .058, .050), SCREEN, 0), stick((0, .28, -.01), (.015, .385, -.01), .013, METAL_D), ball(.017, .405, -.01, .036, hexc('#ff7a4a'))]
    H += [(lambda p, s=s: cylinder(rot(mv(p, s * .215, .150, -.005), 'z', 90), .068, .028, .015), hexc('#27b3a8'), 0) for s in (-1, 1)] + [(lambda p: smax(head(p) - .008, np.maximum(np.abs(p[0]) - .055, .285 - p[1]), .005), hexc('#27b3a8'), 0)]
    z = .160
    bar = lambda pts, r, c=CYAN: (lambda p: smax(polyline((p[0], p[1], 0 * p[2]), [(x, y, 0) for x, y in pts], r), np.abs(p[2] - z) - .013, .004), c, 0)
    dot = lambda x, y, rx, ry, c=CYAN, dz=0.: (lambda p: ellipsoid(mv(p, x, y, z + dz), rx, ry, .012), c, 0)
    E = [dot(s * .068, .172, .030, .042) for s in (-1, 1)] + [dot(s * .068 + .009, .190, .009, .011, WHITE, .008) for s in (-1, 1)]
    S = [bar([(s * .068 - .034, .166), (s * .068 - .018, .184), (s * .068, .190), (s * .068 + .018, .184), (s * .068 + .034, .166)], .0095) for s in (-1, 1)]
    F = [dot(s * .070, .178, .046, .050, WHITE) for s in (-1, 1)] + [dot(s * .064, .174, .015, .018, SCREEN, .010) for s in (-1, 1)]
    D = [dot(s * .068, .160, .030, .036) for s in (-1, 1)] + [bar([(s * .036, .212), (s * .102, .196)], .0085) for s in (-1, 1)]
    M = [bar([(-.044, .092), (-.022, .078), (0, .073), (.022, .078), (.044, .092)], .0085)]
    O = [(lambda p: smax(np.abs(length(p[0], (p[1] - .082) * 1.1) - .022) - .0075, np.abs(p[2] - z) - .013, .003), CYAN, 0)]
    U = [bar([(-.036, .074), (-.018, .086), (0, .090), (.018, .086), (.036, .074)], .0085)]
    # O braço direito (o esquerdo é espelhado), preso no ombro
    A = [ball(0, 0, 0, .040, METAL_D), stick((0, 0, 0), (0, -.115, .01), .022, METAL), ball(0, -.125, .012, .028, METAL_D)] + [(lambda p, s=s: polyline(p, [(0, -.13, .012), (s * .034, -.155, .014), (s * .020, -.195, .018)], .015, .012), hexc('#27b3a8'), 0) for s in (-1, 1)]
    # Uma escova redonda, que gira
    B = [(lambda p: cylinder(p, .045, .020, .01), METAL_D, 0)] + [stick((np.sin(t) * .03, 0, np.cos(t) * .03), (np.sin(t + .22) * .150, -.022, np.cos(t + .22) * .150), .0125, hexc('#ffcf3a') if i % 3 else hexc('#3aa0e8')) for i, t in enumerate(np.linspace(0, 2 * np.pi, 19)[:-1])]
    m = lambda parts, lo, hi, res, tris: mesh_split(parts, lo, hi, res, (.0006, 9, 2), tris=tris, ground=False, ao_dist=.06)
    fb = (-.13, .05, .13), (.13, .25, .19)
    face = lambda parts, tris: mesh_split(parts, *fb, .0045, None, tris=tris, ground=False, ao_dist=.02)
    return {'Body': m(P, (-.34, .02, -.34), (.34, .48, .34), .0100, 5600), 'Head': m(H, (-.27, -.03, -.18), (.27, .46, .19), .0090, 5200), 'Eyes': face(E, 900), 'EyesShut': face(S, 700), 'EyesBig': face(F, 1100), 'EyesSad': face(D, 900), 'Smile': face(M, 400), 'Ooh': face(O, 500), 'Sad': face(U, 400),
            'Arm': m(A, (-.07, -.22, -.06), (.07, .06, .07), .0072, 1300), 'Brush': m(B, (-.17, -.05, -.17), (.17, .04, .17), .0082, 2200)}


def duster():
    """Espanador, na garra do robô."""
    P = [stick((0, -.08, 0), (0, .10, 0), .018, WOOD_L)]
    r = np.random.RandomState(2)
    for i in range(22):
        t, u = i * 2.39996, (i + .5) / 22
        k = .085 * np.sqrt(1 - (u - .3) ** 2)
        P.append((lambda p, t=t, u=u, k=k: capsule(p, (0, .10 + u * .10, 0), (np.cos(t) * k, .13 + u * .19, np.sin(t) * k), .030, .024), [hexc('#ff8fb0'), hexc('#ffc1d2'), hexc('#f26d95')][i % 3], 0))
    return {'Mesh': split(P, (-.16, -.12, -.16), (.16, .40, .16), .0105, 2800, None, ground=False)}


# ---------------------------------------------------------------- gente do museu

GUARD = dict(SKIN=hexc('#c98a5a'), SKIN_D=hexc('#a5663a'), LINE=hexc('#2c1a14'))
RESTORER = dict(SKIN=hexc('#8a5232'), SKIN_D=hexc('#67391f'), LINE=hexc('#21100a'))
UNIFORM, UNIFORM_L, UNIFORM_D = hexc('#2f4f9e'), hexc('#4a6fc4'), hexc('#1e2f66')


def _join(*meshes):
    out, n = [[], [], [], []], 0
    for v, nr, c, f in meshes:
        for k, x in zip(out, (v, nr, c, f + n)):
            k.append(x)
        n += len(v)
    return tuple(np.concatenate(k) for k in out)


def guard_hair():
    """Cabelo grisalho curto e o bigodão."""
    grey, dark = hexc('#a9a4ac'), hexc('#6f6a78')
    tone = lambda p: grey + (dark - grey) * (.5 + .5 * np.sin(p[0] * 70 + p[1] * 25))[..., None] * .8
    P = []
    for s in (-1, 1):
        P.append((lambda p, s=s: taper([(s * .012, .178, J.skin_at(0, .178) + .030), (s * .070, .170, J.skin_at(.07, .17) + .034), (s * .125, .150, J.skin_at(.125, .15) + .026), (s * .165, .170, J.skin_at(.165, .17) + .018)], [.026, .036, .027, .008])(p), tone, 0 if s < 0 else .01))
    m = mesh_split(P, (-.22, .08, .10), (.22, .24, .36), .0085, (.001, 9, 2), tris=1600, ground=False, ao_dist=.05)
    return _join(short_hair(grey, dark, False, True), m)


def guard_cap():
    """Quepe de vigia: copa larga azul, pala preta e a estrela dourada."""
    q = lambda p: rot(mv(p, 0, .490, -.030), 'x', -7)
    r = lambda p: length(q(p)[0], q(p)[2] / .98)
    band = lambda p: smax(r(p) - .312, np.maximum(q(p)[1] - .100, -q(p)[1]), .015)
    crown = lambda p: smax(r(p) - np.interp(q(p)[1], [.08, .20, .30], [.310, .410, .385]), np.maximum(q(p)[1] - .285 - .28 * np.clip(q(p)[2], 0, 1), .085 - q(p)[1]), .055) * .85
    visor = lambda p: smax(smax(np.abs(q(p)[1] - .020 + .42 * np.clip(q(p)[2] - .26, 0, 1) + .55 * q(p)[0] ** 2) - .016, length(q(p)[0] / 1.02, (q(p)[2] - .19) / 1.0) - .290, .012), .17 - q(p)[2], .012) * .85
    P = [(crown, UNIFORM, 0), (band, UNIFORM_D, 0), (lambda p: smax(r(p) - .322, np.abs(q(p)[1] - .112) - .016, .008), BRASS, 0), (visor, hexc('#1b1c2a'), 0), (lambda p: smax(star2(q(p)[0], q(p)[1] - .195, .082), np.abs(q(p)[2] - .385) - .035, .010), BRASS, 0)]
    return {'Mesh': J._small(mesh_split(P, (-.48, .36, -.50), (.48, .96, .56), .0135, (.0012, 8, 3), tris=8000, ground=False, ao_dist=.10))}


def guard_clothes():
    """Uniforme azul de botões dourados, gravata, crachá de estrela e cinto."""
    coat = lambda p: J._tube(p, [(.415, .182, .150), (.52, .182, .156), (.62, .168, .142), (.70, .148, .118), (.752, .126, .098), (.790, .092, .078), (.818, .062, .060)])
    front = lambda d, k: (lambda p: smax(coat(p) - k, np.maximum(d(p), -p[2]), .004))
    P = [(lambda p: J._tube(p, J.BODY), UNIFORM_D, 0), (coat, UNIFORM, 0)]
    P += [(front(lambda p: np.abs(p[0]) - np.interp(p[1], [.66, .70, .80], [.0, .020, .062]), .006), WHITE, 0), (front(lambda p: np.maximum(np.abs(p[0]) - np.interp(p[1], [.60, .66, .78], [.012, .030, .014]), .615 - p[1]), .014), VELVET, 0)]
    P += [(lambda p: smax(coat(p) - .012, np.abs(p[1] - .500) - .024, .006), hexc('#1b1c2a'), 0), (front(lambda p: box((p[0], p[1] - .500, 0 * p[2]), .034, .028, 1, .008), .020), BRASS, 0), (front(lambda p: star2(p[0] - .082, p[1] - .672, .034), .012), BRASS, 0)]
    P += [ball(0, y, J._surface(coat, 0, y) + .012, .012, BRASS) for y in (.565, .450)] + [stick((0, .78, 0), (0, .85, -.01), .050, GUARD['SKIN'])]
    P += [slab(s * .115, .772, .0, .045, .012, .048, BRASS, .008) for s in (-1, 1)]
    with colors(**{k: GUARD[k] for k in ('SKIN', 'SKIN_D')}):
        return {'Torso': mesh_split(P, (-.22, .33, -.20), (.22, .88, .20), .0075, (.001, 9, 1), tris=12000, ground=False, ao_dist=.07), 'Arm': J.arm(UNIFORM, UNIFORM_D, button=BRASS), 'Leg': J.leg(UNIFORM_D, UNIFORM_D, hexc('#23202c'), hexc('#121018'))}


def restorer_hair():
    """Cachos presos num lenço laranja, e os óculos redondos."""
    hair = curly_hair(hexc('#3a2230'), hexc('#1c0f18'))
    scarf_ = lambda p: smax(ellipsoid(mv(p, 0, .400, -.030), .345, .345, .345), np.abs(p[1] - .515 - .35 * np.clip(-p[2], 0, 1) * -1) - .050, .012)
    P = [(scarf_, ORANGE, 0)] + [(lambda p, s=s: ellipsoid(rot(mv(p, .055 + s * .075, .700, .13), 'z', -s * 35), .085, .040, .040), ORANGE, 0) for s in (-1, 1)] + [ball(.055, .690, .15, .034, hexc('#d9641a'))]
    band = mesh_split(P, (-.40, .36, -.42), (.40, .80, .36), .0125, (.001, 9, 2), tris=3000, ground=False, ao_dist=.06)
    G = []
    for s in (-1, 1):
        zz = J.skin_at(s * .112, .285) + .040
        G += [(lambda p, s=s, zz=zz: torus(rot(mv(p, s * .115, .285, zz), 'y', s * 14), .082, .0105), BRASS, 0), (lambda p, s=s, zz=zz: polyline(p, [(s * .195, .295, zz - .02), (s * .235, .300, .10), (s * .245, .300, .0)], .009), BRASS, 0)]
    G.append((lambda p: capsule(p, (-.036, .295, J.skin_at(0, .29) + .046), (.036, .295, J.skin_at(0, .29) + .046), .009), BRASS, 0))
    glasses = mesh_split(G, (-.27, .18, -.03), (.27, .39, .36), .0068, None, tris=2200, ground=False, ao_dist=.03)
    return _join(hair, band, glasses)


def restorer_clothes():
    """Avental creme respingado de tinta, por cima da blusa lilás."""
    shirt = lambda p: J._tube(p, J.SHIRT_CUT)
    body = lambda p: J._tube(p, J.BODY)
    whole = lambda p: np.minimum(shirt(p), body(p))
    skirt = lambda p: J._tube(p, [(.300, .172, .136), (.40, .162, .130), (.52, .148, .116), (.60, .140, .110)])
    lilac, cream = hexc('#9a6bc8'), hexc('#fbeccb')
    P = [(body, J.JEANS, 0), (shirt, lilac, 0)]
    P += [(lambda p: smax(skirt(p) - .008, np.maximum(p[1] - .585, .10 * 0 - p[2] - .02), .008), cream, 0), (lambda p: smax(shirt(p) - .013, np.maximum(np.maximum(np.abs(p[0]) - .078, p[1] - .735), np.maximum(.55 - p[1], -p[2])), .008), cream, 0), (lambda p: smax(shirt(p) - .012, np.abs(p[1] - .565) - .014, .005), hexc('#e2913c'), 0)]
    P += [(lambda p, s=s: smax(shirt(p) - .011, np.maximum(np.abs(np.abs(p[0]) - .066) - .012, .72 - p[1]), .004), cream, 0) for s in (1,)]
    spots = [(-.075, .46, .026, VELVET), (.050, .41, .022, LAPIS), (.085, .50, .020, hexc('#ffcf3a')), (-.02, .50, .017, TURQ), (.030, .67, .018, LAPIS), (-.035, .63, .018, VELVET), (-.045, .37, .018, hexc('#ffcf3a'))]
    P += [(lambda p, x=x, y=y, r=r: smax((shirt(p) - .019) if y > .58 else (skirt(p) - .014), np.maximum(length(p[0] - x, p[1] - y) - r, -p[2]), .003), c, 0) for x, y, r, c in spots]
    with colors(**{k: RESTORER[k] for k in ('SKIN', 'SKIN_D')}):
        P += J._neck(lilac * .88)
        return {'Torso': mesh_split(P, (-.21, .27, -.18), (.21, .88, .18), .0075, (.001, 9, 1), tris=12000, ground=False, ao_dist=.07), 'Arm': J.arm(lilac, hexc('#b48cdc')), 'Leg': J.leg(J.JEANS, J.JEANS_L, hexc('#e2913c'), WHITE)}


def hand_brush():
    """O pincel da restauradora."""
    turn = lambda p: rot(p, 'x', -35)
    P = [(lambda p: capsule(turn(p), (0, -.10, 0), (0, .14, 0), .016, .022), WOOD_L, 0), (lambda p: cylinder(mv(turn(p), 0, .165, 0), .028, .025, .006), METAL, 0), (lambda p: taper([(0, .19, 0), (0, .245, 0), (0, .310, 0)], [.028, .034, .006])(turn(p)), LAPIS, 0)]
    return {'Mesh': split(P, (-.07, -.14, -.12), (.07, .32, .28), .0085, 1200, None, ground=False)}


def hand_star():
    """A estrela adesiva, na mão da Júlia."""
    v, n, c, f = sticker()['Mesh']
    turn = lambda a: np.stack([a[:, 0], -a[:, 2], a[:, 1]], 1)
    return {'Mesh': (turn(v) * .50 + np.array((0, .02, .10), 'f4'), turn(n), c, f)}


MUSEUM = {
    'amphora': amphora, 'amphora_2': column_stub, 'pyramid_gold': pyramid_gold, 'pyramid_gold_2': canopic, 'dino_egg': dino_egg, 'dino_egg_2': dino_skull, 'meteor': meteor, 'meteor_2': capsule_pod, 'cube_statue': statue_block,
    'patch_velvet': patch_velvet, 'patch_reed': patch_reed, 'patch_moss': patch_moss, 'patch_moon': patch_moon, 'fan': fan,
    'cordon': cordon, 'easel': easel, 'info_sign': info_sign, 'mural': mural, 'sarcophagus': sarcophagus, 'dino': dino, 'big_fern': big_fern, 'dig_kit': dig_kit, 'big_rocket': big_rocket, 'saturn': saturn, 'telescope': telescope, 'satellite': satellite,
    'arch_window': arch_window, 'painting': lambda: painting(1), 'painting_2': lambda: painting(2), 'wall_column': wall_column,
    'statue_lady': statue_lady, 'statue_cat': statue_cat, 'statue_sage': statue_sage, 'spot': spot, 'sticker': sticker,
    'wheelprint': wheelprint, 'tuft': tuft, 'socket': socket, 'clue_trail': lambda: clue_photo('trail'), 'clue_brush': lambda: clue_photo('brush'), 'clue_socket': lambda: clue_photo('socket'),
    'flag_museum': flag_museum, 'robot': robot, 'duster': duster, 'hat_guard': guard_cap, 'hand_brush': hand_brush, 'hand_star': hand_star,
    'head_guard': lambda: person(GUARD, guard_hair, lashes=False), 'head_restorer': lambda: person(RESTORER, restorer_hair), 'outfit_guard': guard_clothes, 'outfit_restorer': restorer_clothes}
