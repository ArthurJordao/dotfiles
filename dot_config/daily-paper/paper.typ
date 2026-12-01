// The daily paper: one A4 sheet, printed on both sides.
// Front: masthead, news then Hacker News, priorities. Back: sudoku and
// yesterday's answer. Data comes from issue.json, written by
// ~/.local/scripts/daily-paper next to a copy of this file.
// Only typst's built-in fonts are used, so it looks the same on any machine.

#let issue = json("issue.json")

#let ink = luma(15)
#let soft = luma(95)
#let faint = luma(165)
#let serif = ("Libertinus Serif", "New Computer Modern")
#let mono = "DejaVu Sans Mono"

#set document(title: issue.title + " · " + issue.date)
#set page(paper: "a4", margin: (x: 15mm, top: 13mm, bottom: 14mm))
#set text(font: serif, size: 10.5pt, fill: ink, lang: "en")
#set par(justify: false, leading: 0.5em)

#let label(body) = text(size: 8pt, tracking: 0.14em, weight: "bold", upper(body))
#let thin = line(length: 100%, stroke: 0.5pt + ink)
#let double-rule = stack(spacing: 1.6pt, line(length: 100%, stroke: 1.6pt + ink), line(length: 100%, stroke: 0.5pt + ink))
#let fmt(n) = {
  let s = str(n)
  if n >= 1000 { str(calc.floor(n / 1000)) + "," + s.slice(s.len() - 3) } else { s }
}

#let dot = [#h(0.35em)·#h(0.35em)]
#let meta(s) = text(size: 8.5pt, fill: soft)[
  #smallcaps(s.source)#if s.time != "" [#dot#s.time]
]

// ------------------------------------------------------------------ Sudoku

#let sudoku(grid, size, given: none) = {
  let cell = size / 9
  table(
    columns: (cell,) * 9,
    rows: (cell,) * 9,
    inset: 0pt,
    align: center + horizon,
    stroke: 0.4pt + soft,
    ..for k in (0, 3, 6, 9) {
      (table.hline(y: k, stroke: 1.5pt + ink), table.vline(x: k, stroke: 1.5pt + ink))
    },
    ..for r in range(9) {
      for c in range(9) {
        let n = grid.at(r).at(c)
        let is-given = given == none or given.at(r).at(c) != 0
        (
          if n == 0 { [] } else {
            text(
              size: cell * 0.56,
              weight: if is-given { "bold" } else { "regular" },
              fill: if is-given { ink } else { faint },
              str(n),
            )
          },
        )
      }
    },
  )
}

// =================================================================== FRONT

#grid(
  columns: (1fr, 1fr),
  text(size: 8pt, fill: soft)[No. #issue.issue_no #h(0.4em)·#h(0.4em) #issue.place],
  align(right, text(size: 8pt, fill: soft)[Printed at home #h(0.4em)·#h(0.4em) Free of charge]),
)
#v(-10pt)
#align(center, text(size: 50pt, weight: "bold", tracking: -0.01em, issue.title))
#v(-14pt)
#double-rule
#v(-5pt)
#grid(
  columns: (1fr, auto, 1fr),
  align: (left, center, right),
  text(size: 9pt, style: "italic", issue.date_long),
  text(size: 8pt, tracking: 0.14em, upper[News #h(0.3em)·#h(0.3em) Hacker News #h(0.3em)·#h(0.3em) Priorities #h(0.3em)·#h(0.3em) Sudoku]),
  text(size: 9pt, style: "italic")[Sudoku on the back],
)
#v(-5pt)
#thin
#v(4pt)

#let kicker(body) = text(size: 7.5pt, tracking: 0.14em, fill: soft, upper(body))
#let hairline = line(length: 100%, stroke: 0.4pt + faint)

#let lead = {
  let s = issue.lead
  set text(lang: s.lang)
  block(below: 9pt)[
    #kicker[#s.source#if s.time != "" [#dot#s.time]]
    #v(-3pt)
    #text(size: 20pt, weight: "bold", hyphenate: false, s.title)
    #if s.summary != "" {
      v(-3pt)
      par(justify: true, text(size: 10pt, s.summary))
    }
  ]
}

#let headline(i, s) = block(breakable: false, below: 7pt)[
  #set text(lang: s.lang)
  #grid(
    columns: (16pt, 1fr),
    text(size: 14pt, weight: "bold", fill: faint, str(i)),
    [
      #text(size: 12pt, weight: "semibold", hyphenate: false, s.title)
      #v(-3.5pt)
      #meta(s)
    ],
  )
]

