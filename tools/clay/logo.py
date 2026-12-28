"""Letreiro do jogo: "DETETIVE" em cima de "JÚLIA", com o chapéu dela no J e a lupa.

    python3 tools/clay/logo.py letters      # modela as letras em tools/clay/cards/logo (não vão para o jogo)
    cd game && godot --path . -s ../tools/clay/shoot_logo.gd
    python3 tools/clay/logo.py finish       # recorta, põe a sombra e salva GameLogo.png
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates

from sdf import hexc, mesh, smax, write_glb

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = os.path.join(HERE, 'cards', 'logo')
OUT = os.path.join(HERE, '..', '..', 'game', 'textures', 'gui', 'others', 'GameLogo.png')
FONT = os.path.join(HERE, 'fonts', 'TitanOne-Regular.ttf')
HEIGHT = 760
GOLD = hexc('#ffc52e')


def letter(ch, color, depth, tris):
    """Letra em relevo, com a maiúscula medindo 1 de altura e a origem no centro."""
    fat = .03
    font = ImageFont.truetype(FONT, 300)
    box = font.getbbox('H')
    cap = box[3] - box[1]
    im = Image.new('L', (700, 800))
    d = ImageDraw.Draw(im)
    b = d.textbbox((0, 0), ch, font=font)
    d.text((350 - (b[0] + b[2]) / 2, 400 - (b[1] + b[3]) / 2), ch, 255, font=font)
    m = np.asarray(im) > 127
    field = gaussian_filter((distance_transform_edt(~m) - distance_transform_edt(m)) / cap - fat, 2.0).astype('f4')
    hw, hh = (b[2] - b[0]) / cap / 2 + fat, (b[3] - b[1]) / cap / 2 + fat

    def flat(x, y):
        return map_coordinates(field, [400 - y * cap, 350 + x * cap], order=1, mode='nearest').reshape(x.shape)

    def body(p):
        return smax(flat(p[0], p[1]), np.abs(p[2]) - depth, .11)
    parts = [(body, color, 0)]
    return {'Mesh': mesh(parts, (-hw - .12, -hh - .12, -depth - .1), (hw + .12, hh + .16, depth + .1), .026,
                         (.007, 6, ord(ch)), tris=tris, ground=False, ao_dist=.15)}


def letters():
    os.makedirs(WORK, exist_ok=True)
    for ch, name in zip('JÚLIA', 'JULIA'):
        write_glb(f'{WORK}/{name}.glb', letter(ch, GOLD, .22, 4500))
    for ch in 'DETIV':
        write_glb(f'{WORK}/{ch}_small.glb', letter(ch, hexc('#f7f3ea'), .14, 1800))


def finish():
    im = Image.open(f'{WORK}/photo.png')
    im = im.crop(im.getbbox())
    pad = 40
    out = Image.new('RGBA', (im.width + 2 * pad, im.height + 2 * pad))
    shadow = Image.new('RGBA', im.size, (8, 10, 40, 0))
    shadow.putalpha(im.split()[3].point(lambda v: int(v * .55)))
    out.alpha_composite(shadow, (pad + 10, pad + 16))
    out = out.filter(ImageFilter.GaussianBlur(9))
    out.alpha_composite(im, (pad, pad))
    out = out.resize((round(out.width * HEIGHT / out.height), HEIGHT), Image.LANCZOS)
    out.save(OUT)
    print('GameLogo.png', out.size)


if __name__ == '__main__':
    {'letters': letters, 'finish': finish}[sys.argv[1]]()
