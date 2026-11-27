// Landscape proposal: "Binder". A4 landscape, index tabs down the right edge track the section.
// Set show-images to false for the text-only version (the seed catalog keeps both: landscape, landscape-text).
#let show-images = false

#let ink = rgb("#1A1503")
#let brand = rgb("#593E24")
#let gold = rgb("#734C10")
#let slate = rgb("#6E6A5E")
#let steel = rgb("#D9C9A8")
#let tan = rgb("#B89A6A")
#let mist = rgb("#E8DDBF")
#let frost = rgb("#EFE6C8")
#let paper = rgb("#F9F2D9")
#let card = rgb("#FDF9EC")
#let coral = rgb("#F49E86")
#let electric = rgb("#EE6D49")

#let org = "[Organisation]"
#let event = "[Event name] 2027"
#let sections = ("Overview", "Objectives", "Programme", "Budget", "Partnership", "Contact")
#let tabw = 13mm

#let mono(t, size: 7pt, fill: slate) = text(font: "Geist Mono", size: size, tracking: 0.08em, fill: fill, upper(t))
#let nn(n) = if n < 10 { "0" + str(n) } else { str(n) }

// the index tabs: one per section, the current one filled
#let tabs(active, dark) = {
  let th = 210mm / sections.len()
  stack(..sections.enumerate().map(((i, s)) => {
    let on = i + 1 == active
    let f = if on { if dark { paper } else { brand } } else { if dark { none } else { frost } }
    let c = if on { if dark { brand } else { paper } } else { if dark { steel } else { slate } }
    box(width: tabw, height: th, fill: f,
      stroke: (left: if dark and not on { 0.4pt + steel } else { none }, top: if i > 0 and not on and not dark { 0.6pt + paper } else { none }),
      align(center + horizon, rotate(90deg, reflow: true,
        text(font: "Geist Mono", size: 7pt, tracking: 0.1em, fill: c)[#nn(i + 1)#h(6pt)#upper(s)])))
  }))
}

#set document(title: event + " — partnership proposal", author: org)
#set page(paper: "a4", flipped: true, margin: (left: 16mm, right: tabw + 16mm, top: 16mm, bottom: 16mm), fill: paper,
  background: context {
    let pg = here().page()
    let secs = query(<sec>).filter(m => m.location().page() <= pg)
    let active = if secs.len() > 0 { secs.last().value } else { 0 }
    let dark = query(<dark>).any(m => m.location().page() == pg)
    place(right + top, tabs(active, dark))
  },
  footer: context {
    let dark = query(<dark>).any(m => m.location().page() == here().page())
    let c = if dark { steel } else { slate }
    mono(org + " · " + event, fill: c)
    h(1fr)
    text(font: "Geist Mono", size: 7pt, fill: c)[#counter(page).display("01")]
  })
#set text(font: "Geist", size: 9.5pt, fill: ink, lang: "en", region: "gb", number-width: "tabular")
#set par(leading: 0.68em, spacing: 1.05em)
#set list(marker: text(fill: electric)[—], body-indent: 7pt)

// image / graphic placeholder: a tinted box with a crossed frame and a label
#let ph(label, h: 100%, w: 100%, dark: false) = {
  let f = if dark { gold } else { mist }
  let s = if dark { tan } else { tan }
  let c = if dark { paper } else { slate }
  block(width: w, height: h, fill: f, clip: true, breakable: false)[
    #place(line(start: (0%, 0%), end: (100%, 100%), stroke: 0.4pt + s))
    #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.4pt + s))
    #place(center + horizon, box(fill: f, inset: (x: 7pt, y: 5pt), mono(label, fill: c)))
  ]
}

// section opener: kicker + serif title, and the metadata the tabs read
#let sec(n, title) = [
  #metadata(n) <sec>
  #text(font: "Geist Mono", size: 8pt, tracking: 0.1em, fill: electric)[#nn(n) — #upper(sections.at(n - 1))]
  #v(-2pt)
  #text(font: "Geist Serif", size: 30pt, weight: 500, tracking: -0.025em)[#par(leading: 0.4em)[#title]]
]

#let stat(n, l, fill: ink) = [
  #text(font: "Geist", size: 30pt, weight: 700, tracking: -0.05em, fill: fill)[#n] \
  #v(-6pt)
  #mono(l)
]

