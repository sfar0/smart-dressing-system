#import "../_lib/utils.typ": chapter_outline, inline_title, title_box_chapter

// chapter template
#let chapter_page(chapter_num, chapter_title, body) = {
  // cover page for chapter
  set page(footer: none, numbering: none)

  show heading.where(level: 1): it => {
    set align(center)
    text(size: 24pt, weight: "bold")[#it.body]
  }

  inline_title[Chapter #chapter_num]

  title_box_chapter(heading(context {
    let h = heading()[#chapter_title]
    h.body
  }))

  v(80pt)
  chapter_outline()
  // the content inside the chapter

  set page(
    paper: "a4",
    footer: context {
      stack(
        dir: ttb,
        spacing: 5pt, // <--- Adjust this value to bring the line closer or further
        line(length: 100%, stroke: 0.5pt),
        align(center, counter(page).display()),
      )
    },
    numbering: "1",
    margin: (top: 2.5cm, left: 3cm, right: 2cm, bottom: 2.5em),
    header: context {
      // 1. Retrieve the title from document metadata
      let title = counter(heading).display() // Or use document.title below
      let doc_title = if document.title != none {
        "Chapter " + chapter_num + "." + h(5pt) + document.title
      } else {
        "No Title Set"
      }

      align(left + horizon)[
        #block(
          width: 100%,
          stroke: (bottom: 0.7pt),
          inset: (bottom: 5pt),
          below: 0pt,
          text(style: "italic", size: 12pt, doc_title),
        )
      ]
    },
  )
  set text(
    size: 12pt,
    lang: "en",
    hyphenate: false,
  )

  set par(
    justify: true,
    leading: 0.75em, // space between lines (~1.5 line spacing)
    first-line-indent: 0.5cm,
    spacing: 1.2em, // space between paragraphs
  )
  //      marker: text(1.5em, baseline: -0.2em, [•]),
  set list(
    indent: 1.8em,
    spacing: 1em,
    body-indent: 0.5em,
    marker: ([•], [–], [◦]), // bullet styles per nesting level
  )

  show table.cell.where(y: 0): set text(weight: "bold", fill: white)
  set table(
    stroke: 0.5pt + black,
    inset: 8pt,
    align: left,
    fill: (col, row) => if row == 0 { rgb("#1a1a6e") } // header row gray
    else if calc.odd(row) { luma(245) } // zebra striping
    else { white },
  )
  show figure.where(kind: table): it => {
    //set figure.caption(position: top)
    set block(breakable: true)
    //set figure(gap: 0.5em)
    set text(size: 10pt, style: "italic")
    it
  }

  set figure(
    //supplement: "Figure",
    gap: 0.7em,
    // placement: auto,
  )

  show figure.caption: it => {
    set text(size: 10pt, style: "italic")
    set align(center)
    it
  }

  body
}
