"""Paint the Christmas edition wallpaper over the Aero one: Santa hats on the
bubble pets, fairy lights, a snow blanket and falling snow.

Usage: python3 make-wallpaper.py <aero wallpaper> <output.jpg>
"""
import random, math, sys
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

SRC, OUT = sys.argv[1], sys.argv[2]
W, H = 1600, 900
S = W / 686  # source -> output scale
random.seed(25)

base = Image.open(SRC).convert('RGB').resize((W, H), Image.LANCZOS)
base = base.filter(ImageFilter.UnsharpMask(radius=1.2, percent=25, threshold=3))

# wintry grade: a bit cooler and brighter
r, g, b = base.split()
r = r.point(lambda v: int(v * 0.93))
b = b.point(lambda v: min(255, int(v * 1.06 + 8)))
base = Image.merge('RGB', (r, g, b))
base = ImageEnhance.Brightness(base).enhance(1.04)
img = base.convert('RGBA')

def layer():
    return Image.new('RGBA', (W, H), (0, 0, 0, 0))

# snow blanket over the grass at the bottom
snow = layer()
d = ImageDraw.Draw(snow)
pts = [(0, H)]
for x in range(0, W + 40, 40):
    y = 800 + 18 * math.sin(x / 140) + 10 * math.sin(x / 47 + 1) + random.uniform(-4, 4)
    pts.append((x, y))
pts.append((W, H))
d.polygon(pts, fill=(245, 250, 255, 235))
snow = snow.filter(ImageFilter.GaussianBlur(3))
# soft blue shade near the snow line
shade = layer()
ImageDraw.Draw(shade).polygon([(x, y + 14) for x, y in pts[1:-1]] + [(W, H), (0, H)], fill=(200, 222, 245, 120))
shade = shade.filter(ImageFilter.GaussianBlur(10))
img = Image.alpha_composite(img, snow)
img = Image.alpha_composite(img, shade)

# fairy lights garland across the top
lights = layer()
glow = layer()
dl, dg = ImageDraw.Draw(lights), ImageDraw.Draw(glow)
cols = [(255, 70, 80), (90, 220, 120), (255, 210, 80), (90, 190, 255), (255, 130, 220)]
for seg in range(4):
    x0, x1 = seg * W / 4, (seg + 1) * W / 4
    wire = [(x0 + (x1 - x0) * u / 40, 18 + 55 * math.sin(math.pi * u / 40)) for u in range(41)]
    dl.line(wire, fill=(40, 70, 60, 200), width=3)
    for i in range(1, 9):
        x, y = wire[i * 40 // 9]
        c = cols[(seg * 9 + i) % len(cols)]
        dg.ellipse([x - 18, y - 6, x + 18, y + 30], fill=c + (150,))
        dl.rounded_rectangle([x - 5, y + 2, x + 5, y + 20], radius=5, fill=c + (255,))
        dl.ellipse([x - 2, y + 5, x + 1, y + 10], fill=(255, 255, 255, 200))
img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(9)))
img = Image.alpha_composite(img, lights)

# santa hats (positions in source-pixel coords), drawn 4x then downscaled
def _gradient(size, top, bottom, angle=0):
    """RGBA gradient image from top to bottom color, rotated by angle degrees."""
    w, h = size
    g = Image.linear_gradient('L').resize((w, h))
    if angle:
        g = g.rotate(angle, resample=Image.BICUBIC, expand=False, fillcolor=255)
    return Image.composite(Image.new('RGBA', size, bottom), Image.new('RGBA', size, top), g)


def _paint(dst, mask, src):
    """Paint src onto dst through an L mask."""
    dst.alpha_composite(Image.composite(src, Image.new('RGBA', dst.size, (0, 0, 0, 0)), mask))


def _fur(size, mask, k):
    """Fluffy white fur: soft blue-grey shading plus speckled texture, clipped to mask."""
    fur = _gradient(size, (255, 255, 255, 255), (228, 236, 246, 255))
    noise = Image.effect_noise(size, 40).filter(ImageFilter.GaussianBlur(k * 0.6))
    shade = Image.new('RGBA', size, (170, 190, 215, 255))
    fur = Image.composite(shade, fur, noise.point(lambda v: max(0, v - 150) * 2))
    return fur, mask


