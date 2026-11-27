// Lumen Industry Forum 2027 — Partnership & Sponsorship Proposal
// Option A: the Pulse proposal system, in the Lumen navy palette.
#let ink = rgb("#0E1A2E")
#let navy = rgb("#1F3557")
#let navy7 = rgb("#2D4468")
#let slate = rgb("#566F8F")
#let steel = rgb("#8EA3BE")
#let mist = rgb("#C9D5E4")
#let frost = rgb("#E3E9F1")
#let paper = rgb("#EEF2F7")
#let card = rgb("#FBFCFE")
#let sky = rgb("#8FB4E3")
#let electric = rgb("#3C66C4")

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
#set text(font: "Geist", size: 10pt, fill: ink, lang: "en", region: "gb", number-type: "lining", number-width: "tabular")
#set par(leading: 0.68em, spacing: 1.1em, justify: false)
#show heading.where(level: 1): it => block(above: 2.2em, below: 0.9em)[
  #set text(font: "Geist Serif", size: 22pt, weight: 600, tracking: -0.02em)
  #it.body]
#show heading.where(level: 2): it => block(above: 1.4em, below: 0.6em)[
  #set text(font: "Geist", size: 11pt, weight: 700)
  #it.body]
#let label(t) = text(font: "Geist Mono", size: 7.5pt, tracking: 0.08em, fill: slate, upper(t))
#let tbc = text(font: "Geist Mono", size: 8.5pt, fill: slate)[TBC]
// placeholder to fill before sending: mono, bracketed, electric
#let ph(t) = text(font: "Geist Mono", size: 0.86em, fill: electric)[\[#t\]]
#let dot = text(fill: electric)[●]
#let no = text(fill: mist)[–]
#show link: it => underline(offset: 2pt, stroke: 0.4pt + slate, it)
#set table(column-gutter: 12pt, stroke: (x, y) => (top: if y == 0 { 1pt + ink } else { 0.4pt + mist }), inset: (x: 0pt, y: 6.5pt))
#show table.cell.where(y: 0): set text(font: "Geist Mono", size: 7.5pt, tracking: 0.06em, fill: slate)
#set list(marker: text(fill: electric)[■], indent: 0pt, body-indent: 8pt, spacing: 0.75em)

#let stat(n, d) = block(stroke: (top: 1pt + ink), inset: (top: 10pt), width: 100%)[
  #block(height: 20pt, below: 8pt, align(bottom, text(size: 24pt, weight: 700, tracking: -0.04em, top-edge: "cap-height", bottom-edge: "baseline")[#n]))
  #text(size: 8.5pt, fill: slate)[#d]
]
// ---------- cover ----------
#page(fill: ink, margin: 22mm, footer: none)[
  #set text(fill: paper)
  #grid(columns: (1fr, auto), label[#text(fill: steel)[Partnership & sponsorship proposal]], label[#text(fill: steel)[November 2026]])
  #v(1fr)
  #text(font: "Geist", size: 60pt, weight: 700, tracking: -0.045em)[#par(leading: 0.3em)[Lumen \ Industry \ Forum]]
  #v(-0.6em)
  #text(font: "Geist Mono", size: 13pt, weight: 500, fill: sky, tracking: 0.02em)[2027 · by Lumen]
  #v(1.8em)
  #block(width: 82%)[#text(font: "Geist Serif", size: 30pt, weight: 600, tracking: -0.02em)[A seat in the room.]]
  #v(0.6em)
  #block(width: 72%)[#text(size: 11.5pt, fill: mist)[Putting students in the room with the people shaping their future. March 2027.]]
  #v(2.4em)
  #grid(columns: (auto, 1fr), align: (left + bottom, right + bottom),
    lumen-lockup(30pt, paper),
    [#label[#text(fill: steel)[Prepared for #partner]] \ #v(1pt) #label[#text(fill: steel)[Prepared by #founder]]],
  )
]

// ---------- summary ----------
= Executive summary

Lumen is a youth-led debate and public discourse initiative. In September 2026 its Energy Edition brought nine schools, 88 debaters and a panel of industry voices together in Northport.

In March 2027 we open our next programme cycle with the *Lumen Industry Forum*: a standalone event where learners meet professionals from government, industry, law, education and other fields through keynotes, a moderated panel and protected time for learner questions.

