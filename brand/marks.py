"""Lumen (fictional debate society) logo marks, built on a 48-unit grid. Writes SVGs with fill `currentColor` -> #000."""
import math
from pathlib import Path

def svg(body, extra=""):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">{extra}<g fill="#000">{body}</g></svg>'

marks = {}

# 1 sunset: disc, lower half sliced by gaps that widen toward the bottom
gaps = [(26, 2), (31, 2.6), (36.6, 3.2), (42.6, 3.8)]
mask = '<mask id="m"><rect width="48" height="48" fill="#fff"/>' + "".join(f'<rect x="0" y="{y}" width="48" height="{h}" fill="#000"/>' for y, h in gaps) + "</mask>"
marks["1-sunset"] = svg('<circle cx="24" cy="24" r="22" mask="url(#m)"/>', f"<defs>{mask}</defs>")

# 2 two sides: left half-disc up, right half-disc down, a clean gap between
marks["2-two-sides"] = svg('<path d="M22 4 A18 18 0 0 0 22 40 Z"/><path d="M26 8 A18 18 0 0 1 26 44 Z"/>')

# 3 spark: speech bubble (square corner bottom-left) with a four-point star cut out
star = "M24 11 C25.2 19.6 28.4 22.8 37 24 C28.4 25.2 25.2 28.4 24 37 C22.8 28.4 19.6 25.2 11 24 C19.6 22.8 22.8 19.6 24 11 Z"
marks["3-spark"] = svg(f'<path fill-rule="evenodd" d="M24 2 A22 22 0 1 1 46 24 L46 24 A22 22 0 0 1 24 46 L2 46 L2 24 A22 22 0 0 1 24 2 Z {star}"/>')

# 4 burst: 24 rounded rays, a crescent gap where rays shorten toward lower-left
rays = []
for i in range(24):
    a = math.radians(i * 15 - 90)
    d = abs(((i * 15 - 225) + 180) % 360 - 180)          # distance from 225deg (lower-left)
    outer = 22 if d > 60 else 22 - (60 - d) / 60 * 8
    x1, y1 = 24 + 11 * math.cos(a), 24 + 11 * math.sin(a)
    x2, y2 = 24 + outer * math.cos(a), 24 + outer * math.sin(a)
    rays.append(f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" stroke="#000" stroke-width="2.6" stroke-linecap="round"/>')
marks["4-burst"] = svg('<circle cx="24" cy="24" r="6"/>' + "".join(rays))

# 5 beam: a lowercase l whose foot opens into a quarter sun
marks["5-beam"] = svg('<rect x="6" y="2" width="10" height="44" rx="5"/><path d="M20 46 L20 22 A24 24 0 0 1 44 46 Z"/>')

out = Path(__file__).parent / "marks"
out.mkdir(exist_ok=True)
for k, v in marks.items():
    (out / f"{k}.svg").write_text(v)
print("\n".join(sorted(marks)))

# ── iterations on 2 (two sides) ──
def halves(r=18, gap=4, off=4, cx=24, cy=24, rot=0, cut=None):
    l = f'<path d="M{cx - gap/2} {cy - r - off/2} A{r} {r} 0 0 0 {cx - gap/2} {cy + r - off/2} Z"/>'
    rr = f'<path d="M{cx + gap/2} {cy - r + off/2} A{r} {r} 0 0 1 {cx + gap/2} {cy + r + off/2} Z"/>'
    g = f'<g transform="rotate({rot} {cx} {cy})">{l}{rr}</g>'
    return g
it = {
    "2a-offset": halves(r=19, gap=4, off=6),
    "2b-level": halves(r=19, gap=5, off=0),
    "2c-turn": halves(r=18, gap=4, off=6, rot=-30),
    # 2d: the right half carries a small round "voice" cut-out, so it reads as speaking back
    "2d-voice": '<path d="M22 2 A19 19 0 0 0 22 40 Z"/><path fill-rule="evenodd" d="M26 8 A19 19 0 0 1 26 46 Z M33.5 27 m-3.5 0 a3.5 3.5 0 1 0 7 0 a3.5 3.5 0 1 0 -7 0"/>',
}
for k, v in it.items():
    (out / f"{k}.svg").write_text(svg(v))
