"""Mini biblioteca de SDF (signed distance fields) usada para modelar as peças de massinha.

Cada modelo é uma lista de peças (distância, cor, k). Peças com k > 0 são fundidas
suavemente com o que já existe, como duas bolinhas de massa amassadas uma na outra.
Peças com k = 0 são apenas pressionadas por cima, mantendo o contorno nítido.
"""
import json
import struct

import fast_simplification
import numpy as np
from skimage.measure import marching_cubes


def hexc(h):
    h = h.lstrip('#')
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def length(*a):
    return np.sqrt(sum(x * x for x in a))


def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def rot(p, axis, deg):
    c, s = np.cos(np.radians(deg)), np.sin(np.radians(deg))
    x, y, z = p
    if axis == 'x':
        return x, c * y + s * z, -s * y + c * z
    if axis == 'y':
        return c * x - s * z, y, s * x + c * z
    return c * x + s * y, -s * x + c * y, z


def mv(p, x=0, y=0, z=0):
    return p[0] - x, p[1] - y, p[2] - z


def sphere(p, r):
    return length(*p) - r


def ellipsoid(p, rx, ry, rz):
    k0 = length(p[0] / rx, p[1] / ry, p[2] / rz)
    k1 = length(p[0] / rx ** 2, p[1] / ry ** 2, p[2] / rz ** 2)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-5)


def capsule(p, a, b, ra, rb=None):
    rb = ra if rb is None else rb
    a, b = np.array(a, np.float32), np.array(b, np.float32)
    ba = b - a
    pa = [p[i] - a[i] for i in range(3)]
    h = np.clip(sum(pa[i] * ba[i] for i in range(3)) / float(ba @ ba), 0, 1)
    return length(*[pa[i] - ba[i] * h for i in range(3)]) - (ra + (rb - ra) * h)


def polyline(p, pts, r0, r1=None):
    r1 = r0 if r1 is None else r1
    n = len(pts) - 1
    d = None
    for i in range(n):
        e = capsule(p, pts[i], pts[i + 1], r0 + (r1 - r0) * i / n, r0 + (r1 - r0) * (i + 1) / n)
        d = e if d is None else np.minimum(d, e)
    return d


def box(p, x, y, z, r):
    q = [np.abs(p[0]) - x + r, np.abs(p[1]) - y + r, np.abs(p[2]) - z + r]
    return length(*[np.maximum(v, 0) for v in q]) + np.minimum(np.maximum(np.maximum(q[0], q[1]), q[2]), 0) - r


def cylinder(p, rad, h, r):
    a = length(p[0], p[2]) - rad + r
    b = np.abs(p[1]) - h + r
    return np.minimum(np.maximum(a, b), 0) + length(np.maximum(a, 0), np.maximum(b, 0)) - r


def cone(p, r0, r1, h, r=0.03):
    """Tronco de cone em pé, da base y=0 até y=h."""
    t = p[1] / h
    slope = (r0 - r1) / h
    side = (length(p[0], p[2]) - (r0 + (r1 - r0) * t)) / np.sqrt(1 + slope ** 2)
    return smax(side, np.abs(p[1] - h / 2) - h / 2, r)


def torus(p, R, r):
    return length(length(p[0], p[1]) - R, p[2]) - r


def facets(p, planes, k):
    """Sólido convexo definido por planos (nx, ny, nz, d), com arestas amassadas."""
    d = None
    for n in planes:
        v = np.array(n[:3], np.float32)
        v /= np.linalg.norm(v)
        e = p[0] * v[0] + p[1] * v[1] + p[2] * v[2] - n[3]
        d = e if d is None else smax(d, e, k)
    return d