#v(0.4em)
#block(width: 100%, fill: ink, radius: 10pt, inset: 16pt)[
  #set text(fill: paper)
  #label[#text(fill: sky)[Our ask]]
  #v(4pt)
  #text(font: "Geist Serif", size: 15pt, weight: 600)[Cover a quoted part of the Forum.]
  #v(2pt)
  #text(size: 10pt, fill: mist)[Choose a budget line, such as the venue, catering or learner transport. We send you the supplier’s quotation, you pay the supplier directly, and we manage the booking. You can also support in kind or provide a speaker or panellist.]
]

#v(0.6em)
#grid(columns: (1fr,) * 4, column-gutter: 12pt,
  stat[March][2027, Northport \ venue to be confirmed],
  stat[8–12][Grades taking part, \ Local schools first],
  stat(ph("number"))[learners expected],
  stat(ph("date"))[to confirm your \ partnership by],
)

= Why the Forum

Young people are often asked to prepare for a future economy without being able to hear from the people building it. The Forum gives learners direct, age-appropriate access to professionals, and gives professionals a chance to hear what young people think.

- It protects time for speakers, panels and learner questions that were compressed in 2026.
- It helps learners see career pathways, emerging opportunities and the skills different sectors need.
- It positions learners as participants in national conversations, not spectators.
- Held first in the 2027 cycle, it feeds into outreach, training and the debate competition.

// ---------- record + programme ----------
#pagebreak()
= The 2026 foundation

The inaugural Energy Edition took place on 18–19 September 2026 at Northport High School, Northport, under the theme “The Energy Transition”.

#grid(columns: (1fr,) * 5, column-gutter: 12pt,
  stat[9][schools], stat[25][teams], stat[88][debaters], stat[18][adjudicators], stat[≈141][attendees],
)

#v(0.6em)
Speakers and panellists came from Northwind Energy, the Investment Board, Harbor Bank, Studio Kite, Clearline Safety, Bright Path Leadership and the Northport Vocational Centre, with a keynote statement from the national Energy Office. Coverage followed on City Radio Live, Business Weekly and Energy Digest.

Because the speakers shared the stage days with the debate, sessions were compressed. *The Forum gives them dedicated time.*

= The programme

March 2027. Venue, date, speakers and theme to be confirmed with partners.

#table(columns: (1.3fr, 3.2fr),
  [Session], [What happens],
  [Opening and welcome], [Welcome by the Founder and an introduction to Lumen and the 2027 programme.],
  [Keynote], [An address by a senior government or industry leader on the chosen theme.],
  [Speaker sessions], [Short talks by professionals on careers, skills and opportunities in their fields.],
  [Moderated panel], [Practitioners from government, industry, law, education and youth organisations discuss the theme.],
  text(fill: electric, weight: 700)[Learner Q&A], [*Protected time for learners to question speakers.* Questions are recorded for the post-event report.],
  [Exhibition and networking], [Partner exhibitor space and informal time between learners and professionals.],
  [Closing], [Key points, thanks to partners and an invitation to the 2027 debate and workshop.],
)

// ---------- audience + impact ----------
#pagebreak()
= Who is in the room

#table(columns: (1fr, 3.5fr),
  [Group], [Who],
  [Primary], [High school learners (Grades 8–12) and teacher patrons, with Local schools first.],
  [Secondary], [Professionals, partner organisations and youth organisations: speakers, panellists and exhibitors.],
  [Wider], [Parents, educators, the public and online audiences.],
)

= What it changes

#grid(columns: (1fr, 1fr), column-gutter: 14pt,
  ..(
    (frost, ink, [Outputs], [The Forum delivered; speakers and panellists engaged; learner and school attendance recorded; discussion points and feedback documented; photo, video and social media coverage.]),
    (navy, paper, [Outcomes], [Learners with a clearer picture of sectors and careers; stronger links between schools and professionals; richer research for the debate competition; a credible platform that recurs each year.]),
  ).map(((c, f, t, d)) => block(width: 100%, height: 40mm, fill: c, radius: 10pt, inset: 14pt)[
    #set text(fill: f)
    #text(font: "Geist Serif", size: 15pt, weight: 600)[#t]
    #v(4pt)
    #text(size: 9.5pt)[#d]
  ])
)

= How we measure it

What we record goes into the post-event report every partner receives.

#grid(columns: (1fr, 1fr), column-gutter: 14pt, row-gutter: 12pt,
  ..(
    ([Reach], [Learners, teachers, schools and regions attending.]),
    ([Voices], [Number and range of professionals and institutions taking part.]),
    ([Questions], [Learner questions and discussion points, recorded and summarised.]),
    ([Feedback], [Surveys from learners, teachers and speakers.]),
  ).map(((t, d)) => block(width: 100%, stroke: (top: 1pt + ink), inset: (top: 8pt))[
    #text(weight: 700)[#t] \
    #text(size: 9pt, fill: slate)[#d]
  ])
)