// ───────────── cover ─────────────
#page(fill: brand)[
  #metadata(true) <dark>
  #set text(fill: paper)
  #grid(columns: (1.2fr, 1fr), column-gutter: 14mm, rows: 100%,
    [
      #mono("Partnership proposal · " + "[Month Year]", fill: steel)
      #v(1fr)
      #text(font: "Geist", size: 58pt, weight: 700, tracking: -0.05em)[#par(leading: 0.22em)[Partnership \ proposal]]
      #v(14pt)
      #text(font: "Geist Serif", size: 17pt, weight: 500)[#par(leading: 0.5em)[A one-line promise for #event: what partners help make possible.]]
      #v(18mm)
      #grid(columns: (auto, auto), column-gutter: 14mm, row-gutter: 5pt,
        mono("Prepared for", fill: coral), mono("Prepared by", fill: coral),
        [[Partner organisation]], [[Name], [Role]])
    ],
    if show-images { ph("Cover image · 4:5", dark: true) } else {
      align(right + bottom, text(font: "Geist", size: 190pt, weight: 700, tracking: -0.07em, fill: gold)[#par(leading: 0.1em)[20 \ 27]])
    },
  )
]

// ───────────── at a glance ─────────────
#grid(columns: (1fr, 2.1fr), column-gutter: 14mm, rows: 100%,
  [
    #mono("Contents", fill: electric)
    #v(8pt)
    #for (i, s) in sections.enumerate() [
      #block(width: 100%, stroke: (top: 0.5pt + tan), inset: (y: 7pt), below: 0pt)[
        #text(font: "Geist Mono", size: 8pt, fill: slate)[#nn(i + 1)] #h(8pt) #text(weight: 500)[#s] #h(1fr) #text(font: "Geist Mono", size: 8pt, fill: slate)[#nn(i + 3)]
      ]
    ]
    #line(length: 100%, stroke: 0.5pt + tan)
  ],
  [
    #mono("At a glance", fill: electric)
    #v(6pt)
    #text(font: "Geist Serif", size: 19pt, weight: 500, tracking: -0.01em)[#par(leading: 0.5em)[#org brings [audience] together with [who] to [what changes]. This proposal sets out the event, what it costs and how you can be part of it.]]
    #v(12pt)
    #grid(columns: (1fr,) * 4, column-gutter: 8pt,
      stat("120", "attendees"), stat("12", "schools"), stat("6", "speakers"), stat("1", "day"))
    #v(1fr)
    #if show-images { ph("Event photo · 21:9", h: 62mm) } else {
      block(width: 100%, inset: (left: 12pt, y: 4pt), stroke: (left: 2pt + electric))[
        #text(font: "Geist Serif", size: 15pt, weight: 500)[#par(leading: 0.5em)[“A quote from a past participant or partner that says why this matters, in their own words.”]]
        #v(2pt)
        #mono("[Name], [Role]")
      ]
    }
  ],
)

// ───────────── 01 overview ─────────────
#pagebreak()
#grid(columns: (1.15fr, 1fr), column-gutter: 14mm, rows: 100%,
  [
    #sec(1, [Why this, \ why now])
    #v(10pt)
    #text(font: "Geist Serif", size: 14pt, weight: 500)[#par(leading: 0.5em)[Two or three sentences on the problem or opportunity. Keep it specific: who is affected, what is missing today and what happens if nothing changes.]]

    One paragraph on #org: what you do, who you serve and what you have already delivered. A partner should finish it knowing you can run this.

    #v(4pt)
    - A first reason it matters now
    - A second reason, ideally with a number
    - A third reason, tied to the partner’s goals
    #if not show-images [
      #v(1fr)
      #block(width: 100%, stroke: (top: 1.5pt + brand), inset: (top: 10pt))[
        #grid(columns: (auto, 1fr), column-gutter: 12pt, align: (left + bottom, left + bottom),
          text(font: "Geist", size: 54pt, weight: 700, tracking: -0.05em, fill: electric)[1 in 3],
          text(font: "Geist Serif", size: 13pt, weight: 500)[#par(leading: 0.5em)[[A statistic that frames the problem, with its source.]]])
      ]
    ]
  ],
  [
    #if show-images { ph("Image · context or past event", h: 92mm); v(10pt) }
    #block(width: 100%, height: if show-images { auto } else { 100% }, fill: if show-images { none } else { frost }, inset: if show-images { 0pt } else { 14pt })[
      #mono("Key facts", fill: electric)
      #v(4pt)
      #table(columns: (28mm, 1fr), stroke: (x, y) => (top: 0.5pt + tan), inset: (x: 0pt, y: 7pt),
        mono("Date"), [[Day Month Year]],
        mono("Venue"), [[Venue, City]],
        mono("Audience"), [[Who attends and how many]],
        mono("Format"), [[Keynote, panel, workshops]],
        mono("Theme"), [[Theme to be confirmed]],
      )
    ]
  ],
)

