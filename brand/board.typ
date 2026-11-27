// Lumen brand board: lockups on brand colour and cream, app icon, pattern, small sizes.
#import "lumen.typ": lumen-mark, lumen-lockup
#let brand = rgb("#593E24")
#let paper = rgb("#F9F2D9")
#let ink = rgb("#1A1503")
#let coral = rgb("#EE6D49")
#let navy = rgb("#1F3557")
#set page(width: 320mm, height: 180mm, margin: 8mm, fill: rgb("#161412"))
#let tile(f, body, r: 10pt) = block(width: 100%, height: 100%, fill: f, radius: r, clip: true, body)
#grid(columns: (1.35fr, 1fr, 1fr), rows: (1fr, 1fr), gutter: 6mm,
  grid.cell(rowspan: 2, tile(brand, align(center + horizon, lumen-lockup(30pt, paper)))),
  tile(paper, align(center + horizon, lumen-lockup(19pt, brand))),
  tile(navy, {
    // pattern: the mark tiled, alternate rows shifted half a step
    for row in range(0, 9) {
      for col in range(-1, 9) {
        place(dx: col * 13mm + calc.rem(row, 2) * 6.5mm, dy: row * 10mm - 3mm, lumen-mark(7mm, paper.transparentize(80%)))
      }
    }
    place(center + horizon, lumen-mark(20mm, paper))
  }),
  tile(rgb("#E8E8E8"), align(center + horizon, stack(dir: ltr, spacing: 9mm,
    // app icon
    box(width: 26mm, height: 26mm, radius: 6mm, fill: coral, align(center + horizon, lumen-mark(15mm, paper))),
    // favicon sizes
    stack(spacing: 5mm, ..(12, 8, 5).map(s => box(width: s * 1mm, height: s * 1mm, radius: s * 0.22mm, fill: ink, align(center + horizon, lumen-mark(s * 0.6mm, paper)))))))),
  tile(ink, align(center + horizon, stack(spacing: 6mm,
    lumen-lockup(16pt, paper),
    lumen-lockup(16pt, coral)))),
)
