//Global margin
#set page(
  paper: "a4",
  margin: (top: 2.5cm, left: 3cm, right: 2cm, bottom: 2.5em),
)

//cover page ( to change the margin on the  cover page go to cover_page.typ)
#include "front/cover_page.typ"

#set heading(numbering: "1.1.1")
// begin section
#include "front/index.typ"



// switch to arabic number
#set page(
  footer: context {
    stack(
      dir: ttb,
      spacing: 10pt, // <--- Adjust this value to bring the line closer or further
      line(length: 100%, stroke: 0.5pt),
      align(center, counter(page).display()),
    )
  },
  numbering: "1",
)

#show heading.where(level: 4): set heading(outlined: false)
#show heading.where(level: 5): set heading(outlined: false)
#include "chapters/project-overview-requirements.typ"
#include "chapters/context-modeling-and-interpretation.typ"
#include "chapters/hmi-design-and-adaptation.typ"
//#include "chapters/prototype-and-simulator.typ"
#include "chapters/evaluation-and-critical-review.typ"
#pagebreak()
#show bibliography: it => {
  set page(
    footer: context {
      stack(
        dir: ttb,
        spacing: 5pt, // <--- Adjust this value to bring the line closer or further
        line(length: 100%, stroke: 0.5pt),
        align(center, counter(page).display()),
      )
    },
  )
  show heading.where(level: 1): h => {
    text(size: 14pt, weight: "bold")[#h]
    v(0.8em)
  }
  set heading(numbering: none, outlined: false)
  it
}
#bibliography("references.bib", style: "ieee", full: true)

