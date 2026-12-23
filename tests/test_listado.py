"""Lo que se afirma del cartucho, comprobado contra sus bytes y su listado."""

import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import basic  # noqa: E402
import formatos as F  # noqa: E402
from fisica import ANG, SENO  # noqa: E402
from programa import LINEAS  # noqa: E402

INS, ASM = {}, ""
with open(os.path.join(RAIZ, "src", "superbilliards.asm"), encoding="utf-8") as _f:
    ASM = _f.read()
for _ln in ASM.splitlines():
    _g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", _ln)
    if _g and not _g.group(1).startswith("def"):
        INS[int(_g.group(2), 16)] = re.sub(r"\s+", " ", _g.group(1)).strip()

PROGRAMA = {n: s for _, _, n, s in basic.lineas(F.B)}


def quien(texto):
    return sorted(a for a, i in INS.items() if texto in i)


class Cartucho(unittest.TestCase):
    def test_cabecera(self):
        self.assertEqual(F.B(0x8000, 16), b"AB\0\0\x10\x80\0\0\x4A\x95" + bytes(6))
        self.assertEqual(len(F.ROM.b), 8192)

    def test_ordenes(self):
        o = dict(F.ordenes())
        self.assertEqual(list(o), ["SYSI", "FIELDI", "SHOT", "TARGET", "PLACEQ", "SCRTCH", "POCKET", "CLRBL", "SCRI", "STRSET",
                                   "JOY", "TRIG", "SOFF", "RES"])
        self.assertEqual(o["RES"], 0)
        for a in o.values():
            self.assertTrue(a == 0 or a in INS)

    def test_no_hay_saltos_indirectos(self):
        self.assertEqual(quien("jp (hl)") + quien("jp (ix)") + quien("jp (iy)"), [])

    def test_lo_que_nadie_llama(self):
        for n in ("guarda_pos2_j", "vel2_de_j", "guarda_vel2_j", "signo_2", "se_tocan_i"):
            self.assertEqual(quien(n), [], n)


class Basic(unittest.TestCase):
    def test_el_programa_entero(self):
        ls = basic.lineas(F.B)
        self.assertEqual([n for _, _, n, _ in ls], list(range(100, 721, 10)))
        self.assertEqual((ls[0][0], ls[-1][1]), (0x954B, 0x9FFB))
        self.assertEqual(sorted(LINEAS), sorted(PROGRAMA))
        self.assertEqual(sum(sig - a for a, sig, _, _ in ls), 2736)

    def test_todas_las_ordenes_se_usan(self):
        t = " ".join(PROGRAMA.values())
        for n, _ in F.ordenes():
            self.assertIn("_" + n, t)

    def test_esta_en_el_asm(self):
        for n in PROGRAMA:
            self.assertIn("DATA_basic_%d:" % n, ASM)

    def test_el_premio_se_ensena_multiplicado_y_se_suma_sin_multiplicar(self):
        self.assertIn('"+"FNV$(BO*LV)', PROGRAMA[490])
        self.assertTrue(PROGRAMA[500].endswith("ZC(PL)=ZC(PL)+S*LV+BO"))

    def test_v_es_entera_y_un_error_reinicia(self):
        self.assertIn("DEFINT A-Y", PROGRAMA[100])
        self.assertIn("ON ERROR GOTO 720", PROGRAMA[100])
        self.assertIn("V=VAL(V$)", PROGRAMA[240])
        self.assertEqual(PROGRAMA[720], "_RES")

    def test_textos(self):
        for n, t, _, _ in F.TEXTOS:
            self.assertIn(t.split("(C)")[-1], PROGRAMA[n])


class Datos(unittest.TestCase):
    def test_acaban_donde_deben(self):
        self.assertEqual((F.casillas()[1], F.mesa()[1]), (0x8A04, 0x8B3F))
        self.assertEqual((len(F.casillas()[0]), len(F.mesa()[0])), (30, 608))

    def test_tablas_de_cuentas(self):
        self.assertEqual((len(ANG), max(ANG), len(SENO), SENO[0], SENO[64]), (256, 32, 65, 0, 255))

    def test_bolas(self):
        self.assertEqual(F.BOLAS, [(0, 0), (75, 115), (49, 115), (62, 123), (49, 99), (49, 131), (62, 107)])


if __name__ == "__main__":
    unittest.main()
