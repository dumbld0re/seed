#!/usr/bin/env python3
"""seed: grows a whole document palette from one colour, and sets it into a catalog of Typst templates.

  seed palette brown                 12 coherent shades from one colour (terminal swatches)
  seed palette "#1F3557" --mood deep --format typst -o palette.typ
  seed palette teal --preview teal.html      all four moods on one sheet
  seed add ~/Documents/client/proposal.typ --name record --private
  seed list
  seed new record blue -o ~/Documents/acme/proposal      copy + recolour + compile
  seed catalog --color brown,blue,green                  HTML gallery of every template
  seed view teal -t landscape,record                     build, serve on http://<host>:4831/, open browser

No dependencies beyond Python 3.10+, typst and pdftoppm (poppler).
"""
from __future__ import annotations

import argparse, html, json, math, re, shutil, subprocess, sys
from pathlib import Path

HOME = Path(__file__).resolve().parent
CATALOG = HOME / "catalog"
PRIVATE = CATALOG / "private"   # client templates: same as the others, but git-ignored

def templates() -> dict:
    """name -> folder, for public and private templates."""
    out = {}
    for base in (CATALOG, PRIVATE):
        if base.exists():
            for d in sorted(base.iterdir()):
                if (d / "template.typ").exists():
                    out[d.name] = d
    return dict(sorted(out.items()))

# ───────────────────────────── colour maths (OKLab / OKLCH) ─────────────────────────────

def _lin(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def _gam(c: float) -> float:
    return 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055

def hex_to_rgb(h: str) -> tuple[float, float, float]:
    h = h.lstrip("#")
    if len(h) == 3:
        h = "".join(ch * 2 for ch in h)
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))

def rgb_to_hex(rgb) -> str:
    return "#" + "".join(f"{round(min(1, max(0, c)) * 255):02X}" for c in rgb)

def rgb_to_oklch(rgb):
    r, g, b = (_lin(c) for c in rgb)
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return L, math.hypot(A, B), math.degrees(math.atan2(B, A)) % 360

def oklch_to_rgb_raw(L, C, H):
    a, b = C * math.cos(math.radians(H)), C * math.sin(math.radians(H))
    l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
    m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
    s = (L - 0.0894841775 * a - 1.2914855480 * b) ** 3
    r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
    g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
    bb = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    return r, g, bb

def oklch_to_hex(L, C, H) -> str:
    """Convert, pulling chroma down until the colour fits sRGB (keeps L and hue)."""
    L = min(1, max(0, L))
    lo, hi = 0.0, C
    rgb = oklch_to_rgb_raw(L, C, H)
    if all(-1e-4 <= c <= 1 + 1e-4 for c in rgb):
        return rgb_to_hex(_gam(min(1, max(0, c))) for c in rgb)
    for _ in range(24):
        mid = (lo + hi) / 2
        if all(-1e-4 <= c <= 1 + 1e-4 for c in oklch_to_rgb_raw(L, mid, H)):
            lo = mid
        else:
            hi = mid
    return rgb_to_hex(_gam(min(1, max(0, c))) for c in oklch_to_rgb_raw(L, lo, H))

def hex_oklch(h):
    return rgb_to_oklch(hex_to_rgb(h))

def luminance(h: str) -> float:
    r, g, b = (_lin(c) for c in hex_to_rgb(h))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b

def contrast(a: str, b: str) -> float:
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)

def delta_e(a: str, b: str) -> float:
    (L1, C1, H1), (L2, C2, H2) = hex_oklch(a), hex_oklch(b)
    a1, b1 = C1 * math.cos(math.radians(H1)), C1 * math.sin(math.radians(H1))
    a2, b2 = C2 * math.cos(math.radians(H2)), C2 * math.sin(math.radians(H2))
    return math.sqrt((L1 - L2) ** 2 + (a1 - a2) ** 2 + (b1 - b2) ** 2)

# ───────────────────────────── palette recipe ─────────────────────────────
# Roles are the colour slots every catalog template uses. The names are kept from the
# first templates (a brown client proposal) so old files keep working, whatever hue you generate.

ROLES = [
    # role       usage
    ("ink",      "body text"),
    ("brand",    "bars, cover, bands"),
    ("gold",     "secondary dark, headings"),
    ("slate",    "muted text, labels"),
    ("steel",    "labels on brand"),
    ("tan",      "mid tone, swatches"),
    ("mist",     "card fill"),
    ("frost",    "light fill"),
    ("paper",    "page"),
    ("card",     "lightest surface"),
    ("coral",    "rules, accent on brand"),
    ("electric", "accent on page"),
]
ROLE_NAMES = [r for r, _ in ROLES]

