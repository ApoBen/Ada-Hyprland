#!/usr/bin/python3
"""Piksel imleç seti. Aşağıdaki çizimleri değiştirip çalıştır: python3 uret.py   ("o" iç, "+" gri; kenar kendiliğinden. Renkler RENK'te)
Burada çizilmeyen nadir şekiller Bibata'dan gelir."""
import os, shutil, struct, sys
from pathlib import Path

KOK = Path(__file__).resolve().parent
ORNEK = Path("/usr/share/icons/Bibata-Modern-Classic/cursors")  # imleç adlarının listesi
RENK = {"o": 0xFF000000, "+": 0xFF9A9A9A, "x": 0xFFEF6B6B, "#": 0xFFFFFFFF}

OK = """
o
oo
ooo
oooo
ooooo
oooooo
oooo
o oo
   o"""
EL = """
 oo
 oo
 oo
 oo+o+o
 oo+o+oo
oooooooo
oooooooo
 ooooooo
  ooooo"""
AVUC = """
  o+o+o
  o+o+o+
  o+o+o+o
  ooooooo
oooooooo
oooooooo
 ooooooo
  ooooo"""
YUMRUK = """
  o+o+o
 oo+o+o+o
oooooooo
oooooooo
 ooooooo
  ooooo"""
YAZI = """
oo oo
  o
  o
  o
  o
  o
oo oo"""
YATAY = """
  o   o
 oo   oo
ooooooooo
 oo   oo
  o   o"""
CAPRAZ = """
oooo
ooo
oooo
o ooo
   ooo o
    oooo
     ooo
    oooo"""
ARTI = """
   o
   o

oo   oo

   o
   o"""
YASAK = """
  xxxx
 xoooox
xoxoooox
xooxooox
xoooxoox
xooooxox
 xoooox
  xxxx"""


def nokta(cizim, dx=0, dy=0):
    satirlar = cizim.split("\n")[1:]
    return {(x + dx, y + dy): c for y, s in enumerate(satirlar) for x, c in enumerate(s) if c != " "}


def cevir(p):   # x <-> y
    return {(y, x): c for (x, y), c in p.items()}


def ayna(p):
    g = max(x for x, _ in p)
    return {(g - x, y): c for (x, y), c in p.items()}


def halka(n, dx=0, dy=0, kalin=2, ara=4):   # dönen kareler
    yol = [(0, 0), (1, 0), (2, 0), (2, 1), (2, 2), (1, 2), (0, 2), (0, 1)]
    p = {}
    for i, (a, b) in enumerate(yol):
        yas = (n - i) % 8
        if yas < 4:
            for u in range(kalin):
                for v in range(kalin):
                    p[a * ara + u + dx, b * ara + v + dy] = "o" if yas < 2 else "+"
    return p


def orta(p):
    return (max(x for x, _ in p) + 1) / 2, (max(y for _, y in p) + 1) / 2


yatay, capraz = nokta(YATAY), nokta(CAPRAZ)
dikey = cevir(yatay)
hepsi = {**{(x, y + 2): c for (x, y), c in yatay.items()}, **{(x + 2, y): c for (x, y), c in dikey.items()}}
SET = {  # ad: (kareler, sıcak nokta)
    "default": ([nokta(OK)], (0, 0)),
    "pointer": ([nokta(EL)], (2, 0)),
    "grab": ([nokta(AVUC)], (4, 4)),
    "grabbing": ([nokta(YUMRUK)], (4, 2)),
    "text": ([nokta(YAZI)], (2.5, 3.5)),
    "crosshair": ([nokta(ARTI)], (3.5, 3.5)),
    "not-allowed": ([nokta(YASAK)], (4, 4)),
    "wait": ([halka(n) for n in range(8)], (5, 5)),
    "progress": ([{**halka(n, 7, 6, 1, 3), **nokta(OK)} for n in range(8)], (0, 0)),
    "ew-resize": ([yatay], orta(yatay)),
    "ns-resize": ([dikey], orta(dikey)),
    "nwse-resize": ([capraz], orta(capraz)),
    "nesw-resize": ([ayna(capraz)], orta(capraz)),
    "all-scroll": ([hepsi], orta(hepsi)),
}


def resim(p, kat):
    """Kenarı ekler, kat kat büyütür: (genişlik, yükseklik, pikseller)"""
    p = {(x + 1, y + 1): c for (x, y), c in p.items()}
    for x, y in list(p):
        for k in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            p.setdefault(k, "#")
    g, yk = max(x for x, _ in p) + 1, max(y for _, y in p) + 1
    return g * kat, yk * kat, [RENK[p[x // kat, y // kat]] if (x // kat, y // kat) in p else 0 for y in range(yk * kat) for x in range(g * kat)]


def xcursor(kareler, sicak):
    parca = []
    for kat in (2, 3, 4):  # 24, 36, 48 boyutları
        for p in kareler:
            g, y, pik = resim(p, kat)
            sx, sy = (min(int((s + 1) * kat), u - 1) for s, u in zip(sicak, (g, y)))
            parca.append((kat * 12, struct.pack("<9I", 36, 0xFFFD0002, kat * 12, 1, g, y, sx, sy, 90) + struct.pack(f"<{len(pik)}I", *pik)))
    yer, bas, govde = 16 + 12 * len(parca), struct.pack("<4s3I", b"Xcur", 16, 0x10000, len(parca)), b""
    for boy, d in parca:
        bas += struct.pack("<3I", 0xFFFD0002, boy, yer + len(govde))
        govde += d
    return bas + govde


def main():
    hedef = KOK / "cursors"
    shutil.rmtree(hedef, ignore_errors=True)
    hedef.mkdir()
    for ad, (kareler, sicak) in SET.items():
        (hedef / ad).write_bytes(xcursor(kareler, sicak))
        asil = (ORNEK / ad).resolve()
        for d in ORNEK.iterdir():  # aynı şeklin diğer adları (left_ptr, hand2, ...)
            if d.name not in SET and d.resolve() == asil:
                (hedef / d.name).symlink_to(ad)
    (KOK / "index.theme").write_text("[Icon Theme]\nName=Piksel\nComment=Piksel imleç\nInherits=Bibata-Modern-Classic\n")
    print(len(list(hedef.iterdir())), "imleç adı")


if __name__ == "__main__":
    main()
