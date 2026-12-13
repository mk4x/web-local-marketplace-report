// Page layout, headings and table style shared by the whole report.
// Same look as imap-report. All grey, since the report has to work printed in greyscale.
#let navy = luma(25%)
#let blue = luma(40%)
#let pale = luma(93%)
#let rule = luma(65%)
#let grey = luma(50%)

// Two-column key/value table with a pale label column.
#let keyval(..rows) = table(
  columns: (11.5em, 1fr),
  fill: (x, _) => if x == 0 { pale },
  ..rows
    .pos()
    .map(((k, v)) => (
      text(fill: black, weight: "bold", k),
      text(fill: black, v),
    ))
    .flatten(),
)

// Grey box with notes on what a section has to cover. Delete before hand-in.
#let note(body) = block(
  width: 100%,
  fill: pale,
  stroke: (left: 2pt + grey),
  inset: 8pt,
  radius: 2pt,
)[
  #set text(9.5pt)
  *notes (delete before hand-in)* \
  #body
]

// Use as `#show: report` at the top of main.typ.
#let report(body) = {
  set document(
    title: "Local Marketplace",
    author: ("Marcus Olsen", "Mark Johansen", "Mikkel Thestrup"),
  )
  set page(
    paper: "a4",
    margin: (x: 2.2cm, top: 2.6cm, bottom: 2.4cm),
    header: context if here().page() > 1 {
      set text(8pt, fill: grey)
      align(right)[
        DM585 - Distributed Web Application Project #h(0.4em)|#h(0.4em) _Local
        Marketplace_
      ]
    },
    footer: context if here().page() > 1 {
      set text(8pt, fill: grey)
      align(center)[
        Page #counter(page).display() of #counter(page).final().first()
      ]
    },
  )
  // Main text must be at least 10pt.
  set text(font: "Calibri", size: 10.5pt, lang: "en")
  set par(justify: false, leading: 0.6em, spacing: 1em)
  set list(marker: [–], indent: 1.2em)

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set text(14pt, fill: navy, weight: "bold")
    block(
      below: 1em,
      width: 100%,
      stroke: (bottom: 1pt + rule),
      inset: (bottom: 4pt),
    )[#it]
  }
  show heading.where(level: 2): it => {
    set text(11pt, fill: blue, weight: "bold")
    block(above: 1.4em, below: 0.7em)[#it]
  }
  show heading.where(level: 3): set text(10.5pt, fill: navy, weight: "bold")

  // Tables: dark header row with white text.
  set table(
    stroke: 0.5pt + luma(75%),
    inset: (x: 6pt, y: 5pt),
    fill: (_, y) => if y == 0 { navy },
  )
  show table.cell: set text(10pt)
  show table.cell: set align(left)
  show table.cell.where(y: 0): set text(fill: white, weight: "bold")
  show figure: set block(breakable: true)

  // Code in the text, like `/graphql`, gets a grey box.
  show raw.where(block: false): set text(font: "Consolas", size: 10pt)
  show raw.where(block: false): it => box(
    fill: pale,
    inset: (x: 3pt),
    outset: (y: 3pt),
    radius: 2pt,
  )[#it]

  // Web links are underlined, so the table of contents stays plain.
  show link: it => if type(it.dest) == str {
    underline(text(fill: blue, it))
  } else {
    it
  }

  body
}
