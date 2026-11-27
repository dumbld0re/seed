# seed

![Four document templates, each in a different colour](docs/hero.webp)

**Pick one colour. Get a finished-looking document.**

seed is a small tool for making good-looking PDFs: proposals, project outlines, reports. You give it one colour, like *teal* or *burgundy*. It works out a whole set of shades that go together: deep ones for covers and headings, soft ones for the pages, and one bright accent. It checks that the text stays easy to read, then pours those colours into a ready-made template and gives you the PDF.

No design skills needed, and no fiddling with colour pickers.

## What you get

**A colour set from any colour.** One colour becomes twelve, each with a job: text, headings, page, highlights and so on. Each colour comes in four moods:

- **classic:** balanced
- **deep:** the darkest darks and the brightest page
- **paper:** a warm, toned page
- **soft:** lighter and gentler

![One colour turned into four moods](docs/palette-sheet.png)

**Ready-made templates.** These are documents you fill in rather than design from scratch. There are six to start with:

| Template | What it looks like |
|---|---|
| **cards** | Portrait. A bold colour cover, with information in tidy rounded boxes. |
| **bands** | Portrait. Clean lines and wide colour bands across the page. |
| **record** | Portrait. Headings in a wide side margin, like a printed transcript. |
| **pulse** | Portrait. Grids of facts and figures, good for numbers-heavy proposals. |
| **landscape** | Landscape. Index tabs down the edge, like a binder, with boxes marking where your photos and graphics go. |
| **landscape-text** | The same, for documents without pictures. |

![The landscape template in four colours](docs/preview.png)

The sample documents are for **Lumen**, a made-up debate society, so you can see what a finished one looks like. Swap in your own words and logo.

**A gallery in your browser.** Every template in every colour you want to try, side by side, so you can compare before you choose.

## Try it

You need [Python](https://www.python.org/downloads/) (3.10 or newer) and [Typst](https://github.com/typst/typst#installation), the program that turns templates into PDFs. For the browser gallery you also need `pdftoppm`, which comes with Poppler (`brew install poppler` on a Mac, or your Linux package manager).

1. **Download seed** (one time):
   ```sh
   git clone https://github.com/dumbld0re/seed.git
   ln -s "$PWD/seed/seed.py" ~/.local/bin/seed
   ```
2. **See every template in a colour you like:**
   ```sh
   seed view teal
   ```
   Your browser opens a gallery. Try several colours at once: `seed view navy,forest,plum`.
3. **Start a real document:**
   ```sh
   seed new landscape navy -o my-proposal
   ```
   This creates a `my-proposal` folder with the PDF and the file you edit to change its text. After editing, run `typst compile my-proposal/landscape.typ` to update the PDF.

Changed your mind about the colour? Run `seed new` again with a different one.

---

<details>
<summary><b>For developers</b>: every command, how the colours are worked out, adding templates, tests</summary>

### Commands

```sh
seed palette brown                      # swatches + contrast checks in the terminal
seed palette "#2A4BA0" --all            # all four moods
seed palette teal --mood deep -f typst -o palette.typ   # also css, json
seed palette blue --preview blue.html   # HTML sheet: four moods on a mock page
seed palette navy --accent rust         # your own accent hue
seed palette "#1F3557" --keep           # use the seed exactly as the brand colour

seed list
seed new landscape teal --mood paper -o ./draft         # copy + recolour + compile
seed new record -o ./draft                              # the template's original colours
seed catalog --color brown,blue,green -t landscape      # HTML gallery in ./site
seed view teal -t landscape,record -p 4831 --no-open    # gallery, served on 0.0.0.0:<port>
seed add path/to/doc.typ --name minimal -d "One line"   # import a Typst file as a template
seed add client.typ --name acme --private               # stored in catalog/private/ (git-ignored)
```

Seeds can be a hex code or a name: brown, espresso, chocolate, caramel, blue, navy, royal, sky, denim, green, forest, sage, olive, emerald, teal, red, burgundy, wine, rust, orange, terracotta, gold, mustard, purple, plum, lavender, pink, grey, charcoal, black, slate.

Everything runs on Python 3.10+ with no pip packages, plus `typst` and `pdftoppm`.

### How the palette is worked out

There are 12 roles: ink, brand, gold, slate, steel, tan, mist, frost, paper, card, coral and electric. Each role has a target lightness per mood, and a chroma that is a fixed ratio of the brand's chroma, worked out in OKLCH. The lightness ladders were measured from four hand-tuned palettes made for a real proposal.

- **Warm and cool seeds.** Warm seeds follow a brown recipe: neutrals drift toward cream and stay rich. Cool seeds follow a navy recipe: tints go almost neutral. Seeds in between blend the two.
- **Caps.** Light tones and accents are capped, so vivid seeds don't produce neon.
- **Greys.** Near-grey seeds give a true grey ladder with a muted blue accent.
- **Contrast.** Finally, seed checks the contrast pairs (body text, labels, text and labels on bars, accents) and nudges any colour that fails.

### Templates

`seed add` finds a template's `#let name = rgb("#…")` colour lines and maps each to a role by nearest colour, including aliases and hardcoded shades. It replaces them with `#import "palette.typ": *` and copies any images the template uses into `catalog/<name>/assets`. Rebuilt with its original colours, a template comes out pixel-identical to its source.

To recolour a document later, swap its `palette.typ`:

```sh
seed palette green -f typst -o my-proposal/palette.typ && typst compile my-proposal/landscape.typ
```

The landscape source is `sources/landscape.typ`. Its `show-images` flag switches between the two versions:

```sh
sed 's/^#let show-images = true/#let show-images = false/' sources/landscape.typ > sources/landscape-text.typ
seed add sources/landscape.typ --name landscape --force
seed add sources/landscape-text.typ --name landscape-text --force
```

The Lumen logo is drawn in `brand/` as an SVG that recolours with the palette; see `docs/lumen-brand.png`. In a template, replace the text and the `lumen-*` logo functions with your own.

**Client work stays private.** Templates added with `--private` live in `catalog/private/`, which git ignores, so client names, contacts and photos never reach the repo.

### Tests

```sh
python3 tests/stress.py           # ~2 min: 11.5k palettes, every template in 18 colours, bad inputs
python3 tests/stress.py --quick   # ~45 s
```

The stress test checks that:

- every palette is valid and passes its contrast checks;
- light tones stay calm, and the lightness ladder keeps its order;
- greys stay grey;
- every template compiles in every colour without its page count changing;
- bad input fails with a clear message instead of a traceback.

</details>
