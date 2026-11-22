// ======================================================
// CHAPTER TEMPLATE USAGE
// ------------------------------------------------------
// PURPOSE:
// This file creates a new chapter using the shared
// chapter template.
//
// HOW TO CUSTOMIZE:
// 1) Change chapter title:
//        #let chapter_title = [...]
//
// 2) Write chapter content inside:
//        #let chapter_body = [...]
//
// 3) The chapter page is generated automatically using
//    the function: #chapter_page(...)
//
// ------------------------------------------------------
// HOW TO CREATE ANOTHER CHAPTER:
//
// Copy this file or duplicate this block and change:
//
//   - chapter number ("1")
//   - chapter_title
//   - chapter_body
//
// Example:
//
//   #chapter_page("2", [New Title])[
//       Your content here
//   ]
//
// note that you need to add the new chapter in separate  file and included in main
// ======================================================

// Import chapter template (contains layout and styles)
#import "../_templates/chapter.typ": *
#import "../constant.typ": *
#import "../_lib/utils.typ": (
  definition, figureref, figurerefnocap, note, tableref, titleref,
)

#import "../abbreviations.typ": abbreviations





// ======================================================
// CUSTOMIZATION VARIABLES
// ======================================================

#let chapter_title = [Analysis (Understanding the Problem and Requirements)]

// Chapter title (change this for each chapter)
//#set par(spacing: 1em, leading: 1em, first-line-indent: 1em)
//#set text(size: 14pt)
//table prop

//#show figure: set block(breakable: true)

#let fakepar = context {
  box()
  v(-measure(block() + block()).height)
}
#show heading.where(level: 2): it => {
  //v(1.5em)
  text(size: 14pt, weight: "bold")[#it]
  //v(0.8em)
  fakepar
}
#show heading.where(level: 3): it => {
  // v(1em)
  text(size: 12pt, weight: "bold", style: "italic")[#it]
  //v(0.6em)
  fakepar
}

#show heading.where(level: 4): set heading(outlined: false)
#show heading.where(level: 4): it => {
  // v(0.8em)
  text(size: 12pt, style: "italic")[#it]
  //v(0.4em)
  fakepar
}

#show heading.where(level: 5): it => {
  // v(0.8em)
  text(size: 11pt, style: "italic")[#it]
  //v(0.4em)
  fakepar
}

#show heading.where(level: 6): it => {
  // v(0.8em)
  text(size: 10pt, style: "italic")[#it]
  //v(0.4em)
}

#show table : set text(style : "normal")
// Chapter content
// Write your chapter sections here
#let chapter_body = [
  #heading(depth: 2)[Problem Statement]
  #lvl_4_ab_lvl_2_dwn
  #text()[
  Every day, we waste time choosing what to wear. We check a weather app, look at our schedule, and
  then pick clothes from our wardrobe. This process has several flaws: the information is scattered
  across different sources, it takes time, and it can lead to a wrong choice (for example, being
  too casual for a formal event).

  This project is a simulation of an intelligent dressing assistant, demonstrating how such a
  system could operate in real-life scenarios.
  ]

  #heading(depth: 2)[Project Scope]
  #lvl_4_ab_lvl_2_dwn
  #text()[
  ]
  #heading(depth: 3)[In Scope]
  #lvl_3_dwn_lvl_5_ab
  #text()[
  - An interface that displays the recommended outfit.
  - The output of the system (which, in our case, is the outfit) needs to adapt when the context changes.
  - The system needs to transform raw data into a coherent interpretation and use them to calculate and recommend an outfit.
  - The user should have the possibility to replace an item or request another outfit.
  ]
  #heading(depth: 3)[Out of Scope]
  #lvl_3_dwn_lvl_5_ab
  #text(style: "italic")[
