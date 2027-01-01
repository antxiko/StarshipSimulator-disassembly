"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_la_dificultad(self):
        for n in (1, 3, 5):
            p = J.Partida(n)
            self.assertEqual((p.b(0xC62D), p.b(0xC1AE)), (n, 4 * n))

    def test_delante_y_a_su_distancia(self):
        """Puesto a 0300h en X, el juego lo ve en el centro y calcula esa distancia."""
        p = J.Partida(1)
        p.un_enemigo(0x300)
        for _ in range(4):
            p.hasta(0xA362)
            p.apunta()
        self.assertEqual(p.b(0xC2AD), 0)
        self.assertLess(abs(p.w(0xC153) - 0x300), 0x60)


if __name__ == "__main__":
    unittest.main()
