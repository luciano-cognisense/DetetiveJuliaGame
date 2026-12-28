"""A Júlia de massinha e quem mais usa o corpo dela.

O corpo é montado em Julia3D.gd a partir de peças soltas, para ela se equilibrar de verdade:
"julia" traz a cabeça, o cabelo e os rostos; "hat" o chapéu; e cada "outfit_*" traz tronco, braço e perna.
Origens: cabeça no pescoço, braço no ombro, perna no quadril (as mesmas de JOINTS em Julia3D.gd).
"""
import numpy as np

from props import ball, egg, slab, stick, WHITE, RED, YELLOW, GOLD
from sdf import *

SKIN, SKIN_D, HAIR, HAIR_D = hexc('#ffcc8f'), hexc('#f2a070'), hexc('#ffb63c'), hexc('#dc8a1f')
INK, LINE, TONGUE = hexc('#2a140a'), hexc('#5c2f16'), hexc('#ef7d68')
FELT, FELT_D, BAND = hexc('#dfa05a'), hexc('#8f5525'), hexc('#6a3819')
COAT, COAT_D, COAT_L = hexc('#dba05c'), hexc('#b67a3c'), hexc('#e3ab69')
NAVY, NAVY_D, NAVY_L, SHIRT = hexc('#27444f'), hexc('#1d343d'), hexc('#315663'), hexc('#fdf0d6')
SHOE, SOLE, BUTTON = hexc('#7a431d'), hexc('#4a2612'), hexc('#5c3016')
CORAL, JEANS, JEANS_L, WINE, GREEN = hexc('#fc7757'), hexc('#35667c'), hexc('#6b9dab'), hexc('#8a3a37'), hexc('#0f8a78')
PAJAMA, PAJAMA_L, STAR = hexc('#4f9cc0'), hexc('#6db0cd'), hexc('#fdc649')

# Medidas tiradas da folha de modelo do desenho: a cabeça sem chapéu é um terço da altura
HIP, SHOULDER = .470, .762
# A cabeça é modelada maior, para caber detalhe, e reduzida no fim
HEAD_SCALE = .6265
# Quanto o rosto fica à frente da pele. friends.py muda isto e as cores para modelar os outros personagens
LIFT = 0.


# ---------------------------------------------------------------- cabeça

def skull(p):
    # Testa alta, bochecha reta e queixo largo, quase plano
    d = box(mv(p, 0, .340, .0), .231, .300, .238, .188)
    return smin(d, ellipsoid(mv(p, 0, .150, .080), .190, .105, .150), .05)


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
    return rot(rot(mv(p, x, y, z + out + LIFT), 'y', turn), 'x', -tip)


def trace(points, out=.004):
    return [(x, y, skin_at(x, y) + out + LIFT) for x, y in points]


def taper(points, radii):
    """Traço que engrossa e afina como o do pincel."""
    def d(p):
        return np.minimum.reduce([capsule(p, a, b, ra, rb) for a, b, ra, rb in zip(points, points[1:], radii, radii[1:])])
    return d


def nose(p):
    return ellipsoid(mv(p, 0, .186, skin_at(0, .186) + .006), .034, .030, .026)


def head():
    P = [(skull, SKIN, 0), (lambda p: capsule(p, (0, -.09, -.02), (0, .10, -.02), .082), SKIN, .02),
         (nose, SKIN, .020)]
    ear = lambda p, s: rot(mv(p, s * .262, .206, -.015), 'y', s * 38)
    for s in (-1, 1):
        P.append((lambda p, s=s: smax(ellipsoid(ear(p, s), .062, .076, .036), -ellipsoid(mv(ear(p, s), s * .010, 0, .036), .036, .048, .022), .012), SKIN, .012))
    for s in (-1, 1):
        P.append((lambda p, s=s: ellipsoid(mv(ear(p, s), s * .010, -.002, .010), .034, .046, .012), SKIN_D, 0))
    return mesh_split(P, (-.38, -.18, -.30), (.38, .70, .34), .0125, (.0012, 8, 1), tris=6000, ground=False, ao_dist=.06)


EYE_X, EYE_Y = .122, .278


