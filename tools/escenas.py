#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Cada escena se monta escribiendo en la memoria las variables que dice el listado, y luego
corre el juego. Los bichos se dibujan de las tablas de la ROM. Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))



def portada():
    m = Maquina()
    m.hasta(0xACC3, tope=6000)
    m.cuadros(60)
    png(m, "portada")


def hangar():
    """Con F1, lo que pasa hasta el primer combate."""
    t = []

    def ve(m):
        c = Cinta(m, 3)
        t.append(c)
        return c
    J.Partida(1, ve)
    gif(t[0].t, "hangar")


def _vueltas(p, n, teclas=(), cada=0, apunta=True):
    """N vueltas del juego, con el morro puesto hacia el enemigo; con CADA, aprieta TECLAS una vuelta de cada tantas."""
    for q in range(n):
        p.m.pulsa(*(teclas if cada and q % cada == 0 else ()))
        p.hasta(0xA362)
        if apunta and p.b(0xC1F6):
            p.apunta()
        if not p.b(0xC1F6):
            break
    p.m.pulsa()


def cabina():
    p = J.Partida(1)
    p.un_enemigo(0x180)
    _vueltas(p, 6)
    p.m.mem[0xC73C] = 3
    _vueltas(p, 4)
    png(p.m, "cabina")


def combate():
    p = J.Partida(1)
    p.un_enemigo(0x180, 20)
    p.ve = Cinta(p.m, 2)
    _vueltas(p, 60, ("espacio",), 2)
    print("combate: enemigo", p.b(0xC1F6), [p.b(0xD120 + i) for i in range(4)])
    p.cuadros(60)
    gif(p.ve.t, "combate")


def torpedo():
    p = J.Partida(1)
    p.un_enemigo(0x180, 20)
    p.ve = Cinta(p.m, 2)
    _vueltas(p, 40, ("d",), 8)
    print("torpedo: enemigo", p.b(0xC1F6), [p.b(0xD120 + i) for i in range(4)])
    p.cuadros(40)
    gif(p.ve.t, "torpedo")


def _dispara(p):
    """Un disparo del enemigo, en marcha: el sitio 1 de los cuatro."""
    m = p.m.mem
    m[0xC1A0], m[0xC1A4] = 0xFF, 0x24
    m[0xC2B3], m[0xC2BD] = m[0xC2AD], m[0xC2B7]


def te_dan():
    p = J.Partida(3)
    p.un_enemigo(0x300)
    _vueltas(p, 3)
    p.ve = Cinta(p.m, 2)
    for _ in range(3):
        _dispara(p)
        _vueltas(p, 42)
    gif(p.ve.t, "te-dan")


def bomba():
    p = J.Partida(1)
    p.un_enemigo(0x100, 30)
    _vueltas(p, 3)
    p.ve = Cinta(p.m, 2)
    _vueltas(p, 24, ("bs",), 20)
    print("bomba: enemigo", p.b(0xC1F6), p.b(0xC659))
    gif(p.ve.t, "bomba")


def salto():
    p = J.Partida(1)
    p.cuadros(30)
    p.ve = Cinta(p.m, 2)
    p.m.pulsa("f5")
    p.hasta(0xA5C0)
    p.m.pulsa()
    p.hasta(0xA362)
    p.cuadros(30)
    gif(p.ve.t, "salto")


def finales():
    p = J.Partida(1)
    p.un_enemigo(0x100, 1)
    p.m.mem[0xC1AE] = 1                                                      # el ultimo combate
    _vueltas_hasta(p, 0xBCE0, ("espacio",))
    png(p.m, "ganas")
    p = J.Partida(1)
    p.un_enemigo(0x200)
    for k in range(4):                                                       # los cuatro escudos, averiados y sin nada
        p.m.mem[0xC78C + k] = 9
        p.w(0xC638 + 2 * k, 0)
    _vueltas(p, 2)
    _dispara(p)
    _vueltas_hasta(p, 0xBCE0, ())
    png(p.m, "pierdes")


def _vueltas_hasta(p, a, teclas):
    for q in range(4000):
        if q % 30 == 0:
            p.m.pulsa(*teclas)
        if q % 30 == 15:
            p.m.pulsa()
        r = p.m.hasta(a, 0xA362, tope=3)
        if r == a:
            p.m.pulsa()
            p.m.cuadros(20)
            return
        if r == 0xA362 and p.b(0xC1F6):
            p.apunta()
    raise AssertionError("no llega a %04X" % a)


def naves():
    """El enemigo, por sus ocho lados y a cuatro distancias: los dibujos que elige la rutina 9C47."""
    from maquina import ROM
    m = Maquina()
    m.hasta(0xACC3, tope=6000)
    d = bytes(m.mem[0xC7BE:0xCDDE])
    e, h = 3, Image.new("RGB", (8 * 36 * 3, 4 * 20 * 3))

    def pon(n, x, y):
        b = d[32 * n:32 * n + 32]
        for j in range(16):
            w = b[j] << 8 | b[16 + j]
            for i in range(16):
                if w >> (15 - i) & 1:
                    h.paste((255, 255, 255), ((x + i) * e, (y + j) * e, (x + i) * e + e, (y + j) * e + e))
    for k in range(8):
        if k in (0, 4):                                                      # de costado, en dos trozos
            pon((0x10, 0x15)[k == 4], k * 36 + 2, 2)
            pon((0x10, 0x15)[k == 4] + 1, k * 36 + 18, 2)
        else:
            pon(ROM[0x1C80 + k], k * 36 + 10, 2)
        pon(ROM[0x1C9A + k], k * 36 + 10, 22)
        if k < 4:
            pon(ROM[0x1CB4 + k], k * 72 + 28, 42)
    pon(0x21, 4 * 36, 62)
    h.save(os.path.join(CAR, "naves.png"))


def sonidos():
    def pide(nombre, n, cuadros, antes=None):
        p = J.Partida(1)
        p.un_enemigo(0x3000)
        if antes:
            antes(p)
        p.m.sonidos()

        def corre():
            p.cuadros(3)
            ruido(p.m, n)
            p.cuadros(cuadros)
        graba(p.m, nombre, corre)

    def ruido(m, n):
        """Lo que hace la rutina BDDE: la voz, su cuenta y su rutina, de la tabla BE18."""
        from maquina import ROM
        v, dura, cada, lo, hi = ROM[0x3E18 + 5 * n:][:5]
        a = (0xEB46, 0xEB4C, 0xEB52)[v]
        m.mem[a], m.mem[a + 1], m.mem[a + 2], m.mem[a + 3], m.mem[a + 4] = dura, 1, cada, lo, hi
    pide("motor", 0, 120, lambda p: p.m.mem.__setitem__(0xC636, 8))
    for nom, n, q in (("rayo", 6, 60), ("torpedo", 7, 80), ("bomba", 4, 80), ("ledas", 1, 60), ("destruido", 2, 80), ("tedan", 3, 60), ("escudo", 5, 60), ("cargando", 9, 90), ("arreglando", 11, 60), ("sinusar", 8, 60)):
        pide(nom, n, q)


if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in (sys.argv[3:] or ["portada", "hangar", "cabina", "combate", "torpedo", "te_dan", "bomba", "salto", "finales", "naves", "sonidos"]):
        globals()[f]()
