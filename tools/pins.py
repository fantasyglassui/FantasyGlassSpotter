"""Fantasy Glass Spotter's map markers, in the Fantasy Glass family style: a dark glass disc with a
bright rim (tinted in the game: by the mob's mark, its rank, or the node's kind), a shine across the
top, and a soft shadow.

    python3 tools/pins.py        (needs: pip install cairosvg pillow)

Writes FantasyGlassSpotter/Media/Pins/*.tga (64 px):
  base        the shadow and the glass disc (not tinted)
  rim         the ring and its shine (white, tinted in the game)
  rim_elite   the ring with a crown on top, for elites
  rim_rare    the ring with two sparkles, for rares
  rim_diamond a diamond rim, for ore (so it differs from herbs by shape, not only colour)
  rim_square  a square rim, for chests
  mask        the disc's inside, to round item icons
  gem         a small cut gem: the mark for mobs you haven't marked
  glow        a soft halo for tracked mobs (drawn additive)
"""
import io, math, os

S = 64
C = 32, 31          # the disc's centre (a little high, for the shadow)
R = 24              # the disc's radius
OUT = "#1b1d2b"
GOLD, GOLD_D = "#e9b64a", "#c58f2c"
BLUE, BLUE_D = "#5aa8f0", "#3a78c8"
WHITE, WHITE_D = "#eceef7", "#cdd1e4"

def doc(body, defs=""):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{S}" height="{S}" viewBox="0 0 {S} {S}">'
            f'<defs>{defs}</defs>{body}</svg>')

def base():
    cx, cy = C
    defs = ('<radialGradient id="g" cx="0.42" cy="0.36" r="0.75">'
            '<stop offset="0" stop-color="#3a3354"/><stop offset="0.6" stop-color="#211d33"/>'
            '<stop offset="1" stop-color="#121220"/></radialGradient>'
            '<filter id="b" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2.2"/></filter>')
    body = (f'<ellipse cx="{cx}" cy="{cy + 3}" rx="{R + 1}" ry="{R}" fill="#000" opacity="0.55" filter="url(#b)"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#g)" opacity="0.94"/>')
    return doc(body, defs)

def ring(extra=""):
    """the ring: white (tinted in the game), outlined dark inside and out, with a shine"""
    cx, cy = C
    defs = ('<linearGradient id="r" x1="0" y1="0" x2="0" y2="1">'
            '<stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#b9bccb"/></linearGradient>')
    shine_r = R - 6
    a0, a1 = math.radians(200), math.radians(290)
    x0, y0 = cx + shine_r * math.cos(a0), cy + shine_r * math.sin(a0)
    x1, y1 = cx + shine_r * math.cos(a1), cy + shine_r * math.sin(a1)
    body = (f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="none" stroke="{OUT}" stroke-width="7"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="none" stroke="url(#r)" stroke-width="3.6"/>'
            f'<path d="M{x0:.1f},{y0:.1f} A{shine_r},{shine_r} 0 0 1 {x1:.1f},{y1:.1f}" fill="none" '
            f'stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" opacity="0.55"/>' + extra)
    return doc(body, defs)

def shape_rim(path_d):
    """a rim of another shape, outlined dark inside and out, with a shine"""
    defs = ('<linearGradient id="r" x1="0" y1="0" x2="0" y2="1">'
            '<stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#b9bccb"/></linearGradient>')
    body = (f'<path d="{path_d}" fill="none" stroke="{OUT}" stroke-width="7" stroke-linejoin="round"/>'
            f'<path d="{path_d}" fill="none" stroke="url(#r)" stroke-width="3.6" stroke-linejoin="round"/>')
    return doc(body, defs)

def diamond():
    cx, cy = C
    r = R + 3
    return shape_rim(f"M{cx},{cy - r} L{cx + r},{cy} L{cx},{cy + r} L{cx - r},{cy} Z")

def square():
    cx, cy = C
    r = R - 2
    return shape_rim(f"M{cx - r + 4},{cy - r} H{cx + r - 4} Q{cx + r},{cy - r} {cx + r},{cy - r + 4} V{cy + r - 4} "
                     f"Q{cx + r},{cy + r} {cx + r - 4},{cy + r} H{cx - r + 4} Q{cx - r},{cy + r} {cx - r},{cy + r - 4} "
                     f"V{cy - r + 4} Q{cx - r},{cy - r} {cx - r + 4},{cy - r} Z")

def crown():
    cx, cy = C
    top = cy - R
    pts = [(cx - 13, top + 5), (cx - 11, top - 3), (cx - 5, top + 2), (cx, top - 5.5),
           (cx + 5, top + 2), (cx + 11, top - 3), (cx + 13, top + 5)]
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
    return (f'<polygon points="{p}" fill="#ffffff" stroke="{OUT}" stroke-width="2.4" stroke-linejoin="round"/>')

def sparkle(x, y, r):
    pts = []
    for i in range(8):
        a = math.radians(-90 + i * 45)
        d = r if i % 2 == 0 else r * 0.32
        pts.append((x + d * math.cos(a), y + d * math.sin(a)))
    p = " ".join(f"{px:.1f},{py:.1f}" for px, py in pts)
    return f'<polygon points="{p}" fill="#ffffff" stroke="{OUT}" stroke-width="1.8" stroke-linejoin="round"/>'

