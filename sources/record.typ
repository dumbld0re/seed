// Lumen Industry Forum 2027 — Partnership & Sponsorship Proposal
// v3 "The Record": original proposal content only, set like a debate transcript.
// Signature: a wide marginalia column carries every section; body lines are numbered like a record.
#let ink = rgb("#1A1503")
#let brand = rgb("#593E24")
#let gold = rgb("#734C10")
#let slate = rgb("#6E6A5E")
#let steel = rgb("#D9C9A8")
#let tan = rgb("#B89A6A")
#let paper = rgb("#F9F2D9")
#let coral = rgb("#F49E86")
#let electric = rgb("#EE6D49")

// Lumen logo (fictional brand). The SVG mark is recoloured from the palette, so it follows every generated colour.
#let lumen-svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 48 48\"><g fill=\"#000\"><path d=\"M22 2 A19 19 0 0 0 22 40 Z\"/><path d=\"M26 8 A19 19 0 0 1 26 46 Z\"/></g></svg>"
#let lumen-mark(h, c) = box(height: h, baseline: 18%, image(bytes(lumen-svg.replace("#000", c.to-hex())), format: "svg", height: h))
#let lumen-lockup(h, c) = box(height: h, grid(columns: 4, column-gutter: (h * 0.3, h * 0.36, h * 0.36), align: horizon,
  lumen-mark(h, c),
  text(font: "Geist", size: h * 0.8, weight: 600, tracking: -0.035em, fill: c)[lumen],
  line(angle: 90deg, length: h * 0.62, stroke: 0.6pt + c.transparentize(45%)),
  text(font: "Geist", size: h * 0.34, weight: 400, fill: c.transparentize(15%))[#par(leading: 0.3em)[debate \ society]]))

#let partner = "[Partner / organisation name]"
#let founder = "Lena Hart"
#let role = "Founder & Executive Director"
#let email = "hello@lumen.example"
#let phone = "+00 123 456 789"

// page geometry: wide left margin is the marginalia column
#let ml = 62mm
#let mr = 20mm
#let gut = 6mm             // space between margin column and body
#let mcol = ml - 18mm - gut // usable width of the margin column

#set document(title: "Lumen Industry Forum 2027 — Partnership proposal", author: founder)
#set page(paper: "a4", margin: (left: ml, right: mr, top: 26mm, bottom: 22mm), fill: paper,
  header: context {
    let n = counter(page).get().first()
    if n > 1 {
      place(left, dx: -(ml - 18mm), dy: 12mm,
        text(font: "Geist Mono", size: 7pt, tracking: 0.08em, fill: slate)[#upper[Lumen · Record of proposal]])
    }
  },
  footer: context [
    #set text(font: "Geist Mono", size: 7pt, fill: slate, tracking: 0.08em)
    #place(left, dx: -(ml - 18mm), upper[Industry Forum 2027])
    #h(1fr) #counter(page).display("01")
  ])
#set text(font: "Geist", size: 9.5pt, fill: brand, lang: "en", region: "gb", number-type: "lining", number-width: "tabular")
#set par(leading: 0.7em, spacing: 1.1em)
// line numbers down the right edge, every fifth line, restarting each page
#set par.line(numbering: n => if calc.rem(n, 5) == 0 { text(font: "Geist Mono", size: 6pt, fill: coral)[#n] }, number-margin: right, number-clearance: 6mm, numbering-scope: "page")

#let label(t, fill: slate) = text(font: "Geist Mono", size: 7pt, tracking: 0.08em, fill: fill, upper(t))
#let tbc = text(font: "Geist Mono", size: 8pt, fill: slate)[TBC]
#show link: it => underline(offset: 2pt, stroke: 0.4pt + tan, it)
#set table(column-gutter: 10pt, stroke: (x, y) => (top: if y == 0 { 1pt + brand } else { 0.4pt + coral }), inset: (x: 0pt, y: 6pt))
#show table.cell.where(y: 0): set text(font: "Geist Mono", size: 7pt, tracking: 0.06em, fill: slate)
#show table: set par.line(numbering: none)
#show grid: set par.line(numbering: none)
#set list(marker: text(fill: electric)[—], indent: 0pt, body-indent: 8pt)

// Section heading: number and title hang in the margin column, a hairline runs across the body.
#let secno = counter("sec")
#show heading.where(level: 1): it => {
  secno.step()
  block(above: 2.4em, below: 1em, width: 100%, breakable: false)[
    #place(left + top, dx: -(ml - 18mm), box(width: mcol)[
      #context text(font: "Geist Mono", size: 8pt, fill: electric)[§ #secno.display(n => if n < 10 { "0" + str(n) } else { str(n) })]
      #v(-2pt)
      #text(font: "Geist Serif", size: 17pt, weight: 600, tracking: -0.02em)[#par(leading: 0.45em)[#it.body]]
    ])
    #line(length: 100%, stroke: 1pt + brand)
  ]
}
#show heading.where(level: 2): it => block(above: 1.6em, below: 0.7em)[
  #place(left + top, dx: -(ml - 18mm), box(width: mcol, label(it.body, fill: gold)))
  #line(length: 100%, stroke: 0.4pt + coral)
]