def santa_hat(cx, by, w, h, tilt, flop):
    k = 4
    hw, hh = int(w * 2.2), int(h * 2.0)
    size = (hw * k, hh * k)
    hat = Image.new('RGBA', size, (0, 0, 0, 0))
    ox, oy = (hw - w) / 2, hh - h * 0.35
    P = lambda x, y: ((ox + x) * k, (oy + y) * k)
    lw = max(2, int(k * w / 40))
    outline = (110, 10, 22, 255)
    # red velvet cone with a floppy tip
    tipx, tipy = w * (0.5 + flop), -h * 0.85
    cone = [P(0, 0)]
    for t in range(1, 20):
        u = t / 20
        cone.append(P(0 + (tipx - 0) * u + math.sin(u * math.pi) * -w * 0.08, -h * 0.9 * math.sin(u * math.pi / 2) ** 1.2))
    cone += [P(tipx, tipy)]
    for t in range(19, 0, -1):
        u = t / 20
        cone.append(P(w + (tipx - w) * u + math.sin(u * math.pi) * w * 0.12, -h * 0.75 * math.sin(u * math.pi / 2) ** 1.4))
    cone.append(P(w, 0))
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).polygon(cone, fill=255)
    _paint(hat, m, _gradient(size, (238, 52, 66, 255), (140, 8, 24, 255), angle=-25))
    # soft fold shadow on the right and a glossy Aero shine streak on the left
    fold = Image.new('L', size, 0)
    ImageDraw.Draw(fold).polygon([P(w * 0.62, 0), P(tipx * 0.92, tipy * 0.7), P(w * 1.05, 0)], fill=110)
    fold = Image.composite(fold.filter(ImageFilter.GaussianBlur(k * w / 14)), Image.new('L', size, 0), m)
    _paint(hat, fold, Image.new('RGBA', size, (90, 0, 12, 255)))
    shine = Image.new('L', size, 0)
    ImageDraw.Draw(shine).line([P(w * 0.2, -h * 0.08), P(w * 0.32, -h * 0.45), P(tipx * 0.7, tipy * 0.82)], fill=210, width=int(k * w / 9), joint='curve')
    shine = Image.composite(shine.filter(ImageFilter.GaussianBlur(k * w / 30)), Image.new('L', size, 0), m)
    _paint(hat, shine, Image.new('RGBA', size, (255, 190, 195, 255)))
    ImageDraw.Draw(hat).line(cone + [cone[0]], fill=outline, width=lw, joint='curve')
    # fluffy fur band with a bumpy outline
    band = h * 0.24
    m = Image.new('L', size, 0)
    dm = ImageDraw.Draw(m)
    dm.rounded_rectangle([P(-w * 0.08, -band * 0.5), P(w * 1.08, band * 0.5)], radius=band * 0.5 * k, fill=255)
    n = 16
    for i in range(n + 1):
        bx = -w * 0.06 + (w * 1.12) * i / n
        for by_ in (-band * 0.5, band * 0.5):
            r = band * 0.13
            dm.ellipse([P(bx - r, by_ - r), P(bx + r, by_ + r)], fill=255)
    fur, _ = _fur(size, m, k)
    edge = m.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.MaxFilter(3))
    _paint(hat, m, fur)
    _paint(hat, edge, Image.new('RGBA', size, (175, 190, 212, 255)))
    # pompom: fluffy ball with a highlight
    pr = h * 0.17
    m = Image.new('L', size, 0)
    dm = ImageDraw.Draw(m)
    dm.ellipse([P(tipx - pr, tipy - pr), P(tipx + pr, tipy + pr)], fill=255)
    for i in range(20):
        a_ = i * math.pi / 10
        qx, qy = tipx + pr * 0.95 * math.cos(a_), tipy + pr * 0.95 * math.sin(a_)
        dm.ellipse([P(qx - pr * 0.13, qy - pr * 0.13), P(qx + pr * 0.13, qy + pr * 0.13)], fill=255)
    fur, _ = _fur(size, m, k)
    _paint(hat, m, fur)
    _paint(hat, m.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.MaxFilter(3)), Image.new('RGBA', size, (175, 190, 212, 255)))
    hl = Image.new('L', size, 0)
    ImageDraw.Draw(hl).ellipse([P(tipx - pr * 0.6, tipy - pr * 0.65), P(tipx - pr * 0.05, tipy - pr * 0.15)], fill=200)
    _paint(hat, hl.filter(ImageFilter.GaussianBlur(k * pr / 6)), Image.new('RGBA', size, (255, 255, 255, 255)))
    hat = hat.resize((hw, hh), Image.LANCZOS).rotate(tilt, resample=Image.BICUBIC, expand=True)
    sh = Image.new('RGBA', hat.size, (0, 0, 0, 0))
    sh.putalpha(hat.getchannel('A').point(lambda a: a // 3))
    sh = sh.filter(ImageFilter.GaussianBlur(4))
    x = int(cx - hat.width / 2)
    y = int(by - hat.height + (hh - oy) + 0)
    return hat, sh, (x, y)

# (center x, band y, width, height, tilt deg, tip flop) in source coords
hats = [
    (188, 101, 36, 30, 10, 0.55),    # headphone cat
    (410, 68, 36, 30, -6, 0.6),    # chihuahua
    (574, 47, 34, 28, 10, 0.55),   # pug
    (465, 236, 122, 84, 6, 0.6),   # big kitten
]
for cx, by, w, h, tilt, flop in hats:
    hat, sh, (x, y) = santa_hat(cx * S, by * S, w * S, h * S, tilt, flop)
    img.alpha_composite(sh, (x + 4, y + 6))
    img.alpha_composite(hat, (x, y))

# falling snow, three depths
for size, n, blur, alpha in [(2, 500, 0.6, 170), (4, 220, 1.2, 210), (8, 45, 3, 200)]:
    fl = layer()
    d = ImageDraw.Draw(fl)
    for _ in range(n):
        x, y = random.uniform(0, W), random.uniform(0, H)
        s = size * random.uniform(0.6, 1.3)
        d.ellipse([x - s, y - s, x + s, y + s], fill=(255, 255, 255, alpha))
    img = Image.alpha_composite(img, fl.filter(ImageFilter.GaussianBlur(blur)))

# a few sparkly snowflake stars
sp = layer()
d = ImageDraw.Draw(sp)
for _ in range(14):
    x, y, s = random.uniform(40, W - 40), random.uniform(90, 650), random.uniform(8, 16)
    for a in range(3):
        ang = a * math.pi / 3
        dx, dy = s * math.cos(ang), s * math.sin(ang)
        d.line([(x - dx, y - dy), (x + dx, y + dy)], fill=(255, 255, 255, 230), width=2)
img = Image.alpha_composite(img, sp.filter(ImageFilter.GaussianBlur(0.7)))

img.convert('RGB').save(OUT, quality=92)