def eyes(lashes=True):
    P = []
    for s in (-1, 1):
        q = lambda p, x=0, y=0, out=0., s=s: on_face(p, s * EYE_X - s * x, EYE_Y + y, out)
        iris = lambda p, q=q: q(p, .019, -.006, .005)
        P += [(lambda p, q=q: ellipsoid(q(p, 0, 0, -.004), .063, .068, .016), hexc('#fffaf0'), 0),
              (lambda p, iris=iris: ellipsoid(iris(p), .044, .057, .013), INK, 0),
              # O brilho fica do mesmo lado nos dois olhos
              (lambda p, iris=iris: ellipsoid(mv(iris(p), .013, .022, .011), .011, .015, .006), np.ones(3, 'f4'), 0)]
        lid = [(s * (EYE_X + .068 * np.cos(a)), EYE_Y + .074 * np.sin(a)) for a in np.linspace(-.05, np.pi - .35, 11)]
        P.append((taper(trace(lid, .009), np.interp(range(11), [0, 3, 7, 10], [.008, .0112, .0100, .005])), INK, 0))
        for y0, y1, x1 in ((.010, .032, .100), (.034, .058, .088)) if lashes else ():
            lash = trace([(s * (EYE_X + .066), EYE_Y + y0), (s * (EYE_X + x1 - .012), EYE_Y + y0 + .008), (s * (EYE_X + x1), EYE_Y + y1)], .011)
            P.append((taper(lash, (.010, .008, .003)), INK, 0))
    return _face(P)


def eyes_shut(happy=True, lashes=True):
    P = []
    for s in (-1, 1):
        k = 1 if happy else -1
        lid = [(s * (EYE_X + .070 * np.cos(a)), EYE_Y - .022 * k + .040 * k * np.sin(a)) for a in np.linspace(.0, np.pi, 11)]
        P.append((taper(trace(lid, .006), np.interp(range(11), [0, 3, 7, 10], [.009, .012, .011, .005])), INK, 0))
        for i in (0, 1) if lashes else ():
            x, y = lid[i]
            up = 1 if happy else -.6
            lash = trace([(x, y), (x + s * .024, y + .008 * up), (x + s * .034, y + (.026 + .012 * i) * up)], .008)
            P.append((taper(lash, (.009, .007, .003)), INK, 0))
    return _face(P)


def brows(inner, outer):
    # A voltinha do nariz vem junto porque sempre há uma sobrancelha à mostra, e aqui a malha é fina
    face = lambda p: smin(skull(p), nose(p), .020)
    curl = [(-.004 + .023 * np.cos(a), .186 + .026 * np.sin(a)) for a in np.linspace(.8, 5.1, 11)]
    P = [(taper([(x, y, _surface(face, x, y) + .003) for x, y in curl], np.interp(range(11), [0, 5, 10], [.004, .0068, .005])), hexc('#a85c30'), 0)]
    for s in (-1, 1):
        line = [(s * x, y + inner * (1 - t) + outer * t) for x, y, t in ((.072, .384, 0), (.105, .402, .3), (.145, .405, .6), (.178, .390, .85), (.200, .366, 1))]
        P.append((taper(trace(line, .004), (.011, .015, .0145, .010, .004)), LINE, 0))
    return _face(P)


def _face(P, box=((-.26, .02, .02), (.26, .47, .34)), res=.0056, tris=4200):
    return mesh_split(P, *box, res, None, tris=tris, ground=False, ao_dist=.04)


