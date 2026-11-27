// Lumen Industry Forum 2027 — Partnership & Sponsorship Proposal
// v2: original proposal content only, no rounded cards. Rules, full-bleed bands and a tier ledger.
// Palette: cream paper, brown bars, coral rules.
#let ink = rgb("#1A1503")      // text
#let brand = rgb("#593E24")    // brown bars: cover, ask, contact, lead cards
#let navy = rgb("#734C10")     // golden brown
#let navy7 = rgb("#734C10")
#let slate = rgb("#6E6A5E")    // muted text and labels
#let steel = rgb("#D9C9A8")    // labels on brown
#let mist = rgb("#E8DDBF")     // light card fill
#let frost = rgb("#EFE6C8")
#let paper = rgb("#F9F2D9")    // cream page
#let card = rgb("#FDF9EC")
#let coral = rgb("#F49E86")    // table rules
#let sky = rgb("#F49E86")      // accent on brown
#let electric = rgb("#EE6D49") // accent on cream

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

#set document(title: "Lumen Industry Forum 2027 — Partnership proposal", author: founder)
#set page(paper: "a4", margin: (x: 22mm, top: 24mm, bottom: 22mm), fill: paper,
  footer: context [
    #set text(font: "Geist Mono", size: 7.5pt, fill: slate, tracking: 0.06em)
    #upper[Lumen · Industry Forum 2027 · Partnership proposal] #h(1fr) #counter(page).display()
  ])
#set text(font: "Geist", size: 10pt, fill: brand, lang: "en", region: "gb", number-type: "lining", number-width: "tabular")
#set par(leading: 0.68em, spacing: 1.1em, justify: false)
#show heading.where(level: 1): it => block(above: 2.2em, below: 0.9em)[
  #set text(font: "Geist Serif", size: 22pt, weight: 600, tracking: -0.02em)
  #it.body]
#show heading.where(level: 2): it => block(above: 1.4em, below: 0.6em)[
  #set text(font: "Geist", size: 11pt, weight: 700)
  #it.body]
#let label(t) = text(font: "Geist Mono", size: 7.5pt, tracking: 0.08em, fill: slate, upper(t))
#let tbc = text(font: "Geist Mono", size: 8.5pt, fill: slate)[TBC]
#show link: it => underline(offset: 2pt, stroke: 0.4pt + slate, it)
#set table(column-gutter: 12pt, stroke: (x, y) => (top: if y == 0 { 1pt + brand } else { 0.4pt + coral }), inset: (x: 0pt, y: 6.5pt))
#show table.cell.where(y: 0): set text(font: "Geist Mono", size: 7.5pt, tracking: 0.06em, fill: slate)
#set list(marker: text(fill: electric)[■], indent: 0pt, body-indent: 8pt, spacing: 0.75em)

#let stat(n, d) = block(stroke: (top: 1pt + brand), inset: (top: 10pt), width: 100%)[
  #block(height: 20pt, below: 8pt, align(bottom, text(size: 24pt, weight: 700, tracking: -0.04em, top-edge: "cap-height", bottom-edge: "baseline")[#n]))
  #text(size: 8.5pt, fill: slate)[#d]
]
// full-bleed brown band, square edges, runs to both page edges
#let band(body) = pad(x: -22mm, block(width: 100%, fill: brand, inset: (x: 22mm, y: 18pt), breakable: false, body))
// a numbered editorial row: big mono numeral, title, text, under a heavy rule
#let entry(n, t, d) = block(width: 100%, stroke: (top: 1.6pt + brand), inset: (top: 8pt), breakable: false)[
  #grid(columns: (8mm, 1fr), column-gutter: 4pt,
    move(dy: 3pt, text(font: "Geist Mono", size: 9pt, fill: electric)[#n]),
    stack(spacing: 6pt, text(font: "Geist Serif", size: 15pt, weight: 600)[#t], text(size: 9pt, fill: slate)[#d]))
]

// ---------- cover ----------
#page(fill: brand, margin: 22mm, footer: none)[
  #set text(fill: paper)
  #grid(columns: (1fr, auto), label[#text(fill: steel)[Partnership & sponsorship proposal]], label[#text(fill: steel)[November 2026]])
  #v(1fr)
  #text(font: "Geist", size: 60pt, weight: 700, tracking: -0.045em)[#par(leading: 0.3em)[Lumen \ Industry \ Forum]]
  #v(-0.6em)
  #text(font: "Geist Mono", size: 13pt, weight: 500, fill: sky, tracking: 0.02em)[2027 · by Lumen]
  #v(1.8em)
  #block(width: 86%)[#text(font: "Geist Serif", size: 26pt, weight: 600, tracking: -0.02em)[Putting students in the room with the people shaping their future.]]
  #v(2.4em)
  #grid(columns: (auto, 1fr), align: (left + bottom, right + bottom),
    lumen-lockup(30pt, paper),
    [#label[#text(fill: steel)[Prepared for #partner]] \ #v(1pt) #label[#text(fill: steel)[Prepared by #founder]]],
  )
]

// ---------- summary ----------
= Executive summary

Lumen is a youth-led debate and public discourse initiative. In September 2026 its Energy Edition brought nine schools, 88 debaters and a panel of industry voices together in Northport.

In March 2027 we will open our next programme cycle with the *Lumen Industry Forum*: a standalone event where learners meet professionals from government, industry, law, education and other fields through keynotes, a moderated panel and learner questions.

#v(0.4em)
#band[
  #set text(fill: paper)
  #grid(columns: (32mm, 1fr), column-gutter: 8pt,
    label[#text(fill: sky)[Our ask]],
    [
      #text(font: "Geist Serif", size: 17pt, weight: 600)[Partner with the Forum.]
      #v(2pt)
      #text(size: 10pt, fill: steel)[Through financial sponsorship, in-kind support such as venue, AV, catering or transport, or by providing a speaker or panellist.]
    ])
]

= The 2026 foundation

The inaugural Energy Edition took place on 18–19 September 2026 at Northport High School, Northport, under the theme “The Energy Transition”.

#grid(columns: (1fr,) * 5, column-gutter: 12pt,
  stat[9][schools], stat[25][teams], stat[88][debaters], stat[18][adjudicators], stat[≈141][attendees],
)

