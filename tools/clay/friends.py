"""Os outros personagens do Mundo 1: Didi, Gaia, Bea e o Bandido Ladrão de Sono.

Usam o corpo e o rosto da Júlia (julia.py) com outra cor de pele, outro cabelo e outra roupa.
Cada um tem uma "head_*" e uma "outfit_*"; quem usa o quê está em Cast, em Julia3D.gd.
"""
from contextlib import contextmanager

import numpy as np

import julia as J
from julia import INK, STAR, box, on_face, skull, star_at, taper, trace
from props import ball, egg, slab, stick
from sdf import *

DIDI = dict(SKIN=hexc('#a8623a'), SKIN_D=hexc('#7f4326'), LINE=hexc('#2a140a'))
GAIA = dict(SKIN=hexc('#e8a26c'), SKIN_D=hexc('#c4774a'), LINE=hexc('#4a2412'))
BEA = dict(SKIN=hexc('#cd8650'), SKIN_D=hexc('#a5603a'), LINE=hexc('#33190d'))
BANDIT = dict(SKIN=hexc('#a5633c'), SKIN_D=hexc('#7c4427'), LINE=hexc('#2a140a'))

NIGHT_BLUE, NIGHT_D, NIGHT_L = hexc('#2c3a5c'), hexc('#1f2944'), hexc('#3e5080')
SLIPPER, SLIPPER_L = hexc('#8a76cf'), hexc('#c9bbf2')
SACK, SACK_D, PATCH, THREAD = hexc('#5b5f94'), hexc('#45487a'), hexc('#e2a94b'), hexc('#fbf0da')


@contextmanager
def colors(**values):
    """Troca as cores (ou o LIFT) de julia.py enquanto uma peça é modelada."""
    old = {name: getattr(J, name) for name in values}
    for name, value in values.items():
        setattr(J, name, value)
    try:
        yield
    finally:
        for name, value in old.items():
            setattr(J, name, value)


def person(palette, hair, extra=None, lift=0., lashes=True):
    with colors(**palette):
        parts = {'Head': J.head(), 'Hair': hair(), 'Brows': J.brows(0, 0), 'BrowsUp': J.brows(.020, .014), 'BrowsSad': J.brows(.020, -.022), 'BrowsBrave': J.brows(-.040, .016),
                 'Smile': J.mouth('Smile'), 'Open': J.mouth('Open'), 'Ooh': J.mouth('Ooh'), 'Sad': J.mouth('Sad')}
        with colors(LIFT=lift):
            parts.update({'Eyes': J.eyes(lashes), 'EyesShut': J.eyes_shut(True, lashes), 'EyesSleep': J.eyes_shut(False, lashes)})
            if lift:
                # As sobrancelhas ficam em cima da máscara
                parts.update({'Brows': J.brows(0, 0), 'BrowsUp': J.brows(.020, .014), 'BrowsSad': J.brows(.020, -.022), 'BrowsBrave': J.brows(-.040, .016)})
        if extra:
            parts.update(extra())
    return {name: J._small(part) for name, part in parts.items()}


# ---------------------------------------------------------------- cabelos

def _tone(base, dark, wave):
    return lambda p: base + (dark - base) * np.clip(.35 - .5 * wave(p) + (.05 - p[1]) * .9, 0, 1)[..., None] * .8


def _hair_mesh(P, tris=9500, lo=(-.52, -.26, -.46), hi=(.52, .80, .36)):
    return mesh_split(P, lo, hi, .0135, (.0015, 9, 2), tris=tris, ground=False, ao_dist=.10)