// ───────────── 02 objectives ─────────────
#pagebreak()
#sec(2, [What we will achieve])
#if not show-images [
  #v(10pt)
  #block(width: 62%, text(font: "Geist Serif", size: 19pt, weight: 500)[#par(leading: 0.5em)[Three outcomes we commit to, and how we will know we reached them. Each one is something a partner can point to afterwards.]])
]
#v(1fr)
#grid(columns: (1fr,) * 3, column-gutter: 8mm,
  ..(
    ([Connect], [Put [audience] in the same room as the people shaping their field, with time for real questions.], "Image · connect"),
    ([Equip], [Give every participant something to take away: a skill, a contact or a next step.], "Image · equip"),
    ([Show], [Make partner support visible to [audience], their families and the wider public.], "Image · show"),
  ).enumerate().map(((i, (t, d, l))) => [
    #if show-images { ph(l, h: 58mm); v(10pt) }
    #block(width: 100%, stroke: (top: 1.5pt + brand), inset: (top: 9pt))[
      #text(font: "Geist Mono", size: 8pt, fill: electric)[#nn(i + 1)]
      #v(-4pt)
      #text(font: "Geist Serif", size: 20pt, weight: 500)[#t]
      #v(-2pt)
      #d
      #if not show-images [
        #v(6pt)
        #mono("Measured by", fill: slate) \
        [How you will know it worked]
      ]
    ]
  ])
)

// ───────────── 03 programme ─────────────
#pagebreak()
#grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
  sec(3, [The programme]),
  mono("[Month] – [Month] 2027"))
#v(14mm)
// horizontal timeline: a rule with five stops
#let stops = (
  ([Now], [Plan], [Confirm theme, venue and partners.]),
  ([Month], [Invite], [Open registration and send invitations.]),
  ([Month], [Prepare], [Brief speakers, finalise the programme.]),
  ([Day], [Event], [Run the day and record attendance.]),
  ([After], [Report], [Share highlights and the partner report.]),
)
#block(width: 100%)[
  #grid(columns: (1fr,) * stops.len(), column-gutter: 6mm,
    ..stops.enumerate().map(((i, (d, t, s))) => [
      #mono(d, fill: slate)
      #v(-3pt)
      #block(width: 100%, height: 6.4pt, {
        place(left + horizon, line(length: if i == stops.len() - 1 { 100% } else { 100% + 6mm }, stroke: 1pt + brand))
        place(left + horizon, circle(radius: 3.2pt, fill: if i == 3 { electric } else { brand }))
      })
      #v(2pt)
      #text(font: "Geist Serif", size: 16pt, weight: 500)[#t]
      #v(-3pt)
      #text(size: 9pt)[#s]
    ]))
]
#v(1fr)
#grid(columns: if show-images { (1fr, 1.3fr) } else { (1fr, 1fr) }, column-gutter: 14mm,
  [
    #mono("On the day", fill: electric)
    #v(4pt)
    #table(columns: (18mm, 1fr), stroke: (x, y) => (top: 0.5pt + tan), inset: (x: 0pt, y: 6pt),
      mono("09:00"), [Arrival and registration],
      mono("09:30"), [Opening and keynote],
      mono("10:30"), [Panel and audience questions],
      mono("12:00"), [Exhibition and networking],
      mono("13:00"), [Close],
    )
  ],
  if show-images { ph("Graphic · venue plan or map", h: 50mm) } else [
    #mono("Who is involved", fill: electric)
    #v(4pt)
    #table(columns: (30mm, 1fr), stroke: (x, y) => (top: 0.5pt + tan), inset: (x: 0pt, y: 6pt),
      mono("Speakers"), [[Number] from [sectors]],
      mono("Participants"), [[Number] from [where]],
      mono("Partners"), [Exhibition space and recognition],
      mono("Media"), [[Coverage partners]],
      mono("Team"), [[Organising team]],
    )
  ],
)