- Real sensors and a real weather service
- Real calendar integration
- Wardrobe entry via photos and image recognition
- Machine learning
- Accessories (scarves, gloves, bags)
- Multiple layers on the same body part (the only body part where we will consider multiple layers is the chest)
- Multiple outfit recommendation
  ]
  #heading(depth: 2)[Requirements Overview] <requirements-analysis>
  #lvl_4_ab_lvl_2_dwn
  #text(style: "italic")[To be defined.]
  #heading(depth: 3)[Functional Requirements]
  #lvl_3_dwn_lvl_5_ab
#block({
  show table.cell.where(x: 0): c => {
    if c.y == 0 { c } else {
      table.cell(align: horizon)[#if c.y < 10 [FR0#c.y] else [FR#c.y]]
    }
  }
  [
    #figure(
      table(
        columns: (3.5em, 1fr),
        table.header([], [Requirement]),
        [], [The interface shall let the user define their information (preferred colors, style).],
        [], [The system shall use a predefined wardrobe.],
        [], [The system shall interpret the simulated values into a situation (for example cold, rainy, formal).],
        [], [The system shall apply adaptation rules to select one item per category so that the outfit matches the situation and the user's information.],
        [], [The interface shall display the outfit as slots by category (top, bottom, outer layer, shoes).],
        [], [The interface shall display the interpreted situation (weather, tags, event) in
        location that are easy to spot.],
        [], [The interface shall update the situation and the outfit immediately when  the
        sinario changes.],
        [], [The interface shall let the user replace an item or request another outfit.],
      ),
      caption: [SmartDress Functional Requirements],
    )<func_rec_smartdress>
  ]
})
  #heading(depth: 3)[Non-Functional Requirements]
  #lvl_3_dwn_lvl_5_ab
#block({
  show table.cell.where(x: 0): c => {
    if c.y == 0 { c } else {
      table.cell(align: horizon)[NFR0#c.y]
    }
  }
  [
    #figure(
      table(
        columns: (4em, 8em, 1fr),
        table.header([], [Category], [Requirement]),
        [], [*Responsiveness*], [The interface shall update in a fraction of a second after a simulated change.],
        [], [*Usability*], [The situation and the outfit shall be understandable at a glance.],
        [], [*Clarity*], [The simulation panel shall be visually separated from the user interface, so it is clear what is simulated.],
        [], [*Maintainability*], [the wardrobe and user preferences data shall be easy to change.],
        [], [*Simplicity*], [The interface need to be simple.],
      ),
      caption: [SmartDress Non-Functional Requirements],
    )<nonfunc_rec_smartdress>
  ]
})
  #heading(depth: 3)[Assumptions and Constraints]
  #lvl_3_dwn_lvl_5_ab
  #text()[
  *Assumptions*
  - The simulated values represent what real sensors and services would provide.
  - The predefined wardrobe is realistic enough to test the scenarios.
  - Each outfit contains one item per category (top, bottom, outer layer, shoes), and the warmth
    level of an item represents its total warmth.
  - The rules and thresholds are predefined by the developer (for example cold below 10 °C, rainy
    above 50 % probability).
  - The agenda contains one or more events per sinario.
  - The time is discreate.
  - When events conflict, the most formal one decides the outfit.
  - The wardrobe contains only clothes the user can wear (for example, an adult male user will not have women’s clothing).

  *Constraints*

  - The wardrobe is small.
  ]

  #heading(depth: 3)[Success Criteria]
  #lvl_3_dwn_lvl_5_ab
  #text()[
  - The interface changes the outfit correctly when a simulated input changes.
  - The tested scenarios (rainy interview, hot day, evening sport) produce appropriate, wearable outfits.
  - users understand the interface and the recommendation.]
]










// ======================================================
// DOCUMENT SETTINGS
// ======================================================
// Set document metadata (title used in PDF properties)
#set document(title: chapter_title)


// ======================================================
// CHAPTER GENERATION
// ------------------------------------------------------
// Parameters:
//   "1"             -> Chapter number
//   chapter_title   -> Chapter title
//   [ ... ]         -> Chapter content
// ======================================================
#chapter_page("1", chapter_title)[
  #chapter_body
]