// something that hangs in the margin column, level with the body
#let aside(body) = place(left + top, dx: -(ml - 18mm), box(width: mcol, body))
// a brown band from the page's left edge to its right edge
#let band(body) = pad(left: -ml, right: -mr, block(width: 100%, fill: brand, inset: (left: ml, right: mr, y: 18pt), breakable: false, body))

// ---------- cover ----------
#page(fill: brand, margin: 0pt, header: none, footer: none)[
  #set par.line(numbering: none)
  // the giant cropped word, set vertically up the right edge
  #place(right + bottom, dx: 16mm, dy: -8mm,
    rotate(-90deg, reflow: true, text(font: "Geist", size: 232pt, weight: 700, tracking: -0.06em, fill: gold)[Debate]))
  #block(inset: 18mm, height: 100%, width: 100%)[
    #set text(fill: paper)
    #label(fill: steel)[Partnership & sponsorship proposal] \
    #label(fill: steel)[November 2026]
    #v(1fr)
    #block(width: 52%)[
      #text(font: "Geist Mono", size: 9pt, fill: coral, tracking: 0.04em)[Lumen · 2027]
      #v(4pt)
      #text(font: "Geist", size: 34pt, weight: 700, tracking: -0.04em)[#par(leading: 0.32em)[Lumen \ Industry \ Forum]]
      #v(10pt)
      #text(font: "Geist Serif", size: 15pt, weight: 500)[#par(leading: 0.5em)[Putting students in the room with the people shaping their future.]]
      #v(18pt)
      #lumen-lockup(24pt, paper)
      #v(12pt)
      #label(fill: steel)[Prepared for #partner] \
      #label(fill: steel)[Prepared by #founder]
    ]
  ]
]

// ---------- 01 ----------
= Executive summary

Lumen is a youth-led debate and public discourse initiative. In September 2026 its Energy Edition brought nine schools, 88 debaters and a panel of industry voices together in Northport.

In March 2027 we will open our next programme cycle with the *Lumen Industry Forum*: a standalone event where learners meet professionals from government, industry, law, education and other fields through keynotes, a moderated panel and learner questions.

#v(0.6em)
#band[
  #set par.line(numbering: none)
  #set text(fill: paper)
  #aside(label(fill: coral)[Our ask])
  #text(font: "Geist Serif", size: 19pt, weight: 600, tracking: -0.02em)[Partner with the Forum.]
  #v(2pt)
  #text(size: 9.5pt, fill: steel)[Through financial sponsorship, in-kind support such as venue, AV, catering or transport, or by providing a speaker or panellist.]
]

= The 2026 foundation

The inaugural Energy Edition took place on 18–19 September 2026 at Northport High School, Northport, under the theme “The Energy Transition”.

// the record: figures run as a single ruled ledger line
#v(0.4em)
#grid(columns: (1fr,) * 5, column-gutter: 0pt,
  ..(([9], [schools]), ([25], [teams]), ([88], [debaters]), ([18], [adjudicators]), ([≈141], [attendees])).enumerate().map(((i, (n, d))) =>
    block(width: 100%, inset: (left: if i == 0 { 0pt } else { 8pt }, y: 2pt), stroke: (left: if i == 0 { none } else { 0.4pt + coral }))[
      #text(font: "Geist", size: 26pt, weight: 700, tracking: -0.05em)[#n] \
      #v(-4pt)
      #label[#d]
    ])
)
#v(0.4em)

