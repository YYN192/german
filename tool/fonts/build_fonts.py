#!/usr/bin/env python3
"""Builds Stufe's static font files from the variable Google Fonts sources.

Usage: .venv/bin/python tool/fonts/build_fonts.py SRC_DIR OUT_DIR [serif|newsreader]

SRC_DIR holds SourceSerif4[opsz,wght].ttf, SourceSerif4-Italic[opsz,wght].ttf,
SourceSans3[wght].ttf and SourceSans3-Italic[wght].ttf (from google/fonts,
ofl/). Needs fonttools (see docs/research/TYPOGRAPHY.md for the exact version).
Adobe's Source Sans 3 and Source Serif 4 both carry the Reserved Font Name
"Source" (it is in the name table of each file). Instanced and subset files are
modified versions, so they are renamed "Stufe Sans" and "Stufe Serif" (OFL 1.1,
section 3).
"""
import sys
from pathlib import Path

from fontTools.subset import Options, Subsetter, load_font, save_font
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

UNICODES = (
    "U+0020-007E,U+00A0-024F,U+0250-036F,U+0400-04FF,U+1E00-1EFF,"
    "U+2000-206F,U+20A0-20CF,U+2100-214F,U+2200-22FF,"
    "U+2190-21FF,U+25B6,U+2713"
)
# German only: Source Serif sets the learner's German, never IPA, arrows or
# Cyrillic (those come from Stufe Sans), so its subset is much smaller.
SERIF_UNICODES = (
    "U+0020-007E,U+00A0-017F,U+0300-036F,U+1E9E,U+2000-206F,U+20A0-20CF,U+2212"
)
FEATURES = ["smcp", "c2sc", "onum", "lnum", "tnum", "pnum", "case", "kern", "liga", "ss01"]


def parse_unicodes(spec):
    out = set()
    for part in spec.split(","):
        part = part.replace("U+", "")
        lo, _, hi = part.partition("-")
        out.update(range(int(lo, 16), int(hi or lo, 16) + 1))
    return sorted(out)


def build(src, axes, dst, rename=None, unicodes=UNICODES):
    font = TTFont(src)
    font = instantiateVariableFont(font, axes, inplace=False)
    if rename:
        for rec in font["name"].names:
            if rec.nameID in (1, 3, 4, 6, 16, 17, 25):
                if rec.nameID == 25:
                    rec.string = rename.replace(" ", "")
                elif rec.nameID == 3:
                    rec.string = f"{rename}-{dst.stem}"
                elif rec.nameID == 6:
                    rec.string = dst.stem.replace(" ", "")
                elif rec.nameID in (1, 16):
                    rec.string = rename
                elif rec.nameID == 4:
                    rec.string = dst.stem.replace("-", " ")
    opts = Options()
    opts.layout_features = FEATURES
    opts.name_IDs = ["*"]
    opts.name_languages = ["*"]
    opts.notdef_outline = True
    opts.hinting = False
    sub = Subsetter(opts)
    sub.populate(unicodes=parse_unicodes(unicodes))
    sub.subset(font)
    font.save(dst)
    print(dst.name, dst.stat().st_size)


def main():
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    serif = sys.argv[3] if len(sys.argv) > 3 else "serif"
    out.mkdir(parents=True, exist_ok=True)
    if serif == "newsreader":
        up, it = src / "newsreader_Newsreader[opsz,wght].ttf", src / "newsreader_Newsreader-Italic[opsz,wght].ttf"
        pre = "Newsreader"
    else:
        up, it = src / "sourceserif4_SourceSerif4[opsz,wght].ttf", src / "sourceserif4_SourceSerif4-Italic[opsz,wght].ttf"
        pre = "StufeSerif"
    name = None if serif == "newsreader" else "Stufe Serif"
    build(up, {"wght": 400, "opsz": 18}, out / f"{pre}Text-Regular.ttf", name, SERIF_UNICODES)
    build(it, {"wght": 400, "opsz": 18}, out / f"{pre}Text-Italic.ttf", name, SERIF_UNICODES)
    build(up, {"wght": 600, "opsz": 18}, out / f"{pre}Text-SemiBold.ttf", name, SERIF_UNICODES)
    build(up, {"wght": 500, "opsz": 60}, out / f"{pre}Display-Medium.ttf", name, SERIF_UNICODES)
    build(up, {"wght": 600, "opsz": 60}, out / f"{pre}Display-SemiBold.ttf", name, SERIF_UNICODES)
    if serif != "newsreader":
        s = src / "sourcesans3_SourceSans3[wght].ttf"
        si = src / "sourcesans3_SourceSans3-Italic[wght].ttf"
        build(s, {"wght": 400}, out / "StufeSans-Regular.ttf", "Stufe Sans")
        build(s, {"wght": 600}, out / "StufeSans-SemiBold.ttf", "Stufe Sans")
        build(si, {"wght": 400}, out / "StufeSans-Italic.ttf", "Stufe Sans")


main()
