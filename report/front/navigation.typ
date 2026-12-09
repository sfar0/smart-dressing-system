#set heading(numbering: "1.1.1")
//this to make space between the <Table of content>
#import "../abbreviations.typ": abbreviations
#let abbreviationsList = ()
#abbreviationsList.push(abbreviations)
#show outline: it => {
  show heading: set block(below: 2em)
  it
}
//this for big title  1 , 2 space in content table
#show outline.entry.where(
  level: 1,
): set block(above: 1em, below: 1em)
#show outline.entry.where(
  level: 3,
): set block(above: 1em, below: 1em)
// --- Table of Contents ---
#outline(indent: 1.5em, title: [Table of Contents])

#pagebreak()
// --- List of Figures, Tables, and Abbreviations on one page ---
#outline(
  title: [List of Figures],
  target: figure.where(kind: image),
)
#v(1em)
#outline(
  title: [List of Tables],
  target: figure.where(kind: table),
)
#v(1em)
#heading(level: 1, outlined: false, numbering: none)[List of Abbreviations]
#v(0.6em)
#for dic in abbreviationsList [
  #for (key, value) in dic [
    / #key: #value
  ]
]

#pagebreak()