The 2026 programme drew speakers and panellists from Northwind Energy, the Investment Board, Harbor Bank, Studio Kite, Clearline Safety, Bright Path Leadership and the Northport Vocational Centre, and a keynote statement from the national Energy Office. Coverage followed on City Radio Live, Business Weekly and Energy Digest.

#block(inset: (left: 10pt), stroke: (left: 2pt + electric))[
  #set par.line(numbering: none)
  #text(font: "Geist Serif", size: 13pt, weight: 500)[Because the speakers shared the stage days with the debate, sessions were compressed. The Forum gives them dedicated time.]
]

= The Forum

#table(columns: (24mm, 1fr),
  [Item], [Detail],
  [Timing], [March 2027 (date and venue to be confirmed)],
  [Format], [Opening, keynote, speaker sessions, moderated panel, learner Q&A, exhibition and networking, closing.],
  [Audience], [Learners (Grades 8–12), teacher patrons, professionals, partners and online followers. Local schools first.],
  [Theme], [To be confirmed with partners.],
  [Outputs], [Forum delivered; speakers engaged; attendance recorded; discussion points and feedback documented.],
)

// ---------- about ----------
#pagebreak()
= About Lumen

Lumen is a youth-led debate and public discourse initiative that gives young people a platform to engage on issues of national importance. It works through thematic editions that bring learners, industry, government and youth leaders together around national development priorities, aligned to the national development plan.

== Vision
#text(font: "Geist Serif", size: 14pt, weight: 500)[#par(leading: 0.5em)[To cultivate a generation of informed, critical-thinking and engaged young leaders who actively contribute to the country’s development.]]

== Mission
#text(font: "Geist Serif", size: 14pt, weight: 500)[#par(leading: 0.5em)[To empower young people through debate, research and public discourse platforms that promote critical thinking, informed engagement and meaningful participation in matters of national importance.]]

== Leadership team
#table(columns: (1.2fr, 1.3fr, 2fr),
  [Name], [Role], [Background],
  [*Lena Hart*], [Founder & Executive Director], [Law student and youth leader; national team at the Continental Debate Open (2024).],
  [*Theo Brandt*], [Secretary & Administration Coordinator], [Law student; regional student council chair.],
  [*Maya Osei*], [Finance Coordinator], [Quantitative finance student; Chief Whip, Northport Youth Parliament.],
  [*Jonas Reid*], [Operations & Logistics Coordinator], [Public management student; Chairperson, Standing Committee on Education and ICT, Northport Youth Parliament.],
  [*Sara Lind*], [Debate Programme Coordinator], [Law student; experienced debate facilitator and adjudicator.],
)

= Why partner

#for (k, d) in (
  ("Meet", "Meet, mentor and inspire the next generation of the workforce."),
  ("Commit", "Show visible commitment to youth and to the future of your sector."),
  ("Align", "Align with the national development plan and national youth development priorities."),
  ("Reach", "Gain exhibitor space, branding and reach across schools, learners and parents."),
) [
  #block(width: 100%, stroke: (bottom: 0.4pt + coral), inset: (y: 7pt), below: 0pt, breakable: false)[
    #set par.line(numbering: none)
    #grid(columns: (24mm, 1fr), align: (left + horizon, left + horizon),
      text(font: "Geist Serif", size: 15pt, weight: 600)[#k], text(size: 9.5pt)[#d])
  ]
]

// ---------- money ----------
#pagebreak()
= Timeline

#table(columns: (26mm, 18mm, 1fr),
  [When], [Focus], [Key milestones],
  [Now – February], [Planning], [Confirm theme, speakers, venue and partners; invite schools; approach sponsors.],
  [March], [*Forum*], [Host the Forum; record attendance, questions and feedback.],
  [March – April], [Follow-up], [Share highlights; thank partners; issue the post-event report.],
)

= Budget

No separate budget was prepared for this activity in 2026, when speaker sessions, the panel and the debate shared one event budget of *\$232,150*. Amounts below will be entered once supplier quotations are received.

