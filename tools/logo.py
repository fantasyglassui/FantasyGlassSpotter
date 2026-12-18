"""Fantasy Glass Spotter's logo: the Fantasy Glass family tile (split gold/blue rim, plum/night panel,
constellations, corner ornament, faceted gem) with a spyglass whose lens is a cut gem, over a dotted
spawn route with pins.

    python3 tools/logo.py        (needs: pip install cairosvg pillow)

Writes media/logo.svg and media/logo.png (400 px, CurseForge and README), media/icon.svg (the simpler
small-size version), FantasyGlassSpotter/Media/icon.tga (128 px: add-on list, window, notices) and
FantasyGlassSpotter/Media/minimap.tga (64 px: the spyglass alone, for the round minimap button).
"""
import math
OUT = "#1b1d2b"
GOLD, GOLD_D, GOLD_L = "#e9b64a", "#c58f2c", "#f6d78a"
BLUE, BLUE_D, BLUE_L = "#5aa8f0", "#3a78c8", "#9fd0ff"
WHITE, WHITE_D = "#eceef7", "#cdd1e4"

def P(pts): return " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)

def gem_lens(cx, cy, r):
    """a cut gem seen from above: a large table and eight broad facets, gold left / white middle / blue right"""
    t = r * 0.5
    out = []
    def pt(rad, i): a = math.radians(-90 + 22.5 + i * 45); return (cx + rad * math.cos(a), cy + rad * math.sin(a))
    table = [pt(t, i) for i in range(8)]
    rim = [pt(r, i) for i in range(8)]
    def color(x, i):
        f = (x - (cx - r)) / (2 * r)
        light = i % 2 == 0
        if f < 0.38: return GOLD if light else GOLD_D
        if f < 0.62: return WHITE if light else WHITE_D
        return BLUE if light else BLUE_D
    for i in range(8):
        a, b = table[i], table[(i + 1) % 8]
        ra, rb = rim[i], rim[(i + 1) % 8]
        mx = (a[0] + b[0] + ra[0] + rb[0]) / 4
        out.append(f'<path d="M{a[0]:.1f},{a[1]:.1f} L{ra[0]:.1f},{ra[1]:.1f} A{r},{r} 0 0 1 {rb[0]:.1f},{rb[1]:.1f} L{b[0]:.1f},{b[1]:.1f} Z" '
                   f'fill="{color(mx, i)}" stroke="{OUT}" stroke-width="2.6" stroke-linejoin="round"/>')
    # the table, with a shine across its top-left
    out.append(f'<polygon points="{P(table)}" fill="{WHITE}" stroke="{OUT}" stroke-width="2.8" stroke-linejoin="round"/>')
    out.append(f'<polygon points="{P([table[6], table[7], table[0], (cx - t * 0.1, cy - t * 0.1)])}" fill="#ffffff"/>')
    return "\n".join(out)

def sparkle(x, y, r, color="#ffffff"):
    k = r * 0.22
    pts = [(x, y - r), (x + k, y - k), (x + r, y), (x + k, y + k), (x, y + r), (x - k, y + k), (x - r, y), (x - k, y - k)]
    return f'<polygon points="{P(pts)}" fill="{color}"/>'

def pin(x, y, s, color):
    # a map pin: round head, point down to (x, y)
    return (f'<path d="M{x},{y} C{x - s * 0.9},{y - s * 1.2} {x - s},{y - s * 1.6} {x - s},{y - s * 2} '
            f'A{s},{s} 0 1 1 {x + s},{y - s * 2} C{x + s},{y - s * 1.6} {x + s * 0.9},{y - s * 1.2} {x},{y} Z" '
            f'fill="{color}" stroke="{OUT}" stroke-width="2.4" stroke-linejoin="round"/>'
            f'<circle cx="{x}" cy="{y - s * 2}" r="{s * 0.42}" fill="{OUT}"/>')

def spyglass():
    L = []
    # the spyglass: handle, collar, lens ring, gem lens
    cx, cy, r = 112, 108, 50
    hx0, hy0 = cx + (r + 4) * 0.7071, cy + (r + 4) * 0.7071
    hx1, hy1 = hx0 + 62, hy0 + 62
    L.append(f'<line x1="{hx0:.1f}" y1="{hy0:.1f}" x2="{hx1:.1f}" y2="{hy1:.1f}" stroke="{OUT}" stroke-width="30" stroke-linecap="round"/>')
    L.append(f'<line x1="{hx0:.1f}" y1="{hy0:.1f}" x2="{hx1:.1f}" y2="{hy1:.1f}" stroke="{GOLD_D}" stroke-width="22" stroke-linecap="round"/>')
    L.append(f'<line x1="{hx0 - 3:.1f}" y1="{hy0 + 3:.1f}" x2="{hx1 - 3:.1f}" y2="{hy1 + 3:.1f}" stroke="{GOLD}" stroke-width="9" stroke-linecap="round" opacity=".9"/>')
    mx, my = hx0 + 30, hy0 + 30
    L.append(f'<line x1="{mx - 7:.1f}" y1="{my - 7:.1f}" x2="{mx + 7:.1f}" y2="{my + 7:.1f}" stroke="{OUT}" stroke-width="34" stroke-linecap="butt"/>')
    L.append(f'<line x1="{mx - 5:.1f}" y1="{my - 5:.1f}" x2="{mx + 5:.1f}" y2="{my + 5:.1f}" stroke="{BLUE}" stroke-width="27" stroke-linecap="butt"/>')
    L.append(f'<circle cx="{cx}" cy="{cy}" r="{r + 14}" fill="{OUT}"/>')
    L.append(f'<circle cx="{cx}" cy="{cy}" r="{r + 10}" fill="{GOLD}"/>')
    L.append(f'<path d="M{cx - (r + 10) * 0.7071:.1f},{cy + (r + 10) * 0.7071:.1f} A{r + 10},{r + 10} 0 0 0 {cx + (r + 10) * 0.7071:.1f},{cy - (r + 10) * 0.7071:.1f}" fill="none" stroke="{GOLD_D}" stroke-width="0"/>')
    L.append(f'<circle cx="{cx}" cy="{cy}" r="{r + 4}" fill="{OUT}"/>')
    L.append(gem_lens(cx, cy, r))
    L.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="{OUT}" stroke-width="3"/>')
    return "\n".join(L)