# Lightness per role for each mood, measured from the hand-tuned brown palettes
# (classic = the original proposal, deep = espresso, paper = sand, soft = caramel).
MOODS = {
    "classic": dict(ink=.197, brand=.388, gold=.450, slate=.524, steel=.841, tan=.702, mist=.899, frost=.924, paper=.960, card=.982, coral=.780, electric=.684),
    "deep":    dict(ink=.168, brand=.251, gold=.421, slate=.466, steel=.833, tan=.651, mist=.917, frost=.938, paper=.976, card=.994, coral=.753, electric=.620),
    "paper":   dict(ink=.192, brand=.351, gold=.460, slate=.462, steel=.868, tan=.611, mist=.858, frost=.879, paper=.895, card=.932, coral=.703, electric=.575),
    "soft":    dict(ink=.248, brand=.483, gold=.562, slate=.547, steel=.898, tan=.748, mist=.926, frost=.946, paper=.979, card=.994, coral=.793, electric=.662),
}
MOOD_ALIASES = {"espresso": "deep", "dark": "deep", "sand": "paper", "warm": "paper", "caramel": "soft", "light": "soft", "default": "classic"}
MOOD_NOTES = {"classic": "balanced", "deep": "high contrast", "paper": "toned page", "soft": "lighter"}

# Chroma relative to the brand colour. Warm = measured from the brown palette (creams stay
# rich); cool = measured from the navy palette (light tints go almost neutral).
CREL_WARM = dict(ink=.62, brand=1, gold=1.62, slate=.35, steel=.87, tan=1.35, mist=.76, frost=.75, paper=.62, card=.33, coral=1.98, electric=3.05)
CREL_COOL = dict(ink=.64, brand=1, gold=1.40, slate=.88, steel=.60, tan=.90, mist=.37, frost=.19, paper=.12, card=.05, coral=1.18, electric=2.30)
# Warm palettes drift their neutrals toward yellow (that is what makes brown -> cream).
# Fraction of the way each role's hue moves toward CREAM_HUE, scaled by warmth.
CREAM_HUE = 92
DRIFT = dict(ink=1, brand=0, gold=.28, slate=.9, steel=.75, tan=.5, mist=.9, frost=1, paper=1, card=1, coral=0, electric=0)
# Light tones never get more colourful than the reference palettes, however vivid the seed.
CAP_WARM = dict(tan=.080, steel=.050, mist=.044, frost=.042, paper=.035, card=.019, coral=.110, electric=.170)
CAP_COOL = dict(tan=.065, steel=.046, mist=.026, frost=.014, paper=.009, card=.004, coral=.085, electric=.160)
# Accent hue offsets (degrees) from the brand hue.
ACCENT_WARM = dict(coral=-28, electric=-28)
ACCENT_COOL = dict(coral=-4, electric=5)

# Neutral seeds get a cool near-grey ladder and a muted blue accent (override with --accent).
NEUTRAL_HUE, NEUTRAL_C = 250, 0.012
NEUTRAL_ACCENT = dict(coral=0.07, electric=0.12)

NAMED = {
    "brown": "#593E24", "espresso": "#2E1E10", "chocolate": "#4E3422", "caramel": "#7B5535",
    "blue": "#1F3557", "navy": "#1B2A4A", "royal": "#2A4BA0", "sky": "#3C78B4", "denim": "#34507A",
    "green": "#2F4A35", "forest": "#24402C", "sage": "#5E7560", "olive": "#4F4A22", "emerald": "#1F5A45",
    "teal": "#1E4E52", "red": "#7A2420", "burgundy": "#5A1E28", "wine": "#4E1A2C", "rust": "#8A3E1E",
    "orange": "#A8511E", "terracotta": "#9A4A30", "gold": "#7A5A18", "mustard": "#8A6A14",
    "purple": "#3E2A5A", "plum": "#4A2440", "lavender": "#6A5A8A", "pink": "#8A3A5A",
    "grey": "#3E4348", "gray": "#3E4348", "charcoal": "#2A2D31", "black": "#1A1A1A", "slate": "#3A4552",
}

def warmth(h: float) -> float:
    """1 for browns/oranges, 0 for blues. Smooth in between."""
    return max(0.0, math.cos(math.radians(h - 70))) ** 1.2

def resolve_seed(s: str) -> str:
    k = s.strip().lower()
    if k in NAMED:
        return NAMED[k]
    if re.fullmatch(r"#?[0-9a-fA-F]{3}([0-9a-fA-F]{3})?", s.strip()):
        return "#" + s.strip().lstrip("#").upper()
    sys.exit(f"seed: unknown colour '{s}'. Use a hex code or one of: {', '.join(sorted(NAMED))}")

def resolve_mood(m: str) -> str:
    m = MOOD_ALIASES.get(m.lower(), m.lower())
    if m not in MOODS:
        sys.exit(f"seed: unknown mood '{m}'. Use: {', '.join(MOODS)}")
    return m