def rare():
    cx, cy = C
    return sparkle(cx + R * 0.72, cy - R * 0.72, 9) + sparkle(cx - R * 0.78, cy + R * 0.7, 6)

def mask():
    cx, cy = C
    return doc(f'<circle cx="{cx}" cy="{cy}" r="{R - 3}" fill="#ffffff"/>')

def gem():
    """a cut gem seen from above, gold left, white middle, blue right (the family's colours)"""
    cx, cy, r = 32, 32, 22
    t = r * 0.5
    def pt(rad, i):
        a = math.radians(-90 + 22.5 + i * 45)
        return cx + rad * math.cos(a), cy + rad * math.sin(a)
    table = [pt(t, i) for i in range(8)]
    rim = [pt(r, i) for i in range(8)]
    def color(x, i):
        f = (x - (cx - r)) / (2 * r)
        light = i % 2 == 0
        if f < 0.38: return GOLD if light else GOLD_D
        if f < 0.62: return WHITE if light else WHITE_D
        return BLUE if light else BLUE_D
    out = []
    for i in range(8):
        a, b = table[i], table[(i + 1) % 8]
        ra, rb = rim[i], rim[(i + 1) % 8]
        mx = (a[0] + b[0] + ra[0] + rb[0]) / 4
        out.append(f'<polygon points="{a[0]:.1f},{a[1]:.1f} {ra[0]:.1f},{ra[1]:.1f} {rb[0]:.1f},{rb[1]:.1f} {b[0]:.1f},{b[1]:.1f}" '
                   f'fill="{color(mx, i)}" stroke="{OUT}" stroke-width="3" stroke-linejoin="round"/>')
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in table)
    out.append(f'<polygon points="{p}" fill="{WHITE}" stroke="{OUT}" stroke-width="3" stroke-linejoin="round"/>')
    out.append(f'<polygon points="{table[6][0]:.1f},{table[6][1]:.1f} {table[7][0]:.1f},{table[7][1]:.1f} '
               f'{table[0][0]:.1f},{table[0][1]:.1f} {cx - t * 0.1:.1f},{cy - t * 0.1:.1f}" fill="#ffffff"/>')
    return doc("".join(out))

def glow():
    defs = ('<radialGradient id="h"><stop offset="0.45" stop-color="#ffffff" stop-opacity="0.9"/>'
            '<stop offset="0.75" stop-color="#ffffff" stop-opacity="0.25"/>'
            '<stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>')
    return doc('<circle cx="32" cy="32" r="32" fill="url(#h)"/>', defs)

def png(svg_text, size):
    import cairosvg
    from PIL import Image
    data = cairosvg.svg2png(bytestring=svg_text.encode(), output_width=size, output_height=size)
    return Image.open(io.BytesIO(data)).convert("RGBA")

def sheet(images):
    """a preview of the markers, tinted as in the game (media/pins-preview.png)"""
    from PIL import Image
    tints = [("rim", (0.82, 0.85, 0.92), "gem"), ("rim_elite", (0.95, 0.75, 0.35), "gem"),
             ("rim_rare", (0.62, 0.82, 1.0), "gem"), ("rim", (1.0, 1.0, 0.0), None),
             ("rim", (0.5, 0.9, 0.5), None), ("rim", (0.95, 0.65, 0.4), None), ("rim", (0.95, 0.8, 0.4), None)]
    out = Image.new("RGBA", (len(tints) * 72 + 8, 80), (54, 62, 58, 255))
    for i, (rim, (r, g, b), glyph) in enumerate(tints):
        x = 8 + i * 72
        out.alpha_composite(images["base"], (x, 8))
        if glyph:
            gl = images[glyph].resize((30, 30), Image.LANCZOS)
            out.alpha_composite(gl, (x + 17, 8 + 16))
        tinted = images[rim].copy()
        px = tinted.load()
        for yy in range(S):
            for xx in range(S):
                cr, cg, cb, ca = px[xx, yy]
                px[xx, yy] = (int(cr * r), int(cg * g), int(cb * b), ca)
        out.alpha_composite(tinted, (x, 8))
    return out

def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    dest = os.path.join(root, "FantasyGlassSpotter", "Media", "Pins")
    os.makedirs(dest, exist_ok=True)
    svgs = {"base": base(), "rim": ring(), "rim_elite": ring(crown()), "rim_rare": ring(rare()),
            "mask": mask(), "gem": gem(), "glow": glow(), "rim_diamond": diamond(), "rim_square": square()}
    images = {}
    for name, text in svgs.items():
        img = png(text, S)
        images[name] = img
        img.save(os.path.join(dest, name + ".tga"), rle=False)
    media = os.path.join(root, "media")
    os.makedirs(media, exist_ok=True)
    sheet(images).save(os.path.join(media, "pins-preview.png"))
    print("pins written:", ", ".join(sorted(svgs)))

if __name__ == "__main__":
    main()