def svg(size=256, simple=False, glass_only=False):
    L = []
    view = "38 34 200 200" if glass_only else "0 0 256 256"
    L.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="{view}">')
    L.append("""<defs>
<linearGradient id="plum" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#58364f"/><stop offset="1" stop-color="#3a2944"/></linearGradient>
<linearGradient id="night" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#26356a"/><stop offset="1" stop-color="#18204a"/></linearGradient>
<clipPath id="tl"><polygon points="0,0 256,0 0,256"/></clipPath>
<clipPath id="br"><polygon points="256,0 256,256 0,256"/></clipPath>
<clipPath id="panel"><rect x="27" y="27" width="202" height="202" rx="26"/></clipPath>
</defs>""")
    if glass_only:
        L.append(spyglass())
        L.append('</svg>')
        return "\n".join(L)
    # tile and split rim
    L.append(f'<rect x="12" y="12" width="232" height="232" rx="40" fill="{OUT}"/>')
    L.append(f'<g clip-path="url(#tl)"><rect x="16" y="16" width="224" height="224" rx="37" fill="{GOLD}"/></g>')
    L.append(f'<g clip-path="url(#br)"><rect x="16" y="16" width="224" height="224" rx="37" fill="{BLUE}"/></g>')
    L.append(f'<rect x="24" y="24" width="208" height="208" rx="29" fill="{OUT}"/>')
    # panel: plum and night, split on the diagonal
    L.append('<g clip-path="url(#panel)">')
    L.append('<rect x="0" y="0" width="256" height="256" fill="url(#night)"/>')
    L.append('<polygon points="0,0 256,0 0,256" fill="url(#plum)"/>')
    L.append('<line x1="256" y1="0" x2="0" y2="256" stroke="#c9cbe0" stroke-opacity=".55" stroke-width="2"/>')
    if not simple:
        # constellations on the night side
        stars = [(196, 132), (214, 150), (204, 176), (150, 214), (176, 206)]
        L.append(f'<polyline points="{P(stars[:3])}" fill="none" stroke="#9fb6ff" stroke-opacity=".55" stroke-width="1.6"/>')
        for x, y in stars: L.append(f'<circle cx="{x}" cy="{y}" r="2.6" fill="#e6ecff"/>')
        for x, y in [(222, 112), (186, 226), (120, 222), (218, 200)]: L.append(f'<circle cx="{x}" cy="{y}" r="1.6" fill="#c9d4ff" opacity=".8"/>')
        # the corner ornament, as the family has it
        L.append(f'<path d="M44,74 V46 H74" fill="none" stroke="{GOLD_L}" stroke-width="2.6" stroke-linecap="round" opacity=".85"/>')
        L.append(f'<polygon points="44,38 50,44 44,50 38,44" fill="{GOLD_L}"/>')
        # a dotted spawn route with pins, behind the spyglass
        L.append(f'<path d="M58,200 C92,186 108,214 142,196 S196,150 214,96" fill="none" stroke="{GOLD_L}" stroke-width="3" stroke-dasharray="2 7" stroke-linecap="round" opacity=".9"/>')
    L.append('</g>')
    if not simple:
        L.append(pin(58, 200, 9, GOLD))
        L.append(pin(214, 98, 9, BLUE_L))
    L.append(spyglass())
    # sparkles
    L.append(sparkle(176, 54, 13))
    if not simple: L.append(sparkle(194, 76, 5, "#dfe8ff"))
    L.append('</svg>')
    return "\n".join(L)

if __name__ == "__main__":
    import io, os
    import cairosvg
    from PIL import Image
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    media, game = os.path.join(root, "media"), os.path.join(root, "FantasyGlassSpotter", "Media")
    def png(markup, size):
        return Image.open(io.BytesIO(cairosvg.svg2png(bytestring=markup.encode(), output_width=size, output_height=size))).convert("RGBA")
    open(os.path.join(media, "logo.svg"), "w").write(svg())
    open(os.path.join(media, "icon.svg"), "w").write(svg(simple=True))
    png(svg(), 400).save(os.path.join(media, "logo.png"))
    # the game reads uncompressed 32-bit TGA with sides a power of two
    png(svg(simple=True), 128).save(os.path.join(game, "icon.tga"), rle=False)
    png(svg(glass_only=True), 64).save(os.path.join(game, "minimap.tga"), rle=False)
    print("logo.svg, icon.svg, logo.png, icon.tga, minimap.tga written")