def lumps(p, amp, freq=6.0, seed=0.0):
    """Irregularidade de baixa frequência: a mão nunca deixa a massa perfeita."""
    x, y, z = [v * freq for v in p]
    s = seed * 7.31
    return amp * (np.sin(x + 1.3 * np.sin(y * 0.8 + s) + s) * np.sin(y * 1.1 + s * 1.7 + 0.9 * np.sin(z)) +
                  0.6 * np.sin(z * 1.4 + 1.1 * np.sin(x * 0.7) + s * 0.6))


def evaluate(parts, p, lump):
    d = col = None
    for dist, color, k in parts:
        e = dist(p).astype(np.float32)
        c = color(p) if callable(color) else np.broadcast_to(color, e.shape + (3,))
        if d is None:
            d, col = e, np.array(c, np.float32)
        elif k > 0:
            h = np.clip(0.5 + 0.5 * (d - e) / k, 0, 1)
            d = d * (1 - h) + e * h - k * h * (1 - h)
            col = col * (1 - h[..., None]) + c * h[..., None]
        else:
            m = e < d
            d = np.minimum(d, e)
            col = np.where(m[..., None], c, col)
    if lump:
        d = d + lumps(p, *lump)
    return d, col


def mesh(parts, lo, hi, res, lump=(0.006, 7.0, 0.0), tris=None, ground=True, ao_dist=0.3):
    """Transforma as peças em malha com cor, normal e oclusão de ambiente por vértice."""
    axes = [np.arange(lo[i], hi[i] + res, res, dtype=np.float32) for i in range(3)]
    p = np.meshgrid(*axes, indexing='ij')
    d, _ = evaluate(parts, p, lump)
    if ground:
        d = np.maximum(d, -p[1] - 0.02)
    v, f, _, _ = marching_cubes(d, 0.0, spacing=(res,) * 3)
    v = (v + np.array(lo)).astype(np.float32)
    f = f.astype(np.int32)
    if tris and len(f) > tris:
        v, f = fast_simplification.simplify(v, f, target_count=tris)
        v = v.astype(np.float32)

    def at(q):
        dd, c = evaluate(parts, tuple(q[:, i] for i in range(3)), lump)
        return dd, c

    n = np.zeros_like(v)
    e = res * 0.6
    for i in range(3):
        o = np.zeros(3, np.float32)
        o[i] = e
        n[:, i] = at(v + o)[0] - at(v - o)[0]
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-6)
    # Garante que as faces apontem para fora
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    if (fn * n[f[:, 0]]).sum() < 0:
        f = f[:, ::-1]
    col = at(v)[1]
    occ = np.zeros(len(v), np.float32)
    w = 1.0
    tot = 0
    for i in range(1, 6):
        s = ao_dist * i / 5
        q = v + n * s
        dd = at(q)[0]
        if ground:
            dd = np.minimum(dd, q[:, 1])
        occ += w * np.clip((s - dd) / s, 0, 1)
        tot += w
        w *= 0.75
    ao = np.clip(1 - 1.15 * occ / tot, 0.12, 1)
    return v, n, np.concatenate([np.clip(col, 0, 1), ao[:, None]], 1), f


