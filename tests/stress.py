#!/usr/bin/env python3
"""Stress test for seed. Run: python3 tests/stress.py [--quick]

1. palette sweep: every hue x chroma x lightness x mood x keep -> valid colours, contrast checks pass
2. inputs: names, short hex, odd spacing, bad values -> clean errors, never a traceback
3. formats: typst/css/json, and the typst palette compiles
4. templates: every template in many colours and moods compiles, page count never changes
5. cli errors: missing template, duplicate add, file without colours, paths with spaces
"""
import json, random, re, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
import seed as pk  # noqa: E402

QUICK = "--quick" in sys.argv
PK = [sys.executable, str(ROOT / "seed.py")]
fails, counts = [], {}

def check(group, ok, msg):
    counts[group] = counts.get(group, 0) + 1
    if not ok:
        fails.append(f"[{group}] {msg}")

def run(*args, cwd=None):
    return subprocess.run(PK + list(args), capture_output=True, text=True, cwd=cwd)

HEX = re.compile(r"^#[0-9A-F]{6}$")

# 1 ── palette sweep
t0 = time.time()
hues = range(0, 360, 15 if QUICK else 5)
chromas = (0, 0.02, 0.06, 0.12, 0.3)
lights = (0.12, 0.4, 0.7, 0.95)
worst = (99, "")
for h in hues:
    for c in chromas:
        for l in lights:
            seed = pk.oklch_to_hex(l, c, h)
            for mood in pk.MOODS:
                for keep in (False, True):
                    try:
                        pal, _ = pk.generate(seed, mood, keep)
                    except Exception as e:
                        check("sweep", False, f"{seed} {mood} keep={keep}: {e!r}")
                        continue
                    check("sweep", set(pal) == set(pk.ROLE_NAMES) and all(HEX.match(v) for v in pal.values()), f"{seed} {mood}: bad hex {pal}")
                    for label, fg, bg, ratio, need in pk.report(pal):
                        if keep and fg == "paper" and bg == "brand":
                            continue  # --keep promises the exact brand colour, even a light one
                        if keep and bg == "brand":
                            continue
                        check("contrast", ratio >= need - 0.05, f"{seed} {mood} keep={keep}: {label} {ratio:.2f} < {need}")
                        if not keep:
                            worst = min(worst, (ratio / need, f"{label} {seed} {mood}"))
                    # light tones must stay calm: never more colourful than the reference palettes allow
                    if not keep:
                        for r, cap in pk.CAP_WARM.items():
                            check("calm", pk.hex_oklch(pal[r])[1] <= cap + 0.006, f"{seed} {mood}: {r} chroma {pk.hex_oklch(pal[r])[1]:.3f} > {cap}")
                    # the ladder must keep its order: ink darkest, card lightest
                    L = {r: pk.hex_oklch(v)[0] for r, v in pal.items()}
                    check("order", L["ink"] < L["slate"] < L["mist"] <= L["paper"] + 0.02 and L["paper"] <= L["card"] + 0.005,
                          f"{seed} {mood} keep={keep}: lightness order broken {dict((k, round(v, 2)) for k, v in L.items())}")
print(f"sweep: {counts.get('sweep', 0)} palettes in {time.time() - t0:.1f}s, tightest contrast margin {worst[0]:.2f}x ({worst[1]})")

# neutral seeds must give neutral palettes (no invented hue), accents aside
for seed in ("#FFFFFF", "#000000", "#808080", "#3A3A3A", "#F2F2F2", "#1A1A1A", "#FAFAF9"):
    for mood in pk.MOODS:
        for keep in (False, True):
            pal, _ = pk.generate(seed, mood, keep)
            loud = {r: round(pk.hex_oklch(v)[1], 3) for r, v in pal.items() if r not in ("coral", "electric") and pk.hex_oklch(v)[1] > 0.03}
            check("neutral", not loud, f"{seed} {mood} keep={keep}: coloured roles {loud}")

for name in pk.NAMED:
    for mood in pk.MOODS:
        pal, _ = pk.generate(name, mood)
        check("named", all(r >= n - 0.05 for _, _, _, r, n in pk.report(pal)), f"{name} {mood} fails contrast")
for acc in ("rust", "#00FF00", "#FFFFFF", "#000000", "teal"):
    pal, _ = pk.generate("navy", accent=acc)
    check("accent", all(HEX.match(v) for v in pal.values()), f"accent {acc}")
    check("accent", pk.contrast(pal["electric"], pal["paper"]) >= 2.95, f"accent {acc} unreadable on paper")

# 2 ── input parsing (through the CLI, so errors must be clean)
for good in ("brown", "BROWN", " teal ", "#abc", "abc", "#A1B2C3", "a1b2c3", "#000", "#fff", "#FF00FF"):
    r = run("palette", good, "-f", "json")
    ok = r.returncode == 0
    if ok:
        try:
            ok = set(json.loads(r.stdout)) == set(pk.ROLE_NAMES)
        except Exception:
            ok = False
    check("input", ok, f"'{good}' should work: {r.stderr.strip()[:120]}")