// ───────────── 04 budget ─────────────
#pagebreak()
#grid(columns: (1.55fr, 1fr), column-gutter: 14mm, rows: 100%,
  [
    #sec(4, [What it costs])
    #v(10pt)
    #table(columns: (1.1fr, 1.6fr, 22mm), align: (left, left, right), stroke: (x, y) => (top: if y == 0 { 1pt + brand } else { 0.5pt + tan }), inset: (x: 0pt, y: 6.5pt),
      mono("Item"), mono("Covers"), mono("Amount"),
      [Venue and logistics], [Hire, furniture, AV], [0,000],
      [Hospitality], [Meals and refreshments], [0,000],
      [Speakers], [Transport and thanks], [0,000],
      [Media], [Photo, video, streaming], [0,000],
      [Materials], [Print, signage, certificates], [0,000],
      [Contingency], [10% buffer], [0,000],
      table.hline(stroke: 1pt + brand),
      [*Total*], [], [*00,000*],
    )
    #v(4pt)
    #text(size: 8pt, fill: slate)[Figures are estimates until supplier quotes are in. Every partner receives a financial reconciliation after the event.]
  ],
  [
    #block(width: 100%, fill: brand, inset: 14pt)[
      #set text(fill: paper)
      #mono("Total target", fill: coral)
      #v(2pt)
      #text(font: "Geist", size: 40pt, weight: 700, tracking: -0.05em)[00,000]
      #v(-6pt)
      #mono("[Currency]", fill: steel)
    ]
    #v(10pt)
    #if show-images { ph("Chart · budget split", h: 1fr) } else [
      #mono("Where it goes", fill: electric)
      #v(6pt)
      // a simple proportional bar, drawn from the budget lines
      #let parts = ((30, brand), (20, gold), (15, tan), (15, coral), (10, steel), (10, mist))
      #grid(columns: parts.map(p => p.at(0) * 1fr), ..parts.map(p => box(width: 100%, height: 10mm, fill: p.at(1))))
      #v(6pt)
      #grid(columns: (1fr, 1fr), row-gutter: 5pt, column-gutter: 8pt,
        ..(("Venue", brand), ("Hospitality", gold), ("Speakers", tan), ("Media", coral), ("Materials", steel), ("Contingency", mist)).map(((l, c)) =>
          [#box(width: 7pt, height: 7pt, fill: c, baseline: 1pt) #h(4pt) #text(size: 8.5pt)[#l]]))
    ]
  ],
)

// ───────────── 05 partnership ─────────────
#pagebreak()
#grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
  sec(5, [Ways to partner]),
  mono("Amounts on request"))
#v(1fr)
#grid(columns: (1fr,) * 4, column-gutter: 5mm,
  ..(
    ([Headline], brand, paper, ([Naming rights for the event], [Logo on all materials], [Speaking slot])),
    ([Lead], gold, paper, ([A named session or panel], [Logo on the partner wall], [Social media features])),
    ([Supporting], mist, ink, ([Sponsor a budget line], [Logo in the programme], [Exhibition table])),
    ([Community], frost, ink, ([In-kind support], [Thanks on the day], [Named in the report])),
  ).map(((t, f, c, items)) => block(width: 100%, height: if show-images { 118mm } else { 104mm }, fill: f, inset: 12pt)[
    #set text(fill: c)
    #if show-images { ph("Partner logo", h: 20mm, dark: f == brand or f == gold); v(10pt) }
    #text(font: "Geist Serif", size: 20pt, weight: 500)[#t]
    #v(-6pt)
    #mono("[Amount]", fill: if c == paper { steel } else { slate })
    #v(8pt)
    #for it in items [
      #block(width: 100%, stroke: (top: 0.5pt + if c == paper { steel } else { tan }), inset: (y: 6pt), below: 0pt)[#text(size: 9pt)[#it]]
    ]
  ])
)
#v(8pt)
#text(size: 8.5pt, fill: slate)[Prefer to help in kind? Venue, catering, transport, media and equipment partners are welcome at any level.]

// ───────────── 06 contact ─────────────
#page(fill: brand)[
  #metadata(true) <dark>
  #metadata(6) <sec>
  #set text(fill: paper)
  #grid(columns: (1.2fr, 1fr), column-gutter: 14mm, rows: 100%,
    [
      #text(font: "Geist Mono", size: 8pt, tracking: 0.1em, fill: coral)[06 — CONTACT]
      #v(1fr)
      #text(font: "Geist Serif", size: 46pt, weight: 500, tracking: -0.03em)[#par(leading: 0.3em)[Let’s build it \ together.]]
      #v(10pt)
      We would welcome a short meeting to find the right way for you to be involved.
      #v(14mm)
      #mono("Contact", fill: coral)
      #v(2pt)
      #text(font: "Geist Serif", size: 18pt, weight: 500)[[Name]] \
      #mono("[Role]", fill: steel)
      #v(6pt)
      [email\@organisation.org] · [+00 00 000 0000]
    ],
    if show-images { ph("Image · team or audience", dark: true) } else [
      #v(1fr)
      #mono("Next steps", fill: coral)
      #v(6pt)
      #for (i, s) in ([Reply to this proposal or book a call.], [Agree the partnership level and benefits.], [Sign a short partnership letter.], [Receive your post-event report.]).enumerate() [
        #block(width: 100%, stroke: (top: 0.5pt + steel), inset: (y: 9pt), below: 0pt)[
          #text(font: "Geist Mono", size: 8pt, fill: coral)[#nn(i + 1)] #h(10pt) #text(size: 11pt)[#s]
        ]
      ]
    ],
  )
]