def mouth(kind):
    y = .122
    if kind in ('Smile', 'Sad'):
        k = 1 if kind == 'Smile' else -1
        w = .080 if k > 0 else .056
        line = trace([(x, y - .010 * k + 5.4 * k * x * x) for x in np.linspace(-w, w, 11)], .003)
        P = [(taper(line, np.interp(range(11), [0, 5, 10], [.0055, .0078, .0055])), LINE, 0)]
        if k > 0:
            P += [(taper(trace([(s * .074, y + .024), (s * .086, y + .018)], .003), (.0055, .0045)), LINE, 0) for s in (-1, 1)]
    else:
        rx, ry = (.078, .066) if kind == 'Open' else (.030, .040)
        q = lambda p: on_face(p, 0, y + (.012 if kind == 'Open' else -.008), .001)

        def shape(p, grow=0., out=0.):
            d = ellipsoid(mv(q(p), 0, 0, out), rx + grow, ry + grow, .012)
            # Aberta: reta em cima, funda embaixo
            return smax(d, q(p)[1] - .012 - 2.2 * q(p)[0] ** 2 - grow, .006) if kind == 'Open' else d
        P = [(lambda p: shape(p, .007), INK, 0), (lambda p: shape(p, 0, .004), hexc('#5e1f16'), 0),
             (lambda p: smax(shape(p, -.004, .007), length(q(p)[0] / .050, (q(p)[1] + ry * .95) / (ry * .72)) * .03 - .03, .003), TONGUE, 0)]
        if kind == 'Open':
            P.append((lambda p: smax(shape(p, -.004, .009), -.008 - q(p)[1] + 2.2 * q(p)[0] ** 2, .003), WHITE, 0))
    return _face(P, ((-.11, .02, .12), (.11, .18, .34)), .005, 1800)


def hair():
    # Onde o cabelo começa no rosto: risca à direita da testa, franja até a têmpora
    line = lambda x: np.interp(x, [-.33, -.236, -.16, -.085, .0, .055, .085, .160, .215, .245, .33], [.20, .345, .392, .434, .482, .530, .550, .515, .445, .300, .20])

    def strands(p):
        a = np.arctan2(p[0] - .07, -(p[2] + .03) + .001)
        return np.sin(a * 11 + p[1] * 7) * np.clip((.62 - p[1]) * 6, 0, 1)

    def cap(p):
        d = ellipsoid(mv(p, 0, .365, -.035), .338, .325, .305) + .006 * strands(p)
        return smax(d, np.minimum(line(p[0]) - p[1], p[2] - np.interp(p[1], [.27, .37], [-.105, .03])), .022) * .9

    def tone(p):
        return HAIR + (HAIR_D - HAIR) * np.clip(.34 - .5 * strands(p) + (.02 - p[1]) * 1.1, 0, 1)[..., None] * .85
    P = [(cap, tone, 0)]
    over = lambda pts, out: [(x, y, max(skin_at(x, y), .02) + out if abs(x) < .225 and y < .60 else z) for x, y, z in pts]
    # Franja: mechas largas que saem da risca e varrem a testa
    for pts, r0, r1 in (([(.075, .560, .22), (.0, .518, 0), (-.085, .466, 0), (-.165, .420, 0), (-.240, .366, .10), (-.276, .30, .02)], .036, .014),
                        ([(.080, .600, .20), (-.02, .575, 0), (-.13, .515, 0), (-.215, .445, .13), (-.285, .355, .05), (-.312, .29, -.04)], .046, .020),
                        ([(.100, .585, .20), (.170, .535, 0), (.222, .460, 0), (.254, .380, .07), (.274, .320, .01)], .030, .012)):
        P.append((lambda p, e=over(pts, .022), r0=r0, r1=r1: polyline(p, e, r0, r1), tone, .014))
    # Volume atrás, até os ombros
    P.append((lambda p: ellipsoid(mv(p, 0, .130, -.185), .330, .270, .135) + .008 * strands(p), tone, .06))

    # Mechas em S, com a ponta virada
    def lock(pts, r0=.070, r1=.010):
        n = len(pts)
        return taper(pts, [r0 + (r1 - r0) * (i / (n - 1)) ** 1.6 for i in range(n)])
    locks = []
    for s in (-1, 1):
        locks += [[(s * .270, .32, -.130), (s * .325, .22, -.130), (s * .368, .145, -.105), (s * .398, .090, -.075), (s * .398, .040, -.045), (s * .375, -.005, -.040)],
                  [(s * .290, .15, -.110), (s * .322, .07, -.100), (s * .305, .0, -.085), (s * .325, -.055, -.070), (s * .375, -.070, -.060), (s * .425, -.035, -.055)],
                  [(s * .235, .08, -.140), (s * .262, .0, -.130), (s * .245, -.07, -.110), (s * .270, -.125, -.100), (s * .325, -.135, -.090)]]
    for i, x in enumerate((-.19, -.095, .0, .095, .19)):
        t = 1 if i % 2 else -1
        locks.append([(x, .08, -.250), (x * 1.08 + .02 * t, -.02, -.262), (x * 1.02 - .015 * t, -.10, -.245), (x * 1.08 + .015 * t, -.160, -.245), (x * 1.1 + .055 * t, -.190, -.262)])
    for e in locks:
        P.append((lambda p, e=e: lock(e)(p), tone, .028))
    return mesh_split(P, (-.50, -.26, -.44), (.50, .76, .34), .0135, (.0015, 9, 2), tris=9500, ground=False, ao_dist=.10)


