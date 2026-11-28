// Shared exam template, following ~/Documents/teaching/UG2103LinearAlgebra/final/exam.typ:
// plain bold title, Part I true/false, Part II fill in the blanks, Part III problems,
// "*Solution:*" paragraphs with red final answers and blue step marks.
// Questions are public; answer keys live in keys/<exam>.typ (git-ignored) and are shown
// with --input keys=true. Without the key file the student paper still compiles.

#import "@preview/itemize:0.2.0" as el

#let hbar = symbol("ℏ")
#let hide-solution = sys.inputs.at("keys", default: "false") != "true"

#let mark(it) = text(red, it)        // final answer
#let stepmark(it) = text(blue, it)   // step credit, sums to the part's points

#let underscore(l) = box(width: l, stroke: (bottom: 0.5pt), none)
#let tffill() = [(#h(10pt))]

// Keys are loaded lazily, so a missing key file only matters when keys are requested.
#let load-keys(wanted, loader) = if wanted { loader() } else { (:) }

// solution("13") shows key 13 if loaded; otherwise `height` leaves blank answer space.
#let solution-from(keys) = (id, height: none) => if id in keys {
  block(above: 8pt, below: 10pt, width: 100%)[*Solution:* #keys.at(id)]
} else if height != none {
  v(height)
}

#let part(body) = block(above: 15pt, below: 10pt, text(weight: "bold", body))
#let problem(n, pts, body) = block(above: 10pt, below: 8pt, width: 100%)[*#n. (#pts points)* #body]

#let exam(title: "", info: [], instructions: [], body) = {
  set document(title: title + if hide-solution { "" } else { " - Solutions" })
  set page(
    paper: "a4",
    margin: (x: 2cm, y: 2cm),
    numbering: (current, total) => [Page #current of #total],
  )
  set text(font: "New Computer Modern", size: 11pt)
  set par(justify: true, leading: 0.65em)
  set enum(spacing: 1em)
  set math.mat(delim: "[")
  show: el.default-enum-list

  align(center, block[
    #set par(justify: false)
    #text(size: 17pt, weight: "bold", hyphenate: false)[#title]
    #v(4pt)
    #info
    #if not hide-solution [#v(5pt) *Solutions and marking guide*]
  ])
  v(8pt)
  instructions
  body
}


// Stem on the left, a small diagram on the right.
#let with-figure(body, fig, width: 4.4cm) = grid(
  columns: (1fr, width),
  column-gutter: 12pt,
  align: (left, center + horizon),
  body, fig,
)