#let hn-line(s) = block(below: 5pt, grid(
  columns: (20pt, 1fr),
  column-gutter: 6pt,
  align(right, text(size: 8.5pt, weight: "bold", fill: soft, fmt(s.points))),
  [#text(size: 10pt, s.title) #h(0.3em) #text(size: 8pt, fill: soft, smallcaps(s.domain))],
))

#let news = [
  #label[The news]
  #v(-2pt)
  #thin
  #v(2pt)
  #if issue.lead == none {
    text(style: "italic")[No news this morning.]
  } else {
    lead
    hairline
    v(4pt)
    for (i, s) in issue.headlines.enumerate() { headline(i + 1, s) }
  }
  #if issue.hn.len() > 0 {
    v(8pt)
    label[From Hacker News]
    v(-2pt)
    thin
    v(2pt)
    for s in issue.hn { hn-line(s) }
  }
  #if issue.failed.len() > 0 {
    v(4pt)
    text(size: 7.5pt, fill: soft, style: "italic")[Didn't answer this morning: #issue.failed.join(", ").]
  }
]

#let box-mark(done: false) = box(width: 9pt, height: 9pt, stroke: 0.8pt + ink, baseline: 1pt)

#let priorities = {
  let items = issue.priorities
  let rows = calc.max(items.len() + 2, 6)
  block(
    width: 100%,
    stroke: 1.2pt + ink,
    inset: (x: 9pt, y: 9pt),
  )[
    #align(center, label[Today's priorities])
    #v(-3pt)
    #thin
    #v(3pt)
    #for i in range(rows) {
      block(
        width: 100%,
        above: 0pt,
        below: 0pt,
        inset: (top: 7pt, bottom: 5pt),
        stroke: (bottom: 0.3pt + faint),
      )[
        #grid(
          columns: (15pt, 1fr),
          box-mark(),
          if i < items.len() { text(size: 11pt, items.at(i)) } else { v(8pt) },
        )
      ]
    }
    #if issue.priorities_problem != none {
      v(4pt)
      text(size: 7.5pt, fill: soft, style: "italic", issue.priorities_problem)
    }
  ]
}

// Fills what the priorities leave, one rule per 22pt.
#let notes = block(width: 100%, height: 100%)[
  #label[Notes]
  #v(-2pt)
  #thin
  #layout(size => {
    for _ in range(calc.floor(size.height / 22pt)) {
      block(above: 0pt, below: 0pt, height: 22pt, place(bottom, line(length: 100%, stroke: 0.3pt + faint)))
    }
  })
]

// The right column is exactly the rest of the page, so a long priorities list
// takes note lines rather than pushing the back off page 2. The news column
// stays in flow: if it overflows, the back moves and the script trims it.
#context {
  let rest = page.height - 14mm - here().position().y
  grid(
    columns: (1.85fr, 1fr),
    column-gutter: 8mm,
    news,
    block(height: rest, grid(rows: (auto, 10pt, 1fr), priorities, [], notes)),
  )
}

#place(bottom + center, dy: 4mm, text(size: 7.5pt, fill: soft)[Turn over for today's sudoku #sym.arrow.r])

// ==================================================================== BACK
#pagebreak()
// The script queries this: past page 2, the front overflowed and it trims.
#context [#metadata(here().page()) <back>]

#grid(
  columns: (1fr, auto, 1fr),
  align: (left + bottom, center + bottom, right + bottom),
  text(size: 9pt, style: "italic", issue.date_long),
  text(size: 20pt, weight: "bold", issue.title),
  text(size: 9pt, style: "italic")[No. #issue.issue_no],
)
#v(-6pt)
#double-rule
#v(10pt)

#let sd = issue.sudoku
#align(center)[
  #label[Sudoku #h(0.4em)·#h(0.4em) #sd.difficulty]
  #v(2pt)
  #text(size: 9pt, fill: soft, style: "italic")[Fill each row, column and 3 × 3 box with the digits 1 to 9.]
  #v(6pt)
  #sudoku(sd.puzzle, 150mm)
]

#v(1fr)
#line(length: 100%, stroke: 0.4pt + faint)
#v(6pt)
#grid(
  columns: (52mm, 1fr),
  column-gutter: 10mm,
  [
    #label[Yesterday's answer]
    #v(-3pt)
    #text(size: 8pt, fill: soft, style: "italic", issue.yesterday.date_long)
    #v(2pt)
    #sudoku(issue.yesterday.solution, 50mm, given: issue.yesterday.puzzle)
  ],
  [
    #label[Scratch]
    #v(-2pt)
    #thin
    #for _ in range(7) { block(above: 0pt, below: 0pt, height: 7.85mm, place(bottom, line(length: 100%, stroke: 0.3pt + faint))) }
  ],
)
