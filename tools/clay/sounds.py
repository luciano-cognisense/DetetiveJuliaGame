"""Gera os sons do jogo: efeitos, ambientes e músicas.

    python3 tools/clay/sounds.py            # tudo
    python3 tools/clay/sounds.py bump tap   # só os arquivos que começam com esses nomes

Tudo é sintetizado aqui (numpy e scipy), sem gravações de terceiros. Os volumes já saem equilibrados entre si: o segundo
valor de cada efeito é o pico em dBFS, e o das faixas longas é a sonoridade em LUFS. Precisa do ffmpeg.
"""
import os
import re
import subprocess
import sys
from multiprocessing import Pool

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

RATE = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
AUDIO = os.path.join(HERE, "..", "..", "game", "audio")


# ---------------------------------------------------------------- ferramentas

def seconds(t):
    return np.arange(int(t * RATE)) / RATE


def noise(n, seed):
    return np.random.default_rng(seed).standard_normal(n)


def band(x, low, high, order=2):
    sos = butter(order, [low, high], "band", fs=RATE, output="sos")
    return sosfilt(sos, x)


def low_pass(x, cut, order=2):
    return sosfilt(butter(order, cut, fs=RATE, output="sos"), x)


def attack(x, t=0.002):
    n = max(2, int(t * RATE))
    x = x.copy()
    x[:n] *= np.linspace(0, 1, n)
    return x


def mix(length, *layers):
    """Soma camadas (início em segundos, volume, som)."""
    out = np.zeros(int(length * RATE))
    for start, gain, x in layers:
        i = int(start * RATE)
        x = x[: len(out) - i]
        out[i:i + len(x)] += gain * x
    return out


def glide(f0, f1, t, curve):
    """Seno que desliza de f0 a f1."""
    s = seconds(t)
    f = f1 + (f0 - f1) * np.exp(-s * curve)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE)


def thud(f0=260, f1=110, t=0.16, decay=26, seed=1, soft=1500):
    """O corpo de todo som de massinha: um baque fofo com um pouco de textura."""
    s = seconds(t)
    body = glide(f0, f1, t, 38) * np.exp(-s * decay)
    dough = low_pass(noise(len(s), seed), soft) * np.exp(-s * decay * 2.2)
    return attack(body + 0.9 * dough)


def modes(freqs, decays, gains, t):
    s = seconds(t)
    return attack(sum(g * np.sin(2 * np.pi * f * s + i) * np.exp(-s * d) for i, (f, d, g) in enumerate(zip(freqs, decays, gains))), 0.001)


def pop(f0, f1, t=0.09, decay=38):
    s = seconds(t)
    f = f0 + (f1 - f0) * (s / t) ** 0.6
    return attack(np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-s * decay), 0.003)


def squish(t, low, high, seed, wobble=17):
    """Massinha sendo apertada: ruído que muda de cor, com grãos."""
    s = seconds(t)
    x = noise(len(s), seed)
    a, b = band(x, low, low * 2.2), band(x, high / 2.2, high)
    w = s / t
    grain = 0.65 + 0.35 * np.sin(2 * np.pi * wobble * s + 2 * np.sin(9 * s))
    return (a * (1 - w) + b * w) * np.sin(np.pi * w) ** 0.8 * grain


def loop_noise(t, shape, seed):
    """Ruído sem emenda: desenhado no espectro, então o fim continua no começo."""
    n = int(t * RATE)
    f = np.fft.rfftfreq(n, 1 / RATE)
    rng = np.random.default_rng(seed)
    x = np.fft.irfft(shape(np.maximum(f, 1.0)) * np.exp(2j * np.pi * rng.random(len(f))), n)
    return x / x.std()


def hill(center, width):
    """Morro no espectro, com a largura em oitavas."""
    return lambda f: np.exp(-0.5 * (np.log2(f / center) / width) ** 2) / np.sqrt(f)


def wander(t, speed, seed, floor=0.0):
    """Curva lenta entre floor e 1, também sem emenda."""
    n = int(t * RATE)
    rng = np.random.default_rng(seed)
    s = np.arange(n) / n
    count = max(2, int(t * speed))
    x = sum(np.sin(2 * np.pi * (k * s + rng.random())) / k ** 0.5 for k in range(1, count + 1))
    x = (x - x.min()) / (x.max() - x.min())
    return floor + (1 - floor) * x


# ---------------------------------------------------------------- efeitos

# Timbre de cada mundo: blocos de brinquedo, barril de madeira, tambor de circo no gelo e louça de museu
KNOCK = {
    1: ([392, 705, 1190, 1930], [42, 54, 70, 95], [0.55, 0.45, 0.30, 0.16]),
    2: ([235, 490, 840, 1330], [34, 46, 62, 85], [0.55, 0.50, 0.32, 0.15]),
    3: ([310, 1175, 2090, 3520], [30, 17, 24, 34], [0.60, 0.26, 0.15, 0.08]),
    4: ([420, 1010, 1690, 2840], [34, 26, 36, 52], [0.50, 0.34, 0.20, 0.10])}


def bump(world, take):
    k = 1.0 + 0.05 * (take - 1)
    freqs, decays, gains = KNOCK[world]
    length = 0.5 if world == 3 else 0.26
    ring = modes([f * k for f in freqs], decays, gains, length)
    crumbs = []
    rng = np.random.default_rng(world * 10 + take)
    for i in range(6):
        size = rng.uniform(0.6, 1.4)
        tick = modes([freqs[1] * size * 1.6], [170], [1.0], 0.03)
        crumbs.append((0.05 + 0.024 * i + rng.uniform(0, 0.02), 0.10 * (1 - i / 7), tick))
    return mix(length, (0, 0.62, thud(520 * k, 215 * k, 0.16, 30, take, 2600)), (0, 1.15, ring), *crumbs)


def push(world):
    """Tranco do bloco saindo do lugar."""
    freqs, decays, gains = KNOCK[world]
    ring = modes([f * 0.82 for f in freqs], decays, gains, 0.3)
    return mix(0.34, (0, 0.6, thud(400, 170, 0.2, 24, 7, 2200)), (0, 1.1, ring), (0.03, 0.30, squish(0.26, 350, 1500, 8)))


def slide(world):
    """A Júlia escorregando: laço de 2 s com o giro dele no volume."""
    t = 2.0
    s = seconds(t)
    turn = 0.80 + 0.20 * np.sin(2 * np.pi * 2.0 * s)
    if world == 1:
        # Meias no assoalho, com o pó de sono fazendo um brilhinho agudo
        x = loop_noise(t, hill(1250, 0.65), 11) + 0.22 * loop_noise(t, hill(5600, 0.12), 12) * wander(t, 9, 10, 0.2)
    elif world == 2:
        # Sola molhada: um chiado com respingos
        drops = np.abs(loop_noise(t, hill(34, 0.7), 24)) ** 2
        x = loop_noise(t, hill(1150, 0.70), 13) * wander(t, 14, 14, 0.6) + 0.55 * loop_noise(t, hill(3900, 0.5), 14) * drops / drops.max() * 3
    elif world == 3:
        # Pés no gelo: o risco agudo dos patins por cima de um chiado liso
        blade = np.abs(loop_noise(t, hill(16, 0.6), 17))
        x = loop_noise(t, hill(2100, 0.75), 15) + 0.55 * loop_noise(t, hill(4700, 0.22), 16) * (0.4 + 0.9 * blade / blade.max())
    else:
        # Chão encerado: um deslizar macio com o cantar fininho da sola
        sing = np.sin(2 * np.pi * 880 * s + 5 * np.sin(2 * np.pi * 1.5 * s) + 1.2 * np.sin(2 * np.pi * 11 * s))
        x = loop_noise(t, hill(1700, 0.60), 19) + 0.16 * sing * wander(t, 5, 18, 0.0) ** 2 + 0.3 * loop_noise(t, hill(4200, 0.30), 20)
    return x * turn


def drag():
    t = 2.0
    rub = np.abs(loop_noise(t, hill(26, 0.7), 21))
    return (loop_noise(t, hill(620, 0.75), 22) + 0.4 * loop_noise(t, hill(1500, 0.5), 23)) * (0.4 + 0.6 * rub / rub.max())


def step(kind):
    """Pisada na tábua do quarto, no mato, na areia ou no cascalho de cristal."""
    s = seconds(0.12)
    low, high = {"room": (350, 1600), "grass": (1500, 6500), "crystal": (1800, 7500)}[kind]
    crunch = band(noise(len(s), 31), low, high) * np.exp(-s * 38) * (0.6 + 0.4 * np.abs(band(noise(len(s), 32), 30, 160)) / 0.1).clip(0, 1.6)
    layers = [(0, 0.45, thud(420, 240, 0.12, 40, 33, 2200)), (0.004, 1.1, attack(crunch))]
    if kind == "crystal":
        layers.append((0.01, 0.16, modes([2093, 3136], [26, 34], [1, 0.6], 0.16)))
    return mix(0.18, *layers)