# minimum contrast, the role that moves to fix it, and which way it moves (+ lighter / - darker)
CHECKS = [
    ("ink", "paper", 7.0, "ink", -1, "body text on page"),
    ("slate", "paper", 4.5, "slate", -1, "labels on page"),
    ("paper", "brand", 7.0, "brand", -1, "page text on bars"),
    ("steel", "brand", 4.5, "steel", +1, "labels on bars"),
    ("electric", "paper", 3.0, "electric", -1, "accent on page"),
    ("coral", "brand", 3.0, "coral", +1, "accent on bars"),
]

def generate(seed: str, mood: str = "classic", keep: bool = False, accent: str | None = None):
    """Return (palette dict role->hex, list of fixes applied)."""
    seed = resolve_seed(seed)
    mood = resolve_mood(mood)
    L0, C0, H = hex_oklch(seed)
    neutral = C0 < 0.02                 # white, black, greys: hue is just rounding noise
    if neutral:
        H = NEUTRAL_HUE
    w = warmth(H) ** 2   # only true browns/oranges get the full cream treatment
    brandC = (C0 if keep else NEUTRAL_C) if neutral else (C0 if keep else min(0.12, max(0.035, C0)))
    Ls = dict(MOODS[mood])
    lch = {}
    for r in ROLE_NAMES:
        crel = CREL_COOL[r] + (CREL_WARM[r] - CREL_COOL[r]) * w
        h = H
        if r in ACCENT_WARM:
            h = H + ACCENT_COOL[r] + (ACCENT_WARM[r] - ACCENT_COOL[r]) * w
        else:
            d = ((CREAM_HUE - H + 180) % 360) - 180
            h = H + d * DRIFT[r] * w
        c = brandC * crel
        if r in CAP_WARM:
            c = min(c, CAP_COOL[r] + (CAP_WARM[r] - CAP_COOL[r]) * w)
        if neutral and r in NEUTRAL_ACCENT:   # greys still get a usable, muted accent
            c = max(c, NEUTRAL_ACCENT[r])
        lch[r] = [Ls[r], c, h % 360]
    if keep:
        lch["brand"] = [L0, C0, H]
    if accent:
        aL, aC, aH = hex_oklch(resolve_seed(accent))
        lch["electric"] = [Ls["electric"], max(aC, 0.08), aH]
        lch["coral"] = [Ls["coral"], max(aC, 0.08) * 0.65, aH]
    pal = {r: oklch_to_hex(*v) for r, v in lch.items()}
    fixes = []
    for fg, bg, need, mover, sign, _ in CHECKS:
        if keep and mover == "brand":
            continue
        start = pal[mover]
        n = 0
        while contrast(pal[fg], pal[bg]) < need and 0.02 < lch[mover][0] < 0.99 and n < 60:
            lch[mover][0] += 0.01 * sign
            pal[mover] = oklch_to_hex(*lch[mover])
            n += 1
        if pal[mover] != start:
            fixes.append(f"{mover} {start} -> {pal[mover]} (contrast)")
    return pal, fixes

def report(pal):
    return [(label, fg, bg, contrast(pal[fg], pal[bg]), need) for fg, bg, need, _, _, label in CHECKS]

# ───────────────────────────── output formats ─────────────────────────────

def fmt_typst(pal, title="") -> str:
    usage = dict(ROLES)
    out = [f"// palette generated by seed{(' · ' + title) if title else ''}"]
    out += [f'#let {r:<8} = rgb("{pal[r]}")  // {usage[r]}' for r in ROLE_NAMES]
    out += ["// aliases used by some templates", "#let navy = gold", "#let sky = coral", ""]
    return "\n".join(out)

def fmt_css(pal) -> str:
    return ":root {\n" + "".join(f"  --{r}: {pal[r]};\n" for r in ROLE_NAMES) + "}\n"

def swatch_line(r, hexv, usage=""):
    R, G, B = (round(c * 255) for c in hex_to_rgb(hexv))
    L = luminance(hexv)
    fg = "30" if L > 0.35 else "97"
    return f"  \x1b[48;2;{R};{G};{B}m\x1b[{fg}m  {hexv}  \x1b[0m  {r:<9}\x1b[2m{usage}\x1b[0m"

def print_palette(pal, name, fixes, show_checks=True):
    print(f"\n  \x1b[1m{name}\x1b[0m")
    usage = dict(ROLES)
    for r in ROLE_NAMES:
        print(swatch_line(r, pal[r], usage[r]))
    if show_checks:
        print()
        for label, fg, bg, c, need in report(pal):
            ok = "\x1b[32m✓\x1b[0m" if c >= need else "\x1b[31m✗\x1b[0m"
            print(f"  {ok} {c:4.1f}:1  {label} \x1b[2m(needs {need:g})\x1b[0m")
    for f in fixes:
        print(f"  \x1b[2m· adjusted {f}\x1b[0m")

