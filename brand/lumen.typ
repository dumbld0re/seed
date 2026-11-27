// Lumen logo (fictional brand). The SVG mark is recoloured from the palette, so it follows every generated colour.
#let lumen-svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 48 48\"><g fill=\"#000\"><path d=\"M22 2 A19 19 0 0 0 22 40 Z\"/><path d=\"M26 8 A19 19 0 0 1 26 46 Z\"/></g></svg>"
#let lumen-mark(h, c) = box(height: h, baseline: 18%, image(bytes(lumen-svg.replace("#000", c.to-hex())), format: "svg", height: h))
#let lumen-lockup(h, c) = box(height: h, grid(columns: 4, column-gutter: (h * 0.3, h * 0.36, h * 0.36), align: horizon,
  lumen-mark(h, c),
  text(font: "Geist", size: h * 0.8, weight: 600, tracking: -0.035em, fill: c)[lumen],
  line(angle: 90deg, length: h * 0.62, stroke: 0.6pt + c.transparentize(45%)),
  text(font: "Geist", size: h * 0.34, weight: 400, fill: c.transparentize(15%))[#par(leading: 0.3em)[debate \ society]]))
