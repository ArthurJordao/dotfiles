// One SilverBullet note on A4, double-sided. ~/.local/scripts/print-notes copies
// this next to the note's body.md and passes title and meta as inputs.
// Only typst's built-in fonts are used, so it looks the same on any machine.
#import "@preview/cmarker:0.1.10"

#let title = sys.inputs.at("title", default: "Sem título")
#let meta = sys.inputs.at("meta", default: "")
#let body-file = sys.inputs.at("body", default: "body.md")

#let serif = ("Libertinus Serif", "New Computer Modern")
#let mono = "DejaVu Sans Mono"
#let accent = rgb("#8c2f24")
#let muted = luma(45%)
#let hair = luma(85%)

#set document(title: title)
#set page(paper: "a4", margin: (top: 2.5cm, bottom: 2.3cm, x: 2.4cm),
  footer: context {
    set text(size: 7.5pt, fill: muted)
    grid(columns: (1fr, auto), align: (left, right),
      upper(text(tracking: 0.08em)[#title]), counter(page).display("1"))
  })
#set text(font: serif, size: 11pt, fill: luma(12%), lang: "pt", hyphenate: true)
#set par(justify: true, leading: 0.7em, spacing: 1.05em)
#set list(marker: text(fill: accent)[▪], indent: 0.4em, spacing: 0.7em)
#set enum(indent: 0.4em, spacing: 0.7em)
#set raw(theme: none)

#show link: it => text(fill: accent, it)
#show heading: set text(weight: "bold")
#show heading.where(level: 1): it => block(above: 1.8em, below: 0.8em, text(size: 14pt, it.body))
#show heading.where(level: 2): it => block(above: 1.7em, below: 0.7em)[
  #text(size: 9pt, fill: accent, tracking: 0.14em, upper(it.body))
  #v(0.25em, weak: true)
  #line(length: 100%, stroke: 0.5pt + hair)
]
#show heading.where(level: 3): it => block(above: 1.3em, below: 0.5em, text(size: 11pt, it.body))

#show quote.where(block: true): it => block(inset: (left: 12pt, y: 3pt),
  stroke: (left: 2pt + accent.lighten(60%)), text(style: "italic", fill: luma(28%), it.body))
#show raw.where(block: true): it => block(width: 100%, fill: luma(97%), inset: 9pt,
  stroke: (left: 2pt + luma(85%)), text(font: mono, size: 8.4pt, fill: luma(28%), it))
#show raw.where(block: false): it => box(fill: luma(95.5%), inset: (x: 3pt), outset: (y: 3pt), radius: 2pt,
  text(font: mono, size: 0.86em, it))

// Tables: horizontal rules only, header set apart.
#set table(stroke: (_, y) => (bottom: if y == 0 { 0.7pt + luma(40%) } else { 0.4pt + hair }),
  inset: (x: 9pt, y: 6pt))
#show table.cell.where(y: 0): set text(size: 9.5pt, weight: "bold")

// Markdown task lists arrive as literal brackets.
#show regex("\[ \]"): box(baseline: 1.5pt, square(size: 8pt, stroke: 0.7pt + luma(55%), radius: 1pt)) + h(2.5pt)
#show regex("\[x\]"): box(baseline: 1.5pt, square(size: 8pt, stroke: 0.7pt + accent, radius: 1pt,
  align(center + horizon, text(size: 7pt, fill: accent)[✓]))) + h(2.5pt)
// Wiki links keep their text (the alias, when there is one), lose the brackets.
#show regex("\[\[[^\]]+\]\]"): it => text(fill: accent, it.text.slice(2, -2).split("|").last())

#block(below: 1.5em)[
  #if meta != "" [
    #text(size: 8pt, fill: accent, tracking: 0.16em, weight: "bold")[#upper(meta)]
    #v(0.5em, weak: true)
  ]
  #text(size: 24pt, weight: "bold", hyphenate: false)[#title]
]
#v(0.2em)
#cmarker.render(read(body-file), smart-punctuation: true)