def _small(m):
    return (m[0] * HEAD_SCALE,) + m[1:]


def julia():
    parts = {'Head': head(), 'Hair': hair(), 'Eyes': eyes(), 'EyesShut': eyes_shut(), 'EyesSleep': eyes_shut(False),
             'Brows': brows(0, 0), 'BrowsUp': brows(.020, .014), 'BrowsSad': brows(.020, -.022), 'BrowsBrave': brows(-.040, .016),
             'Smile': mouth('Smile'), 'Open': mouth('Open'), 'Ooh': mouth('Ooh'), 'Sad': mouth('Sad')}
    return {name: _small(part) for name, part in parts.items()}


def hat():
    """Chapéu de feltro: copa alta com o vinco no meio e aba que cai dos lados, escura por baixo."""
    tilt = lambda p: rot(mv(p, 0, .520, -.030), 'x', -7)
    drop = lambda x, z: -.78 * np.clip(np.abs(x) - .15, 0, 1) ** 1.45 + .10 * np.clip(-z - .2, 0, 1)

    def brim(p, thick=.021):
        x, y, z = tilt(p)
        r = length(x / .490, z / .440)
        return smax((np.abs(y - drop(x, z)) - thick), (r - 1) * .44, .02) * .72

    def crown(p):
        x, y, z = tilt(p)
        t = np.clip(y / .36, 0, 1)
        side = (length(x / 1.0, z / .98) - (.325 - .060 * t - .070 * t ** 3)) * .93
        top = .350 + .55 * np.minimum(np.abs(x), .10) ** 1.3 - .10 * np.clip(-z, 0, 1)
        d = smax(side, y - top, .085)
        # A dobra da frente, à esquerda
        d = smax(d, -capsule((x, y, z), (-.150, .215, .265), (-.095, .315, .245), .020, .030), .025)
        return smax(d, -y - .004, .012)
    band = lambda p: smax(crown(p) - .012, np.abs(tilt(p)[1] - .075) - .048, .008)
    def shade(p):
        x, y, z = tilt(p)
        return np.where((y < drop(x, z) - .006)[..., None], FELT_D, FELT)
    P = [(brim, shade, 0), (crown, FELT, 0), (band, BAND, 0)]
    return {'Mesh': _small(mesh_split(P, (-.56, .10, -.56), (.56, 1.02, .50), .0135, (.0015, 8, 3), tris=10000, ground=False, ao_dist=.10))}


# ---------------------------------------------------------------- roupas

def _tube(p, table):
    """Tronco de seção oval; table: [(y, meia largura, meia profundidade)] de baixo para cima."""
    ys, xs, zs = zip(*table)
    rx, rz = np.interp(p[1], ys, xs), np.interp(p[1], ys, zs)
    d = (length(p[0] / rx, p[2] / rz) - 1) * np.minimum(rx, rz) * .92
    return smax(d, np.maximum(p[1] - ys[-1], ys[0] - p[1]), .045)


