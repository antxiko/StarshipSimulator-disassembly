#!/usr/bin/env python3
"""Del titulo al primer combate, con F1 a F5; y lo justo para montar cada escena: sus variables salen del listado."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402


class Partida:
    def __init__(self, dificultad=1, ve=None, hasta=0xA362):
        m = self.m = Maquina()
        self.ve = None
        m.hasta(0xACC3, tope=6000)
        m.cuadros(30)
        m.pulsa("f%d" % dificultad)
        self.hasta(0xB396)
        m.pulsa()
        self.ve = ve(m) if ve else None
        self.hasta(hasta)

    def b(self, a):
        return self.m.mem[a]

    def w(self, a, v=None):
        m = self.m.mem
        if v is not None:
            m[a], m[a + 1] = v & 255, v >> 8
        return m[a] | m[a + 1] << 8

    def cuadros(self, n):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()

    def hasta(self, a, tope=9000):
        for _ in range(tope):
            if self.m.hasta(a, tope=1) == a:
                return
            if self.ve:
                self.ve()
        raise AssertionError("no llega a %04X" % a)

    def un_enemigo(self, lejos=0x0300, escudos=40):
        """Solo el primero, justo delante: a LEJOS de ti en X, que es hacia donde apunta un rumbo de cero."""
        m = self.m.mem
        m[0xC1F7], m[0xC183], m[0xC1F6] = 0, 1, 0xFF
        self.w(0xC1B7, self.w(0xC1B5) + lejos)
        self.w(0xC1C3, self.w(0xC1C1))
        self.w(0xC21E, self.w(0xC21C))
        for k in range(4):
            m[0xD124 - 4 + k] = escudos
        self.w(0xC155, 0xFFFF)
        self.apunta()

    def apunta(self):
        """El morro, hacia donde el juego ha calculado que esta el primer enemigo (C16C y C178)."""
        m = self.m.mem
        m[0xC13F], m[0xC145] = m[0xC16C], m[0xC178]
        m[0xC4DF] = m[0xC4D6] = 0