#v(0.6em)
The 2026 programme drew speakers and panellists from Northwind Energy, the Investment Board, Harbor Bank, Studio Kite, Clearline Safety, Bright Path Leadership and the Northport Vocational Centre, and a keynote statement from the national Energy Office. Coverage followed on City Radio Live, Business Weekly and Energy Digest.

Because the speakers shared the stage days with the debate, sessions were compressed. *The Forum gives them dedicated time.*

= The Forum

#table(columns: (1fr, 3.4fr),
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

Lumen gives young people a platform to engage on issues of national importance. It works through thematic editions that bring learners, industry, government and youth leaders together around national development priorities, aligned to the national development plan.

#v(0.4em)
#grid(columns: (1fr, 1fr), column-gutter: 14pt,
  ..(([Vision], [To cultivate a generation of informed, critical-thinking and engaged young leaders who actively contribute to the country’s development.]),
     ([Mission], [To empower young people through debate, research and public discourse platforms that promote critical thinking, informed engagement and meaningful participation in matters of national importance.]),
  ).map(((t, d)) => block(width: 100%, stroke: (top: 1.6pt + brand), inset: (top: 8pt))[
    #label[#text(fill: electric)[#t]]
    #v(4pt)
    #text(font: "Geist Serif", size: 12.5pt, weight: 500)[#par(leading: 0.55em)[#d]]
  ])
)

== Leadership team
#table(columns: (1.35fr, 1.5fr, 2.4fr),
  [Name], [Role], [Background],
  [*Lena Hart*], [Founder & Executive Director], [Law student and youth leader; national team at the Continental Debate Open (2024).],
  [*Theo Brandt*], [Secretary & Administration Coordinator], [Law student; regional student council chair.],
  [*Maya Osei*], [Finance Coordinator], [Quantitative finance student; Chief Whip, Northport Youth Parliament.],
  [*Jonas Reid*], [Operations & Logistics Coordinator], [Public management student; Chairperson, Standing Committee on Education and ICT, Northport Youth Parliament.],
  [*Sara Lind*], [Debate Programme Coordinator], [Law student; experienced debate facilitator and adjudicator.],
)

= Why partner

#grid(columns: (1fr, 1fr), column-gutter: 14pt, row-gutter: 14pt,
  entry([01], [Meet], [Meet, mentor and inspire the next generation of the workforce.]),
  entry([02], [Commit], [Show visible commitment to youth and to the future of your sector.]),
  entry([03], [Align], [Align with the national development plan and national youth development priorities.]),
  entry([04], [Reach], [Gain exhibitor space, branding and reach across schools, learners and parents.]),
)

// ---------- money ----------
#pagebreak()
= Timeline

#table(columns: (1.2fr, 1fr, 3.2fr),
  [When], [Focus], [Key milestones],
  [Now – February], [Planning], [Confirm theme, speakers, venue and partners; invite schools; approach sponsors.],
  [March], [*Forum*], [Host the Forum; record attendance, questions and feedback.],
  [March – April], [Follow-up], [Share highlights; thank partners; issue the post-event report.],
)

= Budget

#text(fill: slate)[No separate budget was prepared for this activity in 2026, when speaker sessions, the panel and the debate shared one event budget of *\$232,150*. Amounts below will be entered once supplier quotations are received.]

