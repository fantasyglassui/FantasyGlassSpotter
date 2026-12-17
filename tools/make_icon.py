"""Draws the Fantasy Glass Spotter emblem: a smoky indigo glass orb in a gold rim,
a gold compass star and an arcane-blue gem "eye" at its centre.

    python tools/make_icon.py

Writes media/logo.png (400x400, for CurseForge) and
FantasyGlassSpotter/Media/icon.tga (64x64, the in-game icon).
"""
import math
import os
import cairocffi as cairo
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GOLD = (0.95, 0.78, 0.42)
GOLD_DARK = (0.55, 0.40, 0.18)
ARCANE = (0.55, 0.78, 1.0)


def star(ctx, cx, cy, r_out, r_in, points=4, rot=-math.pi / 2):
    for i in range(points * 2):
        r = r_out if i % 2 == 0 else r_in
        a = rot + i * math.pi / points
        x, y = cx + r * math.cos(a), cy + r * math.sin(a)
        ctx.line_to(x, y) if i else ctx.move_to(x, y)
    ctx.close_path()


def draw(size):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(s)
    ctx.scale(size / 400.0, size / 400.0)
    c = 200

    # soft arcane glow
    g = cairo.RadialGradient(c, c, 150, c, c, 200)
    g.add_color_stop_rgba(0, 0.35, 0.5, 1, 0.45)
    g.add_color_stop_rgba(1, 0.35, 0.5, 1, 0)
    ctx.set_source(g)
    ctx.arc(c, c, 200, 0, 2 * math.pi)
    ctx.fill()

    # gold rim
    rim = cairo.LinearGradient(0, 40, 0, 360)
    rim.add_color_stop_rgb(0, *GOLD)
    rim.add_color_stop_rgb(0.5, *GOLD_DARK)
    rim.add_color_stop_rgb(1, *GOLD)
    ctx.set_source(rim)
    ctx.arc(c, c, 168, 0, 2 * math.pi)
    ctx.fill()

    # glass orb
    orb = cairo.RadialGradient(c - 40, c - 50, 20, c, c, 156)
    orb.add_color_stop_rgb(0, 0.22, 0.26, 0.52)
    orb.add_color_stop_rgb(0.6, 0.08, 0.09, 0.24)
    orb.add_color_stop_rgb(1, 0.03, 0.035, 0.10)
    ctx.set_source(orb)
    ctx.arc(c, c, 154, 0, 2 * math.pi)
    ctx.fill()

    # inner arcane ring
    ctx.set_source_rgba(*ARCANE, 0.45)
    ctx.set_line_width(3)
    ctx.arc(c, c, 146, 0, 2 * math.pi)
    ctx.stroke()

    # faint second star, rotated
    ctx.new_path()
    star(ctx, c, c, 108, 26, 4, -math.pi / 2 + math.pi / 4)
    ctx.set_source_rgba(*GOLD, 0.35)
    ctx.fill()

    # main compass star
    ctx.new_path()
    star(ctx, c, c, 138, 30)
    sg = cairo.LinearGradient(c - 138, c - 138, c + 138, c + 138)
    sg.add_color_stop_rgb(0, 1.0, 0.9, 0.62)
    sg.add_color_stop_rgb(1, *GOLD_DARK)
    ctx.set_source(sg)
    ctx.fill_preserve()
    ctx.set_source_rgba(0.2, 0.14, 0.05, 0.9)
    ctx.set_line_width(3)
    ctx.stroke()

    # gem eye
    ctx.new_path()
    ctx.arc(c, c, 40, 0, 2 * math.pi)
    ctx.set_source_rgb(0.12, 0.10, 0.06)
    ctx.fill()
    gem = cairo.RadialGradient(c - 10, c - 12, 4, c, c, 34)
    gem.add_color_stop_rgb(0, 0.85, 0.95, 1)
    gem.add_color_stop_rgb(0.45, *ARCANE)
    gem.add_color_stop_rgb(1, 0.10, 0.25, 0.65)
    ctx.set_source(gem)
    ctx.arc(c, c, 33, 0, 2 * math.pi)
    ctx.fill()
    ctx.set_source_rgb(0.04, 0.06, 0.16)
    ctx.arc(c, c, 12, 0, 2 * math.pi)
    ctx.fill()

    # glass reflection
    sheen = cairo.LinearGradient(0, 46, 0, 200)
    sheen.add_color_stop_rgba(0, 1, 1, 1, 0.30)
    sheen.add_color_stop_rgba(1, 1, 1, 1, 0)
    ctx.set_source(sheen)
    ctx.save()
    ctx.translate(c, 120)
    ctx.scale(118, 70)
    ctx.arc(0, 0, 1, math.pi, 2 * math.pi)
    ctx.restore()
    ctx.close_path()
    ctx.fill()

    s.flush()
    img = Image.frombuffer("RGBA", (size, size), bytes(s.get_data()), "raw", "BGRA", 0, 1)
    return img


if __name__ == "__main__":
    os.makedirs(os.path.join(ROOT, "media"), exist_ok=True)
    os.makedirs(os.path.join(ROOT, "FantasyGlassSpotter", "Media"), exist_ok=True)
    draw(400).save(os.path.join(ROOT, "media", "logo.png"))
    draw(64).save(os.path.join(ROOT, "FantasyGlassSpotter", "Media", "icon.tga"))
    print("wrote media/logo.png and FantasyGlassSpotter/Media/icon.tga")