def straight_hair(base=hexc('#4a2e22'), dark=hexc('#22130e')):
    """Didi: liso e repicado até o pescoço, com franja. Também é o cabelo da mulher da bota."""
    line = lambda x: np.interp(x, [-.34, -.245, -.17, -.06, .02, .05, .10, .17, .245, .34], [.18, .36, .425, .452, .478, .490, .470, .430, .36, .18])

    def strands(p):
        a = np.arctan2(p[0], -(p[2] + .03) + .001)
        return np.sin(a * 12 + p[1] * 3) * np.clip((.64 - p[1]) * 6, 0, 1)
    tone = _tone(base, dark, strands)

    def cap(p):
        d = ellipsoid(mv(p, 0, .355, -.035), .338, .330, .312) + .010 * strands(p)
        return smax(d, np.minimum(line(p[0]) - p[1], p[2] - np.interp(p[1], [.27, .37], [-.095, .03])), .022) * .9
    P = [(cap, tone, 0), (lambda p: ellipsoid(mv(p, 0, .190, -.165), .318, .215, .150) + .012 * strands(p), tone, .06)]
    near = lambda pts, out: [(x, y, max(J.skin_at(x, y), .02) + out if abs(x) < .225 and y < .60 else z) for x, y, z in pts]
    # Franja em mechas, quase até a sobrancelha
    for pts, r0, r1 in (([(.03, .600, .20), (-.03, .545, 0), (-.075, .490, 0), (-.095, .440, 0)], .046, .012), ([(-.02, .600, .20), (-.10, .540, 0), (-.155, .480, 0), (-.185, .425, 0)], .046, .012),
                        ([(-.06, .590, .18), (-.17, .520, 0), (-.225, .440, .13), (-.262, .350, .07)], .044, .014), ([(.04, .600, .20), (.045, .550, 0), (.030, .500, 0), (-.005, .455, 0)], .040, .010),
                        ([(.04, .600, .20), (.11, .545, 0), (.150, .490, 0), (.165, .438, 0)], .044, .012), ([(.08, .590, .18), (.18, .515, 0), (.228, .435, .13), (.262, .350, .07)], .042, .014)):
        P.append((lambda p, e=near(pts, .020), r0=r0, r1=r1: taper(e, list(np.linspace(r0, r1, len(e))))(p), tone, .012))
    for s in (-1, 1):
        for pts in ([(s * .275, .33, -.110), (s * .325, .22, -.115), (s * .335, .13, -.095), (s * .335, .07, -.075), (s * .395, .035, -.065)],
                    [(s * .270, .22, -.140), (s * .300, .10, -.140), (s * .290, .02, -.120), (s * .315, -.03, -.110), (s * .370, -.045, -.110)]):
            P.append((lambda p, e=pts: taper(e, [.070, .068, .055, .034, .010])(p), tone, .028))
    for i, x in enumerate((-.18, -.06, .06, .18)):
        P.append((lambda p, e=[(x, .10, -.255), (x * 1.05, .03, -.262), (x * 1.05, -.03, -.240), (x * 1.15 + .05 * (-1) ** i, -.080, -.255)]: taper(e, [.075, .066, .045, .010])(p), tone, .028))
    # O fiozinho arrepiado no alto
    P.append((lambda p: taper([(.03, .66, -.03), (.075, .700, .0), (.135, .690, .02)], [.022, .015, .004])(p), tone, .015))
    return _hair_mesh(P)


