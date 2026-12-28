"""Desenha a interface (botões, textos, diálogos, medalhas) como peças de massinha.

As imagens saem com o dobro da resolução lógica (800x480) e substituem as originais
em "game/textures/gui". Uso: python3 tools/clay/gui.py [filtro]
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates

from textures import height

HERE = os.path.dirname(os.path.abspath(__file__))
GUI = os.path.join(HERE, '..', '..', 'game', 'textures', 'gui')
CARDS = os.path.join(HERE, 'cards')
S = 2    # resolução final / resolução lógica
SS = 2   # superamostragem
K = S * SS

RELIEF = height(1024, 5)
WOBBLE = [gaussian_filter(np.random.RandomState(i).randn(2200, 3500), 14, mode='wrap') for i in (1, 2)]
WOBBLE = [w / w.std() for w in WOBBLE]


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.


def lin(c):
    return np.asarray(c, float) ** 2.2


class Canvas:
    def __init__(self, w, h, seed=0):
        self.w, self.h = int(w * K), int(h * K)
        self.rgb = np.zeros((self.h, self.w, 3))
        self.a = np.zeros((self.h, self.w))
        self.seed = seed

    def mask(self, draw):
        im = Image.new('L', (self.w, self.h))
        draw(ImageDraw.Draw(im))
        return np.asarray(im) / 255.

    def clay(self, mask, color, bevel=5, shadow=3, strength=1.0, wobble=1.0, gloss=.35, image=None):
        """Assenta uma peça de massa por cima do que já existe. bevel e shadow em px lógicos."""
        self.seed += 1
        oy, ox = (self.seed * 137) % 400, (self.seed * 211) % 400
        if wobble:
            yy, xx = np.mgrid[0:self.h, 0:self.w].astype(np.float32)
            dy, dx = [w[oy % 200:oy % 200 + self.h, ox % 200:ox % 200 + self.w] for w in WOBBLE]
            mask = map_coordinates(mask, [yy + dy * wobble * K * .45, xx + dx * wobble * K * .45], order=1)
        inside = mask > .5
        if not inside.any():
            return
        r = bevel * K
        d = distance_transform_edt(inside)
        t = np.clip(d / r, 0, 1)
        z = r * .85 * np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1))
        tex = np.tile(RELIEF, (3, 4))[oy:oy + self.h, ox:ox + self.w]
        z = gaussian_filter(z, .55 * K) + tex * strength * .75 * (K / 4)
        gy, gx = np.gradient(z)
        n = np.stack([-gx, -gy, np.ones_like(gx)], 2)
        n /= np.linalg.norm(n, axis=2, keepdims=True)
        L = np.array([-.46, -.60, .66])
        L /= np.linalg.norm(L)
        ndl = n @ L
        wrap = np.clip((ndl + .35) / 1.35, 0, 1)
        wrap = wrap * (wrap * (3 - 2 * wrap) * .5 + .5)
        base = lin(color) if image is None else image
        base = np.broadcast_to(base, self.rgb.shape)
        bleed = base ** 2 + (1 - base ** 2) * np.clip(wrap * 1.6, 0, 1)[..., None]
        sky = np.array([.52, .55, .66])
        ao = .62 + .38 * np.clip(d / (r * .8), 0, 1)
        out = base * wrap[..., None] * bleed * .90 + base * sky * ao[..., None] * .46
        H = L + np.array([0, 0, 1])
        H /= np.linalg.norm(H)
        ndh = np.clip(n @ H, 0, 1)
        out += (ndh ** 42 * gloss * .42)[..., None]
        if shadow:
            sh = gaussian_filter(np.roll(inside.astype(float), (int(shadow * K * .8), int(shadow * K * .55)), (0, 1)), shadow * K * .45)
            sh = np.clip(sh * .62, 0, 1)
            na = self.a + sh * (1 - self.a)
            dark = np.array([.018, .014, .035])
            keep = self.rgb * (1 - sh[..., None]) * self.a[..., None] + dark * (sh * (1 - self.a * .0))[..., None] * 1.0
            self.rgb = np.where(na[..., None] > 1e-4, keep / np.maximum(na, 1e-4)[..., None], 0)
            self.a = na
        m = inside.astype(float)
        na = m + self.a * (1 - m)
        self.rgb = np.where(m[..., None] > 0, out, self.rgb)
        self.a = na

    def save(self, path):
        a = self.a.reshape(self.h // SS, SS, self.w // SS, SS).mean((1, 3))
        c = (self.rgb * self.a[..., None]).reshape(self.h // SS, SS, self.w // SS, SS, 3).mean((1, 3))
        c = np.clip(c / np.maximum(a, 1e-4)[..., None], 0, 1) ** (1 / 2.2)
        im = (np.concatenate([c, a[..., None]], 2) * 255).round().astype('u1')
        os.makedirs(os.path.dirname(path), exist_ok=True)
        Image.fromarray(im).save(path)


def font(px):
    return ImageFont.truetype(os.path.join(HERE, 'fonts', 'TitanOne-Regular.ttf'), int(px * K))


def text(c, x, y, s, px, anchor='mm', spacing=1.0):
    """Máscara de um texto; cada letra é levemente girada, como se colada à mão."""
    f = font(px)
    widths = [f.getlength(ch) + spacing * K for ch in s]
    total = sum(widths)
    cx = x * K - (total / 2 if anchor[0] == 'm' else 0)
    out = Image.new('L', (c.w, c.h))
    r = np.random.RandomState(len(s) * 7 + ord(s[0]))
    for ch, w in zip(s, widths):
        if ch != ' ':
            tile = Image.new('L', (int(px * K * 2),) * 2)
            m = tile.width / 2
            ImageDraw.Draw(tile).text((m, m), ch, 255, font=f, anchor='mm')
            tile = tile.rotate(r.uniform(-4, 4), Image.BICUBIC)
            box = (int(cx + w / 2 - m), int(y * K + r.uniform(-.02, .02) * px * K - m))
            big = Image.new('L', out.size)
            big.paste(tile, box)
            out = Image.fromarray(np.maximum(np.asarray(out), np.asarray(big)))
        cx += w
    return np.asarray(out) / 255.


def rrect(c, x0, y0, x1, y1, r):
    return c.mask(lambda d: d.rounded_rectangle([x0 * K, y0 * K, x1 * K, y1 * K], r * K, 255))


def poly(c, *pts):
    return c.mask(lambda d: d.polygon([(x * K, y * K) for x, y in pts], 255))


def circle(c, x, y, r):
    return c.mask(lambda d: d.ellipse([(x - r) * K, (y - r) * K, (x + r) * K, (y + r) * K], 255))


def stroke(c, pts, w):
    def f(d):
        p = [(x * K, y * K) for x, y in pts]
        d.line(p, 255, int(w * K), joint='curve')
        for x, y in p:
            d.ellipse([x - w * K / 2, y - w * K / 2, x + w * K / 2, y + w * K / 2], 255)
    return c.mask(f)


WHITE, NAVY, BLUE = rgb('#f7f3ea'), rgb('#4b3a86'), rgb('#5a3fa8')
PAPER, FRAME = rgb('#f8efdc'), rgb('#b9733a')
STAGE = {1: (rgb('#a98be0'), rgb('#5a3fa8')), 2: (rgb('#4fbfd0'), rgb('#1c7f98')),
         3: (rgb('#e8736a'), rgb('#a8323c')), 4: (rgb('#f7b13c'), rgb('#cf7d1a'))}
NAMES = {1: ['O Ladrão', 'de Sono'], 2: ['O Mistério', 'da Bota'], 3: ['O Nariz', 'que Sumiu'], 4: ['As Estátuas', 'que Andam']}


def slab(c, x, y, w, h, color, r=18):
    c.clay(rrect(c, x + 4, y + 4, x + w - 7, y + h - 8, r), color, bevel=9, shadow=3.5, strength=1.5, wobble=1.3)


def icon_menu(c, x, y):
    m = 0
    for i in range(3):
        yy = y + 24 + i * 14.5
        m = np.maximum(m, np.maximum(circle(c, x + 22, yy, 4.6), stroke(c, [(x + 34, yy), (x + 56, yy)], 8)))
    return m


def icon_repeat(c, x, y):
    a = np.radians(np.arange(-20, 275, 8))
    m = stroke(c, [(x + 39 + 17 * np.cos(t), y + 39 + 17 * np.sin(t)) for t in a], 8)
    return np.maximum(m, poly(c, (x + 36, y + 10), (x + 36, y + 34), (x + 53, y + 22)))


def icon_next(c, x, y):
    return np.maximum(poly(c, (x + 18, y + 21), (x + 18, y + 56), (x + 40, y + 38.5)), poly(c, (x + 38, y + 21), (x + 38, y + 56), (x + 61, y + 38.5)))


def icon_no(c, x, y):
    return np.maximum(stroke(c, [(x + 26, y + 26), (x + 52, y + 52)], 11), stroke(c, [(x + 52, y + 26), (x + 26, y + 52)], 11))


def icon_yes(c, x, y):
    return stroke(c, [(x + 22, y + 40), (x + 34, y + 52), (x + 56, y + 25)], 11)


def icon_info(c, x, y):
    return np.maximum(circle(c, x + 39, y + 23, 6.5), stroke(c, [(x + 39, y + 38), (x + 39, y + 54)], 11))


def icon_fx(c, x, y):
    m = np.maximum(rrect(c, x + 16, y + 30, x + 28, y + 47, 3), poly(c, (x + 24, y + 38), (x + 41, y + 20), (x + 41, y + 57)))
    for r in (12, 21):
        a = np.radians(np.arange(-42, 43, 7))
        m = np.maximum(m, stroke(c, [(x + 38 + r * np.cos(t), y + 38.5 + r * np.sin(t)) for t in a], 5.5))
    return m


def icon_clapper(c, x, y):
    """Claquete do stop motion."""
    m = rrect(c, x + 17, y + 36, x + 61, y + 60, 3)
    for i in range(3):
        u = x + 17 + i * 16
        m = np.maximum(m, poly(c, (u, y + 31 - i * 3.4), (u + 9, y + 29 - i * 3.4), (u + 14, y + 19 - i * 3.4), (u + 5, y + 21 - i * 3.4)))
    return m


def icon_back(c, x, y):
    return np.maximum(poly(c, (x + 16, y + 38), (x + 38, y + 19), (x + 38, y + 57)), stroke(c, [(x + 36, y + 38), (x + 57, y + 38)], 13))


def icon_quit(c, x, y):
    a = np.radians(np.arange(-50, 231, 7))
    ring = stroke(c, [(x + 38.5 + 18 * np.cos(t), y + 40 + 18 * np.sin(t)) for t in a], 8)
    return np.maximum(ring, stroke(c, [(x + 38.5, y + 18), (x + 38.5, y + 37)], 8))


def icon_hanger(c, x, y):
    a = np.radians(np.arange(-200, 61, 10))
    hook = [(x + 38.5 + 6.5 * np.cos(t), y + 22 + 6.5 * np.sin(t)) for t in a] + [(x + 38.5, y + 36)]
    return np.maximum(stroke(c, hook, 5), stroke(c, [(x + 38.5, y + 36), (x + 62, y + 53), (x + 15, y + 53), (x + 38.5, y + 36)], 6.5))


def icon_magnifier(c, x, y):
    ring = np.maximum(circle(c, x + 33, y + 33, 19) - circle(c, x + 33, y + 33, 11.5), 0)
    return np.maximum(ring, stroke(c, [(x + 47, y + 47), (x + 60, y + 60)], 11))


def icon_shirt(c, x, y):
    body = poly(c, (x + 27, y + 19), (x + 50, y + 19), (x + 66, y + 32), (x + 57, y + 43), (x + 52, y + 39), (x + 52, y + 60), (x + 25, y + 60), (x + 25, y + 39), (x + 20, y + 43), (x + 11, y + 32))
    return body * (1 - circle(c, x + 38.5, y + 17, 7.5))


def icon_book(c, x, y):
    cover = rrect(c, x + 16, y + 14, x + 61, y + 63, 5)
    rings = sum(circle(c, x + 22, y + 22 + 11 * i, 2.6) for i in range(4))
    small = Image.fromarray((icon_magnifier(c, x, y) * 255).astype('u1')).crop([int(v * K) for v in (x + 10, y + 10, x + 68, y + 68)]).resize((30 * K, 30 * K), Image.LANCZOS)
    glass = Image.new('L', (c.w, c.h))
    glass.paste(small, (int((x + 28) * K), int((y + 23) * K)))
    return np.clip(cover - rings - np.asarray(glass) / 255., 0, 1)


def icon_camera(c, x, y):
    m = np.maximum(rrect(c, x + 14, y + 27, x + 64, y + 58, 7), poly(c, (x + 28, y + 30), (x + 33, y + 19), (x + 47, y + 19), (x + 52, y + 30)))
    return m * (1 - circle(c, x + 40, y + 42, 10.5)) + circle(c, x + 40, y + 42, 5.5)


def icon_play(c, x, y):
    return poly(c, (x + 25, y + 18), (x + 25, y + 58), (x + 59, y + 38))


def icon_pause(c, x, y):
    return np.maximum(rrect(c, x + 21, y + 18, x + 34, y + 58, 5), rrect(c, x + 43, y + 18, x + 56, y + 58, 5))


def button(name, icon, color):
    c = Canvas(80, 80, len(name))
    slab(c, 0, 0, 80, 80, color)
    c.clay(icon(c, 0, 0), WHITE, bevel=4, shadow=2, strength=.6, wobble=.5)
    c.save(f'{GUI}/buttons/{name}.png')


def buttons():
    button('ButtonMenu', icon_menu, NAVY)
    button('ButtonNext', icon_next, rgb('#46a85a'))
    button('ButtonRepeat', icon_repeat, NAVY)
    button('ButtonYes', icon_yes, rgb('#46a85a'))
    button('ButtonNo', icon_no, rgb('#d0504c'))
    button('ButtonInfo', icon_info, rgb('#3aa3dc'))
    button('ButtonCollection', icon_shirt, rgb('#ef6f5a'))
    button('ButtonBack', icon_back, NAVY)
    button('ButtonQuit', icon_quit, NAVY)
    button('ButtonCasebook', icon_book, rgb('#2f9d92'))
    button('ButtonPause', icon_pause, NAVY)
    button('ButtonResume', icon_play, rgb('#46a85a'))
    for name, icon in (('ButtonFx', icon_fx), ('ButtonStopMotion', icon_clapper)):
        c = Canvas(160, 80, 3)
        slab(c, 0, 0, 80, 80, rgb('#3aa3dc'))
        slab(c, 80, 0, 80, 80, rgb('#8d99a3'))
        c.clay(np.maximum(icon(c, 0, 0), icon(c, 80, 0)), WHITE, bevel=4, shadow=2, strength=.6, wobble=.5)
        c.clay(stroke(c, [(80 + 20, 20), (80 + 57, 57)], 9), rgb('#e0483f'), bevel=4, shadow=2, strength=.6, wobble=.5)
        c.save(f'{GUI}/buttons/{name}.png')
    c = Canvas(240, 80, 9)
    slab(c, 0, 0, 240, 80, rgb('#ffb52e'), 26)
    c.clay(text(c, 118, 38, 'Jogar', 42), WHITE, bevel=6, shadow=2.5, strength=.8, wobble=.5)
    c.save(f'{GUI}/buttons/ButtonPlay.png')
    for i, (light, _) in STAGE.items():
        c = Canvas(192, 96, i * 5)
        slab(c, 0, 0, 96, 96, light, 24)
        slab(c, 96, 0, 96, 96, light * .28 + rgb('#8d8782') * .62, 24)
        c.save(f'{GUI}/buttons/ButtonStage{i}Level.png')


def labels():
    def atlas(name, items, cw, ch, cols, px, color, bevel):
        rows = -(-len(items) // cols)
        c = Canvas(cw * cols, ch * rows, len(items))
        m = 0
        for i, s in enumerate(items):
            m = np.maximum(m, text(c, cw * (i % cols + .5), ch * (i // cols + .5), s, px, spacing=0))
        c.clay(m, color, bevel=bevel, shadow=1.8, strength=.55, wobble=.35)
        c.save(f'{GUI}/labels/{name}.png')
    atlas('LabelNumbers', [str(i) for i in range(1, 25)], 72, 72, 6, 44, WHITE, 5)
    atlas('LabelNumbersSmall', list('0123456789'), 37, 47, 5, 47, WHITE, 5)
    atlas('LabelNumberSteps', list('0123456789'), 24, 32, 5, 29, BLUE, 4)
    atlas('LabelSlash', ['/'], 32, 48, 1, 46, WHITE, 5)
    for i, n in NAMES.items():
        c = Canvas(300, 80, i)
        c.clay(text(c, 150, 44, ' '.join(n), 34), STAGE[i][1], bevel=5, shadow=2, strength=.7, wobble=.4)
        c.save(f'{GUI}/labels/LabelStage{i}.png')


def plate(path, line, w, h, px, color):
    c = Canvas(w, h, len(line))
    c.clay(rrect(c, 4, 4, w - 8, h - 9, h * .36), color, bevel=9, shadow=4, strength=1.3, wobble=1.2)
    c.clay(text(c, w / 2 - 2, h / 2 - 2, line, px), WHITE, bevel=5, shadow=2.4, strength=.6, wobble=.4)
    c.save(f'{GUI}/labels/{path}.png')


def notices():
    plate('Soon', 'Mais fases em breve!', 480, 86, 34, rgb('#ef6f5a'))
    plate('ToBeContinued', 'O mistério continua em breve!', 530, 62, 26, rgb('#ef6f5a'))


def medal(c, x, y, s, color):
    rib = rgb('#d8433f') if color is not None else None
    dark = color * .72
    for sx in (-1, 1):
        c.clay(poly(c, *[(x + sx * a * s, y + b * s) for a, b in ((2, 20), (22, 14), (30, 62), (19, 54), (9, 64))]), rib, bevel=4 * s, shadow=1.6 * s, strength=.7, wobble=.4 * s)
    a = np.linspace(0, 2 * np.pi, 160)
    edge = [(x + (30 + 2.2 * np.cos(t * 12)) * s * np.cos(t), y + (30 + 2.2 * np.cos(t * 12)) * s * np.sin(t)) for t in a]
    c.clay(poly(c, *edge), color, bevel=6 * s, shadow=2 * s, strength=.8, wobble=.3 * s, gloss=.8)
    c.clay(circle(c, x, y, 19 * s), dark, bevel=3 * s, shadow=0, strength=.6, wobble=.3 * s, gloss=.6)
    st = [(x + r * s * np.sin(k * np.pi / 5), y - r * s * np.cos(k * np.pi / 5)) for k, r in enumerate([14, 6.4] * 5)]
    c.clay(poly(c, *st), color * .5 + np.ones(3) * .5, bevel=3 * s, shadow=1 * s, strength=.4, wobble=.2 * s, gloss=.8)


BRONZE, SILVER, GOLD = rgb('#c4743a'), rgb('#c3c9d2'), rgb('#ffc928')


def others():
    c = Canvas(96, 40, 1)
    for i, m in enumerate((BRONZE, SILVER, GOLD)):
        medal(c, 24 * (i + 1) + 11.5, 13, .37, m)
    c.save(f'{GUI}/others/Medals.png')
    c = Canvas(288, 128, 2)
    for i, m in enumerate((BRONZE, SILVER, GOLD)):
        medal(c, 96 * i + 47, 44, 1.18, m)
    c.save(f'{GUI}/others/MedalsLevelComplete.png')

    c = Canvas(128, 32, 4)
    m = 0
    for i, rot in enumerate((0, 90, 180, 270)):
        c.clay(rrect(c, 32 * i + 2, 2, 32 * i + 29, 28, 8), NAVY, bevel=4, shadow=1.3, strength=.6, wobble=.5)
        t = np.radians(rot)
        pts = [(32 * i + 15.5 + px * np.cos(t) - py * np.sin(t), 15 + px * np.sin(t) + py * np.cos(t)) for px, py in ((0, -8), (8, 6), (-8, 6))]
        m = np.maximum(m, poly(c, *pts))
    c.clay(m, WHITE, bevel=2.5, shadow=1, strength=.4, wobble=.3)
    c.save(f'{GUI}/others/DirectionIcon.png')

    def dialog(w, h):
        c = Canvas(w, h, w + h)
        c.clay(rrect(c, 5, 5, w - 9, h - 11, 34), FRAME, bevel=12, shadow=5, strength=1.6, wobble=1.8)
        c.clay(rrect(c, 20, 19, w - 24, h - 26, 24), PAPER, bevel=7, shadow=2, strength=1.5, wobble=1.4)
        return c
    c = dialog(600, 360)
    c.clay(text(c, 300, 60, 'Fase completa!', 46), BLUE, bevel=6, shadow=2.5, strength=.8, wobble=.5)
    c.clay(text(c, 78, 108, 'Passos:', 25, 'lm'), BLUE, bevel=4, shadow=2, strength=.6, wobble=.4)
    c.save(f'{GUI}/others/LevelCompleteDialog.png')
    c = dialog(600, 180)
    c.clay(np.maximum(text(c, 298, 48, 'Quer mesmo', 32), text(c, 298, 84, 'sair do jogo?', 32)), BLUE, bevel=5, shadow=2, strength=.7, wobble=.4)
    c.save(f'{GUI}/others/ExitDialog.png')
    c = dialog(600, 270)
    c.clay(text(c, 298, 66, 'Acabaram os passos!', 40), rgb('#d0504c'), bevel=6, shadow=2.5, strength=.8, wobble=.5)
    c.clay(text(c, 298, 116, 'Vamos tentar de novo?', 27), BLUE, bevel=4, shadow=2, strength=.6, wobble=.4)
    c.save(f'{GUI}/others/OutOfMovesDialog.png')
    c = Canvas(112, 50, 12)
    c.clay(rrect(c, 3, 3, 106, 44, 15), NAVY, bevel=7, shadow=2.5, strength=1.1, wobble=.9)
    c.save(f'{GUI}/others/StepCounter.png')
    c = Canvas(800, 80, 6)
    c.clay(rrect(c, 5, 4, 793, 74, 26), FRAME, bevel=9, shadow=3, strength=1.4, wobble=1.6)
    c.clay(rrect(c, 14, 12, 783, 65, 18), PAPER, bevel=6, shadow=1.5, strength=1.3, wobble=1.2)
    c.save(f'{GUI}/others/PauseBar.png')

    c = Canvas(800, 480, 8)
    c.clay(rrect(c, 40, 28, 758, 448, 40), FRAME, bevel=13, shadow=6, strength=1.8, wobble=2)
    c.clay(rrect(c, 58, 45, 740, 428, 28), PAPER, bevel=8, shadow=2, strength=1.6, wobble=1.6)
    y = 98
    head = body = 0
    for title, who in (('Criação do jogo, arte e programação', 'Arthur Guedes Caminha'), ('Criação das fases', 'Luciano Caminha Junior'), ('Programação', 'Matheus Bassi Blank')):
        head = np.maximum(head, text(c, 398, y, title, 25))
        body = np.maximum(body, text(c, 398, y + 42, who, 34))
        y += 120
    c.clay(head, rgb('#e08a1e'), bevel=4, shadow=1.8, strength=.6, wobble=.35)
    c.clay(body, BLUE, bevel=5, shadow=2, strength=.7, wobble=.4)
    c.save(f'{GUI}/others/Credits.png')


def cards():
    """Cartões dos mundos. O pronto mostra um lugar da história, fotografado; os outros, um mistério ainda na argila crua."""
    ready = (1, 2, 3, 4)
    for i, (light, dark) in STAGE.items():
        # O mundo pronto também tem a versão trancada, com o preço em medalhas desenhado pela tela
        for locked in ((False, True) if i in ready and i > 1 else (i not in ready,)):
            c = Canvas(160, 400, i * 3)
            c.clay(rrect(c, 3, 3, 153, 391, 26), rgb('#8b8580') if locked else dark, bevel=9, shadow=4, strength=1.5, wobble=1.4)
            if locked:
                c.clay(rrect(c, 13, 13, 143, 380, 18), rgb('#6f6a72'), bevel=6, shadow=0, strength=1.6, wobble=1.2)
                c.clay(text(c, 78, 185, '?', 130), light * .55 + rgb('#8b8580') * .45, bevel=11, shadow=4, strength=1.2, wobble=.9)
                if i in ready:
                    medal(c, 48, 304, .62, GOLD)
                else:
                    c.clay(text(c, 78, 300, 'Em breve', 22), WHITE, bevel=4, shadow=2.4, strength=.5, wobble=.3)
            else:
                photo = Image.open(f'{CARDS}/card{i}.png').convert('RGB').resize((c.w, c.h), Image.LANCZOS)
                win = rrect(c, 13, 13, 143, 380, 18)
                m = win > .5
                c.rgb[m] = lin(np.asarray(photo) / 255.)[m]
                if i in (2, 3, 4):
                    # O céu claro ou a cortina enfeitada escurecem no alto, para o título aparecer
                    fade = np.clip(1 - np.linspace(0, c.h / K, c.h) / 130, 0, 1)[:, None, None] ** .8
                    c.rgb = np.where(m[..., None], c.rgb * (1 - .80 * fade) + lin(rgb({2: '#155a86', 3: '#4a0f1c', 4: '#1f1b52'}[i])) * .80 * fade, c.rgb)
                # sombra da moldura sobre a foto
                edge = gaussian_filter(1 - np.roll(win, (int(3 * K), int(2 * K)), (0, 1)), 2.2 * K)
                c.rgb[m] *= (1 - .75 * np.clip(edge, 0, 1))[m][:, None]
            t = 0
            for k, line in enumerate(NAMES[i]):
                t = np.maximum(t, text(c, 78, (48 if len(NAMES[i]) == 1 else 38) + k * 28, line, 20.5 if i == 4 else 25 if len(line) < 9 else 23 if len(line) > 9 or i != 3 else 21, spacing=.4))
            c.clay(t, WHITE, bevel=4.5, shadow=2.6, strength=.6, wobble=.35)
            if not locked or i not in ready:
                c.save(f'{GUI}/buttons/ButtonStage{i}.png')
            if locked:
                c.save(f'{GUI}/others/DisabledStage{i}.png')


def icons():
    """Ícones do app a partir da foto da Júlia (fundo transparente)."""
    res = os.path.join(GUI, '..', '..')
    julia = Image.open(f'{CARDS}/icon.png').convert('RGBA')
    julia = julia.crop(julia.getbbox())

    def put(bg, frac, dy=0.0):
        k = bg.height * frac / julia.height
        im = julia.resize((round(julia.width * k), round(julia.height * k)), Image.LANCZOS)
        bg.alpha_composite(im, ((bg.width - im.width) // 2, round((bg.height - im.height) / 2 + dy * bg.height)))
        return bg

    def slab(n, square):
        c = Canvas(n / S, n / S, 4)
        w = n / S
        m = np.ones((c.h, c.w)) if square else rrect(c, w * .02, w * .02, w * .97, w * .96, w * .23)
        c.clay(m, rgb('#6a4bb5'), bevel=.01 if square else w * .06, shadow=0 if square else w * .015, strength=1.6, wobble=0 if square else 1)
        path = f'{CARDS}/_slab.png'
        c.save(path)
        return Image.open(path).convert('RGBA')
    put(Image.new('RGBA', (432, 432)), .56).save(f'{res}/icons/AdaptiveIconForeground.png')
    slab(432, True).convert('RGB').save(f'{res}/icons/AdaptiveIconBackground.png')
    main = put(slab(384, False), .78)
    main.resize((192, 192), Image.LANCZOS).save(f'{res}/icons/MainIcon.png')
    main.resize((64, 64), Image.LANCZOS).save(f'{res}/icon.png')
    os.remove(f'{CARDS}/_slab.png')


# Peças do armário e quantas medalhas de ouro cada uma pede (as mesmas de scripts/clay/Wardrobe.gd)
WEAR = {'outfit_detective': 0, 'outfit_pajama': 2, 'outfit_coral': 4, 'outfit_stripes': 6, 'hat': 0, 'hand_magnifier': 0, 'hand_lantern': 0, 'hat_straw': 0, 'hat_top': 0, 'hat_guard': 0}


def level_badge(icon, color, path):
    """Bolinha pendurada no botão de uma fase que esconde algo."""
    c = Canvas(44, 44, 8)
    c.clay(circle(c, 21, 21, 18), color, bevel=6, shadow=2.5, strength=.7, wobble=.5)
    small = Image.fromarray((icon(Canvas(80, 80), 0, 0) * 255).astype('u1')).resize((30 * K, 30 * K), Image.LANCZOS)
    mark = Image.new('L', (c.w, c.h))
    mark.paste(small, (int(6.5 * K), int(6 * K)))
    c.clay(np.asarray(mark) / 255., WHITE, bevel=2, shadow=1, strength=.3, wobble=.1)
    c.save(f'{GUI}/{path}.png')


def card(name, path, state, gold=0, seed=1):
    """Cartão quadrado com uma foto recortada: "Locked" em argila crua, "Off" pintado e "On" em uso."""
    photo = Image.open(f'{CARDS}/{name}.png').convert('RGBA')
    photo = photo.crop(photo.getbbox())
    c = Canvas(100, 100, seed)
    if state == 'On':
        c.clay(rrect(c, 2, 2, 95, 94, 22), rgb('#46a85a'), bevel=7, shadow=3, strength=1.2, wobble=1.0)
        c.clay(rrect(c, 9, 9, 88, 87, 16), rgb('#d9f3d2'), bevel=5, shadow=1, strength=1.0, wobble=.8)
    else:
        c.clay(rrect(c, 4, 4, 93, 92, 20), rgb('#b5b0aa') if state == 'Locked' else rgb('#dccbf5'), bevel=8, shadow=3, strength=1.2, wobble=1.0)
    low = state == 'Locked' and gold
    k = min(66 * K / photo.width, (48 if low else (78 if name.startswith('outfit') else 62)) * K / photo.height)
    im = photo.resize((round(photo.width * k), round(photo.height * k)), Image.LANCZOS)
    layer = Image.new('RGBA', (c.w, c.h))
    layer.paste(im, (int(48.5 * K - im.width / 2), int((36 if low else 48) * K - im.height / 2)))
    pic = np.asarray(layer) / 255.
    a = pic[..., 3:]
    sh = gaussian_filter(np.roll(pic[..., 3], (int(3 * K), int(2 * K)), (0, 1)), 2 * K)[..., None] * .45 * c.a[..., None]
    color = lin(pic[..., :3])
    if state == 'Locked':
        # Ainda em argila crua
        color = color.mean(2, keepdims=True) * .35 * np.array([1., .95, .9]) + np.array([.10, .09, .085])
    c.rgb = c.rgb * (1 - sh) * (1 - a) + color * a
    c.a = np.maximum(c.a, pic[..., 3])
    if low:
        medal(c, 33, 70, .30, GOLD)
        c.clay(text(c, 62, 73, str(gold), 25), WHITE, bevel=4, shadow=2, strength=.5, wobble=.3)
    c.save(f'{GUI}/{path}{state}.png')


def collection():
    for name, gold in WEAR.items():
        for state in ('Locked', 'Off', 'On'):
            card(name, f'collection/{name}', state, gold, gold or len(name))

    c = Canvas(470, 356, 5)
    c.clay(rrect(c, 5, 5, 461, 345, 34), FRAME, bevel=12, shadow=5, strength=1.6, wobble=1.8)
    c.clay(rrect(c, 20, 19, 446, 330, 24), PAPER, bevel=7, shadow=2, strength=1.5, wobble=1.4)
    c.clay(text(c, 178, 58, 'Armário da Júlia', 31), BLUE, bevel=5, shadow=2.2, strength=.7, wobble=.4)
    medal(c, 362, 50, .52, GOLD)
    c.save(f'{GUI}/collection/Panel.png')

    level_badge(icon_hanger, rgb('#ef6f5a'), 'collection/Hanger')

    c = Canvas(160, 50, 3)
    c.clay(text(c, 78, 24, 'Peça nova!', 22), rgb('#e08a1e'), bevel=4, shadow=2, strength=.6, wobble=.35)
    c.save(f'{GUI}/collection/NewItem.png')
    c = Canvas(32, 32, 2)
    c.clay(circle(c, 15, 15, 12), rgb('#e0483f'), bevel=5, shadow=2, strength=.6, wobble=.4)
    c.clay(np.maximum(stroke(c, [(15, 9), (15, 16)], 4.5), circle(c, 15, 21.5, 2.4)), WHITE, bevel=2, shadow=0, strength=.3, wobble=.1)
    c.save(f'{GUI}/collection/Badge.png')


PHOTO_W, PHOTO_H = 420, 280


def print_photo(c, image, x, y, w, h):
    win = rrect(c, x, y, x + w, y + h, 3) > .5
    layer = Image.new('RGB', (c.w, c.h))
    layer.paste(image.resize((int(w * K), int(h * K)), Image.LANCZOS), (int(x * K), int(y * K)))
    c.rgb[win] = lin(np.asarray(layer) / 255.)[win]


def lens():
    """A lupa que passeia sobre as fotos (scripts/ClueViewer.gd): furada no vidro, com o meio dele no meio da imagem."""
    photo = Image.open(f'{CARDS}/lens.png').convert('RGBA')
    im = Image.new('RGBA', (960, 960))
    im.paste(photo, (480 - 398, 480 - 398))
    y, x = np.mgrid[:960, :960] - 479.5
    pic = np.array(im)
    pic[..., 3] = pic[..., 3] * np.clip(np.hypot(x, y) - 185, 0, 1)
    Image.fromarray(pic).resize((672, 672), Image.LANCZOS).save(f'{GUI}/casebook/Lens.png')


def casebook():
    """Caderno da Júlia: as fotos das pistas, as cenas da história e os ícones. Só entra o que já foi fotografado."""
    ready = lambda name: os.path.exists(f'{CARDS}/{name}.png')
    for name in filter(ready, ('clue_1', 'clue_2', 'clue_3', 'clue_4', 'clue_5', 'clue_6', 'clue_7', 'clue_8', 'clue_9', 'clue_10', 'clue_11', 'clue_12')):
        photo = Image.open(f'{CARDS}/{name}.png').convert('RGB')
        os.makedirs(f'{GUI}/casebook', exist_ok=True)
        photo.resize((PHOTO_W * S, PHOTO_H * S), Image.LANCZOS).save(f'{GUI}/casebook/{name}.png')
        c = Canvas(194, 150, 7)
        c.clay(rrect(c, 4, 4, 187, 142, 8), WHITE, bevel=4, shadow=3, strength=.8, wobble=.8)
        print_photo(c, photo, 13, 13, 165, 110)
        c.save(f'{GUI}/casebook/{name}Small.png')
    c = Canvas(194, 150, 40)
    c.clay(rrect(c, 4, 4, 187, 142, 8), rgb('#c9beb0'), bevel=4, shadow=3, strength=1.2, wobble=.8)
    c.clay(text(c, 95, 72, '?', 80), rgb('#a3988c'), bevel=7, shadow=1.5, strength=.8, wobble=.6)
    c.save(f'{GUI}/casebook/ClueLocked.png')
    for name in ('SceneLocked', *filter(ready, ('opening', 'scene_2', 'scene_3', 'scene_4', 'ending', 'boot_opening', 'boot_rocks', 'boot_lady', 'boot_dog', 'boot_ending', 'circus_opening', 'circus_backstage', 'circus_yard', 'circus_lake', 'circus_ending', 'museum_opening', 'museum_egypt', 'museum_dinos', 'museum_space', 'museum_ending'))):
        # Quadrinho de filme, com os furos em cima e embaixo
        locked = name == 'SceneLocked'
        c = Canvas(114, 86, 11)
        holes = sum(rrect(c, 11 + 16 * i, y, 19 + 16 * i, y + 5.5, 1.5) for i in range(6) for y in (8, 68))
        c.clay(np.clip(rrect(c, 3, 3, 108, 79, 8) - holes, 0, 1), rgb('#a3988c') if locked else rgb('#3a2f5c'), bevel=3, shadow=2.5, strength=.8, wobble=.5)
        if locked:
            c.clay(icon_clapper(c, 17, 1), rgb('#857b70'), bevel=3, shadow=1, strength=.6, wobble=.4)
        else:
            print_photo(c, Image.open(f'{CARDS}/{name}.png').convert('RGB'), 10, 17, 91, 48)
            c.clay(circle(c, 55, 41, 15), rgb('#46a85a'), bevel=5, shadow=2.5, strength=.6, wobble=.4)
            c.clay(poly(c, (50, 33), (50, 49), (64, 41)), WHITE, bevel=2, shadow=1, strength=.3, wobble=.2)
        c.save(f'{GUI}/casebook/{name}{"" if locked else "Small"}.png')
    c = Canvas(PHOTO_W + 44, PHOTO_H + 72, 41)
    c.clay(rrect(c, 5, 5, PHOTO_W + 35, PHOTO_H + 60, 12), WHITE, bevel=8, shadow=5, strength=1.0, wobble=1.0)
    c.save(f'{GUI}/casebook/PhotoPaper.png')

    for i in (1, 2, 3, 4):
        # O papel é o mesmo em todas as páginas, para só a tinta mudar ao virar
        c = Canvas(664, 420, 42)
        c.clay(rrect(c, 5, 5, 655, 409, 34), rgb('#2f9d92'), bevel=12, shadow=5, strength=1.6, wobble=1.8)
        c.clay(rrect(c, 20, 19, 640, 394, 24), PAPER, bevel=7, shadow=2, strength=1.5, wobble=1.4)
        c.clay(text(c, 330, 50, f'Caso {i}: ' + ' '.join(NAMES[i]), 25 if i == 4 else 29), BLUE, bevel=5, shadow=2.2, strength=.7, wobble=.4)
        c.clay(text(c, 330, 262, 'A história', 26), rgb('#c9632f'), bevel=4, shadow=2, strength=.6, wobble=.4)
        c.save(f'{GUI}/casebook/Panel{i}.png')
    for name, flip in (('PageNext', 1), ('PagePrevious', -1)):
        c = Canvas(56, 56, 13)
        c.clay(circle(c, 27, 27, 23), rgb('#ef6f5a'), bevel=7, shadow=3, strength=.8, wobble=.6)
        c.clay(poly(c, *[(27 + flip * x, 27 + y) for x, y in ((-7, -12), (-7, 12), (13, 0))]), WHITE, bevel=3, shadow=1.5, strength=.4, wobble=.3)
        c.save(f'{GUI}/casebook/{name}.png')

    c = Canvas(160, 50, 3)
    c.clay(text(c, 78, 24, 'Pista nova!', 22), rgb('#1f8f84'), bevel=4, shadow=2, strength=.6, wobble=.35)
    c.save(f'{GUI}/casebook/NewClue.png')
    level_badge(icon_magnifier, rgb('#2f9d92'), 'casebook/ClueBadge')
    for name in ('clue', 'clue_sleep', 'clue_scrap', 'clue_bite', 'clue_paw', 'clue_fur', 'clue_carrot', 'clue_slipper', 'clue_scarf', 'clue_trail', 'clue_brush', 'clue_socket'):
        for state in ('Locked', 'Off'):
            card(name, f'casebook/{name}', state, seed=5)
    c = Canvas(196, 52, 12)
    c.clay(rrect(c, 4, 4, 187, 42, 16), rgb('#46a85a'), bevel=7, shadow=3, strength=1.1, wobble=1.0)
    c.clay(text(c, 97, 25, 'Caso resolvido!', 18), WHITE, bevel=4, shadow=2, strength=.6, wobble=.35)
    c.save(f'{GUI}/casebook/Solved.png')


def guess():
    """Tela de palpite: o painel e um cartão para cada suspeito."""
    os.makedirs(f'{GUI}/guess', exist_ok=True)
    for i, question in ((1, 'Quem é o ladrão de sono?'), (2, 'Quem pegou a bota?'), (3, 'Quem levou o nariz?'), (4, 'Quem move as estátuas?')):
        c = Canvas(700, 424, 43)
        c.clay(rrect(c, 5, 5, 691, 413, 34), FRAME, bevel=12, shadow=5, strength=1.6, wobble=1.8)
        c.clay(rrect(c, 20, 19, 676, 398, 24), PAPER, bevel=7, shadow=2, strength=1.5, wobble=1.4)
        c.clay(text(c, 348, 54, question, 35), BLUE, bevel=5, shadow=2.2, strength=.7, wobble=.4)
        c.clay(text(c, 348, 172, 'Dê o seu palpite!', 24), rgb('#c9632f'), bevel=4, shadow=2, strength=.6, wobble=.4)
        c.save(f'{GUI}/guess/Panel{i}.png')
    for name, label, color in (('cat', 'Gato', '#f2b36a'), ('bandit', 'Bandido', '#9fb4ea'), ('owl', 'Coruja', '#c3a6e6'), ('seagull', 'Gaivota', '#7cc3e0'), ('dog', 'Cachorro', '#a9cf74'), ('crab', 'Caranguejo', '#f3c56b'), ('mage', 'Mágica', '#f2b36a'), ('rabbit', 'Coelho', '#7cc3e0'), ('acrobat', 'Trapezista', '#c3a6e6'), ('guard', 'Vigia', '#7cc3e0'), ('restorer', 'Restauradora', '#f2b36a'), ('robot', 'Robô', '#a9cf74')):
        photo = Image.open(f'{CARDS}/suspect_{name}.png').convert('RGBA')
        photo = photo.crop(photo.getbbox())
        c = Canvas(180, 194, len(name))
        c.clay(rrect(c, 4, 4, 173, 186, 24), rgb(color), bevel=9, shadow=4, strength=1.3, wobble=1.1)
        k = min(150 * K / photo.width, 134 * K / photo.height)
        im = photo.resize((round(photo.width * k), round(photo.height * k)), Image.LANCZOS)
        layer = Image.new('RGBA', (c.w, c.h))
        layer.paste(im, (int(88 * K - im.width / 2), int(146 * K - im.height)))
        pic = np.asarray(layer) / 255.
        a = pic[..., 3:]
        sh = gaussian_filter(np.roll(pic[..., 3], (int(3 * K), int(2 * K)), (0, 1)), 2 * K)[..., None] * .45 * c.a[..., None]
        c.rgb = c.rgb * (1 - sh) * (1 - a) + lin(pic[..., :3]) * a
        c.a = np.maximum(c.a, pic[..., 3])
        c.clay(text(c, 88, 166, label, 25 if len(label) < 9 else 22 if len(label) < 12 else 17.5), WHITE, bevel=5, shadow=2.4, strength=.6, wobble=.4)
        c.save(f'{GUI}/guess/{name}.png')


def wall():
    c = Canvas(256, 256, 2)
    tex = np.asarray(Image.fromarray(RELIEF.astype('f4')))
    z = tex * 2.6
    gx, gy = (np.roll(z, -1, 1) - np.roll(z, 1, 1)) / 2, (np.roll(z, -1, 0) - np.roll(z, 1, 0)) / 2
    n = np.stack([-gx, -gy, np.ones_like(gx)], 2)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    c.rgb = lin(rgb('#7a5cc4')) * (.45 + .62 * np.clip(n @ np.array([-.46, -.6, .66]), 0, 1) / .66)[..., None]
    c.a[:] = 1
    c.save(f'{GUI}/../backgrounds/BackgroundStageSelection.png')


if __name__ == '__main__':
    todo = {'buttons': buttons, 'labels': labels, 'others': others, 'cards': cards, 'icons': icons, 'collection': collection, 'casebook': casebook, 'lens': lens, 'guess': guess, 'notices': notices, 'wall': wall}
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor() as ex:
        for f in [ex.submit(todo[k]) for k in (sys.argv[1:] or todo)]:
            f.result()
