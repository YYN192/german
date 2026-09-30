"""Draws the Stufe app icon: three ascending blocks (der, die, das).

Run: python3 tool/make_icon.py  (needs Pillow), then
     dart run flutter_launcher_icons
Colours are the light-theme gender tokens from lib/core/theme/stufe_tokens.dart.
"""
from PIL import Image, ImageDraw

SIZE = 1024
PAPER = (250, 246, 238, 255)   # paper
DER = (31, 90, 166, 255)       # der
DIE = (179, 38, 30, 255)       # die
DAS = (43, 116, 50, 255)       # das


def steps(draw, box):
    """A three-step staircase rising left to right inside box.

    The blocks touch, so the silhouette reads as stairs (die Stufe), not as
    a bar chart; only the outer top corners are rounded.
    """
    x0, y0, x1, y1 = box
    w = (x1 - x0) / 3
    radius = int(w * 0.12)
    for i, colour in enumerate([DER, DIE, DAS]):
        height = (y1 - y0) * (i + 1) / 3
        left = x0 + i * w
        top = y1 - height
        draw.rounded_rectangle(
            [left, top, left + w, y1],
            radius=radius,
            fill=colour,
            corners=(True, True, False, False),
        )
        # Square off the inner joins so the steps sit flush.
        if i > 0:
            draw.rectangle([left, top + radius, left + radius, y1], fill=colour)


def full_icon(path):
    img = Image.new('RGBA', (SIZE, SIZE), PAPER)
    d = ImageDraw.Draw(img)
    m = SIZE * 0.2
    steps(d, (m, m, SIZE - m, SIZE - m))
    img.save(path)


def foreground(path):
    # Adaptive icons: keep the mark inside the central 66% safe zone.
    img = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    m = SIZE * 0.3
    steps(d, (m, m, SIZE - m, SIZE - m))
    img.save(path)


if __name__ == '__main__':
    full_icon('assets/icon/icon.png')
    foreground('assets/icon/icon_foreground.png')
    print('wrote assets/icon/icon.png and icon_foreground.png')