BODY = [(.425, .108, .048), (.49, .116, .060), (.55, .118, .086), (.62, .116, .086), (.71, .108, .080), (.775, .085, .066), (.812, .056, .052)]
COAT_CUT = [(.298, .200, .152), (.42, .176, .136), (.55, .156, .120), (.67, .142, .108), (.745, .124, .096), (.790, .092, .080), (.822, .062, .062)]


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
    # Aberto na frente: uma fresta até a barra, mais larga no peito
    gap = lambda y: np.interp(y, [.29, .40, .52, .64, .76, .82], [.056, .046, .044, .044, .060, .050])

    def cloth(p):
        return smax(coat(p), np.where(p[2] > 0, gap(p[1]) - np.abs(p[0]), -1), .012)

    body = lambda p: _tube(p, BODY)
    # Colete com decote em V e duas pontas embaixo
    vest = lambda p: smax(body(p) - .008, np.where(p[2] > 0, np.maximum(p[1] - .672 - 1.9 * np.abs(p[0]), .492 + .5 * np.abs(np.abs(p[0]) - .022) - p[1]), .492 - p[1]) * .5, .005)
    P = [(lambda p: smax(body(p), .640 - p[1], .01), SHIRT, 0), (lambda p: smax(body(p), p[1] - .66, .01), NAVY, 0), (vest, NAVY, 0), (cloth, COAT, 0)]
    # Lapela: larga, com o bico para o ombro, fechando numa ponta no botão de cima
    wide = lambda y: np.interp(y, [.615, .725, .728, .748, .751, .80], [.0, .070, .070, .034, .046, .050])
    edge = lambda p: np.maximum(gap(p[1]) - np.abs(p[0]), np.abs(p[0]) - gap(p[1]) - wide(p[1]))
    P.append((lambda p: smax(coat(p) - .013, np.maximum(np.maximum(edge(p) * .8, np.maximum(.612 - p[1], p[1] - .805)), -p[2]), .006), COAT_L, 0))
    # Gola em volta do pescoço
    P.append((lambda p: smax(length(length(p[0], p[2] + .006) - .072, (p[1] - .806 + .16 * p[2]) * .75) - .020, p[2] - .040, .015), COAT_L, 0))
    for s in (-1, 1):
        P.append((lambda p, s=s: box(rot(rot(mv(p, s * .029, .786, .070), 'z', s * 34), 'x', -28), .024, .030, .008, .006), SHIRT, 0))
    z = lambda x, y: _surface(body, x, y)
    P += [(lambda p: ellipsoid(mv(p, 0, .765, z(0, .765) + .012), .019, .019, .015), NAVY_L, 0),
          (lambda p: smax(capsule(p, (0, .750, z(0, .75) + .006), (0, .672, z(0, .672) + .006), .011, .023), np.abs(p[2] - z(0, .70) - .004) - .014, .005), NAVY_L, 0)]
    P += [ball(.0, y, z(0, y) + .009, .0125, BUTTON) for y in (.615, .545)]
    c = lambda x, y, back=False: _surface(coat, x, y, back)
    for y in (.602, .502):
        P.append(ball(-.068, y, c(-.068, y) + .003, .0145, BUTTON))
    for y in (.602, .502):
        P.append((lambda p, y=y: capsule(p, (.058, y, c(.058, y)), (.074, y + .003, c(.074, y)), .0035), COAT_D, 0))
    # Bolsos com aba, acompanhando a curva do casaco
    for s in (-1, 1):
        side = lambda p, x0, x1, y0, y1, s=s: np.maximum(np.maximum(x0 - s * p[0], s * p[0] - x1), np.maximum(np.maximum(y0 - p[1], p[1] - y1), -p[2])) * .8
        P += [(lambda p, side=side: smax(coat(p) - .005, side(p, .076, .146, .392, .520), .006), COAT * .97, 0),
              (lambda p, side=side: smax(coat(p) - .012, side(p, .070, .150, .500, .542), .008), COAT_L, 0)]
    # Atrás: o cintinho com dois botões e a costura do meio
    P += [(lambda p: smax(coat(p) - .012, np.maximum(np.maximum(np.abs(p[0]) - .092, np.abs(p[1] - .565) - .022), p[2]), .010), COAT_L, 0),
          (lambda p: smax(coat(p) - .002, np.maximum(np.maximum(np.abs(p[0]) - .0035, p[1] - .54), p[2]), .002), COAT_D, 0)]
    P += [ball(s * .070, .565, c(s * .070, .565, True) - .010, .0125, BUTTON) for s in (-1, 1)]
    return _torso(P)