// ---------- about ----------
#pagebreak()
= About Lumen

Lumen gives young people a platform to engage on issues of national importance. It works through thematic editions that bring learners, industry, government and youth leaders together around national development priorities, aligned to the national development plan.

#grid(columns: (1fr, 1fr), column-gutter: 14pt,
  ..(
    (frost, ink, [Vision], [To cultivate a generation of informed, critical-thinking and engaged young leaders who actively contribute to the country’s development.]),
    (navy, paper, [Mission], [To empower young people through debate, research and public discourse platforms that promote critical thinking, informed engagement and meaningful participation in matters of national importance.]),
  ).map(((c, f, t, d)) => block(width: 100%, height: 46mm, fill: c, radius: 10pt, inset: 14pt)[
    #set text(fill: f)
    #text(font: "Geist Serif", size: 15pt, weight: 600)[#t]
    #v(4pt)
    #text(size: 9.5pt)[#d]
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

// ---------- why partner ----------
#pagebreak()
= Why partner

#grid(columns: (1fr, 1fr), column-gutter: 14pt, row-gutter: 14pt,
  ..(
    (ink, [Meet], [Meet, mentor and inspire the next generation of the workforce.]),
    (navy7, [Commit], [Show visible commitment to youth and to the future of your sector.]),
    (mist, [Align], [Align with the national development plan and national youth development priorities.]),
    (frost, [Reach], [Gain exhibitor space, branding and reach across schools, learners and parents.]),
  ).map(((c, t, d)) => block(width: 100%, fill: c, radius: 10pt, inset: 12pt)[
    #set text(fill: if c == ink or c == navy7 { paper } else { ink })
    #text(font: "Geist Serif", size: 15pt, weight: 600)[#t]
    #v(4pt)
    #text(size: 9pt)[#d]
  ])
)
#v(14pt, weak: true)
#block(width: 100%, fill: card, stroke: 0.6pt + mist, radius: 10pt, inset: 12pt)[
  #grid(columns: (1fr, 2.2fr), column-gutter: 14pt,
    [
      #text(font: "Geist Serif", size: 15pt, weight: 600)[CSR & ESG]
      #v(2pt)
      #label[#text(fill: electric)[Social impact, on record]]
    ],
    text(size: 9pt)[A documented investment in youth education and skills: the social pillar of your ESG and CSR commitments. You pay for a named, quoted item, and the post-event report shows what it delivered: learners, schools and regions reached, learner questions and feedback. A financial reconciliation comes with it.],
  )
]

= How funding works

#grid(columns: (1fr,) * 3, column-gutter: 12pt,
  ..(
    ([01], [Choose a line], [Pick an item from the budget on the next page, or a combination.]),
    ([02], [Get the quotation], [We send you the supplier’s quotation for that item.]),
    ([03], [Pay the supplier], [You pay the supplier directly. We manage the booking and report on it.]),
  ).map(((n, t, d)) => block(width: 100%, stroke: (top: 1pt + ink), inset: (top: 8pt))[
    #text(font: "Geist Mono", size: 8pt, fill: electric)[#n] \
    #text(weight: 700)[#t] \
    #text(size: 9pt, fill: slate)[#d]
  ])
)

#v(0.6em)
#text(size: 9pt, fill: slate)[Costs that don’t come with a supplier quotation, such as speaker appreciation and the contingency buffer, sit in a small programme fund that partners can support directly.]

= Timeline

#table(columns: (1.2fr, 1fr, 3.2fr),
  [When], [Focus], [Key milestones],
  [Now – February], [Planning], [Confirm theme, speakers, venue and partners; collect quotations; invite schools; plan media coverage.],
  [March], [*Forum*], [Host the Forum; record attendance, questions and feedback; begin regional school outreach.],
  [March – April], [Follow-up], [Share highlights; thank partners; issue the post-event report and financial reconciliation.],
)

// ---------- budget ----------
#pagebreak()
= The budget, line by line

In 2026 the speaker sessions, the panel and the debate shared one event budget of *\$232,150*. Each line below is priced from a supplier quotation. Cover a line and you are named its partner.