#table(columns: (1.3fr, 2.2fr, 16mm), align: (left, left, right),
  [Budget item], [Covers], [\$],
  [Venue and logistics], [Venue hire, furniture, AV equipment and testing], tbc,
  [Hospitality], [Meals and refreshments], tbc,
  [Human resources], [Moderator, event staff and volunteers], tbc,
  [Speaker support], [Transport and appreciation], tbc,
  [Media and documentation], [Photography, videography, streaming], tbc,
  [Materials], [Printing, stationery, certificates, signage], tbc,
  [Contingency], [Buffer for quotation changes], tbc,
  table.hline(stroke: 1pt + brand),
  [*Total*], [], text(font: "Geist Mono", size: 8pt, weight: 700)[TBC],
)
#text(size: 8pt, fill: slate)[Tentative figures are based on the 2026 budget and will be updated once supplier quotations are received.]

= Accountability

Funds are managed through an activity-based budget and supplier quotations. We keep supporting documents and issue a *post-event report and financial reconciliation* to every partner.

= Risks

#table(columns: (34mm, 1fr),
  [Risk], [Mitigation],
  [Speaker withdrawal], [Reserve speakers and written confirmations.],
  [Low attendance], [Early invitations and school outreach.],
  [Funding shortfall], [Early outreach; programme scaled to confirmed resources.],
)

// ---------- tiers ----------
#pagebreak()
= Partnership opportunities

Investment levels for the Forum will be set once the budget is confirmed.

#v(9mm)
// tier ledger: the tier name hangs in the margin, its terms sit in the body
#v(0.6em)
#for (sw, t, latin, d) in (
  (brand, [Platinum], [Socius Platineus], [Naming rights: “The \[Partner\] Lumen Industry Forum”; headline logo on all materials and broadcasts; keynote or panel opportunity.]),
  (gold, [Gold], [Socius Aureus], [Association with a Forum session or panel; high-visibility social media branding.]),
  (tan, [Silver], [Socius Argenteus], [Official sponsor of a budget line (e.g. Hospitality or Media); logo on the partner wall.]),
  (steel, [Bronze], [Socius Aeneus], [Sponsor of learner materials or certificates; recognition in the post-event report.]),
) [
  #pad(left: -(ml - 18mm), block(width: 100%, stroke: (top: 0.4pt + coral), inset: (y: 10pt), below: 0pt, breakable: false)[
    #set par.line(numbering: none)
    #grid(columns: (mcol + gut, 1fr, 16mm), align: (left + top, left + top, right + top),
      grid(columns: (10pt, 1fr), column-gutter: 6pt,
        move(dy: 5pt, square(size: 8pt, fill: sw)),
        [#text(font: "Geist Serif", size: 17pt, weight: 600)[#t] \ #v(-3pt) #label[#latin]]),
      text(size: 9.5pt)[#d],
      label[\$ TBC],
    )
  ])
]
#pad(left: -(ml - 18mm), line(length: 100%, stroke: 0.4pt + coral))

== In-kind and activity partners
Support a specific part of the activity, in kind or in funds.

#v(0.2em)
#grid(columns: (1fr, 1fr), column-gutter: 16pt,
  ..(
    ([Logistics], [Socius Logisticus]), ([Accommodation], [Socius Hospitii]),
    ([Transport], [Socius Transportis]), ([Knowledge], [Socius Scientiae]),
    ([Technology], [Socius Technologiae]), ([Media], [Socius Mediorum]),
    ([Catering], [Socius Ciborum]), ([Venue], [Socius Loci]),
  ).map(((t, l)) => block(width: 100%, stroke: (bottom: 0.4pt + coral), inset: (y: 6pt))[
    #text(weight: 600)[#t Partner] \ #label[#l]
  ])
)

// ---------- close ----------
= Next steps

We would welcome a meeting to discuss how you would like to be involved. To confirm a partnership, please contact:

#v(0.6em)
#band[
  #set par.line(numbering: none)
  #set text(fill: paper)
  #aside(label(fill: coral)[Contact])
  #text(font: "Geist Serif", size: 19pt, weight: 600)[#founder] \
  #label(fill: steel)[#role]
  #v(8pt)
  #link("mailto:" + email)[#email] · #link("mailto:lena@lumen.example")[lena\@lumen.example] \
  #text(fill: steel)[#phone · Northport]
]

#v(1fr)
#pad(left: -(ml - 18mm), grid(columns: (mcol + gut, 1fr), align: (left + horizon, left + horizon),
  lumen-mark(22pt, brand),
  text(font: "Geist Serif", size: 15pt, weight: 600)[Every voice, better heard.]))