def curly_hair(base, dark, size=1.0, low=-.05, seed=1, count=150):
    """Cachos: bolinhas de massa por cima de uma touca, com o rosto livre."""
    r = np.random.RandomState(seed)
    curls = []
    for i in range(count):
        t = (i + .5) / count
        up, turn = 1 - 1.72 * t, i * 2.39996
        flat = np.sqrt(max(0, 1 - up * up))
        x, y, z = flat * np.cos(turn), up, flat * np.sin(turn)
        at = np.array([x * .335 * size, .36 + y * (.325 if y > 0 else .325 + .02), -.035 + z * .300 * size])
        at += r.uniform(-.012, .012, 3)
        # Janela do rosto, com a risca no meio
        if at[2] > .02 and abs(at[0]) < .262 and at[1] < .505 - .38 * abs(at[0]) ** 1.25 - .02 * (abs(at[0]) > .04):
            continue
        # As orelhas ficam de fora
        if at[2] > -.09 and at[1] < .30:
            continue
        curls.append((*at, r.uniform(.052, .070)))
    # O volume que cai atrás e dos lados
    for i in range(46):
        s = -1 if i % 2 else 1
        y = low + (.32 - low) * (i // 2) / 22.
        wide = .335 * size + .035 * np.sin((y - low) * 9)
        turn = r.uniform(.15, 1.45)
        curls.append((s * wide * np.cos(turn * .9), y, -.115 - .20 * np.sin(turn), r.uniform(.058, .078)))
    tone = lambda p: base + (dark - base) * np.clip(.35 + .5 * np.sin(p[0] * 38 + 2 * np.sin(p[1] * 31)) * np.sin(p[1] * 36 + p[2] * 30) + (.1 - p[1]) * .8, 0, 1)[..., None] * .85

    def balls(p):
        d = None
        for x, y, z, k in curls:
            e = sphere(mv(p, x, y, z), k)
            d = e if d is None else np.minimum(d, e)
        return d

    def cap(p):
        d = ellipsoid(mv(p, 0, .360, -.045), .315 * size, .305, .285)
        gate = np.minimum(np.interp(p[0], [-.3, -.24, -.15, -.03, .0, .03, .15, .24, .3], [.2, .36, .455, .515, .535, .515, .455, .36, .2]) - p[1], p[2] - np.interp(p[1], [.27, .37], [-.105, .03]))
        return smax(d, gate, .02) * .9
    P = [(cap, tone, 0), (lambda p: ellipsoid(mv(p, 0, .140, -.190), .285 * size, .230, .120), tone, .05), (balls, tone, .012)]
    return _hair_mesh(P, 12000)


# ---------------------------------------------------------------- bandido

def beanie(mask=True):
    ribs = lambda p: np.cos(np.arctan2(p[0], p[2] + .02) * 26)

    def cap(p):
        d = ellipsoid(mv(p, 0, .430, -.012), .292, .300, .285) - .004 * ribs(p) * np.clip((.70 - p[1]) * 5, 0, 1)
        return smax(d, .420 - p[1] - .10 * p[2], .015) * .9
    cuff = lambda p: smax(np.abs(length(p[0] / 1.02, p[2] + .012) - .282) - .026 - .003 * ribs(p), np.abs(p[1] + .10 * p[2] - .452) - .048, .018) * .9
    P = [(cap, NIGHT_BLUE, 0), (cuff, NIGHT_L, 0)]
    for s in (-1, 1):
        P.append((lambda p, s=s: ellipsoid(mv(p, s * .238, .345, -.030), .030, .075, .070), hexc('#2a1a14'), 0))
    if mask:
        def band(p):
            low = .205 + .036 * np.exp(-(p[0] / .045) ** 2) - .012 * np.exp(-((np.abs(p[0]) - .12) / .06) ** 2) + .30 * np.clip(-(p[2] - .06), 0, .15)
            high = .372 - .18 * np.clip(-(p[2] - .06), 0, .15) - .012 * np.exp(-(p[0] / .05) ** 2)
            return smax(skull(p) - .013, np.maximum(low - p[1], p[1] - high), .008)
        P.append((band, NIGHT_D, 0))
    return _hair_mesh(P, 7000)


def eye_bags():
    """Sem a máscara: as olheiras de quem não dorme faz tempo."""
    P = []
    for s in (-1, 1):
        for k, (dy, w, c) in enumerate(((.090, .015, hexc('#6a3350')), (.116, .007, hexc('#7a4030')))):
            line = [(s * (J.EYE_X + .052 * np.cos(a)), J.EYE_Y - dy + .034 - .036 * np.sin(a)) for a in np.linspace(.25, np.pi - .25, 7)]
            P.append((taper(trace(line, .001), np.interp(range(7), [0, 3, 6], [.003, w, .003])), c, 0))
    return {'Bags': J._face(P, tris=1200)}


def bandit_clothes():
    cut = lambda p: J._tube(p, [(.435, .146, .114), (.50, .150, .118), (.62, .142, .110), (.72, .130, .100), (.775, .098, .080), (.815, .066, .062)])
    ribs = lambda p, y, h: smax(cut(p) - .008 - .002 * np.cos(np.arctan2(p[0], p[2]) * 30), np.abs(p[1] - y) - h, .006)
    P = [(lambda p: J._tube(p, J.BODY), NIGHT_D, 0), (cut, NIGHT_BLUE, 0), (lambda p: ribs(p, .462, .024), NIGHT_L, 0),
         (lambda p: smax(length(length(p[0], p[2] + .004) - .064, (p[1] - .812) * .8) - .017, -1 + 0 * p[1], .01), NIGHT_L, 0)]
    with colors(**{k: BANDIT[k] for k in ('SKIN', 'SKIN_D')}):
        sleeve = J.arm(NIGHT_BLUE, NIGHT_L)
    return {'Torso': J._torso(P), 'Arm': sleeve, 'Leg': slippers(NIGHT_D, NIGHT_L)}


def slippers(cloth, cuff):
    """Pernas de calça escura com pantufas enormes: a pegada da primeira pista."""
    ground = -J.HIP
    turn = lambda p: rot(p, 'y', 12)
    pants = lambda p: smax(capsule(p, (0, -.01, 0), (0, -.40, 0), .066, .060), -.352 - p[1], .012)
    foot = lambda p: smax(smin(ellipsoid(mv(turn(p), 0, ground + .050, .060), .082, .064, .112), ellipsoid(mv(turn(p), 0, ground + .055, -.020), .066, .068, .070), .04), ground + .002 - p[1], .012)
    P = [(pants, cloth, 0), (lambda p: cylinder(mv(p, 0, -.336, 0), .072, .026, .013), cuff, 0), (foot, SLIPPER, 0),
         (lambda p: smax(foot(p) - .006, p[1] - ground - .022, .005), SLIPPER_L, 0),
         (lambda p: length(length(turn(p)[0], turn(p)[2] + .006) - .060, p[1] - ground - .104) - .019, SLIPPER_L, 0),
         (lambda p: smax(foot(p) - .010, star_at(turn(p)[0], .085 - turn(p)[2], .046) * .8, .004), STAR, 0)]
    return mesh_split(P, (-.13, -.49, -.13), (.13, .09, .21), .0075, (.001, 9, 3), tris=3400, ground=False, ao_dist=.06)


def sack_cloth(p):
    """Fronha de travesseiro velha: listras largas, quase da mesma cor."""
    band = np.sin(np.arctan2(p[0], p[2]) * 9 + p[1] * 3)
    return SACK + (SACK_D - SACK) * np.clip(.5 + band * 2.2, 0, 1)[..., None]


def patch(at, turn, w, h, thick=.014, thread=.009):
    """Remendo costurado, com os pontos de linha."""
    local = lambda p: rot(rot(mv(p, *at), 'y', turn), 'z', 12)
    P = [(lambda p: box(local(p), w, h, thick, .010), PATCH, 0)]
    for i in (-1, 0, 1):
        for a, b in (((i * w * .62, h * .72), (i * w * .62, h * 1.25)), ((i * w * .62, -h * .72), (i * w * .62, -h * 1.25)), ((w * .72, i * h * .62), (w * 1.25, i * h * .62)), ((-w * .72, i * h * .62), (-w * 1.25, i * h * .62))):
            P.append((lambda p, a=a, b=b: capsule(local(p), (*a, thick), (*b, thick), thread), THREAD, 0))
    return P


def sack_on_back():
    """O saco no ombro, cheio de sonos: brilha pelos furinhos."""
    bag = lambda p: smin(ellipsoid(mv(p, .03, .600, -.335), .250, .265, .215), capsule(p, (.06, .76, -.24), (.125, .845, -.06), .095, .045), .10) + .008 * np.sin(np.arctan2(p[0], p[2] + .33) * 11) * np.clip((p[1] - .60) * 4, 0, 1)
    P = [(bag, sack_cloth, 0), (lambda p: taper([(.125, .845, -.07), (.128, .846, .015), (.118, .775, .110), (.110, .66, .150)], [.048, .036, .030, .034])(p), sack_cloth, .03),
         (lambda p: ellipsoid(mv(p, .108, .610, .155), .046, .050, .030), sack_cloth, .02), (lambda p: torus(rot(mv(p, .110, .660, .150), 'x', 90), .034, .012), STAR, 0)]
    P += patch((-.150, .640, -.500), 208, .070, .060)
    r = np.random.RandomState(4)
    G = []
    for x, y, k in ((.10, .56, .040), (.17, .48, .026), (.02, .47, .032), (.19, .60, .022), (.10, .42, .018), (-.05, .55, .016), (.06, .66, .020), (-.16, .46, .024), (-.10, .40, .014)):
        z = -.335 - .215 * np.sqrt(max(.02, 1 - ((x - .03) / .25) ** 2 - ((y - .60) / .265) ** 2))
        G.append((lambda p, x=x, y=y, z=z, k=k: ellipsoid(mv(p, x, y, z), k, k, k * .7), hexc('#ffd766'), 0))
        # Também dos lados, para brilhar de frente
        G.append((lambda p, y=y, k=k, s=(1 if x > .05 else -1), z=-.335 + (x - .05) * .7: ellipsoid(mv(p, .03 + s * .25 * np.sqrt(max(.05, 1 - ((y - .60) / .265) ** 2 - ((z + .335) / .215) ** 2)), y, z), k * .7, k, k), hexc('#ffd766'), 0))
    box_ = (-.28, .30, -.60), (.36, .92, .22)
    return {'Mesh': mesh_split(P, *box_, .0105, (.003, 8, 2), tris=5200, ground=False, ao_dist=.12), 'Glow': mesh_split(G, *box_, .008, None, tris=1800, ground=False, ao_dist=.02)}


def sack_open():
    """O saco no chão, aberto, com a luz dos sonos saindo."""
    fold = lambda p: .012 * np.sin(np.arctan2(p[0], p[2]) * 9) * np.clip(p[1] * 3, 0, 1)
    body = lambda p: smax(np.abs(ellipsoid(mv(p, 0, .24, 0), .36, .30, .32) + fold(p)) - .022, p[1] - .43, .02)
    rim = lambda p: length(length(p[0], p[2] * 1.12) - .265 + fold(p), (p[1] - .440 - .02 * np.sin(np.arctan2(p[0], p[2]) * 5)) * .9) - .040
    P = [(body, sack_cloth, 0), (rim, SACK, .03)] + patch((.10, .20, .315), 16, .085, .070, .018, .013)
    G = [(lambda p: ellipsoid(mv(p, 0, .36, 0), .245, .085, .215), hexc('#ffdf7d'), 0)]
    return {'Mesh': mesh_split(P, (-.46, -.05, -.42), (.46, .56, .42), .015, (.004, 8, 2), tris=4200, ground=True, ao_dist=.12), 'Glow': mesh_split(G, (-.3, .2, -.3), (.3, .5, .3), .018, None, tris=700, ground=False)}


ROPE, ROPE_D = hexc('#d9a05a'), hexc('#a8703a')


def _twist(p, along, around):
    return ROPE + (ROPE_D - ROPE) * np.clip(.5 + 1.6 * np.sin(along * 90 + around * 2), 0, 1)[..., None]


def rope_coils():
    """As voltas da corda em torno do corpo, com os braços presos."""
    P = []
    for i, y in enumerate((.700, .628, .556)):
        ring = lambda p, y=y, i=i: length(length(p[0] / 1.42, p[2] * 1.06) - .150, p[1] - y - .10 * p[0] * (1 if i % 2 else -1)) - .0185
        P.append((ring, lambda p, y=y: _twist(p, np.arctan2(p[0], p[2]) * .2, np.arctan2(p[1] - y, .01)), 0))
    P += [egg(.02, .628, .178, .036, .030, .026, ROPE), stick((.02, .625, .185), (.075, .545, .195), .0135, ROPE), stick((.02, .625, .185), (-.030, .535, .190), .0135, ROPE)]
    return {'Mesh': mesh_split(P, (-.27, .46, -.20), (.27, .78, .24), .0085, None, tris=4200, ground=False, ao_dist=.05)}


def lasso():
    """O laço no ar, deitado, com a ponta em (0, 0, 0)."""
    ring = lambda p: length(length(p[0], p[2]) - .34, p[1]) - .024
    return {'Mesh': mesh_split([(ring, lambda p: _twist(p, np.arctan2(p[0], p[2]) * .34, 0 * p[1]), 0), ball(0, 0, .34, .042, ROPE_D)], (-.4, -.06, -.4), (.4, .06, .42), .011, None, tris=2200, ground=False)}


def rope():
    """Um pedaço reto de corda, de 1 unidade em +Z: estica entre a mão e o laço."""
    return {'Mesh': mesh([(lambda p: capsule(p, (0, 0, 0), (0, 0, 1), .021), lambda p: _twist(p, p[2] * .6, np.arctan2(p[0], p[1])), 0)], (-.05, -.05, -.05), (.05, .05, 1.05), .011, None, tris=900, ground=False)}


# ---------------------------------------------------------------- pijamas

def pajama(palette, main, light, dots, short=False):
    cut = lambda p: J._tube(p, [(.442, .152, .116), (.55, .140, .108), (.68, .130, .100), (.745, .117, .091), (.785, .087, .075), (.812, .060, .058)])
    with colors(**palette):
        neck = J._neck(light)[1:]

        def spots(shape, points):
            if dots is None:
                return []
            return [(lambda p: smax(shape(p) - .005, np.minimum.reduce([np.where((p[2] > 0) == front, length(p[0] - x, p[1] - y) - r, 1) for x, y, r, front in points]) * .8, .003), dots, 0)]
        chest = [(-.075, .70, .015, True), (.080, .69, .017, True), (-.095, .60, .018, True), (.055, .605, .014, True), (.110, .55, .017, True), (-.045, .53, .016, True), (-.115, .49, .014, True), (.065, .48, .016, True), (-.040, .655, .012, True),
                 (-.07, .68, .017, False), (.06, .70, .016, False), (.0, .62, .018, False), (.09, .58, .016, False), (-.09, .56, .017, False), (.03, .51, .016, False)]
        P = [(lambda p: J._tube(p, J.BODY), main, 0), (cut, main, 0)] + spots(cut, chest) + neck
        z = lambda x, y: J._surface(cut, x, y)
        for s in (-1, 1):
            P.append((lambda p, s=s: ellipsoid(rot(rot(mv(p, s * .038, .776, .080), 'z', s * 40), 'x', -30), .038, .021, .010), light, 0))
        P.append((lambda p: capsule(p, (.018, .75, z(.018, .75)), (.018, .455, z(.018, .455)), .0035), main * .72, 0))
        P += [ball(.0, y, z(0, y) + .003, .0115, light) for y in (.695, .61, .525)]
        limb = [(.0, -.05, .015, True), (-.02, -.10, .013, True), (.018, -.14, .015, True), (-.01, -.20, .014, True), (.0, -.08, .015, False), (.01, -.17, .015, False)]
        shin = [(.010, -.06, .016, True), (-.026, -.12, .015, True), (.022, -.17, .016, True), (-.012, -.23, .015, True), (.020, -.29, .014, True), (.0, -.11, .016, False), (.01, -.22, .016, False)]
        return {'Torso': J._torso(P), 'Arm': J.arm(main, None if short else light, short=short, print_on=lambda c: spots(c, limb[:3] if short else limb)),
                'Leg': J.leg(main, light, J.SKIN, J.SKIN, bare=True, print_on=lambda c: spots(c, shin))}


FRIENDS = {
    'head_didi': lambda: person(DIDI, straight_hair),
    'head_gaia': lambda: person(GAIA, lambda: curly_hair(hexc('#8a4a26'), hexc('#5c2c14'), 1.02, -.04, 2)),
    'head_bea': lambda: person(BEA, lambda: curly_hair(hexc('#432a1f'), hexc('#24140f'), 1.10, -.12, 5, 165)),
    'head_bandit': lambda: person(BANDIT, beanie, lift=.013, lashes=False),
    'head_bandit_tired': lambda: person(BANDIT, lambda: beanie(False), eye_bags, lashes=False),
    'outfit_didi': lambda: pajama(DIDI, hexc('#2f5f8c'), hexc('#4d82b0'), None),
    'outfit_gaia': lambda: pajama(GAIA, hexc('#6a78c4'), hexc('#8d9ade'), hexc('#e9ecff')),
    'outfit_bea': lambda: pajama(BEA, hexc('#ef8aa0'), hexc('#f9b3c0'), hexc('#fff0f0'), short=True),
    'outfit_bandit': bandit_clothes,
    'back_sack': sack_on_back, 'back_rope': rope_coils, 'sack_open': sack_open, 'lasso': lasso, 'rope': rope}