#table(columns: (1.4fr, 2.1fr, 1.8fr, 1fr), align: (left, left, left, right),
  [Line], [Covers], [You become], [Quote (\$)],
  [Venue], [Venue hire and furniture], [Venue Partner \ #label[Socius Loci]], ph("amount"),
  [Sound and AV], [AV equipment, testing and on-site technical support], [Technology Partner \ #label[Socius Technologiae]], ph("amount"),
  [Catering], [Meals and refreshments for learners, speakers and guests], [Catering Partner \ #label[Socius Ciborum]], ph("amount"),
  [Learner transport], [Buses for schools that need them], [Transport Partner \ #label[Socius Transportis]], ph("amount"),
  [Media], [Photography, videography and streaming], [Media Partner \ #label[Socius Mediorum]], ph("amount"),
  [Event staff], [Moderator, event staff and volunteer support], [Logistics Partner \ #label[Socius Logisticus]], ph("amount"),
  [Speaker accommodation], [Rooms for out-of-town speakers, if needed], [Accommodation Partner \ #label[Socius Hospitii]], ph("amount"),
  [Learner materials], [Printing, stationery, certificates and signage], [Bronze partner], ph("amount"),
  [Programme fund], [Speaker appreciation and a contingency buffer], [Named in the report], ph("amount"),
  table.hline(stroke: 1pt + ink),
  [*Total*], [], [], text(weight: 700)[#ph("total")],
)
#text(size: 8.5pt, fill: slate)[Suppliers and amounts are entered once quotations are received. Speakers and panellists are recognised as Knowledge Partners (Socius Scientiae).]

// ---------- tiers ----------
#pagebreak()
= Recognition

Your tier follows the total value you cover, in funds or in kind.

#grid(columns: (1fr, 1fr), column-gutter: 14pt, row-gutter: 14pt,
  ..(
    (ink, paper, sky, [Platinum], [Socius Platineus], [Naming rights: “The \[Partner\] Lumen Industry Forum”; headline logo on all materials and broadcasts; keynote or panel opportunity.]),
    (navy7, paper, sky, [Gold], [Socius Aureus], [Association with a Forum session or panel; high-visibility social media branding.]),
    (mist, ink, navy, [Silver], [Socius Argenteus], [Official partner of a budget line (e.g. Catering or Media); logo on the partner wall.]),
    (frost, ink, slate, [Bronze], [Socius Aeneus], [Sponsor of learner materials or certificates; recognition in the post-event report.]),
  ).map(((c, f, l, t, latin, d)) => block(width: 100%, height: 40mm, fill: c, radius: 10pt, inset: 14pt)[
    #set text(fill: f)
    #grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
      text(font: "Geist Serif", size: 17pt, weight: 600)[#t],
      text(font: "Geist Mono", size: 8pt, fill: l)[from \$ \[amount\]])
    #v(2pt)
    #text(font: "Geist Mono", size: 7.5pt, tracking: 0.06em, fill: l, upper(latin))
    #v(6pt)
    #text(size: 9pt)[#d]
  ])
)

== What each tier receives
#table(columns: (2.6fr, 1fr, 1fr, 1fr, 1fr), align: (left, center, center, center, center),
  [Benefit], [Platinum], [Gold], [Silver], [Bronze],
  [Named in the Forum title], dot, no, no, no,
  [Headline logo on materials and broadcasts], dot, no, no, no,
  [Keynote or panel opportunity], dot, dot, no, no,
  [Social media branding], dot, dot, no, no,
  [Exhibitor space], dot, dot, dot, no,
  [Logo on the partner wall], dot, dot, dot, no,
  [Post-event report and reconciliation], dot, dot, dot, dot,
)

// ---------- close ----------
#pagebreak()
= Accountability

Wherever possible, partners pay suppliers directly against a quotation, so every contribution is tied to a named item. Any funds we receive are managed through an activity-based budget. We keep supporting documents and issue a *post-event report and financial reconciliation* to every partner.

= Risks

#table(columns: (1.3fr, 2.7fr),
  [Risk], [Mitigation],
  [Speaker withdrawal], [Invite more speakers than needed; confirm in writing; keep reserve speakers.],
  [Low attendance], [Early formal invitations; school outreach; transport support where possible.],
  [Technical issues], [Professional AV with pre-event testing; on-site technical support.],
  [Programme overrun], [Timed agenda with a moderator; protected Q&A time.],
  [Funding shortfall], [Early partner outreach; programme scaled to confirmed resources.],
)

= Next steps

We would welcome a meeting to agree which part of the Forum you would like to cover. To take part, please confirm by #ph("date").

#v(0.6em)
#block(width: 100%, fill: ink, radius: 10pt, inset: 18pt)[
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
      #text(size: 10pt, fill: mist)[#phone · Northport]
    ],
  )
]

#v(1fr)
#grid(columns: (auto, 1fr), column-gutter: 8pt, align: horizon,
  lumen-mark(18pt, navy),
  label[Every voice, better heard],
)