def _torso(P, z0=-.22, tris=12000):
    return mesh_split(P, (-.25, .25, z0), (.25, .87, .22), .0070, (.001, 9, 1), tris=tris, ground=False, ao_dist=.07)


# Do ombro ao pulso; a mão fica logo abaixo
WRIST = -.262


def arm(sleeve, cuff=None, short=False, print_on=None, button=None):
    end = -.105 if short else WRIST + .012
    cloth = lambda p: smax(capsule(p, (0, -.004, 0), (0, end - .03, 0), .046, .053 if not short else .056), end - p[1], .010)
    P = [stick((0, -.02, 0), (0, WRIST - .01, 0), .030, SKIN, 0, .027), egg(0, WRIST - .040, .002, .036, .040, .030, SKIN, .012)]
    # Dedos juntos, um pouco dobrados, e o polegar para a frente
    P += [stick((.018 - .012 * i, WRIST - .055, -.012 + .009 * i), (.014 - .012 * i, WRIST - .088 + .004 * abs(i - 1.4), -.006 + .009 * i), .0155, SKIN, .003, .0135) for i in range(4)]
    P += [stick((-.024, WRIST - .020, .016), (-.040, WRIST - .055, .026), .0135, SKIN, .008, .010), (cloth, sleeve, 0)]
    if print_on:
        P += print_on(cloth)
    if cuff is not None:
        P.append((lambda p: cylinder(mv(p, 0, WRIST + .034, 0), .064, .028, .012), cuff, 0))
        if button is not None:
            P.append(ball(.046, WRIST + .034, .046, .011, button))
    return mesh_split(P, (-.09, -.38, -.09), (.09, .07, .09), .0070, (.001, 9, 2), tris=3400, ground=False, ao_dist=.05)


def leg(cloth, cuff, shoe, sole, laces=None, bare=False, print_on=None):
    ground = -HIP
    pants = lambda p: smax(capsule(p, (0, -.01, 0), (0, -.40, 0), .064, .057), -.352 - p[1], .012)
    P = [(pants, cloth, 0), (lambda p: cylinder(mv(p, 0, -.338, 0), .070, .033, .013), cuff, 0)]
    if print_on:
        P += print_on(pants)
    # O pé aponta um pouco para fora
    turn = lambda p: rot(p, 'y', 14)
    foot = lambda p: smax(smin(ellipsoid(mv(turn(p), 0, ground + .044, .046), .064, .054, .088), capsule(turn(p), (0, -.34, 0), (0, ground + .040, .0), .052, .056), .03), ground + .002 - p[1], .010)
    if bare:
        P += [stick((0, -.34, 0), (0, ground + .04, 0), .038, SKIN), (lambda p: smax(ellipsoid(mv(turn(p), 0, ground + .032, .036), .054, .036, .080), ground + .002 - p[1], .010), SKIN, .03)]
        P += [(lambda p, i=i: sphere(mv(turn(p), .034 - .017 * i, ground + .020, .112 - .004 * abs(i - 1.2)), .0145 if i else .018), SKIN, .005) for i in range(5)]
    else:
        P += [(foot, shoe, 0), (lambda p: smax(foot(p) - .006, p[1] - ground - .020, .005), sole, 0)]
        if laces is not None:
            P += [(lambda p, i=i: capsule(turn(p), (-.024, ground + .092 - .012 * i, .052 + .020 * i), (.024, ground + .092 - .012 * i, .052 + .020 * i), .0075), laces, 0) for i in range(3)]
    return mesh_split(P, (-.12, -.49, -.10), (.12, .09, .18), .0075, (.001, 9, 3), tris=3000, ground=False, ao_dist=.06)


def detective():
    return {'Torso': torso_detective(), 'Arm': arm(COAT, COAT_L, button=BUTTON), 'Leg': leg(NAVY, NAVY_L, SHOE, SOLE)}


SHIRT_CUT = [(.480, .142, .110), (.56, .134, .104), (.68, .128, .098), (.745, .116, .090), (.785, .086, .074), (.812, .060, .058)]


