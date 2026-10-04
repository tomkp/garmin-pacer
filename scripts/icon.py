"""Draws resources/drawables/launcher_icon.png, the field in miniature: a
value across the top and the bottom, two in the middle, between dotted
rules. Run it with `python3 scripts/icon.py` (it needs Pillow)."""
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 54  # the Forerunner 165's launcher icon
SCALE = 8  # drawn big and scaled down, for soft edges
DIM, WHITE = (52, 54, 58), (245, 246, 248)

big = SIZE * SCALE
image = Image.new("RGB", (big, big), (0, 0, 0))
draw = ImageDraw.Draw(image)


def dot(x, y, radius, colour):
    x, y, radius = x * SCALE, y * SCALE, radius * SCALE
    draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=colour)


# On a grid of 7, with small dim dots for the rules
centre = SIZE / 2
for column in (-1, 0, 1):
    dot(centre + column * 7, centre - 14, 2.2, WHITE)
    dot(centre + column * 7, centre + 14, 2.2, WHITE)
for column in (-3, -2, 2, 3):
    dot(centre + column * 7, centre, 2.2, WHITE)
for column in range(-3, 4):
    dot(centre + column * 7, centre - 7, 1.2, DIM)
    dot(centre + column * 7, centre + 7, 1.2, DIM)
dot(centre, centre, 1.2, DIM)

out = Path(__file__).resolve().parent.parent / "resources/drawables/launcher_icon.png"
image.resize((SIZE, SIZE), Image.LANCZOS).save(out)
print(f"Drew {out}")
