#import "../_templates/chapter.typ": *
#import "../constant.typ": *
#import "../_lib/utils.typ": (
  definition, figureref, figurerefnocap, note, tableref, titleref,
)

#let chapter_title = [Problem Setting]

#let fakepar = context {
  box()
  v(-measure(block() + block()).height)
}
#show heading.where(level: 2): it => {
  text(size: 14pt, weight: "bold")[#it]
  fakepar
}
#show heading.where(level: 3): it => {
  text(size: 12pt, weight: "bold", style: "italic")[#it]
  fakepar
}
#show heading.where(level: 4): set heading(outlined: false)
#show heading.where(level: 4): it => {
  text(size: 12pt, style: "italic")[#it]
  fakepar
}
#show heading.where(level: 5): it => {
  text(size: 11pt, style: "italic")[#it]
  fakepar
}
#show table: set text(style: "normal", size: 9pt)
#show table: set par(justify: false)
#set table(inset: 4pt)
#show figure: set block(breakable: true)

#let chapter_body = [
  #text(size: 14pt, weight: "bold")[Introduction]
  #lvl_4_ab_lvl_2_dwn
  SmartDress is a context-aware outfit recommendation prototype. It combines environmental inputs
  and clothing to propose an outfit. The report follows the project from its initial intentions to the
  evaluated prototype. This chapter defines the problem, the users and actors, and the pervasive
  setting that distinguishes the project from a conventional interface.

  #heading(depth: 2)[Problem Statement]
  #lvl_4_ab_lvl_2_dwn
  Choosing an outfit is a small but recurrent decision that depends on several sources: weather,
  the day's activities, the wardrobe, and personal taste. It becomes harder when time is short.
  A conventional app that only lists clothes leaves interpretation and decision to the user.
  SmartDress investigates whether context can be interpreted, and used to produce a
  recommendation that is both adapted and understandable.\
  The project pursues six objectives:
  + *Model context:* Identify the user, platform, and environment variables that matter for
    dressing, and separate stable data from changing data.
  + *Interpret context:* Transform raw values into a situation and into explicit outfit requirements.
  + *Decide:* Select a coherent outfit with explicit, inspectable rules and scores rather
    than an opaque prediction.
  + *Adapt and degrade:* Recompute when context changes and state clearly when context is
    missing instead of inventing values.
  + *Preserve control:* Let the user control some aspects of the application.
  + *Evaluate:* Separate context recognition from the relevance of the adaptation.

  #heading(depth: 2)[Usage Setting]
  #lvl_4_ab_lvl_2_dwn
  A typical use begins in the morning. The user opens the app and sees the interpreted context and
  recommended outfit with its warnings. If an item does not suit them, they replace it or request a
  full outfit. After dressing, they mark the outfit as worn. The interaction is deliberately short,
  as it happens while the user is preparing to leave.
  Two actors are involved:
  - The user is the primary actor. They read the recommendations and respond to them, updating
    their preferences and wardrobe state.
  - The system acquires and processes context before adapting the presentation.

  #heading(depth: 2)[Project Scope]
  #lvl_4_ab_lvl_2_dwn
  #heading(depth: 3)[In Scope]
  #lvl_3_dwn_lvl_5_ab
  #text()[
    - Display the interpreted situation, recommendation, and any warnings.
    - Interpret simulated time, agenda events, temperature, and rain probability.
    - Filter clothes by availability and score them against context and preferences.
    - Replace one item or request a different complete outfit.
    - Mark selected clothes as worn and update their status and last-worn date.
    - Move clothing from dirty to in-laundry and back to clean.
    - Clearly identify missing inputs context rather than treating it as known.
  ]
  #heading(depth: 3)[Out of Scope]
  #lvl_3_dwn_lvl_5_ab
  #text(style: "italic")[
    - Live weather-provider, GPS, or calendar integration.
    - User-created wardrobe entries, image recognition, or persistent database storage.
    - Machine learning or automatic learning of personal taste.
    - Accessories and multiple garments per category.
    - Personal body or demographic data (such as age, height, gender, or skin tone) in scoring.
  ]
  #heading(depth: 2)[Requirements Overview] <requirements-analysis>

  #heading(depth: 3)[User Needs]
  #lvl_4_ab_lvl_2_dwn
  The target users own a moderate wardrobe and have varied weekly activities. They are not
  fashion experts and do not want to spend several minutes comparing clothes.
  #figure(
    table(
      columns: (0.6fr, 2fr, 2.2fr),
      table.header([*Need*], [*User expectation*], [*Design response*]),
      [N1],
      [Obtain a usable answer quickly.],
      [A single recommendation screen with the outfit and the situation.],

      [N2],
      [Understand why the outfit was chosen.],
      [warnings and a short explanation.],

      [N3],
      [Keep control over the final choice.],
      [Replace an item, request an alternative, edit preferences.],

      [N4],
      [
        Clothing filtering
      ],
      [Dirty and in-laundry items are excluded , missing categories are reported.],

      [N5],
      [Use the application while preparing to leave.],
      [Mobile-first layout, limited actions, automatic refresh, no long forms.],
    ),
    caption: [User needs with design responses],
  )<tab_user_needs>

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
          [],
          [The system shall load predefined scenarios, a user profile, and a wardrobe from JSON files.],

          [],
          [The system shall interpret agenda events and available weather values into activity,
            temperature, and precipitation context.],

          [],
          [The system shall identify missing context variables and return a warning without inventing their values.],

          [],
          [The system shall exclude dirty and in-laundry items from recommendation candidates.],

          [],
          [The system shall score available items and select one item per required outfit category.],

          [],
          [The interface shall display the  date and time, reference event, interpreted
            weather, outfit, and recommendation status.],

          [],
          [The system shall refresh the recommendation as time advances and scenario timelines change.],

          [],
          [The user shall be able to replace one item or request an alternative complete outfit.],

          [],
          [The user shall be able to mark the displayed outfit as worn and update clothing status
            through the laundry lifecycle.],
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
          columns: (4em, 9em, 1fr),
          table.header([], [Category], [Requirement]),
          [],
          [*Clarity*],
          [Missing context and recommendation warnings shall be distinguishable from a complete recommendation.],

          [],
          [*Responsiveness*],
          [The interface shall refresh automatically without requiring the user to reload the page.],

          [],
          [*Usability*],
          [The current situation, selected outfit, and available actions shall be presented clearly.],

          [],
          [*Maintainability*],
          [Scenario, profile, and wardrobe data shall remain separate from recommendation logic.],

          [],
          [*Reliability*],
          [Invalid requests and unavailable recommendation outcomes shall be reported explicitly.],
        ),
        caption: [SmartDress Non-Functional Requirements],
      )<nonfunc_rec_smartdress>
    ]
  })
  #heading(depth: 2)[Source Code Repository]

  The complete source code for the SmartDress prototype is available at:

  #align(center)[
    #link(
      "https://github.com/sfar0/smart-dressing-system",
    )[https://github.com/sfar0/smart-dressing-system]
  ]
  #heading(depth: 2)[Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter framed SmartDress as a context-aware decision aid rather than a clothes catalogue.
  The problem is the recurrent decision. The users need speed and control. The
  pervasive setting makes adaptation central. These elements define the context model presented in
  the next chapter.
]

#set document(title: chapter_title)

#chapter_page("1", chapter_title)[
  #chapter_body
]
