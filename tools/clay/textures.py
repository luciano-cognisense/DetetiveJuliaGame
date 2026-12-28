"""Gera a textura (repetível) de relevo da massinha: ondulações, granulado e digitais.

RG = inclinação da superfície, B = altura.
"""
import os

import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'textures', 'clay')


def noise(n, lo, hi, seed):
    """Ruído periódico com frequências entre lo e hi ciclos por textura."""
    r = np.random.RandomState(seed)
    f = np.fft.fftfreq(n) * n
    q = np.hypot(*np.meshgrid(f, f))
    s = np.fft.fft2(r.randn(n, n)) * ((q >= lo) & (q <= hi)) / np.maximum(q, 1)
    a = np.fft.ifft2(s).real
    return a / a.std()


def height(n=512, seed=1):
    r = np.random.RandomState(seed)
    y, x = np.mgrid[0:n, 0:n] / n
    h = .55 * noise(n, 2, 7, seed) + .16 * noise(n, 8, 24, seed + 1) + .05 * noise(n, 50, 130, seed + 2)
    warp = noise(n, 1, 5, seed + 3)
    for _ in range(11):
        cx, cy, a = r.rand(), r.rand(), r.rand() * np.pi
        dx, dy = (x - cx + .5) % 1 - .5, (y - cy + .5) % 1 - .5
        u, v = dx * np.cos(a) + dy * np.sin(a), -dx * np.sin(a) + dy * np.cos(a)
        d = np.hypot(u / .085, v / .125)
        m = np.clip(1.25 - d, 0, 1) ** .8
        rid = np.sin((np.hypot(u * 1.25, v + .035) * 78 + warp * .10) * 2 * np.pi)
        h += m * (.15 * rid - .30)
    return h


def main():
    os.makedirs(OUT, exist_ok=True)
    h = height()
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 1.6
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 1.6
    b = (h - h.min()) / (h.max() - h.min())
    img = np.stack([.5 + .5 * np.clip(gx, -1, 1), .5 + .5 * np.clip(gy, -1, 1), b, np.ones_like(b)], 2)
    Image.fromarray((img * 255).round().astype('u1')).save(os.path.join(OUT, 'ClayDetail.png'))


if __name__ == '__main__':
    main()
