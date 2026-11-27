# seed

![Landscape template in four generated palettes](docs/preview.png)

`seed` grows a coherent, contrast-checked 12-colour palette from one colour, then sets it into a catalog of Typst document templates.

## Quick look

```sh
seed view teal                              # every template in teal, served + opened in the browser
seed view brown,blue,green -t landscape     # several colours, chosen templates
seed view "#2A4BA0" --mood deep --no-open   # build and serve only
```

`seed view` generates the palettes, builds each template in them, writes a gallery with links to each palette sheet, serves it on `0.0.0.0:4831`, and opens `http://<hostname>:4831/`. On the tailnet that is `http://arch:4831/`, so it works from your phone too. If the server is already running it is reused; change the port with `-p`.

## Palettes

```sh
seed palette brown                      # swatches + contrast checks in the terminal
seed palette "#2A4BA0" --all            # all four moods
seed palette teal --mood deep -f typst -o palette.typ
seed palette blue --preview blue.html   # HTML sheet: four moods on a mock page
seed palette navy --accent rust         # pick your own accent hue
seed palette "#1F3557" --keep           # use the seed exactly as the brand colour
```

Seeds can be a hex code or a name: brown, espresso, chocolate, caramel, blue, navy, royal, sky, denim, green, forest, sage, olive, emerald, teal, red, burgundy, wine, rust, orange, terracotta, gold, mustard, purple, plum, lavender, pink, grey, charcoal, black, slate.

**Moods** (lightness ladders measured from four hand-tuned palettes for a real client proposal):

| mood | feel | was |
|---|---|---|
| `classic` | balanced | the original proposal |
| `deep` | darkest darks, brightest page | espresso |
| `paper` | toned page | sand |
| `soft` | lighter, gentler | caramel |

**How it works.** Every palette has 12 roles: ink, brand, gold, slate, steel, tan, mist, frost, paper, card, coral and electric. The names come from the first templates and stay the same whatever hue you generate. Run `seed palette x` to see what each role is used for. Each role has a target lightness for each mood, and a chroma that is a fixed ratio of the brand's chroma, all worked out in OKLCH.

Warm seeds follow the brown recipe: neutrals drift toward cream and stay rich. Cool seeds follow the navy recipe: tints go almost neutral. Seeds in between blend the two. After generating, `seed` checks the contrast pairs (body text, labels, text and labels on bars, and accents) and nudges any colour that fails.

## Templates

```sh
seed add path/to/doc.typ --name record -d "One-line description"   # import into the catalog
seed list
seed new landscape teal -o ~/Documents/acme/proposal    # copy + recolour + compile
seed new record -o ./draft                               # original colours
seed catalog --color brown,blue,green                    # HTML gallery in ./site
```

`seed add` finds a template's `#let name = rgb("#…")` colour lines and maps each one to a role by nearest colour. It also maps aliases such as `navy`, and any hardcoded shade of a palette colour. Those lines are then replaced with `#import "palette.typ": *`, and the images the template references are copied into `catalog/<name>/assets`. Rebuilt with its original colours, a template comes out pixel-identical to the source PDF.

A template can use any role. To recolour a document later, swap its `palette.typ`:

```sh
seed palette green -f typst -o ~/Documents/acme/proposal/palette.typ && typst compile …
```

Needs Python 3.10+, `typst`, and `pdftoppm` (poppler). No pip packages.

## Catalog

| template | layout |
|---|---|
| `cards` | portrait; colour cover, rounded cards for vision, tiers and partners |
| `bands` | portrait; hairline rules, full-bleed colour bands, a tier ledger |
| `record` | portrait; a wide margin column for headings, numbered lines like a transcript |
| `pulse` | portrait; card grid, stat rows, outcome panels |
| `landscape` | landscape; index tabs down the right edge track the section; crossed-box placeholders for images and graphics |
| `landscape-text` | the same layout, text only: the placeholders become type (a big year, a quote, key facts, a budget bar) |

![Portrait templates in generated palettes](docs/portrait.png)

The portrait templates are filled with sample content for **Lumen**, a made-up debate society, so you can see a finished document. Its logo is drawn in `brand/` and recolours with the palette; see `docs/lumen-brand.png`. Replace the text and the `lumen-*` logo functions with your client's.

The landscape source lives in `sources/landscape.typ`. Its `show-images` flag switches between the two versions. After editing it, run:

```sh
sed 's/^#let show-images = true/#let show-images = false/' sources/landscape.typ > sources/landscape-text.typ
seed add sources/landscape.typ --name landscape --force
seed add sources/landscape-text.typ --name landscape-text --force
```

**Client work stays private.** `seed add file.typ --private` stores a template in `catalog/private/`. It is git-ignored, so client names, contacts and photos never reach the repo, but it works like any other template in `list`, `new`, `catalog` and `view`.

## Tests

```sh
python3 tests/stress.py           # ~2 min: 11.5k palettes, every template x 18 colours, bad inputs
python3 tests/stress.py --quick   # ~45 s
```

The stress test checks that:

- every palette is valid and passes its contrast checks;
- light tones stay calm, and the lightness ladder keeps its order;
- greys stay grey;
- every template compiles in every colour without its page count changing;
- bad input fails with a clear message instead of a traceback.
