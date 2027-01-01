"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "starshipsim.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "starshipsim.asm"), lee("src", "starshipsim.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "0e5062bb18b4a6fb93a89318772928874dd4d6ea")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x4000)
        for k, a, b in json.loads(lee("work", "starshipsim.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x8000:b - 0x8000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x8000:b - 0x8000]), hex(a))
            dueno[a - 0x8000:b - 0x8000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_la_cabina_empaquetada(self):
        """Lo que dicen las cuentas gasta justo los dibujos que hay hasta el mapa de los sprites."""
        i, d, casillas = 0x3F6, 0x866, 0
        while ROM[i]:
            c = ROM[i]
            casillas += c & 0x7F
            d += 1 if c < 0x80 else c - 0x80
            i += 1
        self.assertEqual((0x8000 + d, casillas), (0x9023, 768 * 8))

    def test_los_senos(self):
        import math
        for k in range(63):
            self.assertLessEqual(abs(ROM[0x2257 + k] - 127 * math.sin(k * math.pi / 128)), 1.5, k)


if __name__ == "__main__":
    unittest.main()
