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

#let chapter_title = [Project Overview and Requirements]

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
  #text(size: 14pt, weight: "bold")[Introduction]
  #lvl_4_ab_lvl_2_dwn
  SmartDress is a prototype of a context-aware dressing assistant. It demonstrates how agenda,
  weather, wardrobe availability, and user preferences can be combined to recommend an outfit.
  The prototype uses predefined data and accelerated simulation rather than live sensors or
  external services.

  #heading(depth: 2)[Problem Statement]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    Choosing an outfit can require checking several sources independently: the weather, the
    user's agenda, personal preferences, and the clothes currently available. Making this
    decision manually can take time and may produce an unsuitable choice, such as selecting
    clothes that are not appropriate for rain or a formal event. SmartDress explores how these
    context elements can be interpreted together and used to produce an explainable recommendation.
  ]

  #heading(depth: 2)[Project Scope]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    The project is a demonstrator of context interpretation, rule-based matching, scoring, and
    interface adaptation. Its results are intended to illustrate the decision process, not to
    guarantee that an outfit is suitable for every real person or weather condition.
  ]
  #heading(depth: 3)[In Scope]
  #lvl_3_dwn_lvl_5_ab
  #text()[
    - Display the interpreted situation, recommendation, and any warnings.
    - Interpret simulated time, agenda events, temperature, and rain probability.
    - Filter clothes by availability and score them against context and preferences.
    - Replace one item or request a different complete outfit.
    - Advance simulated time and update recommendations as event and weather timelines change.
    - Mark selected clothes as worn and update their status and last-worn date.
    - Move clothing from dirty to in-laundry and back to clean.
    - Clearly identify missing weather context rather than treating it as known.
  ]
  #heading(depth: 3)[Out of Scope]
  #lvl_3_dwn_lvl_5_ab
  #text(style: "italic")[
    - Live weather-provider, GPS, or calendar integration.
    - User-created wardrobe entries, image recognition, or persistent database storage.
    - Machine learning or automatic learning of personal taste.
    - Accessories and multiple garments per category.
    - Personal body or demographic data (such as age, height, gender, or skin tone) in scoring.
    - Production-level advice about health, safety, or weather protection.
  ]
  #heading(depth: 2)[Requirements Overview] <requirements-analysis>
  #lvl_4_ab_lvl_2_dwn
  The requirements below describe the implemented demonstrator and its observable behavior.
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
        [], [The system shall load predefined scenarios, a user profile, and a wardrobe from JSON files.],
        [], [The system shall interpret agenda events and available weather values into activity, temperature, and precipitation context.],
        [], [The system shall identify missing weather variables and return a warning without inventing their values.],
        [], [The system shall exclude dirty and in-laundry items from recommendation candidates.],
        [], [The system shall score available items and select one item per required outfit category.],
        [], [The interface shall display the simulated date and time, reference event, interpreted weather, outfit, and recommendation status.],
        [], [The system shall refresh the recommendation as simulated time advances and scenario timelines change.],
        [], [The user shall be able to replace one item or request an alternative complete outfit.],
        [], [The user shall be able to mark the displayed outfit as worn and update clothing status through the laundry lifecycle.],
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
        [], [*Clarity*], [Missing context and recommendation warnings shall be distinguishable from a complete recommendation.],
        [], [*Responsiveness*], [The interface shall refresh automatically without requiring the user to reload the page.],
        [], [*Usability*], [The current situation, selected outfit, and available actions shall be presented clearly.],
        [], [*Maintainability*], [Scenario, profile, and wardrobe data shall remain separate from recommendation logic.],
        [], [*Reliability*], [Invalid requests and unavailable recommendation outcomes shall be reported explicitly.],
      ),
      caption: [SmartDress Non-Functional Requirements],
    )<nonfunc_rec_smartdress>
  ]
})
  #heading(depth: 3)[Assumptions and Constraints]
  #lvl_3_dwn_lvl_5_ab
  #text()[
  *Assumptions*
  - Scenario data represents context that real sensors and services could provide.
  - Temperature below 10 °C is cold; 10–24 °C is mild; 25 °C or above is hot.
  - Rain probability of 50 % or more is treated as rainy.
  - The system uses an event in progress, otherwise the next upcoming event, otherwise everyday activity.
  - The small predefined wardrobe is adequate to demonstrate matching and availability rules.

  *Constraints*
  - No live context provider is connected; values are scenario data.
  - Wardrobe updates are held in process memory and reset when the server restarts.
  - The recommendation is limited by the attributes and items present in the predefined data.
  ]

  #heading(depth: 3)[Success Criteria]
  #lvl_3_dwn_lvl_5_ab
  #text()[
    - Each defined scenario returns a valid recommendation status.
    - Changes to simulated time, agenda, or weather timeline are reflected in the returned situation and recommendation.
    - Missing weather and unavailable clothing are explicitly identified.
    - Replacement, alternative-outfit, mark-as-worn, and laundry actions behave as specified.
    - The user can distinguish the interpreted context, selected outfit, and any warning.
  ]

  #heading(depth: 2)[Chapter Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter established the problem, scope, and requirements for SmartDress. The prototype
  focuses on explainable recommendations from predefined context and wardrobe data, while
  excluding live providers and personal body measurements. These requirements guide the context
  model and implementation presented in the following chapters.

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