def quack():
    """A galinha de borracha: um guincho anasalado que sobe, racha e murcha."""
    t = 0.52
    s = seconds(t)
    f = np.interp(s, [0, 0.05, 0.16, 0.30, t], [520, 980, 900, 640, 330]) * (1 + 0.035 * np.sin(2 * np.pi * 34 * s))
    phase = 2 * np.pi * np.cumsum(f) / RATE
    reed = sum(np.sin(k * phase) / k ** 0.55 for k in range(1, 9))
    voice = band(reed, 900, 2600) + 0.5 * band(reed, 2800, 4600) + 0.25 * low_pass(reed, 900)
    shape = np.interp(s, [0, 0.015, 0.10, 0.17, 0.20, 0.32, t], [0, 1, 0.9, 0.45, 0.85, 0.6, 0])
    air = band(noise(len(s), 121), 2500, 8000) * np.exp(-s * 9)
    return mix(0.6, (0, 1.0, voice * shape), (0, 0.10, air), (0.40, 0.25, squish(0.16, 900, 2600, 122)))


def woof(f, t, seed):
    s = seconds(t)
    tone = f * np.interp(s / t, [0, 0.18, 1], [0.75, 1.25, 0.62])
    phase = 2 * np.pi * np.cumsum(tone) / RATE
    growl = sum(np.sin(k * phase) / k ** 0.8 for k in range(1, 12)) * (0.8 + 0.2 * np.sin(2 * np.pi * 70 * s))
    breath = band(noise(len(s), seed), 500, 2400)
    return attack((band(growl, 300, 1500) + 0.45 * breath) * np.sin(np.pi * np.minimum(s / t, 1)) ** 0.6 * np.exp(-s * 6), 0.006)


def bark():
    """Au, au!"""
    return mix(0.62, (0, 1.0, woof(330, 0.17, 131)), (0.27, 0.9, woof(350, 0.19, 132)))


def growl():
    """Um resmungo curto, mais curioso do que bravo."""
    s = seconds(0.6)
    f = np.interp(s, [0, 0.4, 0.6], [150, 170, 260])
    x = sum(np.sin(2 * np.pi * k * np.cumsum(f) / RATE) / k ** 0.7 for k in range(1, 14))
    return band(x, 260, 1500) * (0.65 + 0.35 * np.sin(2 * np.pi * 26 * s)) * np.sin(np.pi * s / 0.6) ** 0.7


def splash():
    s = seconds(0.7)
    x = noise(len(s), 141)
    water = band(x, 500, 1800) * np.exp(-s * 9) + 0.7 * band(x, 2200, 7000) * np.exp(-s * 6) * np.minimum(s / 0.05, 1)
    return mix(0.9, (0, 0.5, attack(water, 0.008)), (0, 0.6, pop(260, 620, 0.12, 22)), *[(0.16 + 0.07 * i, 0.22, pop(700 + 170 * i, 1200 + 210 * i, 0.06, 48)) for i in range(5)])


def bike_bell():
    """Trim-trim da campainha."""
    ring = [(0.045 * i, 0.5 * (0.85 ** i), modes([2350, 3790, 5480], [9, 13, 20], [0.5, 0.3, 0.16], 0.7)) for i in range(6)]
    return mix(1.5, *ring, *[(a + 0.42, g * 0.9, x) for a, g, x in ring])


def boing():
    """O pulo do coelho: uma mola curtinha."""
    s = seconds(0.42)
    f = np.interp(s, [0, 0.05, 0.42], [210, 420, 300]) * (1 + 0.16 * np.sin(2 * np.pi * 17 * s) * np.exp(-s * 6))
    phase = 2 * np.pi * np.cumsum(f) / RATE
    spring = (np.sin(phase) + 0.45 * np.sin(2 * phase) + 0.22 * np.sin(3.02 * phase)) * np.exp(-s * 8)
    return mix(0.46, (0, 1.0, attack(spring, 0.004)), (0, 0.35, thud(300, 160, 0.10, 44, 151, 2200)))


def crunch():
    """Nhac: três mordidas na cenoura."""
    def bite(seed):
        rng = np.random.default_rng(seed)
        ticks = [(rng.uniform(0, 0.055), rng.uniform(0.3, 0.9), band(noise(500, seed + i), 1300, 6200) * np.exp(-np.arange(500) / 70)) for i in range(9)]
        return mix(0.13, (0, 0.8, thud(560, 300, 0.07, 58, seed, 3200)), *ticks)
    return mix(0.62, (0, 1.0, bite(161)), (0.19, 0.8, bite(171)), (0.38, 0.65, bite(181)))


def honk():
    """Fom-fom: o nariz do palhaço no lugar."""
    def horn(t, k):
        s = seconds(t)
        f = 233 * k * np.interp(s / t, [0, 0.12, 0.8, 1], [0.86, 1.0, 1.0, 0.80])
        phase = 2 * np.pi * np.cumsum(f) / RATE
        reed = sum(np.sin(n * phase) / n ** 0.6 for n in range(1, 12))
        return attack((band(reed, 380, 1500) + 0.35 * band(reed, 1900, 3600)) * np.interp(s / t, [0, 0.06, 0.8, 1], [0, 1, 0.8, 0]), 0.004)
    return mix(0.62, (0, 0.9, horn(0.16, 1.0)), (0.22, 1.0, horn(0.32, 1.0)))


def drumroll():
    """O rufar que segura o suspense, com o prato no fim."""
    rng = np.random.default_rng(191)
    hits = [(i * 0.042, 0.35 + 0.65 * (i / 40) ** 1.4 * rng.uniform(0.85, 1.0), mix(0.09, (0, 0.6, thud(330, 190, 0.09, 48, 192 + i % 5, 2400)), (0, 0.55, band(noise(2600, 200 + i), 1600, 6500) * np.exp(-np.arange(2600) / 620)))) for i in range(40)]
    s = seconds(1.3)
    crash = band(noise(len(s), 251), 2600, 11000) * np.exp(-s * 3.6)
    return fade_out(mix(3.1, *hits, (1.70, 0.9, thud(150, 70, 0.22, 16, 252)), (1.70, 0.65, attack(crash))), 0.4)


def applause():
    """A plateia batendo palmas: centenas de estalinhos que chegam e vão embora."""
    t = 3.4
    rng = np.random.default_rng(261)
    claps = [band(noise(1300, 262 + i), 700 * rng.uniform(0.8, 1.3), 3600) * np.exp(-np.arange(1300) / rng.uniform(150, 300)) for i in range(12)]
    out = np.zeros(int(t * RATE))
    for person in range(46):
        at, pace = rng.uniform(0, 0.5), rng.uniform(0.19, 0.28)
        end = rng.uniform(2.1, 3.2)
        while at < end:
            i = int(at * RATE)
            x = claps[rng.integers(12)] * rng.uniform(0.3, 1.0)
            x = x[:len(out) - i]
            out[i:i + len(x)] += x
            at += pace * rng.uniform(0.9, 1.1)
    return fade_out(out * np.interp(seconds(t), [0, 0.35, 2.2, t], [0.3, 1, 0.9, 0.2]), 0.7)


def blip(f0, f1, t, wave=0.35):
    """Uma sílaba do robô: um apito redondo que sobe ou desce."""
    s = seconds(t)
    f = f0 + (f1 - f0) * (s / t)
    p = 2 * np.pi * np.cumsum(f) / RATE
    return (np.sin(p) + wave * np.sin(3 * p) / 3 + 0.12 * np.sin(2 * p)) * np.sin(np.pi * np.minimum(s / t, 1)) ** 0.4


def robot_beep():
    """Bi-bup? O robô pergunta."""
    return mix(0.62, (0, 0.8, blip(760, 780, 0.09)), (0.12, 0.8, blip(980, 960, 0.08)), (0.23, 1.0, blip(700, 1240, 0.26)))


def robot_happy():
    return mix(0.95, *[(0.105 * i, 0.9, blip(f, f * 1.03, 0.10)) for i, f in enumerate((784, 988, 1175, 1568))], (0.44, 1.0, blip(1320, 1580, 0.16)), (0.62, 0.9, blip(1580, 1180, 0.24)))


def robot_scared():
    """O susto: sobe num pulo e sai tremendo."""
    s = seconds(0.7)
    f = 1250 + 260 * np.sin(2 * np.pi * 13 * s) - 380 * s
    p = 2 * np.pi * np.cumsum(f) / RATE
    return mix(0.98, (0, 1.0, blip(520, 1700, 0.17)), (0.19, 0.75, attack((np.sin(p) + 0.15 * np.sin(3 * p)) * np.exp(-s * 2.6), 0.01)))


def robot_sad():
    return mix(1.0, (0, 0.9, blip(740, 690, 0.22)), (0.27, 0.9, blip(620, 570, 0.24)), (0.56, 1.0, blip(520, 330, 0.40)))