PREVIEW_CSS = """
:root{--bg:#F4F3EF;--fg:#1C1B19;--mute:#6B6960;--line:#DEDBD2}
@media (prefers-color-scheme:dark){:root:not([data-theme=light]){--bg:#161614;--fg:#EDEBE4;--mute:#9A978C;--line:#2E2D2A}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:14px/1.45 Geist,system-ui,sans-serif}
main{max-width:1180px;margin:0 auto;padding:32px 16px 64px}
h1{font-weight:600;font-size:22px;letter-spacing:-.02em;margin:0 0 4px}
.sub{font:500 12px "Geist Mono",monospace;color:var(--mute);letter-spacing:.06em;text-transform:uppercase;margin:0 0 28px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,300px));gap:20px;justify-content:start}@media(max-width:480px){main{max-width:332px}}
.mood h2{font:500 12px "Geist Mono",monospace;letter-spacing:.06em;text-transform:uppercase;margin:0 0 10px;display:flex;justify-content:space-between;gap:8px}
.mood h2 span{color:var(--mute);white-space:nowrap}
.sheet{aspect-ratio:210/297;border-radius:4px;overflow:hidden;box-shadow:0 0 0 1px var(--line);display:flex;flex-direction:column;background:var(--paper);color:var(--ink);font-size:8px}
.cv{background:var(--brand);color:var(--paper);padding:14px;flex:0 0 34%;display:flex;flex-direction:column;justify-content:flex-end;position:relative;overflow:hidden}
.cv .k{font:500 6px "Geist Mono",monospace;letter-spacing:.1em;color:var(--coral);text-transform:uppercase}
.cv .t{font-weight:700;font-size:17px;letter-spacing:-.03em;line-height:1}
.cv .big{position:absolute;right:-6px;top:-10px;font-weight:700;font-size:64px;color:var(--gold);letter-spacing:-.06em;line-height:1}
.bd{padding:12px 14px;display:flex;flex-direction:column;gap:7px;flex:1}
.bar{background:var(--brand);color:var(--paper);padding:4px 6px;font-weight:600;font-size:8px;display:flex;gap:6px}.bar i{font-style:normal;color:var(--coral);font-family:"Geist Mono",monospace}
.p{color:var(--ink);line-height:1.4}.lab{font:500 5.5px "Geist Mono",monospace;letter-spacing:.1em;color:var(--slate);text-transform:uppercase}
.row{display:flex;justify-content:space-between;border-top:.5px solid var(--coral);padding-top:3px}
.cards{display:grid;grid-template-columns:1fr 1fr;gap:4px}.cards div{padding:5px;border-radius:2px;font-weight:600}
.n{font-weight:700;font-size:15px;letter-spacing:-.04em;color:var(--ink)}.acc{color:var(--electric);font-family:"Geist Mono",monospace;font-size:6px}
.sw{display:grid;grid-template-columns:repeat(6,1fr);margin-top:10px;border-radius:4px;overflow:hidden;box-shadow:0 0 0 1px var(--line)}
.sw div{aspect-ratio:1;display:flex;align-items:flex-end;padding:3px;overflow:hidden;font:500 6.5px "Geist Mono",monospace;letter-spacing:.02em}
.chk{margin-top:8px;font:500 11px "Geist Mono",monospace;color:var(--mute);display:flex;flex-wrap:wrap;gap:4px 10px}
"""

def preview_block(pal, mood):
    v = ";".join(f"--{r}:{pal[r]}" for r in ROLE_NAMES)
    sw = "".join(f'<div style="background:{pal[r]};color:{"#000" if luminance(pal[r]) > .35 else "#fff"}" title="{r} {pal[r]}">{r}</div>' for r in ROLE_NAMES)
    worst = min(c / n for _, _, _, c, n in report(pal))
    short = {"body text on page": "text", "labels on page": "labels", "page text on bars": "bar text", "labels on bars": "bar labels"}
    chk = " ".join(f'<span>{c:.1f}:1 {short[l]}</span>' for l, _, _, c, _ in report(pal)[:4])
    return f'''<section class="mood" style="{v}">
<h2>{mood}<span>{MOOD_NOTES[mood]}</span></h2>
<div class="sheet"><div class="cv"><div class="big">Aa</div><div class="k">Proposal · 2027</div><div class="t">Partnership<br>Proposal</div></div>
<div class="bd"><div class="bar"><i>01</i>Executive summary</div>
<div class="p">A short paragraph of body text set in ink on the page colour, so you can judge reading contrast.</div>
<div style="display:flex;gap:10px"><div><div class="n">25</div><div class="lab">teams</div></div><div><div class="n">88</div><div class="lab">debaters</div></div><div><div class="n">≈141</div><div class="lab">guests</div></div></div>
<div class="row"><span class="lab">Venue</span><span>March 2027</span></div><div class="row"><span class="lab">Format</span><span>Keynote · Panel</span></div>
<div class="cards"><div style="background:var(--brand);color:var(--paper)">Platinum <span style="color:var(--steel);font-weight:400">N$ TBC</span></div><div style="background:var(--gold);color:var(--paper)">Gold</div><div style="background:var(--mist)">Silver</div><div style="background:var(--frost);color:var(--slate)">Bronze</div></div>
<div class="acc">→ next steps</div></div></div>
<div class="sw">{sw}</div>
<div class="chk">{chk}</div></section>'''