def mesh_split(parts, lo, hi, res, lump=(0.006, 7.0, 0.0), tris=None, ground=False, ao_dist=0.3):
    """Como mesh(), mas cada peça apenas encostada (k = 0) vira a sua própria casca.

    As cores se separam onde as cascas se cruzam, então o desenho (olhos, estrelas, listras) sai nítido
    mesmo com poucos triângulos. Peças com k > 0 fundem-se com a anterior.
    """
    groups = []
    for part in parts:
        if part[2] > 0 and groups:
            groups[-1].append(part)
        else:
            groups.append([part])
    axes = [np.arange(lo[i], hi[i] + res, res, dtype=np.float32) for i in range(3)]
    grid = np.meshgrid(*axes, indexing='ij')
    fields = [evaluate(g, grid, lump)[0] for g in groups]
    solids = []
    for i, d in enumerate(fields):
        if ground:
            d = np.maximum(d, -grid[1] - 0.02)
        if d.min() >= 0:
            raise ValueError('peça %d vazia ou fora da caixa' % i)
        v, f, _, _ = marching_cubes(d, 0.0, spacing=(res,) * 3)
        solids.append(((v + np.array(lo)).astype(np.float32), f.astype(np.int32)))
    total = sum(len(f) for _, f in solids)
    out = []
    for group, (v, f) in zip(groups, solids):
        want = max(60, int(len(f) * tris / total)) if tris else len(f)
        if len(f) > want:
            v, f = fast_simplification.simplify(v, f, target_count=want)
            v = v.astype(np.float32)
        own = lambda q, g=group: evaluate(g, tuple(q[:, i] for i in range(3)), lump)
        n = np.zeros_like(v)
        e = res * 0.6
        for i in range(3):
            o = np.zeros(3, np.float32)
            o[i] = e
            n[:, i] = own(v + o)[0] - own(v - o)[0]
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-6)
        fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        if (fn * n[f[:, 0]]).sum() < 0:
            f = f[:, ::-1]
        occ, w, tot = np.zeros(len(v), np.float32), 1.0, 0
        for i in range(1, 6):
            s = ao_dist * i / 5
            q = v + n * s
            dd = evaluate(parts, tuple(q[:, i] for i in range(3)), lump)[0]
            if ground:
                dd = np.minimum(dd, q[:, 1])
            occ += w * np.clip((s - dd) / s, 0, 1)
            tot += w
            w *= 0.75
        ao = np.clip(1 - 1.15 * occ / tot, 0.12, 1)
        out.append((v, n, np.concatenate([np.clip(own(v)[1], 0, 1), ao[:, None]], 1), f))
    first = np.cumsum([0] + [len(o[0]) for o in out[:-1]])
    return tuple(np.concatenate([o[i] for o in out]) for i in range(3)) + (np.concatenate([o[3] + k for o, k in zip(out, first)]).astype(np.int32),)


def write_glb(path, nodes):
    """nodes: {nome: (v, n, cor, faces)} -> um .glb com um MeshInstance por nome."""
    blob = b''
    views, acc, meshes, ns = [], [], [], []

    def add(a, target, ctype, typ, norm=False, mm=False):
        nonlocal blob
        raw = a.tobytes()
        views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(raw), 'target': target})
        blob += raw + b'\0' * (-len(raw) % 4)
        x = {'bufferView': len(views) - 1, 'componentType': ctype, 'count': len(a) if typ != 'SCALAR' else a.size, 'type': typ}
        if norm:
            x['normalized'] = True
        if mm:
            x['min'], x['max'] = a.min(0).tolist(), a.max(0).tolist()
        acc.append(x)
        return len(acc) - 1

    total = 0
    for name, (v, n, c, f) in nodes.items():
        total += len(f)
        prim = {'attributes': {
            'POSITION': add(v.astype('<f4'), 34962, 5126, 'VEC3', mm=True),
            'NORMAL': add(n.astype('<f4'), 34962, 5126, 'VEC3'),
            'COLOR_0': add((c * 255 + 0.5).astype('u1'), 34962, 5121, 'VEC4', norm=True)},
            'indices': add(f.astype('<u4').ravel(), 34963, 5125, 'SCALAR')}
        meshes.append({'name': name, 'primitives': [prim]})
        ns.append({'name': name, 'mesh': len(meshes) - 1})
    js = json.dumps({'asset': {'version': '2.0', 'generator': 'tools/clay'}, 'scene': 0,
                     'scenes': [{'nodes': list(range(len(ns)))}], 'nodes': ns, 'meshes': meshes,
                     'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(blob)}]},
                    separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    with open(path, 'wb') as fh:
        fh.write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(blob)))
        fh.write(struct.pack('<II', len(js), 0x4E4F534A) + js)
        fh.write(struct.pack('<II', len(blob), 0x004E4942) + blob)
    return total