def vacuum():
    """O aspirador liga, trabalha e desliga."""
    t = 2.4
    s = seconds(t)
    speed = np.interp(s, [0, 0.45, 1.75, t], [0.25, 1.0, 1.0, 0.2])
    p = 2 * np.pi * np.cumsum(196 * speed) / RATE
    motor = np.sin(p) + 0.5 * np.sin(2 * p + 0.4) + 0.28 * np.sin(3.01 * p) + 0.16 * np.sin(5 * p)
    air = band(noise(len(s), 401), 700, 4200) * 0.9
    return (0.55 * motor + air) * speed ** 1.5 * np.interp(s, [0, 0.1, 2.1, t], [0, 1, 1, 0])


def snore():
    """O vigia cochilando: ronca, e assobia ao soltar o ar."""
    a, b = seconds(0.85), seconds(0.75)
    rasp = np.maximum(0, np.sin(2 * np.pi * np.cumsum(np.interp(a, [0, 0.85], [27, 40])) / RATE)) ** 2
    pull = band(noise(len(a), 411), 180, 1300) * rasp * np.sin(np.pi * a / 0.85) ** 0.7
    p = 2 * np.pi * np.cumsum(np.interp(b, [0, 0.2, 0.75], [880, 1010, 640])) / RATE
    push_ = (0.30 * np.sin(p) + 0.10 * band(noise(len(b), 412), 900, 3000)) * np.sin(np.pi * b / 0.75)
    return mix(1.75, (0, 1.6, pull), (0.95, 0.7, push_))


def scrape():
    """A estátua andando: pedra pesada deslizando na cera."""
    t = 1.5
    s = seconds(t)
    rub = np.abs(loop_noise(t, hill(19, 0.6), 421))
    x = loop_noise(t, hill(330, 0.6), 422) + 0.45 * loop_noise(t, hill(1300, 0.5), 423)
    return x * (0.45 + 0.6 * rub / rub.max()) * np.interp(s, [0, 0.2, 1.1, t], [0, 1, 1, 0])


def twinkle():
    """A piscadinha da estátua."""
    return mix(1.2, *[(0.075 * i, 0.8 * 0.92 ** i, modes([f, f * 2.76], [7, 13], [1, 0.35], 0.9)) for i, f in enumerate((1568, 1976, 2349, 3136))])


def hole_in():
    s = seconds(0.34)
    gulp = np.sin(2 * np.pi * np.cumsum(760 * np.exp(-s * 5.2) + 130) / RATE) * np.sin(np.pi * np.minimum(s / 0.34, 1)) ** 0.7
    return mix(0.5, (0, 0.75, gulp), (0, 0.35, squish(0.30, 500, 1400, 41)), (0.30, 0.9, pop(330, 150, 0.12, 26)))


def hole_out():
    s = seconds(0.26)
    rise = np.sin(2 * np.pi * np.cumsum(190 + 620 * (s / 0.26) ** 2) / RATE) * np.sin(np.pi * s / 0.26) ** 0.8
    return mix(0.5, (0, 0.6, rise), (0, 0.25, squish(0.24, 400, 2200, 42)), (0.22, 1.0, pop(420, 980, 0.13, 26)))


def wind():
    """Cata-vento: um sopro com as pás batendo."""
    s = seconds(0.62)
    shape = np.sin(np.pi * (s / 0.62) ** 0.6) ** 1.4
    x = noise(len(s), 51)
    air = band(x, 500, 1300) * (1 - s / 0.62) + band(x, 1100, 3000) * (s / 0.62)
    blades = 0.62 + 0.38 * np.sin(2 * np.pi * np.cumsum(30 - 22 * s) / RATE)
    return air * shape * blades


def tap(low=False):
    k = 0.72 if low else 1.0
    return mix(0.14, (0, 0.9, pop(520 * k, (400 if low else 860) * k, 0.10, 40)), (0, 0.4, thud(300, 170, 0.07, 60, 61, 2600)))


def swipe():
    """Seta que entra na fila."""
    return mix(0.07, (0, 1.0, pop(900, 1250, 0.05, 75)), (0, 0.25, thud(400, 260, 0.04, 90, 62, 3000)))


def blocked():
    """Não dá para ir por aí, ou ainda está trancado."""
    one = mix(0.14, (0, 0.8, pop(560, 400, 0.12, 30)), (0, 0.4, thud(380, 230, 0.12, 38, 63, 1800)))
    return mix(0.30, (0, 1.0, one), (0.12, 0.8, one))


def wear_on():
    return mix(0.75, (0, 0.55, squish(0.20, 500, 2600, 71)), (0.15, 0.9, pop(420, 900, 0.12, 28)),
               *[(0.22 + 0.06 * i, 0.22, note(f, 0.5, "bell")) for i, f in enumerate((note_hz("F#5"), note_hz("A5"), note_hz("D6")))])


def wear_off():
    return mix(0.34, (0, 0.4, squish(0.16, 1400, 500, 72)), (0.10, 0.9, pop(760, 330, 0.14, 26)))


def assemble():
    """As peças da fase caindo no lugar."""
    rng = np.random.default_rng(81)
    layers = []
    for i in range(20):
        start = 0.10 + 1.45 * (i / 19) ** 0.85 + rng.uniform(-0.02, 0.02)
        k = rng.uniform(0.85, 1.55)
        layers.append((start, rng.uniform(0.35, 0.75), thud(520 * k, 250 * k, 0.12, 36, 82 + i, 2600)))
        layers.append((start, 0.22, pop(430 * k, 620 * k, 0.06, 55)))
    return mix(2.0, *layers)


def medal(kind):
    """Caso resolvido: três notas curiosas em menor que se abrem em maior. Só o ouro ganha o final inteiro."""
    tune = {"Bronze": [(0, "D4", "A4 D5"), (0.20, "A3", "C#5 E5"), (0.44, "D4", "F#5 A5")],
            "Silver": [(0, "D4", "A4 D5"), (0.18, "F4", "A4 F5"), (0.36, "A3", "C#5 E5"), (0.66, "D4", "F#5 A5 D6")],
            "Gold": [(0, "D4", "A4 D5"), (0.18, "F4", "A4 F5"), (0.36, "A3", "C#5 E5"), (0.60, "G4", "B4 G5"), (0.78, "A4", "C#5 A5"), (1.08, "D3 D4", "F#5 A5 D6")]}[kind]
    layers = [(0, 0.45, mix(0.24, (0, 1.0, pop(380, 760, 0.10, 30)), (0.07, 0.8, pop(620, 1200, 0.10, 34))))]
    for start, bass, chord in tune:
        layers += [(0.16 + start, 0.42, note(note_hz(n), 1.6, "marimba")) for n in bass.split()]
        layers += [(0.16 + start + 0.012 * i, 0.22, note(note_hz(n), 1.8, "bell")) for i, n in enumerate(chord.split())]
        layers.append((0.16 + start, 0.26, thud(260, 130, 0.10, 40, 95, 2600)))
    if kind == "Gold":
        for i, n in enumerate("A5 D6 F#6 A6 D7".split()):
            layers.append((1.40 + 0.085 * i, 0.13, note(note_hz(n), 1.2, "bell")))
    return fade_out(mix({"Bronze": 1.7, "Silver": 2.2, "Gold": 3.2}[kind], *layers), 0.5)


def treasure():
    """A Júlia acha uma pista ou uma peça escondida: a pergunta sobe e fica no ar."""
    return fade_out(mix(1.0, (0, 0.6, pop(380, 1050, 0.14, 24)), *[(0.04 + 0.075 * i, 0.26, note(note_hz(n), 0.8, "bell")) for i, n in enumerate("D5 F5 G#5 D6".split())]), 0.3)


def slide_away():
    """Na cena de abertura, ela parte deslizando."""
    s = seconds(1.3)
    x = band(noise(len(s), 64), 900, 3600) * np.sin(np.pi * (s / 1.3) ** 0.5) ** 1.3
    return mix(1.4, (0, 0.6, x), (0, 0.7, pop(300, 1300, 0.30, 9)))


def title():
    """O letreiro aparecendo."""
    return fade_out(mix(1.2, (0, 0.5, pop(420, 860, 0.13, 26)), (0.02, 0.20, note(note_hz("D6"), 1.0, "bell")), (0.11, 0.18, note(note_hz("A6"), 1.0, "bell"))), 0.4)


def new_item():
    return fade_out(mix(1.4, *[(0.085 * i, 0.3, note(note_hz(n), 1.2, "bell")) for i, n in enumerate("D5 F#5 A5 D6".split())],
                        (0, 0.5, pop(420, 980, 0.13, 26))), 0.4)


def lose():
    """Acabaram os movimentos: três notas que descem e murcham, sem drama."""
    layers = [(0.17 * i, 0.5, note(note_hz(n), 1.1, "marimba")) for i, n in enumerate("A4 F4 D4".split())]
    return fade_out(mix(1.6, *layers, (0.52, 0.42, pop(420, 150, 0.34, 9)), (0.52, 0.30, squish(0.30, 1500, 350, 97))), 0.5)