#table(columns: (1.4fr, 2.6fr, 1fr), align: (left, left, right),
  [Budget item], [Covers], [Tentative (\$)],
  [Venue and logistics], [Venue hire, furniture, AV equipment and testing], tbc,
  [Hospitality], [Meals and refreshments], tbc,
  [Human resources], [Moderator, event staff and volunteers], tbc,
  [Speaker support], [Transport and appreciation], tbc,
  [Media and documentation], [Photography, videography, streaming], tbc,
  [Materials], [Printing, stationery, certificates, signage], tbc,
  [Contingency], [Buffer for quotation changes], tbc,
  table.hline(stroke: 1pt + brand),
  [*Total*], [], text(font: "Geist Mono", size: 8.5pt, weight: 700)[TBC],
)
#text(size: 8.5pt, fill: slate)[Tentative figures are based on the 2026 budget and will be updated once supplier quotations are received.]

= Accountability

Funds are managed through an activity-based budget and supplier quotations. We keep supporting documents and issue a *post-event report and financial reconciliation* to every partner.

= Risks

#table(columns: (1.2fr, 2.8fr),
  [Risk], [Mitigation],
  [Speaker withdrawal], [Reserve speakers and written confirmations.],
  [Low attendance], [Early invitations and school outreach.],
  [Funding shortfall], [Early outreach; programme scaled to confirmed resources.],
)

// ---------- tiers ----------
#pagebreak()
= Partnership opportunities

Investment levels for the Forum will be set once the budget is confirmed.

#v(0.3em)
#block(width: 100%, stroke: (top: 1.6pt + brand))[
#for (sw, t, latin, d) in (
    (brand, [Platinum], [Socius Platineus], [Naming rights: “The \[Partner\] Lumen Industry Forum”; headline logo on all materials and broadcasts; keynote or panel opportunity.]),
    (navy, [Gold], [Socius Aureus], [Association with a Forum session or panel; high-visibility social media branding.]),
    (rgb("#B89A6A"), [Silver], [Socius Argenteus], [Official sponsor of a budget line (e.g. Hospitality or Media); logo on the partner wall.]),
    (steel, [Bronze], [Socius Aeneus], [Sponsor of learner materials or certificates; recognition in the post-event report.]),
  ) [
  #block(width: 100%, stroke: (bottom: 0.4pt + coral), inset: (y: 11pt), breakable: false)[
    #grid(columns: (8pt, 40mm, 1fr, 18mm), column-gutter: 10pt, align: (left + top, left + top, left + top, right + top),
      move(dy: 4pt, square(size: 8pt, fill: sw)),
      [#text(font: "Geist Serif", size: 17pt, weight: 600)[#t] \ #v(-2pt) #text(font: "Geist Mono", size: 7pt, tracking: 0.06em, fill: slate, upper(latin))],
      text(size: 9pt)[#d],
      text(font: "Geist Mono", size: 8pt, fill: slate)[\$ TBC],
    )
  ]
]
]

== In-kind and activity partners
Support a specific part of the activity, in kind or in funds.

#v(0.3em)
#grid(columns: (1fr,) * 4, column-gutter: 12pt, row-gutter: 12pt,
  ..(
    ([Logistics], [Socius Logisticus]), ([Accommodation], [Socius Hospitii]),
    ([Transport], [Socius Transportis]), ([Knowledge], [Socius Scientiae]),
    ([Technology], [Socius Technologiae]), ([Media], [Socius Mediorum]),
    ([Catering], [Socius Ciborum]), ([Venue], [Socius Loci]),
  ).map(((t, l)) => block(width: 100%, stroke: (top: 0.6pt + coral), inset: (top: 7pt, bottom: 2pt))[
    #text(size: 10pt, weight: 600)[#t]
    #v(2pt)
    #text(font: "Geist Mono", size: 7pt, tracking: 0.04em, fill: slate, upper(l))
  ])
)

// ---------- close ----------
= Next steps

We would welcome a meeting to discuss how you would like to be involved. To confirm a partnership, please contact:

#v(0.6em)
#band[
  #set text(fill: paper)
  #grid(columns: (1fr, auto), align: (left + horizon, right + horizon), column-gutter: 16pt,
    [
      #text(font: "Geist Serif", size: 18pt, weight: 600)[#founder] \
      #v(2pt)
      #label[#text(fill: steel)[#role]]
    ],
    [
      #set align(right)
      #text(size: 10pt)[#link("mailto:" + email)[#email]] \
      #text(size: 10pt)[#link("mailto:lena@lumen.example")[lena\@lumen.example]] \
      #text(size: 10pt, fill: mist)[#phone · Northport]
    ],
  )
]

#v(1fr)
#grid(columns: (auto, 1fr), column-gutter: 8pt, align: horizon,
  lumen-mark(18pt, brand),
  label[Every voice, better heard],
)
