"""Fantasy Glass Spotter's interface pieces, in the Frosted HUD style: rounded rectangles and pills
(drawn sliced in the game, so corners stay round at any size), a checkmark, the toggle's knob, the
header emblem and a set of line icons.

    python3 tools/ui_art.py        (needs: pip install cairosvg pillow)

Writes FantasyGlassSpotter/Media/UI/*.tga, all white (tinted in the game):
  r6_fill, r6_line      a 6 px rounded rectangle, filled / its 1 px outline (slice margins 8)
  r10_fill, r10_line    the same with a 10 px radius, for windows (slice margins 12)
  pill_fill, pill_line  a pill (fully round ends) for chips, 24 px or taller (slice margins 12)
  pills_*, pillxs_*     smaller pills: switches (16 px and up, margins 8) and bars (8 px, margins 4)
  dot                   a round knob
  check                 a checkmark
  box, box_on           a checkbox: its outline / filled
  emblem                the window's emblem: a glass marker with the Spotter diamond (in colour)
  i_<name>              line icons, 24 px grid drawn at 64 px
"""
import io, os
import cairosvg
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "FantasyGlassSpotter", "Media", "UI")

ICONS = {
    "search": '<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/>',
    "pin": '<path d="M12 21s-6-5.5-6-11a6 6 0 0 1 12 0c0 5.5-6 11-6 11z"/><circle cx="12" cy="10" r="2.2"/>',
    "star": '<path d="M12 4l2.4 5 5.4.6-4 3.7 1.1 5.4L12 16l-4.9 2.7 1.1-5.4-4-3.7 5.4-.6z"/>',
    "map": '<path d="M4 6l5-2 6 2 5-2v14l-5 2-6-2-5 2z"/><path d="M9 4v14M15 6v14"/>',
    "leaf": '<path d="M5 19c0-8 6-13 14-14-1 8-6 14-14 14z"/><path d="M5 19l8-8"/>',
    "coin": '<circle cx="12" cy="12" r="7"/><path d="M12 8v8M9.5 10h4a1.5 1.5 0 0 1 0 3h-3a1.5 1.5 0 0 0 0 3h4"/>',
    "gear": '<circle cx="12" cy="12" r="3"/><path d="M12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2.1 2.1M16.3 16.3l2.1 2.1M5.6 18.4l2.1-2.1M16.3 7.7l2.1-2.1"/>',
    "eye": '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
    "clock": '<circle cx="12" cy="12" r="8"/><path d="M12 7v5l3 2"/>',
    "x": '<path d="M6 6l12 12M18 6L6 18"/>',
    "route": '<circle cx="6" cy="18" r="2"/><circle cx="18" cy="6" r="2"/><path d="M8 18h6a4 4 0 0 0 0-8h-4a4 4 0 0 1 0-8h6"/>',
    "lock": '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    "unlock": '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 7.5-2"/>',
    "bell": '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
    "chev": '<path d="M9 6l6 6-6 6"/>',
    "chevl": '<path d="M15 6l-6 6 6 6"/>',
    "chevd": '<path d="M6 9l6 6 6-6"/>',
    "chart": '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>',
    "share": '<circle cx="6" cy="12" r="2.2"/><circle cx="18" cy="6" r="2.2"/><circle cx="18" cy="18" r="2.2"/><path d="M8 11l8-4M8 13l8 4"/>',
    "scroll": '<path d="M7 4h10a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H7"/><path d="M7 4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2"/><path d="M9 9h6M9 13h6M9 17h4"/>',
    "target": '<circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="2.5"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3"/>',
    "rec": '<circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="3" fill="#fff"/>',
    "compact": '<path d="M9 4H5v4M15 4h4v4M9 20H5v-4M15 20h4v-4"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "trash": '<path d="M5 7h14M10 7V5h4v2M7 7l1 13h8l1-13"/>',
    "more": '<circle cx="6" cy="12" r="1.2" fill="#fff"/><circle cx="12" cy="12" r="1.2" fill="#fff"/><circle cx="18" cy="12" r="1.2" fill="#fff"/>',
}


def png(svg, w, h):
    return Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg.encode(), output_width=w, output_height=h))).convert("RGBA")


def save(img, name):
    img.save(os.path.join(OUT, name + ".tga"))


def rounded(name, size, radius, stroke=None):
    s = size
    if stroke:
        body = f'<rect x="0.5" y="0.5" width="{s - 1}" height="{s - 1}" rx="{radius - 0.5}" fill="none" stroke="#fff" stroke-width="1"/>'
    else:
        body = f'<rect x="0" y="0" width="{s}" height="{s}" rx="{radius}" fill="#fff"/>'
    save(png(f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="0 0 {s} {s}">{body}</svg>', s, s), name)


def main():
    os.makedirs(OUT, exist_ok=True)
    rounded("r6_fill", 32, 6)
    rounded("r6_line", 32, 6, stroke=True)
    rounded("r10_fill", 32, 10)
    rounded("r10_line", 32, 10, stroke=True)
    rounded("pill_fill", 32, 12)
    rounded("pill_line", 32, 12, stroke=True)
    rounded("pills_fill", 32, 8)
    rounded("pills_line", 32, 8, stroke=True)
    rounded("pillxs_fill", 16, 4)
    rounded("pillxs_line", 16, 4, stroke=True)
    save(png('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><circle cx="32" cy="32" r="30" fill="#fff"/></svg>', 64, 64), "dot")
    save(png('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5" fill="none" '
             'stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>', 64, 64), "check")
    save(png('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="4" y="4" width="56" height="56" rx="12" '
             'fill="none" stroke="#fff" stroke-width="5"/></svg>', 64, 64), "box")
    save(png('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="2" y="2" width="60" height="60" rx="13" '
             'fill="#fff"/></svg>', 64, 64), "box_on")
    emblem = ('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 24 24">'
              '<circle cx="12" cy="12" r="8.6" fill="#1d1a2e"/>'
              '<circle cx="12" cy="12" r="8.6" fill="none" stroke="#1b1d2b" stroke-width="2.6"/>'
              '<circle cx="12" cy="12" r="8.6" fill="none" stroke="#d2d8ea" stroke-width="1.5"/>'
              '<path d="M6.3 9.2A6.6 6.6 0 0 1 10 5.8" fill="none" stroke="#fff" stroke-width="0.9" stroke-linecap="round" opacity="0.5"/>'
              '<path d="M12 8.6l2.1 3.4-2.1 3.4-2.1-3.4z" fill="#eceef7"/><path d="M9.9 12l2.1-3.4v6.8z" fill="#e9b64a"/>'
              '<path d="M14.1 12l-2.1 3.4V8.6z" fill="#5aa8f0"/></svg>')
    save(png(emblem, 64, 64), "emblem")
    for name, body in ICONS.items():
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="#fff" '
               f'stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">{body}</svg>')
        save(png(svg, 64, 64), "i_" + name)


if __name__ == "__main__":
    main()