def fade_out(x, t):
    n = int(t * RATE)
    x = x.copy()
    x[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    return x


# ---------------------------------------------------------------- músicas das fases

STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def note_hz(name):
    letter, sign, octave = re.match(r"([A-G])([b#]?)(\d)", name).groups()
    return 440.0 * 2 ** ((STEPS[letter] + {"b": -1, "#": 1, "": 0}[sign] + 12 * (int(octave) + 1) - 69) / 12)


def note(f, t, voice):
    s = seconds(t)
    if voice == "bell":
        x = np.sin(2 * np.pi * f * s) * np.exp(-s * 3.6) + 0.22 * np.sin(2 * np.pi * f * 2.0 * s) * np.exp(-s * 6) + 0.10 * np.sin(2 * np.pi * f * 4.07 * s) * np.exp(-s * 14)
    elif voice == "marimba":
        x = np.sin(2 * np.pi * f * s) * np.exp(-s * 5.5) + 0.28 * np.sin(2 * np.pi * f * 3.93 * s) * np.exp(-s * 20) + 0.08 * np.sin(2 * np.pi * f * 9.2 * s) * np.exp(-s * 50)
    elif voice == "kalimba":
        x = np.sin(2 * np.pi * f * s) * np.exp(-s * 4.2) + 0.16 * np.sin(2 * np.pi * f * 2 * s) * np.exp(-s * 7) + 0.12 * np.sin(2 * np.pi * f * 5.4 * s) * np.exp(-s * 34)
        x[:600] += 0.05 * low_pass(noise(600, 5), 3000)
    elif voice == "string":
        # Corda dedilhada macia: harmônicos que se apagam em ritmos diferentes
        x = sum(np.sin(2 * np.pi * f * k * s) * np.exp(-s * (2.6 + 1.5 * k)) * np.sin(np.pi * k * 0.23) / k ** 1.3 for k in range(1, 9))
    else:
        raise ValueError(voice)
    x = attack(x, 0.004)
    n = min(len(x), int(0.06 * RATE))
    x[-n:] *= np.linspace(1, 0, n)
    return x


class Song:
    """Faixa em laço: o que passa do fim entra de novo pelo começo, então não há emenda."""

    def __init__(self, bpm, beats):
        self.beat = 60.0 / bpm
        self.n = int(round(beats * self.beat * RATE))
        self.beats = beats
        self.dry = np.zeros((self.n, 2))

    def add(self, beat, x, gain, pan=0.0):
        i = (int(beat * self.beat * RATE) + np.arange(len(x))) % self.n
        # Uma nota nunca dura mais que a faixa, então os índices não se repetem
        self.dry[i, 0] += x * gain * np.cos((pan + 1) * np.pi / 4)
        self.dry[i, 1] += x * gain * np.sin((pan + 1) * np.pi / 4)

    def tune(self, start, text, voice, gain, pan=0.0, shift=1.0, seed=0):
        """"Eb5:1.5 -:0.5 C5" = nota:tempos; "-" é pausa."""
        rng = np.random.default_rng(seed)
        for token in text.split():
            name, _, length = token.partition(":")
            length = float(length or 1)
            if name != "-":
                self.add(start + rng.uniform(0, 0.02), note(note_hz(name) * shift, 2.6, voice), gain * rng.uniform(0.82, 1.0), pan)
            start += length
        return start

    def pad(self, start, beats, names, gain):
        """Acorde de fundo, bem macio, que entra e sai devagar."""
        t = (beats + 1.5) * self.beat
        s = seconds(t)
        shape = np.sin(np.pi * np.minimum(s / t, 1)) ** 0.8
        for i, name in enumerate(names.split()):
            f = note_hz(name)
            for side, detune in ((-0.6, 0.9985), (0.6, 1.0015)):
                x = np.sin(2 * np.pi * f * detune * s) + 0.25 * np.sin(4 * np.pi * f * detune * s + i)
                self.add(start, x * shape, gain, side)

    def render(self, room, wet, echo=None):
        """room: duração da reverberação; echo: (tempos, volume)."""
        out = self.dry
        if echo:
            delay = int(echo[0] * self.beat * RATE)
            out = out + sum(np.roll(self.dry[:, ::-1] if k % 2 else self.dry, delay * k, 0) * echo[1] ** k for k in (1, 2, 3))
        s = seconds(room)
        reply = np.zeros_like(out)
        for side in (0, 1):
            tail = low_pass(noise(len(s), 100 + side), 3800) * np.exp(-s * 6.9 / room) * np.minimum(s / 0.02, 1)
            tail /= np.sqrt((tail ** 2).sum())
            reply[:len(tail), side] = tail
        return out + wet * np.fft.irfft(np.fft.rfft(out, axis=0) * np.fft.rfft(reply, axis=0), self.n, axis=0)


def snap(seed):
    """Estalo de dedos."""
    return mix(0.09, (0, 0.8, band(noise(1500, seed), 1500, 5200) * np.exp(-np.arange(1500) / 260)), (0, 0.5, pop(1500, 1100, 0.05, 90)))


# Baixo que anda na ponta dos pés: um compasso de quatro tempos para cada acorde
SNEAK = {"Dm": "D3:1 A3:.67 G#3:.33 A3:1 F3:1", "Gm": "G2:1 D3:.67 C#3:.33 D3:1 Bb2:1", "A7": "A2:1 E3:.67 D#3:.33 E3:1 C#3:1", "Bb": "Bb2:1 F3:.67 E3:.33 F3:1 D3:1"}
CHORDS = {"Dm": "F4 A4 D5", "Gm": "G4 Bb4 D5", "A7": "G4 C#5 E5", "Bb": "F4 Bb4 D5"}


def sneak(song, chords, seed, snaps=True):
    """Acompanhamento de detetive: o baixo dedilhado, os acordes no contratempo e os estalos."""
    for bar, name in enumerate(chords.split()):
        song.tune(bar * 4, SNEAK[name], "string", 0.34, -0.15, seed=seed + bar)
        for beat in (1.67, 3.67):
            for i, n in enumerate(CHORDS[name].split()):
                song.add(bar * 4 + beat, note(note_hz(n), 0.35, "marimba"), 0.07, 0.35 - 0.2 * i)
        if snaps:
            for beat in (1, 3):
                song.add(bar * 4 + beat, snap(seed * 50 + bar * 4 + beat), 0.060, 0.3)


def music_room():
    """Mundo 1: na ponta dos pés pelo quarto, de noite. Escuta quem fica pensando na fase, então respira bastante."""
    song = Song(92, 96)
    sneak(song, "Dm Dm Gm Dm A7 A7 Dm A7 Dm Dm Gm Dm Bb A7 Dm Dm Gm Gm Dm Dm A7 Bb Dm A7", 200)
    a = "-:1 A4:.67 D5:.33 F5:1 E5:1 -:.67 D5:.33 C#5:.67 D5:.33 A4:2 -:1 Bb4:.67 D5:.33 G5:1 F5:1 -:.67 E5:.33 D5:.67 E5:.33 F5:2"
    b = "-:1 E5:.67 G5:.33 Bb5:1 A5:1 -:.67 G5:.33 E5:.67 C#5:.33 A4:2 -:1 D5:.67 E5:.33 F5:1 A5:1 G#5:.67 A5:.33 E5:3"
    c = "-:1 D5:.67 F5:.33 Bb5:1 A5:1 -:.67 G5:.33 E5:.67 C#5:.33 E5:2 D5:3 -:5"
    d = "G5:1.67 F5:.33 D5:2 Bb4:1.67 D5:.33 G4:2 A4:1.67 D5:.33 F5:2 E5:1.67 D5:.33 A4:2"
    e = "-:1 C#5:.67 E5:.33 G5:1 E5:1 -:.67 D5:.33 F5:.67 Bb5:.33 A5:2 D5:2 A4:2 C#5:3 -:1"
    song.tune(0, a, "marimba", 0.24, 0.15, seed=1)
    song.tune(16, b, "marimba", 0.24, 0.15, seed=2)
    song.tune(32, a, "bell", 0.19, 0.2, seed=3)
    song.tune(48, c, "bell", 0.19, 0.2, seed=4)
    song.tune(64, d, "kalimba", 0.26, 0.1, seed=5)
    song.tune(80, e, "kalimba", 0.26, 0.1, seed=6)
    return song.render(1.6, 0.26, (1.0, 0.16))


def music_chase():
    """Mundo 1, nas ruas: o tema do quarto correndo atrás do bandido. Mesmos acordes, passo dobrado."""
    song = Song(138, 96)
    chords = "Dm Dm Gm Dm A7 A7 Dm A7 Dm Dm Gm Dm Bb A7 Dm Dm Gm Gm Dm Dm A7 Bb Dm A7"
    sneak(song, chords, 700, snaps=False)
    for bar, name in enumerate(chords.split()):
        for half in range(8):
            # Passinhos: um chocalho leve, mais forte no contratempo
            song.add(bar * 4 + half * 0.5, band(noise(1100, 7000 + bar * 8 + half), 3500, 8500) * np.exp(-np.arange(1100) / 190), 0.050 if half % 2 else 0.026, 0.3)
        for beat in (0, 2):
            song.add(bar * 4 + beat, thud(150, 70, 0.16, 24, seed=900 + bar), 0.13)
    run = "D5:.5 A4:.5 D5:.5 F5:.5 E5:.5 D5:.5 E5:.5 C#5:.5 D5:.5 A4:.5 D5:.5 F5:.5 A5:1 -:1 G5:.5 F5:.5 G5:.5 Bb5:.5 A5:.5 G5:.5 F5:.5 G5:.5 A5:1 F5:.5 D5:.5 A4:1 -:1"
    dash = "E5:.5 C#5:.5 E5:.5 G5:.5 Bb5:1 A5:1 G5:.5 E5:.5 G5:.5 E5:.5 C#5:1 A4:1 D5:.5 E5:.5 F5:.5 G5:.5 A5:1 D6:1 C#6:.5 A5:.5 G5:.5 E5:.5 A5:1 -:1"
    last = "Bb5:.5 A5:.5 Bb5:.5 F5:.5 D5:1 F5:1 E5:.5 G5:.5 A5:.5 C#6:.5 E5:1 C#5:1 D5:1 A5:1 F5:1 D5:1 D6:2 -:2"
    leap = "G5:1.5 D5:.5 Bb4:1 D5:1 G5:1.5 Bb5:.5 A5:1 G5:1 F5:1.5 D5:.5 A4:1 D5:1 F5:1.5 A5:.5 G#5:1 A5:1"
    back = "E5:1.5 C#5:.5 A4:1 C#5:1 F5:1.5 D5:.5 Bb4:1 D5:1 D5:.5 E5:.5 F5:.5 G5:.5 A5:1 F5:1 C#5:.5 E5:.5 G5:.5 E5:.5 A5:1 -:1"
    for start, text, voice, gain, seed in ((0, run, "marimba", 0.24, 1), (16, dash, "marimba", 0.24, 2), (32, run, "bell", 0.17, 3), (48, last, "bell", 0.17, 4), (64, leap, "kalimba", 0.25, 5), (80, back, "kalimba", 0.25, 6)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(1.2, 0.20, (1.0, 0.12))


# Mundo 2: sol na beira do mar. Quatro tempos para cada acorde, com o violãozinho no contratempo
SHORE_BASS = {"D": "D3:1.5 A3:.5 F#3:1 A3:1", "G": "G2:1.5 D3:.5 B2:1 D3:1", "A": "A2:1.5 E3:.5 C#3:1 E3:1", "Bm": "B2:1.5 F#3:.5 D3:1 F#3:1", "Em": "E3:1.5 B2:.5 G3:1 B2:1"}
SHORE_CHORDS = {"D": "A4 D5 F#5", "G": "B4 D5 G5", "A": "A4 C#5 E5", "Bm": "B4 D5 F#5", "Em": "B4 E5 G5"}
SHORE = "D G D A D G A D Bm G D A G A D D G A Bm Bm Em A D A"


def shore(song, seed, busy):
    for bar, name in enumerate(SHORE.split()):
        song.tune(bar * 4, SHORE_BASS[name], "string", 0.30, -0.15, seed=seed + bar)
        for beat in ((0.5, 1.5, 2.5, 3.5) if busy else (1, 1.67, 3, 3.67)):
            for i, n in enumerate(SHORE_CHORDS[name].split()):
                song.add(bar * 4 + beat + 0.025 * i, note(note_hz(n), 0.5, "string"), 0.075, 0.4 - 0.15 * i)
        for half in range(8):
            # Chocalho de conchas
            song.add(bar * 4 + half * 0.5, band(noise(1300, seed * 9 + bar * 8 + half), 4200, 9000) * np.exp(-np.arange(1300) / 230), (0.034 if half % 2 else 0.018) * (1.5 if busy else 1), 0.3)


def music_shore():
    """Mundo 2: um passeio de bicicleta com uma pergunta no meio. Alegre, mas com respiro para pensar."""
    song = Song(100, 96)
    shore(song, 1200, False)
    a = "-:.5 A4:.5 D5:.5 F#5:.5 A5:1 F#5:1 G5:.67 F#5:.33 D5:1 B4:2 -:.5 A4:.5 D5:.5 E5:.5 F#5:1 D5:1 E5:2 -:2"
    b = "-:.5 A4:.5 D5:.5 F#5:.5 A5:1 B5:1 G5:.67 A5:.33 B5:1 G5:2 E5:.67 F#5:.33 G5:1 E5:1 C#5:1 D5:2 -:2"
    c = "F#5:1.5 E5:.5 D5:1 B4:1 G4:1 B4:1 D5:2 F#5:1.5 G5:.5 F#5:1 D5:1 E5:3 -:1"
    d = "B5:1 A5:.5 G5:.5 D5:2 C#5:.5 E5:.5 A5:1 G5:1 E5:1 F#5:2 D5:2 -:4"
    e = "D5:.67 G5:.33 B5:1 A5:.67 G5:.33 D5:1 C#5:.67 E5:.33 A5:1 G5:.67 E5:.33 C#5:1 D5:1 F#5:1 B5:2 A#5:.67 B5:.33 F#5:1 D5:2"
    f = "G5:1 E5:.5 F#5:.5 G5:1 B5:1 A5:1.5 G5:.5 E5:2 F#5:.67 E5:.33 D5:1 A4:2 C#5:2 -:2"
    for start, text, voice, gain, seed in ((0, a, "marimba", 0.25, 1), (16, b, "marimba", 0.25, 2), (32, c, "bell", 0.18, 3), (48, d, "bell", 0.18, 4), (64, e, "kalimba", 0.27, 5), (80, f, "kalimba", 0.27, 6)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(1.5, 0.24, (1.0, 0.12))


def music_dog_chase():
    """Mundo 2, na praia: a mesma melodia correndo atrás do cachorro, com o tambor marcando as patas."""
    song = Song(152, 96)
    shore(song, 1700, True)
    for bar in range(24):
        for beat, gain in ((0, 0.15), (1.5, 0.08), (2, 0.13), (3.5, 0.08)):
            song.add(bar * 4 + beat, thud(190, 85, 0.15, 26, seed=1800 + bar), gain, -0.1)
    a = "D5:.5 F#5:.5 A5:.5 F#5:.5 D5:.5 F#5:.5 A5:1 G5:.5 B5:.5 G5:.5 D5:.5 B4:1 D5:1 F#5:.5 A5:.5 F#5:.5 D5:.5 A4:.5 D5:.5 F#5:1 E5:.5 C#5:.5 E5:.5 A5:.5 G5:1 E5:1"
    b = "D5:.5 F#5:.5 A5:.5 F#5:.5 D5:.5 F#5:.5 A5:1 B5:.5 A5:.5 G5:.5 F#5:.5 G5:1 B5:1 C#6:.5 B5:.5 A5:.5 G5:.5 E5:1 C#5:1 D5:1 A5:1 D6:1 -:1"
    c = "B5:1.5 F#5:.5 D5:1 F#5:1 G5:.5 F#5:.5 G5:.5 B5:.5 D6:1 B5:1 A5:1.5 F#5:.5 D5:1 F#5:1 E5:.5 F#5:.5 G5:.5 A5:.5 C#6:1 A5:1"
    d = "D6:.5 B5:.5 G5:.5 B5:.5 D5:1 G5:1 C#6:.5 A5:.5 E5:.5 A5:.5 C#5:1 E5:1 F#5:.5 G5:.5 A5:.5 F#5:.5 D5:1 A5:1 D6:1 -:3"
    e = "G5:1 D5:.5 G5:.5 B5:1 G5:1 A5:1 E5:.5 A5:.5 C#6:1 A5:1 B5:1 F#5:.5 B5:.5 D6:1 B5:1 A#5:.5 B5:.5 F#5:1 D5:1 -:1"
    f = "E5:.5 G5:.5 B5:.5 G5:.5 E5:1 G5:1 C#5:.5 E5:.5 A5:.5 E5:.5 C#5:1 E5:1 D5:.5 F#5:.5 A5:.5 D6:.5 A5:1 F#5:1 E5:.5 G5:.5 C#6:.5 G5:.5 A5:1 -:1"
    for start, text, voice, gain, seed in ((0, a, "marimba", 0.24, 1), (16, b, "marimba", 0.24, 2), (32, c, "bell", 0.17, 3), (48, d, "bell", 0.17, 4), (64, e, "kalimba", 0.25, 5), (80, f, "kalimba", 0.25, 6)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(1.1, 0.18, (1.0, 0.10))


# Mundo 3: o circo. Um baixo que manda e dois acordes que respondem
CIRCUS = {"Dm": ("D3 A2", "F4 A4 D5"), "Gm": ("G2 D3", "G4 Bb4 D5"), "A7": ("A2 E3", "G4 C#5 E5"), "Bb": ("Bb2 F3", "F4 Bb4 D5"), "F": ("F3 C3", "F4 A4 C5"), "C7": ("C3 G3", "G4 Bb4 E5"), "D": ("D3 A2", "F#4 A4 D5"), "G": ("G2 D3", "G4 B4 D5")}


def music_circus():
    """Mundo 3: uma valsa de circo na ponta dos pés. Em menor, porque falta um nariz; no meio ela lembra que é festa."""
    song = Song(126, 144)
    chords = "Dm Dm A7 A7 Gm A7 Dm A7 Dm Dm Gm Gm A7 A7 Dm Dm F C7 C7 F Bb F A7 A7 Dm Dm A7 A7 Gm A7 Dm A7 " \
             "D G A7 D D G A7 D Gm Gm Dm Dm Bb A7 Dm A7"
    for bar, name in enumerate(chords.split()):
        bass, chord = CIRCUS[name]
        song.add(bar * 3, note(note_hz(bass.split()[bar % 2]), 1.6, "string"), 0.34, -0.15)
        for beat in (1, 2):
            for i, n in enumerate(chord.split()):
                song.add(bar * 3 + beat + 0.015 * i, note(note_hz(n), 0.32, "marimba"), 0.068, 0.35 - 0.2 * i)
        if bar % 2:
            song.add(bar * 3 + 2, snap(1900 + bar), 0.050, 0.3)
        # Um triângulo a cada quatro compassos
        if bar % 4 == 3:
            song.add(bar * 3 + 1, note(note_hz("D7"), 1.2, "bell"), 0.035, -0.4)
    a = "D5:1 F5:.5 E5:.5 D5:1 A5:2 G#5:1 A5:1 G5:.5 F5:.5 E5:1 C#5:3 Bb4:1 D5:.5 C#5:.5 D5:1 E5:1 G5:1 C#5:1 D5:2 A4:1 -:1 C#5:1 E5:1"
    b = "D5:1 F5:.5 E5:.5 D5:1 A5:2 A5:1 Bb5:1 A5:.5 G5:.5 D5:1 G5:3 G#5:1 A5:.5 G#5:.5 A5:1 G5:1 E5:1 C#5:1 D5:3 -:3"
    c = "A5:1 C6:1 A5:1 G5:2 E5:1 Bb5:1 G5:1 E5:1 F5:3 D5:1 F5:1 Bb5:1 A5:2 F5:1 E5:1 G5:1 C#5:1 E5:3"
    d = "F#5:1 A5:1 D6:1 B5:2 G5:1 E5:1 G5:1 C#6:1 A5:3 F#5:1 D5:1 F#5:1 G5:1 B5:1 D6:1 C#6:1 A5:1 E5:1 D5:3"
    e = "Bb5:1 A5:.5 G5:.5 D5:1 G5:3 A5:1 G5:.5 F5:.5 D5:1 F5:3 F5:1 D5:1 Bb4:1 C#5:1 E5:1 G5:1 F5:1 E5:1 D5:1 C#5:3"
    for start, text, voice, gain, seed in ((0, a, "marimba", 0.27, 1), (24, b, "marimba", 0.27, 2), (48, c, "kalimba", 0.28, 3), (72, a, "bell", 0.19, 4), (96, d, "kalimba", 0.29, 5), (120, e, "bell", 0.19, 6)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(1.7, 0.27, (1.5, 0.12))


def music_gallop():
    """Mundo 3, no lago: a valsa vira galope atrás do coelho. Um-dois, um-dois, sem parar para respirar."""
    song = Song(158, 96)
    chords = "Dm Dm A7 A7 Gm A7 Dm A7 Dm Dm A7 A7 Gm A7 Dm Dm F C7 Bb F Gm Dm A7 A7"
    for bar, name in enumerate(chords.split()):
        bass, chord = CIRCUS[name]
        for beat in range(4):
            song.add(bar * 4 + beat, note(note_hz(bass.split()[beat % 2]), 0.7, "string"), 0.26, -0.15)
            for i, n in enumerate(chord.split()):
                song.add(bar * 4 + beat + 0.5, note(note_hz(n), 0.22, "marimba"), 0.062, 0.35 - 0.2 * i)
            song.add(bar * 4 + beat, thud(170, 80, 0.13, 30, seed=2000 + bar), 0.10 if beat % 2 == 0 else 0.05, -0.1)
        # Caixinha em galope: tá, ta-ta
        for beat, gain in ((0, .04), (.5, .03), (.75, .04), (1, .05), (1.5, .03), (1.75, .04), (2, .04), (2.5, .03), (2.75, .04), (3, .05), (3.5, .03), (3.75, .04)):
            song.add(bar * 4 + beat, band(noise(1000, 2100 + bar * 16 + int(beat * 4)), 2600, 8000) * np.exp(-np.arange(1000) / 170), gain, 0.3)
    a = "D5:.5 F5:.25 E5:.25 D5:.5 F5:.5 A5:1 G#5:.5 A5:.5 D6:.5 A5:.5 F5:.5 A5:.5 D5:1 -:1 G5:.5 F5:.25 E5:.25 C#5:.5 E5:.5 G5:1 F#5:.5 G5:.5 Bb5:.5 G5:.5 E5:.5 C#5:.5 A4:1 -:1"
    b = "Bb4:.5 D5:.5 G5:.5 Bb5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 D5:.5 F5:.5 A5:.5 D6:.5 C#6:.5 A5:.5 G5:.5 E5:.5 F5:1 D5:1 -:2 C#5:.5 D5:.5 E5:.5 G5:.5 A5:1 -:1"
    e = "Bb4:.5 D5:.5 G5:.5 Bb5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 D5:1 A5:1 D6:1 -:1 G5:.5 A5:.5 Bb5:.5 G5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 D5:1 F5:1 D5:1 -:1"
    c = "C6:1 A5:.5 C6:.5 F5:1 A5:1 G5:.5 A5:.5 Bb5:.5 G5:.5 E5:1 C5:1 D5:1 F5:.5 Bb5:.5 D6:1 Bb5:1 A5:.5 C6:.5 A5:.5 F5:.5 C5:1 F5:1"
    d = "Bb5:1 G5:.5 Bb5:.5 D6:1 Bb5:1 A5:1 F5:.5 A5:.5 D5:1 F5:1 E5:.5 G5:.5 C#6:.5 G5:.5 E5:.5 C#5:.5 E5:.5 G5:.5 A5:1 G5:.5 E5:.5 C#5:1 -:1"
    for start, text, voice, gain, seed in ((0, a, "marimba", 0.25, 1), (16, b, "marimba", 0.25, 2), (32, a, "bell", 0.17, 3), (48, e, "bell", 0.17, 4), (64, c, "kalimba", 0.26, 5), (80, d, "kalimba", 0.26, 6)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(1.1, 0.18, (1.0, 0.10))


MUSEUM = {"Em": ("E3 B2", "G4 B4 E5"), "Am": ("A2 E3", "A4 C5 E5"), "B7": ("B2 F#3", "A4 D#5 F#5"), "C": ("C3 G2", "G4 C5 E5"), "G": ("G2 D3", "G4 B4 D5"), "D": ("D3 A2", "F#4 A4 D5"), "F#": ("F#2 C3", "A4 C5 E5")}


def music_museum():
    """Mundo 4: anda, para e escuta, como quem brinca de estátua. No fim de cada frase a música congela, e só o relógio bate."""
    song = Song(98, 128)
    chords = "Em Em Am Em F# B7 Em B7 Em Em Am Em F# B7 Em Em G D Em Em C G F# B7 Em Em Am Em F# B7 Em B7"
    for bar, name in enumerate(chords.split()):
        bass, chord = MUSEUM[name]
        frozen = bar % 4 == 3
        for beat, k in ((0, 0),) if frozen else ((0, 0), (1.5, 0), (2, 1), (3.5, 1)):
            song.add(bar * 4 + beat, note(note_hz(bass.split()[k]), 1.2, "string"), 0.32 if beat in (0, 2) else 0.16, -0.15)
        for beat in () if frozen else (1, 3):
            for i, n in enumerate(chord.split()):
                song.add(bar * 4 + beat + 0.02 * i, note(note_hz(n), 0.30, "marimba"), 0.066, 0.35 - 0.2 * i)
        if frozen:
            # Tique-taque do relógio grande
            for beat in (1, 2, 3):
                song.add(bar * 4 + beat, modes([1250 if beat % 2 else 960, 2700], [60, 90], [1, 0.4], 0.12), 0.070, -0.35)
        elif bar % 2:
            song.add(bar * 4 + 3, snap(2300 + bar), 0.045, 0.3)
    a = "E5:.5 -:.5 G5:.5 F#5:.5 E5:1 B4:1 E5:.5 -:.5 G5:.5 A5:.5 B5:2 C6:1 B5:.5 A5:.5 G5:1 A5:1 B5:.5 -:3.5"
    b = "A5:.5 -:.5 C6:.5 B5:.5 A5:1 E5:1 F#5:1 A5:.5 F#5:.5 D#5:2 E5:1 G5:1 F#5:.5 E5:.5 D#5:1 F#5:.5 -:3.5"
    c = "A5:.5 -:.5 C6:.5 B5:.5 A5:1 E5:1 F#5:1 A5:.5 F#5:.5 D#5:1 B4:1 E5:1 G5:.5 F#5:.5 E5:2 E5:.5 -:3.5"
    d = "D5:1 G5:1 B5:1.5 A5:.5 A5:1 F#5:1 D5:2 G5:1 F#5:.5 E5:.5 B5:1 G5:1 E5:.5 -:3.5"
    e = "C5:1 E5:1 G5:1.5 A5:.5 B5:1 G5:1 D5:2 A5:1 G5:.5 F#5:.5 E5:1 C5:1 D#5:.5 -:3.5"
    for start, text, voice, gain, seed in ((0, a, "marimba", 0.26, 1), (16, b, "marimba", 0.26, 2), (32, a, "bell", 0.18, 3), (48, c, "bell", 0.18, 4), (64, d, "kalimba", 0.28, 5), (80, e, "kalimba", 0.28, 6), (96, a, "marimba", 0.26, 7), (112, b, "bell", 0.18, 8)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(2.3, 0.34, (1.0, 0.14))


def music_robot_chase():
    """Mundo 4, na sala do espaço: o tema do museu ligado na tomada. Um motorzinho de colcheias e os apitos do robô."""
    song = Song(152, 96)
    chords = "Em Em Am Em F# B7 Em B7 Em Em Am Em F# B7 Em Em G D Em Em C G F# B7"
    for bar, name in enumerate(chords.split()):
        bass, chord = MUSEUM[name]
        low, high = [note_hz(n) for n in bass.split()]
        for half in range(8):
            song.add(bar * 4 + half * 0.5, note((low, low, high, low, low * 2, low, high, low)[half], 0.42, "string"), 0.22 if half % 2 == 0 else 0.13, -0.15)
            song.add(bar * 4 + half * 0.5, band(noise(900, 2500 + bar * 8 + half), 3800, 9000) * np.exp(-np.arange(900) / 150), 0.046 if half % 2 else 0.024, 0.3)
        for beat in (0, 2):
            song.add(bar * 4 + beat, thud(165, 75, 0.14, 28, seed=2700 + bar), 0.12)
        for beat in (1.5, 3.5):
            for i, n in enumerate(chord.split()):
                song.add(bar * 4 + beat, note(note_hz(n), 0.22, "marimba"), 0.060, 0.35 - 0.2 * i)
        if bar % 4 == 3:
            for i, n in enumerate(("E6", "B5", "E6")):
                song.add(bar * 4 + 2.5 + i * 0.5, blip(note_hz(n), note_hz(n) * 1.02, 0.10), 0.045, -0.45)
    a = "E5:.5 B4:.5 E5:.5 G5:.5 F#5:.5 E5:.5 B5:1 G5:.5 F#5:.5 E5:.5 G5:.5 B5:2 C6:.5 B5:.5 A5:.5 B5:.5 C6:.5 A5:.5 E5:1 G5:.5 F#5:.5 E5:1 -:2"
    b = "A5:.5 F#5:.5 C5:.5 F#5:.5 A5:1 C6:1 B5:.5 A5:.5 F#5:.5 A5:.5 D#5:2 E5:.5 G5:.5 B5:.5 G5:.5 E5:1 B4:1 D#5:.5 F#5:.5 A5:1 -:2"
    c = "A5:.5 F#5:.5 C5:.5 F#5:.5 A5:1 C6:1 B5:.5 A5:.5 F#5:.5 A5:.5 D#5:2 E5:.5 G5:.5 B5:.5 E6:.5 D6:.5 B5:.5 G5:.5 F#5:.5 E5:1 B4:1 -:2"
    d = "B5:1 G5:.5 B5:.5 D6:1 B5:1 A5:1 F#5:.5 A5:.5 D5:1 F#5:1 G5:.5 A5:.5 B5:.5 G5:.5 E5:1 B4:1 E5:.5 F#5:.5 G5:1 -:2"
    e = "C6:1 G5:.5 C6:.5 E6:1 C6:1 B5:1 G5:.5 B5:.5 D5:1 G5:1 A5:.5 C6:.5 E6:.5 C6:.5 A5:.5 F#5:.5 E5:.5 C5:.5 D#5:.5 F#5:.5 B5:1 -:2"
    for start, text, voice, gain, seed in ((0, a, "marimba", 0.25, 1), (16, b, "marimba", 0.25, 2), (32, a, "bell", 0.17, 3), (48, c, "bell", 0.17, 4), (64, d, "kalimba", 0.26, 5), (80, e, "kalimba", 0.26, 6)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    return song.render(1.1, 0.18, (1.0, 0.10))


def music_theme():
    """Tela inicial: o tema da Júlia. Começa desconfiado, em ré menor, e a segunda parte abre em ré maior."""
    song = Song(108, 96)
    sneak(song, "Dm Dm Gm Gm A7 A7 Dm A7 Dm Dm Gm Gm A7 A7 Dm Dm", 100)
    hook = "D5:.67 F5:.33 A5:1 G#5:.67 A5:.33 F5:1 D5:.67 F5:.33 A5:1 D6:1 -:1 Bb5:.67 A5:.33 G5:1 F5:.67 G5:.33 D5:1 Bb4:.67 D5:.33 G5:2 -:1"
    ask = "C#5:.67 E5:.33 G5:1 F#5:.67 G5:.33 E5:1 A5:.67 G5:.33 E5:1 C#5:1 -:1 D5:1 -:.67 A4:.33 D5:1 F5:1 E5:3 -:1"
    answer = "C#5:.67 E5:.33 G5:1 F#5:.67 G5:.33 E5:1 A5:.67 Bb5:.33 A5:1 G5:.67 E5:.33 C#5:1 D5:1 F5:1 A5:1 G#5:.67 A5:.33 D6:2 -:2"
    for start, text, voice, gain, seed in ((0, hook, "marimba", 0.30, 1), (16, ask, "marimba", 0.30, 2), (32, hook, "bell", 0.21, 3), (48, answer, "bell", 0.21, 4)):
        song.tune(start, text, voice, gain, 0.12, seed=seed)
    # Oito compassos de sol: a coragem dela
    bass = ["D3:1 A3:1 F#3:1 A3:1", "G2:1 D3:1 B2:1 D3:1", "A2:1 E3:1 C#3:1 E3:1", "D3:1 A3:1 F#3:1 A3:1", "B2:1 F#3:1 D3:1 F#3:1", "G2:1 D3:1 B2:1 D3:1", "A2:1 E3:1 G3:1 E3:1", "A2:1 E3:.67 D#3:.33 E3:1 C#3:1"]
    pads = ["F#4 A4 D5", "G4 B4 D5", "G4 C#5 E5", "F#4 A4 D5", "F#4 B4 D5", "G4 B4 D5", "G4 A4 E5", "G4 C#5 E5"]
    for bar in range(8):
        song.tune(64 + bar * 4, bass[bar], "string", 0.32, -0.15, seed=60 + bar)
        song.pad(64 + bar * 4, 4, pads[bar], 0.022)
        for beat in (1, 3):
            song.add(64 + bar * 4 + beat, snap(900 + bar * 4 + beat), 0.055, 0.3)
    song.tune(64, "F#5:1.67 A5:.33 D6:2 B5:1.67 A5:.33 G5:2 E5:1.67 G5:.33 C#6:1 B5:1 A5:3 -:1", "kalimba", 0.32, 0.1, seed=7)
    song.tune(80, "D6:1.67 C#6:.33 B5:1 F#5:1 G5:1.67 A5:.33 B5:2 A5:1 G5:1 E5:1 C#5:1 E5:2 -:2", "kalimba", 0.32, 0.1, seed=8)
    return song.render(1.7, 0.28, (1.0, 0.14))


# ---------------------------------------------------------------- ambientes

AMBIENCE = 40.0


def scatter(t, count, seed, make, gap=0.0):
    """Espalha sons curtos pela faixa, sem emenda."""
    rng = np.random.default_rng(seed)
    out = np.zeros(int(t * RATE))
    for i in range(count):
        start = (i + rng.uniform(gap, 1 - gap)) * t / count
        x = make(rng) * rng.uniform(0.4, 1.0)
        out[(int(start * RATE) + np.arange(len(x))) % len(out)] += x
    return out


def room(x, t, wet):
    s = seconds(t)
    tail = low_pass(noise(len(s), 200), 4200) * np.exp(-s * 6.9 / t)
    tail /= np.sqrt((tail ** 2).sum())
    return x + wet * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(tail, len(x)), len(x))


def breeze(center, seed, whistle=0.0):
    t = AMBIENCE
    x = loop_noise(t, hill(center, 0.8), seed) * wander(t, 0.25, seed + 1, 0.25)
    x += 0.6 * loop_noise(t, hill(center * 2.4, 0.5), seed + 2) * wander(t, 0.3, seed + 3) ** 2
    if whistle:
        x += whistle * loop_noise(t, hill(center * 1.9, 0.03), seed + 4) * wander(t, 0.2, seed + 5) ** 3
    return x


def gull(rng):
    """Gaivota ao longe: dois ou três gritos que caem."""
    parts, start = [], 0.0
    f = rng.uniform(1250, 1700)
    for i in range(rng.integers(2, 5)):
        t = rng.uniform(0.20, 0.34)
        s = seconds(t)
        phase = 2 * np.pi * np.cumsum(f * np.interp(s / t, [0, 0.2, 1], [0.85, 1.25, 0.80])) / RATE
        parts.append((start, 1.0, (np.sin(phase) + 0.45 * np.sin(2 * phase) + 0.2 * np.sin(3 * phase)) * np.sin(np.pi * s / t) ** 0.8))
        start += t + rng.uniform(0.05, 0.12)
    return low_pass(mix(start + 0.05, *parts), 3600)


def waves():
    """Ondas que chegam devagar e se desfazem em espuma, sem emenda."""
    t = AMBIENCE
    out = 0.35 * loop_noise(t, hill(380, 0.8), 350)
    body, foam = loop_noise(t, hill(620, 0.8), 351), loop_noise(t, hill(2900, 0.7), 352)
    n = len(out)
    rng = np.random.default_rng(353)
    for i in range(6):
        start = (i + rng.uniform(-0.12, 0.12)) * t / 6
        s = (np.arange(n) / RATE - start) % t
        out += rng.uniform(0.7, 1.0) * (body * np.interp(s, [0, 2.4, 6.0], [0, 1, 0]) + 0.55 * foam * np.interp(s, [0, 1.8, 2.8, 6.5], [0, 0.1, 1, 0]))
    return out


def cricket(rng):
    f = rng.uniform(3900, 4700)
    s = seconds(rng.uniform(0.7, 1.5))
    t = len(s) / RATE
    pulses = np.maximum(0, np.sin(2 * np.pi * 27 * s)) ** 2 * (np.sin(2 * np.pi * 3.2 * s) > -0.35)
    return np.sin(2 * np.pi * f * s) * low_pass(pulses, 300) * np.sin(np.pi * s / t) ** 0.5


def jingle(rng):
    f = rng.uniform(2300, 3300)
    return mix(0.7, *[(0.07 * i, 0.5 * 0.7 ** i, modes([f * k, f * k * 2.7], [9, 16], [1, 0.4], 0.45)) for i, k in enumerate(rng.uniform(0.94, 1.06, 3))])


def ambience(kind):
    t = AMBIENCE
    if kind == "room":
        # Casa dormindo: relógio, grilos lá fora e um sopro na janela
        beats = np.zeros(int(t * RATE))
        for i in range(int(t)):
            tick = modes([1900 if i % 2 else 1500, 3900], [160, 230], [1.0, 0.5], 0.05)
            start = int(i * RATE)
            beats[start:start + len(tick)] += tick
        return 0.4 * breeze(420, 300) + 0.30 * low_pass(scatter(t, 18, 321, cricket), 3500) + 1.1 * room(beats, 0.5, 0.3)
    if kind == "sea":
        return waves() + 0.55 * room(scatter(t, 7, 354, gull), 1.4, 0.5)
    if kind == "night":
        return 0.5 * breeze(700, 320) + 0.75 * scatter(t, 26, 321, cricket)
    if kind == "circus":
        # Debaixo da lona: o vento lá fora, o pano que ondula e a plateia cochichando longe
        flap = np.abs(loop_noise(t, hill(5, 0.5), 334))
        crowd = loop_noise(t, hill(520, 0.45), 335) * (0.5 + 0.5 * np.abs(loop_noise(t, hill(4.5, 0.4), 336)))
        return 0.7 * breeze(360, 330) + 0.22 * loop_noise(t, hill(240, 0.5), 333) * flap + 0.30 * crowd * wander(t, 0.2, 337, 0.3)
    if kind == "snow":
        # Noite de neve: vento fino e, de vez em quando, um sininho no varal de luzes
        return breeze(640, 340, 0.16) + 0.5 * room(scatter(t, 9, 341, jingle), 1.8, 0.5)
    # Museu à noite: o relógio grande no eco do salão, um estalo de madeira e o ar parado
    beats = np.zeros(int(t * RATE))
    for i in range(int(t)):
        tick = modes([820 if i % 2 else 640, 1900], [70, 120], [1.0, 0.4], 0.09)
        beats[int(i * RATE):int(i * RATE) + len(tick)] += tick
    creak = lambda rng: mix(0.5, *[(0.05 * i + rng.uniform(0, 0.02), 0.5, modes([rng.uniform(240, 420), rng.uniform(700, 1100)], [60, 90], [1, 0.4], 0.08)) for i in range(rng.integers(3, 7))])
    return 0.45 * breeze(300, 360) + 1.0 * room(beats, 2.2, 0.8) + 0.45 * room(scatter(t, 5, 361, creak), 2.4, 0.7)


# ---------------------------------------------------------------- saída

EFFECTS = {
    "swipe": (swipe, -15), "blocked": (blocked, -9), "tap": (tap, -9), "back": (lambda: tap(True), -9),
    "wear_on": (wear_on, -7), "wear_off": (wear_off, -9), "assemble": (assemble, -10),
    "hole_in": (hole_in, -7), "hole_out": (hole_out, -7), "wind": (wind, -9), "drag": (drag, -10), "new_item": (new_item, -8), "treasure": (treasure, -8), "lose": (lose, -7), "title": (title, -11),
    "quack": (quack, -6), "bark": (bark, -8), "growl": (growl, -12), "splash": (splash, -10), "bike_bell": (bike_bell, -13),
    "boing": (boing, -9), "crunch": (crunch, -9), "honk": (honk, -8), "drumroll": (drumroll, -9), "applause": (applause, -10),
    "robot_beep": (robot_beep, -12), "robot_happy": (robot_happy, -12), "robot_scared": (robot_scared, -11), "robot_sad": (robot_sad, -12), "vacuum": (vacuum, -13), "snore": (snore, -10), "scrape": (scrape, -10), "twinkle": (twinkle, -11),
    "step_room": (lambda: step("room"), -8), "slide_away": (slide_away, -10), "step_grass": (lambda: step("grass"), -8), "step_crystal": (lambda: step("crystal"), -8)}
for _w in KNOCK:
    EFFECTS["slide_%d" % _w] = (lambda w=_w: slide(w), {1: -12, 2: -12, 3: -13, 4: -13}[_w])
    EFFECTS["push_%d" % _w] = (lambda w=_w: push(w), -7)
    for _t in (1, 2, 3):
        EFFECTS["bump_%d_%d" % (_w, _t)] = (lambda w=_w, t=_t: bump(w, t), -5)
for _k in ("Bronze", "Silver", "Gold"):
    EFFECTS["medal_" + _k.lower()] = (lambda k=_k: medal(k), -4)

LONG = {
    "theme": (music_theme, -22),
    "stage_1": (music_room, -25), "chase": (music_chase, -25), "stage_2": (music_shore, -25), "chase_2": (music_dog_chase, -25), "stage_3": (music_circus, -25), "chase_3": (music_gallop, -25), "stage_4": (music_museum, -25), "chase_4": (music_robot_chase, -25),
    "ambience_room": (lambda: ambience("room"), -38), "ambience_sea": (lambda: ambience("sea"), -35), "ambience_night": (lambda: ambience("night"), -36),
    "ambience_circus": (lambda: ambience("circus"), -37), "ambience_snow": (lambda: ambience("snow"), -36), "ambience_museum": (lambda: ambience("museum"), -37)}


def ffmpeg(*args, data=None):
    return subprocess.run(["ffmpeg", "-y", "-hide_banner", "-nostats", *args], input=data, capture_output=True, check=True)


def loudness(path):
    log = ffmpeg("-i", path, "-af", "ebur128", "-f", "null", "-").stderr.decode()
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", log)[-1])


def save(name):
    os.makedirs(os.path.join(AUDIO, "fx"), exist_ok=True)
    if name in EFFECTS:
        make, peak = EFFECTS[name]
        x = make()
        if not name.startswith(("slide", "drag")):
            # Graves que o alto-falante do celular não reproduz só gastariam volume
            x = sosfilt(butter(2, 90, "high", fs=RATE, output="sos"), x)
            x = fade_out(x, 0.01)
        x = x / np.abs(x).max() * 10 ** (peak / 20)
        wavfile.write(os.path.join(AUDIO, "fx", name + ".wav"), RATE, np.round(x * 32767).astype(np.int16))
        return name
    path = os.path.join(AUDIO, "music", name + ".ogg")
    make, target = LONG[name]
    x = make()
    x = x / np.abs(x).max() * 0.5
    channels = 1 if x.ndim == 1 else 2
    raw = x.astype("<f4").tobytes()
    source = ["-f", "f32le", "-ar", str(RATE), "-ac", str(channels), "-i", "-"]
    log = ffmpeg(*source, "-af", "ebur128", "-f", "null", "-", data=raw).stderr.decode()
    gain = target - float(re.findall(r"I:\s+(-?[\d.]+) LUFS", log)[-1])
    ffmpeg(*source, "-af", "volume=%.2fdB" % gain, "-c:a", "libvorbis", "-q:a", "4" if channels == 2 else "3", path, data=raw)
    return name


if __name__ == "__main__":
    names = [n for n in [*EFFECTS, *LONG] if len(sys.argv) == 1 or n.startswith(tuple(sys.argv[1:]))]
    with Pool(min(4, os.cpu_count() or 1)) as pool:
        for done in pool.imap_unordered(save, names):
            print(done)