for bad in ("notacolour", "#12345", "#GGGGGG", "", "12", "rgb(1,2,3)"):
    r = run("palette", bad)
    check("input", r.returncode != 0 and "Traceback" not in r.stderr and "seed:" in r.stderr, f"'{bad}' should fail cleanly: rc={r.returncode} {r.stderr.strip()[:120]}")
for bad in ("neon", "x"):
    r = run("palette", "blue", "--mood", bad)
    check("input", r.returncode != 0 and "Traceback" not in r.stderr, f"mood '{bad}' should fail cleanly")

# 3 ── formats
with tempfile.TemporaryDirectory() as td:
    td = Path(td)
    for fmt in ("typst", "css", "json"):
        r = run("palette", "plum", "-f", fmt, "-o", str(td / f"p.{fmt}"))
        check("format", r.returncode == 0 and (td / f"p.{fmt}").stat().st_size > 100, f"{fmt}: {r.stderr[:120]}")
    (td / "palette.typ").write_text((td / "p.typst").read_text())
    roles = ", ".join(pk.ROLE_NAMES + ["navy", "sky"])
    (td / "t.typ").write_text('#import "palette.typ": *\n#for c in (' + roles + ',) { box(width: 1cm, height: 1cm, fill: c) }\n')
    r = subprocess.run(["typst", "compile", str(td / "t.typ")], capture_output=True, text=True)
    check("format", r.returncode == 0, f"typst palette does not compile: {r.stderr[:200]}")
    r = run("palette", "teal", "--preview", str(td / "v.html"))
    check("format", r.returncode == 0 and "<section" in (td / "v.html").read_text(), "preview html")

# 4 ── every template, many colours and moods; layout (page count) must not move
names = list(pk.templates())
rng = random.Random(7)
seeds = ["brown", "navy", "#FF00FF", "#FFFFFF", "#000000", "#808080", "olive", "#00FFAA", "burgundy", "#123"]
seeds += [pk.oklch_to_hex(rng.uniform(.15, .9), rng.uniform(0, .25), rng.uniform(0, 360)) for _ in range(2 if QUICK else 8)]
t0 = time.time()
with tempfile.TemporaryDirectory(prefix="pk stress ") as td:   # a space in the path on purpose
    for n in names:
        base = run("new", n, "-o", f"{td}/{n}-orig")
        check("build", base.returncode == 0, f"{n} original: {base.stderr[:200]}")
        pages = int(re.search(r"Pages:\s+(\d+)", subprocess.run(["pdfinfo", f"{td}/{n}-orig/{n}.pdf"], capture_output=True, text=True).stdout).group(1))
        for i, s in enumerate(seeds if not QUICK else seeds[:5]):
            mood = list(pk.MOODS)[i % 4]
            out = f"{td}/{n}-{i}"
            r = run("new", n, s, "--mood", mood, "-o", out)
            ok = r.returncode == 0
            check("build", ok, f"{n} {s} {mood}: {r.stderr[:200]}")
            if ok:
                info = subprocess.run(["pdfinfo", f"{out}/{n}.pdf"], capture_output=True, text=True).stdout
                p = int(re.search(r"Pages:\s+(\d+)", info).group(1))
                check("layout", p == pages, f"{n} {s} {mood}: {p} pages, original has {pages}")
    print(f"templates: {len(names)} × {len(seeds) if not QUICK else 5} colours in {time.time() - t0:.1f}s")

    # 5 ── cli errors
    r = run("new", "does-not-exist", "blue", "-o", f"{td}/x")
    check("cli", r.returncode != 0 and "Traceback" not in r.stderr, "missing template")
    (Path(td) / "nocolour.typ").write_text("= Hello\nNo colours here.\n")
    r = run("add", f"{td}/nocolour.typ", "--name", "zz-stress")
    check("cli", r.returncode != 0 and "Traceback" not in r.stderr, f"file without colours: {r.stderr[:160]}")
    r = run("add", str(ROOT / "sources/landscape.typ"), "--name", "landscape")
    check("cli", r.returncode != 0 and "exists" in r.stderr, "duplicate add without --force")
    r = run("catalog", "-t", "nope", "-o", f"{td}/site")
    check("cli", r.returncode != 0 and "Traceback" not in r.stderr, "catalog with unknown template")
    r = run("view", "teal", "-t", "landscape", "-o", f"{td}/site", "--no-open", "-p", "48999")
    check("cli", r.returncode == 0 and "http://" in r.stdout, f"view on a spare port: {r.stderr[:160]}")
    subprocess.run(["pkill", "-f", "http.server 48999"], capture_output=True)
    check("cli", "zz-stress" not in pk.templates(), "failed add left a folder behind")

print()
for g, n in counts.items():
    bad = sum(1 for f in fails if f.startswith(f"[{g}]"))
    print(f"  {'✓' if not bad else '✗'} {g:<9} {n - bad}/{n}")
if fails:
    print(f"\n{len(fails)} failures:")
    for f in fails[:40]:
        print("  " + f)
    sys.exit(1)
print("\nall passed")