def preview_html(seed_label, pals):
    blocks = "".join(preview_block(p, m) for m, p in pals.items())
    return f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(seed_label)} palette</title>
<link href="https://fonts.googleapis.com/css2?family=Geist:wght@400;600;700&family=Geist+Mono:wght@500&display=swap" rel="stylesheet">
<style>{PREVIEW_CSS}</style></head><body><main>
<h1>{html.escape(seed_label)}</h1><p class="sub">four moods · 12 roles each</p>
<div class="grid">{blocks}</div></main></body></html>'''

# ───────────────────────────── template catalog ─────────────────────────────

LET_RE = re.compile(r'^#let\s+([A-Za-z][\w-]*)\s*=\s*rgb\("(#[0-9A-Fa-f]{6})"\)[^\n]*\n?', re.M)
IMG_RE = re.compile(r'image\(\s*(?:if [^{]*\{\s*)?"([^"]+)"')

def detect_roles(src: str):
    """Map the template's own colour variables onto seed roles by nearest colour."""
    lets = [(m.group(1), m.group(2).upper()) for m in LET_RE.finditer(src)]
    if not lets:
        sys.exit("seed: no `#let name = rgb(\"#xxxxxx\")` colour lines found in that template.")
    byname = dict(lets)
    seed = byname.get("brand") or byname.get("primary")
    if not seed:   # darkest-but-not-ink, most saturated
        cands = [(h, hex_oklch(h)) for _, h in lets]
        mids = [c for c in cands if 0.26 <= c[1][0] <= 0.46] or cands
        seed = max(mids, key=lambda c: c[1][1])[0]
    ref, _ = generate(seed, "classic", keep=True)
    mapping, taken = {}, {}
    for name, h in lets:
        # a role already holding a *different* colour is penalised, so distinct shades stay distinct
        best = min(ROLE_NAMES, key=lambda r: delta_e(h, ref[r]) - (0.03 if r == name else 0)
                   + (0.08 if taken.get(r, h) != h else 0))
        mapping[name] = best
        taken.setdefault(best, h)
    # the colour the template uses for each role (first wins), to rebuild the original
    original = {}
    for name, h in lets:
        original.setdefault(mapping[name], h)
    for r in ROLE_NAMES:
        original.setdefault(r, ref[r])
    return lets, mapping, original

def convert_template(src: str):
    lets, mapping, original = detect_roles(src)
    first = LET_RE.search(src)
    alias_lines = [f"#let {n} = {mapping[n]}" for n, _ in lets if mapping[n] != n]
    header = '#import "palette.typ": *\n' + ("".join(a + "\n" for a in alias_lines))
    body = src[:first.start()] + "\x00" + LET_RE.sub("", src[first.start():])
    body = body.replace("\x00", header, 1)
    hex2role = {h: mapping[n] for n, h in lets}
    stray = []
    def rep(m):
        h = m.group(1).upper()
        if h in hex2role:
            return hex2role[h]
        near = min(ROLE_NAMES, key=lambda r: delta_e(h, original[r]))
        if delta_e(h, original[near]) < 0.03:   # a hard-coded shade of a palette colour
            return near
        stray.append(h)
        return m.group(0)
    body = re.sub(r'rgb\("(#[0-9A-Fa-f]{6})"\)', rep, body)
    return body, mapping, original, stray

def typst_compile(typ: Path, pdf: Path):
    r = subprocess.run(["typst", "compile", "--root", str(typ.parent), str(typ), str(pdf)], capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"seed: typst failed on {typ}:\n{r.stderr}")

def render_pngs(pdf: Path, prefix: Path, dpi=60, pages=None):
    args = ["pdftoppm", "-r", str(dpi), "-png"]
    if pages:
        args += ["-f", "1", "-l", str(pages)]
    subprocess.run(args + [str(pdf), str(prefix)], check=True)
    return sorted(prefix.parent.glob(prefix.name + "-*.png"), key=lambda p: int(p.stem.rsplit("-", 1)[1]))

def tmpl_dir(name):
    t = templates()
    if name not in t:
        sys.exit(f"seed: no template '{name}'. Templates: {', '.join(t) or 'none'}")
    return t[name]

def build(name, out: Path, pal, stem=None):
    """Copy a template into `out` with a palette and compile it. Returns the PDF path."""
    d = tmpl_dir(name)
    out.mkdir(parents=True, exist_ok=True)
    stem = stem or name
    shutil.copy(d / "template.typ", out / f"{stem}.typ")
    assets = d / "assets"
    if assets.exists():
        shutil.copytree(assets, out, dirs_exist_ok=True)
    (out / "palette.typ").write_text(fmt_typst(pal, name))
    pdf = out / f"{stem}.pdf"
    typst_compile(out / f"{stem}.typ", pdf)
    return pdf

def cmd_add(a):
    src_path = Path(a.file).expanduser().resolve()
    src = src_path.read_text()
    name = a.name or re.sub(r"[^a-z0-9]+", "-", src_path.stem.lower()).strip("-")
    existing = templates().get(name)
    d = (PRIVATE if a.private else CATALOG) / name
    if existing and not a.force:
        sys.exit(f"seed: template '{name}' exists. Use --force to replace it.")
    body, mapping, original, stray = convert_template(src)
    if existing:
        shutil.rmtree(existing)
    (d / "assets").mkdir(parents=True)
    (d / "template.typ").write_text(body)
    copied = []
    for rel in sorted(set(IMG_RE.findall(src))):
        p = (src_path.parent / rel)
        if p.exists():
            (d / "assets" / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(p.resolve(), d / "assets" / rel)
            copied.append(rel)
    first = src.splitlines()[:6]
    desc = a.desc or next((l.lstrip("/ ").strip() for l in first[1:] if l.startswith("//")), "")
    try:
        source = str(src_path.relative_to(HOME))      # keep paths inside the repo relative (no home folder in git)
    except ValueError:
        source = str(src_path)
    meta = dict(name=name, description=desc, source=source, original=original, mapping=mapping)
    (d / "meta.json").write_text(json.dumps(meta, indent=2))
    pdf = build(name, d / ".build", original, "original")
    pngs = render_pngs(pdf, d / ".build" / "thumb", dpi=50, pages=2)
    for i, p in enumerate(pngs[:2], 1):
        shutil.copy(p, d / f"thumb-{i}.png")
    print(f"added '{name}'  ({len(mapping)} colours mapped, {len(copied)} assets)")
    for n, r in mapping.items():
        print(f"  {n:<9} -> {r}")
    if stray:
        print(f"  left as-is (not part of the palette): {', '.join(sorted(set(stray)))}")

def cmd_list(a):
    t = templates()
    if not t:
        return print("catalog is empty. Add one: seed add <file.typ> --name <name>")
    for n, d in t.items():
        m = json.loads((d / "meta.json").read_text())
        tag = " \x1b[33mprivate\x1b[0m" if d.parent == PRIVATE else ""
        print(f"  \x1b[1m{n:<16}\x1b[0m{tag} \x1b[2m{m.get('description','')}\x1b[0m")

def cmd_new(a):
    d = tmpl_dir(a.template)
    meta = json.loads((d / "meta.json").read_text())
    if a.color:
        pal, fixes = generate(a.color, a.mood, a.keep, a.accent)
    else:
        pal, fixes = meta["original"], []
    out = Path(a.out or f"./{a.template}").expanduser()
    pdf = build(a.template, out, pal, a.stem or a.template)
    print(f"{pdf}  ·  edit {out / ((a.stem or a.template) + '.typ')}, colours in {out / 'palette.typ'}")
    for f in fixes:
        print(f"  · adjusted {f}")

def cmd_palette(a):
    seed = resolve_seed(a.color)
    moods = list(MOODS) if (a.all or a.preview) else [resolve_mood(a.mood)]
    pals = {}
    for m in moods:
        pal, fixes = generate(a.color, m, a.keep, a.accent)
        pals[m] = pal
        if a.format == "swatch" and not a.preview:
            print_palette(pal, f"{a.color} · {m}  (seed {seed})", fixes)
    if a.preview:
        p = Path(a.preview).expanduser()
        p.write_text(preview_html(f"{a.color} ({seed})", pals))
        print(f"preview: {p}")
        return
    if a.format != "swatch":
        pal = pals[moods[0]]
        text = {"typst": lambda: fmt_typst(pal, f"{a.color} {moods[0]}"), "css": lambda: fmt_css(pal),
                "json": lambda: json.dumps(pal, indent=2) + "\n"}[a.format]()
        if a.out:
            Path(a.out).expanduser().write_text(text)
            print(f"wrote {a.out}")
        else:
            sys.stdout.write(text)
    print()

def cmd_catalog(a):
    out = Path(a.out).expanduser() if a.out else CATALOG.parent / "site"
    out.mkdir(parents=True, exist_ok=True)
    colours = [c.strip() for c in (a.color or "").split(",") if c.strip()] or [None]
    names = list(templates())
    only = [t.strip() for t in (getattr(a, "templates", None) or "").split(",") if t.strip()]
    if only:
        missing = [t for t in only if t not in names]
        if missing:
            sys.exit(f"seed: no template {', '.join(missing)}. Templates: {', '.join(names)}")
        names = only
    mood = resolve_mood(a.mood)
    sheets = []
    for c in colours:
        if c:
            (out / "palettes").mkdir(exist_ok=True)
            slug = c.lower().replace("#", "")
            pals = {m: generate(c, m, getattr(a, "keep", False), getattr(a, "accent", None))[0] for m in MOODS}
            (out / "palettes" / f"{slug}.html").write_text(preview_html(f"{c} ({resolve_seed(c)})", pals))
            dots = "".join(f'<i style="background:{pals[mood][r]}"></i>' for r in ("brand", "gold", "paper", "electric"))
            sheets.append(f'<a class="chip" href="palettes/{slug}.html"><span class="d">{dots}</span>{html.escape(c)}</a>')
    cards = []
    for n in names:
        meta = json.loads((tmpl_dir(n) / "meta.json").read_text())
        for c in colours:
            tag = (c or "original").lower().replace("#", "") + ("" if not c or mood == "classic" else f"-{mood}")
            pal = generate(c, mood, getattr(a, "keep", False), getattr(a, "accent", None))[0] if c else meta["original"]
            work = out / "build" / f"{n}-{tag}"
            pdf = build(n, work, pal, n)
            shutil.copy(pdf, out / f"{n}-{tag}.pdf")
            for old in out.glob(f"{n}-{tag}-*.png"):
                old.unlink()
            pngs = render_pngs(pdf, out / f"{n}-{tag}", dpi=50)
            dots = "".join(f'<i style="background:{pal[r]}"></i>' for r in ("brand", "gold", "paper", "electric"))
            imgs = "".join(f'<img src="{p.name}" alt="{n} page {i}" loading="lazy">' for i, p in enumerate(pngs, 1))
            cards.append(f'<article><header><b>{html.escape(n)}</b><span class="d">{dots}</span><span class="c">{html.escape(c or "original")}{"" if not c or mood == "classic" else " · " + mood}</span><a href="{n}-{tag}.pdf">PDF</a></header>'
                         f'<p>{html.escape(meta.get("description",""))}</p><div class="pages">{imgs}</div></article>')
    page = f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Template catalog</title>
<link href="https://fonts.googleapis.com/css2?family=Geist:wght@400;600&family=Geist+Mono:wght@500&display=swap" rel="stylesheet">
<style>
:root{{--bg:#F4F3EF;--fg:#1C1B19;--mute:#6B6960;--line:#DEDBD2}}
@media (prefers-color-scheme:dark){{:root:not([data-theme=light]){{--bg:#161614;--fg:#EDEBE4;--mute:#9A978C;--line:#2E2D2A}}}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--bg);color:var(--fg);font:14px/1.45 Geist,system-ui,sans-serif}}
main{{max-width:1180px;margin:0 auto;padding:32px 16px 64px}}h1{{font-weight:600;font-size:22px;letter-spacing:-.02em;margin:0 0 28px}}
article{{border-top:1px solid var(--line);padding:18px 0 26px}}
article header{{display:flex;align-items:center;gap:10px;flex-wrap:wrap}}article b{{font-weight:600;font-size:16px;white-space:nowrap}}
.c{{font:500 12px "Geist Mono",monospace;color:var(--mute);text-transform:uppercase;letter-spacing:.06em;white-space:nowrap}}
.d{{display:inline-flex}}.d i{{width:12px;height:12px;border-radius:50%;margin-left:-3px;box-shadow:0 0 0 1px rgb(0 0 0/.15)}}.d i:first-child{{margin-left:0}}
article a{{margin-left:auto;color:var(--fg);font:500 12px "Geist Mono",monospace;white-space:nowrap}}
article p{{margin:4px 0 12px;color:var(--mute);font-size:13px}}
.pages{{display:flex;gap:10px;overflow-x:auto;padding-bottom:6px}}.pages img{{height:300px;width:auto;border-radius:3px;box-shadow:0 0 0 1px var(--line)}}
@media(max-width:480px){{.pages img{{height:220px}}}}
.chips{{display:flex;flex-wrap:wrap;gap:6px;margin:-14px 0 24px}}.chips span.l{{font:500 12px "Geist Mono",monospace;color:var(--mute);text-transform:uppercase;letter-spacing:.06em;align-self:center;margin-right:4px}}
.chip{{display:inline-flex;align-items:center;gap:7px;height:30px;padding:0 12px;border-radius:999px;box-shadow:inset 0 0 0 1px var(--line);color:var(--fg);text-decoration:none;font:500 13px Geist,sans-serif;white-space:nowrap}}.chip:hover{{box-shadow:inset 0 0 0 1px var(--mute)}}
</style></head><body><main><h1>Template catalog</h1>{('<div class="chips"><span class="l">Palettes</span>' + "".join(sheets) + "</div>") if sheets else ""}{"".join(cards)}</main></body></html>'''
    (out / "index.html").write_text(page)
    shutil.rmtree(out / "build", ignore_errors=True)
    print(f"catalog: {out / 'index.html'}  ({len(names)} templates × {len(colours)} colour{'s' if len(colours) > 1 else ''})")
    return out