def _neck(color):
    return [(lambda p: length(length(p[0], p[2]) - .060, p[1] - .803) - .011, color, 0), stick((0, .78, 0), (0, .85, -.01), .050, SKIN)]


def _backpack(color):
    dark = color * .80
    P = [slab(0, .660, -.155, .108, .120, .062, color, .05), slab(0, .600, -.222, .078, .056, .032, dark, .03), slab(0, .755, -.160, .092, .030, .064, dark, .028),
         ball(0, .600, -.256, .011, GOLD)]
    for s in (-1, 1):
        path = [(s * .080, .775, -.10), (s * .084, .812, -.02), (s * .086, .780, .066), (s * .092, .70, .100), (s * .108, .60, .090), (s * .140, .545, .0), (s * .10, .56, -.11)]
        P.append((lambda p, e=path: polyline(p, e, .0165), dark, 0))
    return P


def casual(shirt, pack, shoe, sole, laces, bands=None):
    cut = lambda p: _tube(p, SHIRT_CUT)
    P = [(lambda p: _tube(p, BODY), JEANS, 0), (cut, shirt, 0)]
    if bands:
        P += bands(cut)
    return {'Torso': _torso(P + _neck(shirt * .88) + _backpack(pack), -.29, 12000), 'Arm': arm(shirt, short=True, print_on=bands and (lambda c: bands(c, SHOULDER))),
            'Leg': leg(JEANS, JEANS_L, shoe, sole, laces=laces)}


def coral():
    return casual(CORAL, WINE, hexc('#f6e2bf'), hexc('#fbf0da'), hexc('#d2b48a'))


def stripes():
    def bands(shape, dy=0.):
        return [(lambda p: smax(shape(p) - .004, .019 - np.abs(((p[1] + dy - .498) / .078) % 1 - .5) * .078, .003), STAR, 0)]
    return casual(CORAL, GREEN, hexc('#e8552c'), WHITE, WHITE, bands)


def pajama():
    table = [(.442, .152, .116), (.55, .140, .108), (.68, .130, .100), (.745, .117, .091), (.785, .087, .075), (.812, .060, .058)]
    shirt = lambda p: _tube(p, table)
    dots = [(-.070, .695, .031, True), (-.072, .575, .034, True), (.082, .640, .030, True), (.088, .520, .024, True), (-.115, .500, .018, True), (-.020, .490, .016, True),
            (-.075, .66, .034, False), (.060, .70, .026, False), (.070, .56, .036, False), (-.055, .52, .024, False)]
    P = [(lambda p: _tube(p, BODY), PAJAMA, 0), (shirt, PAJAMA, 0)] + stars(shirt, dots) + _neck(PAJAMA_L)[1:]
    z = lambda x, y: _surface(shirt, x, y)
    for s in (-1, 1):
        P.append((lambda p, s=s: box(rot(rot(mv(p, s * .038, .776, .080), 'z', s * 40), 'x', -30), .036, .019, .009, .008), PAJAMA_L, 0))
    P.append((lambda p: capsule(p, (.018, .75, z(.018, .75)), (.018, .455, z(.018, .455)), .0035), PAJAMA * .75, 0))
    P += [ball(.0, y, z(0, y) + .003, .0105, PAJAMA_L) for y in (.695, .61, .525)]
    on_sleeve = [(.0, -.06, .026, True), (.008, -.150, .028, True), (-.02, -.205, .014, True), (.0, -.10, .028, False)]
    on_leg = [(.010, -.075, .030, True), (-.024, -.165, .020, True), (.010, -.240, .030, True), (.0, -.16, .030, False)]
    return {'Torso': _torso(P), 'Arm': arm(PAJAMA, PAJAMA_L, print_on=lambda c: stars(c, on_sleeve)),
            'Leg': leg(PAJAMA, PAJAMA_L, SKIN, SKIN, bare=True, print_on=lambda c: stars(c, on_leg))}


JULIA = {'julia': julia, 'hat': hat, 'outfit_detective': detective, 'outfit_coral': coral, 'outfit_stripes': stripes, 'outfit_pajama': pajama}