# ───────────────────────────── view: build, serve on the tailnet, open ─────────────────────────────

def _listening(port):
    import socket
    with socket.socket() as so:
        so.settimeout(0.3)
        return so.connect_ex(("127.0.0.1", port)) == 0

def serve(folder: Path, port: int) -> str:
    """Serve `folder` on 0.0.0.0:port (detached, survives seed exiting). Returns the tailnet URL."""
    import socket, time, urllib.request
    pidfile = HOME / f".serve-{port}.pid"
    if _listening(port):
        # already serving: fine if it is ours (same folder), otherwise say so
        if not pidfile.exists() or pidfile.read_text().split()[1:2] != [str(folder)]:
            print(f"  note: port {port} is already in use; assuming it serves {folder}")
    else:
        proc = subprocess.Popen([sys.executable, "-m", "http.server", str(port), "--bind", "0.0.0.0", "--directory", str(folder)],
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        pidfile.write_text(f"{proc.pid} {folder}")
        for _ in range(200):          # first start can take a few seconds
            if _listening(port):
                break
            time.sleep(0.1)
    url = f"http://{socket.gethostname().split('.')[0]}:{port}/"
    try:
        urllib.request.urlopen(url, timeout=3).read(1)
    except Exception as e:
        print(f"  warning: {url} did not answer ({e}); try http://localhost:{port}/")
    return url

def cmd_view(a):
    a.color = a.colors
    out = cmd_catalog(a)
    url = serve(out.resolve(), a.port)
    print(f"view: {url}")
    if not a.no_open:
        subprocess.Popen(["xdg-open", url], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)

# ───────────────────────────── cli ─────────────────────────────

def main():
    ap = argparse.ArgumentParser(prog="seed", description="seed: one colour in, a whole document palette out, set into Typst templates.",
                                 formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__.split("\n\n")[1])
    sub = ap.add_subparsers(dest="cmd", required=True)

    def colour_opts(p):
        p.add_argument("--mood", "-m", default="classic", help="classic | deep | paper | soft (aliases: espresso, sand, caramel)")
        p.add_argument("--keep", action="store_true", help="use the seed exactly as the brand colour instead of normalising it")
        p.add_argument("--accent", help="override the accent colour (hex or name)")

    p = sub.add_parser("palette", help="generate a palette from one colour")
    p.add_argument("color", help="hex (#2A4BA0) or a name (brown, blue, teal, burgundy ...)")
    colour_opts(p)
    p.add_argument("--all", "-a", action="store_true", help="show all four moods")
    p.add_argument("--format", "-f", default="swatch", choices=["swatch", "typst", "css", "json"])
    p.add_argument("--out", "-o", help="write to file")
    p.add_argument("--preview", help="write an HTML sheet with all moods to this path")
    p.set_defaults(fn=cmd_palette)

    p = sub.add_parser("add", help="add a Typst file to the catalog (its colours become palette roles)")
    p.add_argument("file"); p.add_argument("--name", "-n"); p.add_argument("--desc", "-d")
    p.add_argument("--force", action="store_true")
    p.add_argument("--private", action="store_true", help="client work: store in catalog/private (git-ignored)")
    p.set_defaults(fn=cmd_add)

    p = sub.add_parser("list", help="list templates"); p.set_defaults(fn=cmd_list)

    p = sub.add_parser("new", help="start a document from a template, optionally recoloured")
    p.add_argument("template"); p.add_argument("color", nargs="?", help="omit to keep the template's original colours")
    colour_opts(p)
    p.add_argument("--out", "-o", help="output folder (default ./<template>)")
    p.add_argument("--stem", help="file name for the .typ/.pdf")
    p.set_defaults(fn=cmd_new)

    p = sub.add_parser("catalog", help="render every template to an HTML gallery")
    p.add_argument("--color", "-c", help="comma-separated colours, e.g. brown,blue,green (default: originals)")
    p.add_argument("--mood", "-m", default="classic")
    p.add_argument("--out", "-o", help="output folder (default seed/site)")
    p.add_argument("--templates", "-t", help="comma-separated templates (default: all)")
    p.set_defaults(fn=cmd_catalog)

    p = sub.add_parser("view", help="colours -> templates -> gallery, served on the tailnet and opened in the browser")
    p.add_argument("colors", nargs="?", help="comma-separated colours, e.g. teal or brown,#2A4BA0 (default: originals)")
    colour_opts(p)
    p.add_argument("--templates", "-t", help="comma-separated templates (default: all)")
    p.add_argument("--out", "-o", help="output folder (default seed/site)")
    p.add_argument("--port", "-p", type=int, default=4831)
    p.add_argument("--no-open", action="store_true", help="build and serve, but don't open a browser")
    p.set_defaults(fn=cmd_view)

    a = ap.parse_args()
    a.fn(a)

if __name__ == "__main__":
    main()
