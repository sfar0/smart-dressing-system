#import "../_templates/chapter.typ": *
#import "../constant.typ": *
#import "../_lib/utils.typ": (
  definition, figureref, figurerefnocap, note, tableref, titleref,
)

#let chapter_title = [HMI Design]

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
#show table: set text(style: "normal", size: 8.5pt)
#show table: set par(justify: false)
#set table(inset: 3.5pt)
#show figure: set block(breakable: true)

#let chapter_body = [
  #text(size: 14pt, weight: "bold")[Introduction]

  #fakepar
  This chapter turns the context model into an interaction design. It covers the CADA loop. The
  component architecture comes next. The screens follow. The rules connect a recognized
  situation to a visible change.

  #heading(depth: 2)[CADA Loop]
  #tableref(<tab_cada>, "Table") summarizes our Collect-Analyse-Decide-Act (CADA) loop.
  #figure(
    table(
      columns: (0.7fr, 1.5fr, 1.8fr),
      table.header([*Stage*], [*Task*], [*Output*]),
      [Collect], [Read context.], [Event. Date. Weather.],
      [Analyse], [Interpret context.], [Situation. Requirements.],
      [Decide], [Build the outfit.], [Outfit. Score. Status. Warnings.],
      [Act],
      [Show the outfit. Offer correction.],
      [Cards. Badges. Replace action.],
    ),
    caption: [CADA stages],
  )<tab_cada>

  #heading(depth: 2)[Component Architecture]
  #lvl_4_ab_lvl_2_dwn
  The client interface communicates with the API. Routes dispatch requests to the controller, which
  invokes the recommendation service. The service coordinates the simulation clock, context
  interpreter, scoring functions, and JSON repositories.

  #note()[
    The repository provides scenario and wardrobe data. It is not a database server.

  ]
  #figure(
    image(
      "../assets/components.png",
      width: 65%,
      fit: "contain",
    ),
    kind: image,
    caption: [SmartDress component architecture],
  )<fig_component_architecture>

  #pagebreak()
  #heading(depth: 3)[Responsibilities]
  #figure(
    table(
      columns: (1.1fr, 2fr),
      table.header([*Component*], [*Responsibility*]),
      [Interface],
      [Displays the situation, outfit, status, warnings, and wardrobe actions; polls for updated recommendations.],

      [Routes and controller],
      [Expose HTTP endpoints, validate request data, invoke service operations, and return JSON responses.],

      [Recommendation service],
      [Coordinates inputs, time, interpretation, item selection, scoring, and warnings.],

      [Context interpreter],
      [Maps event, temperature, and rain probability to activity and clothing requirements.],

      [Scoring engine],
      [Scores wardrobe items, ranks category matches, and calculates outfit scores.],

      [Simulation clock],
      [Calculates the simulated date and time independently for each scenario.],

      [JSON repository],
      [Loads predefined JSON data and updates wardrobe status in memory.],

      [Recommendation logger],
      [Records recommendation snapshots and relevant simulation changes.],
    ),
    caption: [Responsibilities of the main implementation components],
  )<tab_component_responsibilities>

  #heading(depth: 2)[Recommendation Request Flow]
  On startup, the interface requests the startup data. It then sends a recommendation request for
  the selected scenario. The server runs the recommendation pipeline. It returns the
  recommendation payload. The interface renders the response.

  #figure(
    table(
      columns: (0.55fr, 1.5fr, 2fr),
      table.header([*Step*], [*Component*], [*Action*]),
      [1],
      [Interface],
      [Loads initial data, then posts the selected scenario ID.],

      [2],
      [Controller],
      [Validates the request and calls the recommendation service.],

      [3], [Service and clock], [Gets this scenario's simulated date and time.],
      [4],
      [Interpreter],
      [Selects the current or next event and interprets available weather.],

      [5],
      [Scoring engine],
      [Ranks clean items, assembles the outfit, and calculates its score.],

      [6],
      [Service and interface],
      [Returns and displays the recommendation, including any warning.],
    ),
    caption: [Recommendation request sequence],
  )<tab_request_flow>

  #heading(depth: 2)[User Interface]
  #figure(
    table(
      columns: (0.9fr, 1.7fr, 1.7fr),
      table.header([*Screen*], [*Purpose*], [*Actions*]),
      [Today's outfit],
      [Show the situation. Show the outfit.],
      [Read the outfit. Read the warnings. Request another option.],

      [Replace an item],
      [Change one category.],
      [Choose a category. Choose a clean alternative. Cancel.],

      [Wardrobe],
      [Manage availability.],
      [Change status. Mark as worn. Check last worn.],

      [Preferences], [Edit the profile.], [Select style. Select colors.],
    ),
    caption: [Screens],
  )<tab_hmi_screens>

  #figure(
    image("../assets/ui.drawio.png", width: 58%, fit: "contain"),
    kind: image,
    caption: [UI],
  )<fig_hmi_mockups>

  #heading(depth: 2)[Adaptations]
  #lvl_4_ab_lvl_2_dwn
  The interface reacts to seven changes.

  #figure(
    table(
      columns: (0.5fr, 1.6fr, 1.7fr, 1.6fr, 0.8fr),
      table.header(
        [*ID*], [*Trigger*], [*Mechanism*], [*Effect*], [*Initiative*]
      ),
      [A1],
      [Time crosses an event.],
      [Re-interpret event.],
      [Label changes. Formality changes.],
      [System],

      [A2],
      [Weather entry reached.],
      [Re-interpret weather.],
      [Tag changes. Outfit changes.],
      [System],

      [A3],
      [Item becomes dirty.],
      [Exclude item. Select alternative.],
      [Card changes. Warning appears.],
      [System],

      [A4],
      [Weather missing.],
      [Keep `unknown`. Use activity.],
      [Warning shown.],
      [System],

      [A5],
      [User replaces an item.],
      [Score alternatives.],
      [One card changes.],
      [Mixed],

      [A6],
      [User asks for another.],
      [Exclude current items. Rebuild.],
      [Outfit changes.],
      [Mixed],

      [A7],
      [User edits preferences.],
      [Validate. Store.],
      [Later outfits change.],
      [Mixed],
    ),
    caption: [Adaptations],
  )<tab_hmi_adaptations>

  #heading(depth: 2)[Rule-Based Expert System]
  #lvl_4_ab_lvl_2_dwn
  SmartDress uses a deterministic, rule-based expert-system approach. Its knowledge is encoded as
  decision tables and conditional rules in the context interpretation and scoring modules. The
  context interpreter applies rules to inputs to produce a situation. The recommendation service
  then applies the scoring rules.
  #pagebreak()
  #figure(
    table(
      columns: (0.65fr, 2fr, 2.4fr),
      table.header([*Rule*], [*condition*], [*action*]),
      [R1],
      [An agenda event is in progress at simulated time.],
      [Use that event as the reference event.],

      [R2],
      [No event is in progress, but a future event exists.],
      [Use the earliest upcoming event.],

      [R3], [No current or future event exists.], [Use everyday activity.],
      [R4],
      [Interpreted temperature is cold, mild, or hot.],
      [Prefer warm, medium, or light garments respectively. Require an outer layer for cold. Make
        it optional for mild. Omit it for hot weather.],

      [R5],
      [Interpreted precipitation is rainy.],
      [Require an outer layer and prioritize water-resistant clothing.],

      [R6],
      [Weather value is missing.],
      [Keep the value unknown. Identify it in the warning and use the remaining context.],

      [R7],
      [Clothing status is dirty or in laundry.],
      [Score the item for comparison, but exclude it from selection.],

      [R8],
      [Rainy context has no clean waterproof coat.],
      [Select the best available clean alternative and warn about protection.],

      [R9],
      [A required outfit category has no available item.],
      [Return an incomplete/blocked recommendation rather than claiming a complete outfit.],
    ),
    caption: [Expert system rules],
  )<tab_expert_rules>

  #heading(depth: 2)[ECA Rules]
  #lvl_4_ab_lvl_2_dwn

  #figure(
    table(
      columns: (0.4fr, 1.4fr, 1.5fr, 1.8fr, 0.9fr),
      table.header(
        [*ID*], [*Event*], [*Condition*], [*Action*], [*Initiative*]
      ),
      [E1],
      [Time advances.],
      [Event crossed.],
      [Recompute event. Re-score.],
      [System],

      [E2],
      [Weather changes.],
      [Value available. Value missing.],
      [Update situation. Keep `unknown`. Warn.],
      [System],

      [E3],
      [Outfit built.],
      [Rain. No clean coat.],
      [Select alternative. Warn.],
      [System],

      [E4],
      [Outfit built.],
      [Required category empty.],
      [Block. Name the category.],
      [System],

      [E5],
      [User opens Replace.],
      [Category chosen.],
      [List alternatives.],
      [User],

      [E6],
      [User confirms.],
      [Alternative chosen.],
      [Keep items. Re-score. Warn.],
      [Mixed],

      [E7],
      [User asks for another.],
      [Outfit exists.],
      [Exclude current items. Rebuild.],
      [User],

      [E8],
      [User marks worn.],
      [Outfit selected.],
      [Update dates. Advance time.],
      [Mixed],
    ),
    caption: [ECA rules],
  )<tab_hmi_eca>
  #heading(depth: 2)[Item Scoring and Outfit Compatibility]<item_score>
  Each wardrobe item is scored, including items marked dirty or in laundry, so that its suitability
  can be compared with the clean alternatives. Only clean items are eligible for selection. Six
  match factors are normalized from 0 to 1. Formality (F). Water resistance (R). Warmth (W). Style
  (S). Color (C). Variety based on last-worn date (V). The item score is out of 100:

  #align(center)[
    $
      "ItemScore" = 30 dot "F" + 25 dot "R" + 20 dot "W" + 10 dot "S" + 10 dot "C" + 5 dot "V"
    $
  ]

  #figure(
    table(
      columns: (1.4fr, 0.6fr, 2fr),
      table.header([*Item score factor*], [*Weight*], [*Purpose*]),
      [Formality], [30 %], [Match clothing formality to the activity.],
      [Water resistance], [25 %], [Prefer protection when rain is expected.],
      [Warmth], [20 %], [Match garment warmth to interpreted temperature.],
      [Style], [10 %], [Match or accommodate the preferred style.],
      [Color], [10 %], [Favor preferred colors and neutral colors.],
      [Variety],
      [5 %],
      [Reduce the score of recently worn items without excluding them.],
    ),
    caption: [Factors and weights used to score an item],
  )<tab_scoring_factors>
  #fakepar
  The values for these factors come from match tables. Each row pairs a condition with its match value.
  #figure(
    table(
      columns: (1.2fr, 2.5fr, 1fr),
      table.header([*Factor*], [*Condition*], [*Match*]),
      [Formality], [Same formality as required], [1],
      [Formality], [Formal required, classic item], [0.8],
      [Formality], [Formal required, casual item], [0.3],
      [Formality], [Formal required, sporty item], [0],
      [Formality], [Classic required, formal item], [0.9],
      [Formality], [Classic required, casual item], [0.6],
      [Formality], [Classic required, sporty item], [0.2],
      [Formality], [Casual required, classic item], [0.8],
      [Formality], [Casual required, sporty item], [0.6],
      [Formality], [Casual required, formal item], [0.3],
      [Formality], [Sporty required, casual item], [0.6],
      [Formality], [Sporty required, classic item], [0.2],
      [Formality], [Sporty required, formal item], [0],
      [Formality], [Social required, classic item], [1],
      [Formality], [Social required, formal item], [0.9],
      [Formality], [Social required, casual item], [0.5],
      [Formality], [Social required, sporty item], [0.1],
      [Warmth], [Warm item in cold weather], [1],
      [Warmth], [Medium item in cold weather], [0.6],
      [Warmth], [Light item in cold weather], [0.2],
      [Warmth], [Medium item in mild weather], [1],
      [Warmth], [Light item in mild weather], [0.8],
      [Warmth], [Warm item in mild weather], [0.5],
      [Warmth], [Light item in hot weather], [1],
      [Warmth], [Medium item in hot weather], [0.5],
      [Warmth], [Warm item in hot weather], [0],
      [Water resistance], [Waterproof in rainy weather], [1],
      [Water resistance], [Moderate resistance in rainy weather], [0.7],
      [Water resistance], [Low resistance in rainy weather], [0.3],
      [Water resistance], [No resistance in rainy weather], [0],
      [Water resistance], [Any resistance when rain is not required], [0.5],
      [Style], [Exact style match], [1],
      [Style], [Compatible style], [0.7],
      [Style], [Incompatible style], [0.2],
      [Style], [No style selected or no garment style value], [0.5],
      [Color], [Garment in a preferred color], [1],
      [Color], [Unselected neutral color], [0.5],
      [Color], [Another unselected color], [0.2],
      [Color], [No preferred colors selected], [0.5],
      [Variety], [Worn within one day], [0.2],
      [Variety], [Worn two days ago], [0.7],
      [Variety], [Older or never-worn item], [1],
    ),
    caption: [Match tables for the scoring factors],
  )
  #fakepar
  The outfit compatibility score K checks whether the selected items form a coherent outfit rather
  than a loose set of clothes. A high score means the items agree. A low score signals a mismatch
  that the user may want to fix.

  The score is computed from four integer sub-scores. Each sub-score checks the set of clothes in
  the outfit:

  #figure(
    table(
      columns: (1fr, 2.6fr, 0.8fr),
      table.header([*Sub-score*], [*Rule*], [*Points*]),
      [Formality (Fₒ)],
      [3 if all items share formality, or if both formal and classic occur. Otherwise 1.5.],
      [3 / 1.5],

      [Style (Sₒ)],
      [2 if all styles match. Otherwise 1.5 if none are sporty. Otherwise 0.5.],
      [2 / 1.5 / 0.5],

      [Color (Cₒ)],
      [2 if there is at most one distinct non-neutral color. Otherwise 1.],
      [2 / 1],

      [Protection (Pₒ)],
      [2 if any item is waterproof. Otherwise 1.5 if any is moderate. Otherwise 1.],
      [2 / 1.5 / 1],
    ),
    caption: [Sub-scores used to calculate outfit compatibility],
  )<tab_compatibility_parts>

  The outfit compatibility score K is computed as follows:

  #align(center)[
    $ K = min(10, F_o + S_o + C_o + P_o) $
  ]

  If fewer than three outfit items are present, K is zero. Otherwise K is normalized to the same
  0–100 scale as the item average. The final outfit score gives 90% weight to the average item
  score and 10% to compatibility:

  #align(center)[
    $ "OutfitScore" = 0.90 times "ItemAverage" + 0.10 times (10 times K) $
  ]

  For example, suppose an outfit has an item average of 85 and its compatibility sub-scores are 3
  for formality, 2 for style, 2 for color, and 2 for protection. Then K = 9 and the final score
  is $0.90 times 85 + 0.10 times 90 = 85.5$. This example illustrates the calculation. It is not
  a fixed score assigned to a particular scenario.

  #note()[
    This chapter mentioned that we score even dirty clothes. This decision solves one problematic
    state. It occurs when a category of the outfit feels incorrect. For example, the system
    recommends a T-shirt in cold weather because the long-sleeved sweaters are dirty. If a clean
    cloth falls in the bottom half of its category, it counts as a flag. If an outfit collects more
    than two flags, the user receives a warning to check the wardrobe.
  ]

  #heading(depth: 2)[Continuous time simulation]
  #lvl_4_ab_lvl_2_dwn
  The server maintains the simulation clock. When a scenario receives its first recommendation
  request, the clock stores the real start time. It also stores the scenario's configured simulated
  start time. Later requests convert elapsed real time into simulated minutes:

  #align(center)[
    $ "Simulated elapsed minutes" = "elapsed real seconds" times 10 $
  ]

  By default, one real second advances ten simulated minutes. The client requests an update every
  three seconds, so the displayed time advances by about thirty simulated minutes per update. A
  scenario starting at 11:00 reaches 14:00 after roughly eighteen real seconds.

  Each scenario has an independent clock. Every request uses the current simulated time to identify
  the reference event. It selects the latest weather entry reached in that scenario's timeline. It
  then recalculates the recommendation.

  #note()[
    The user may mark the recommended outfit as worn. The system updates the last-worn history of the
    selected items. An item stays clean until worn for three consecutive days, then becomes dirty.
    The user can later move dirty items to laundry and mark them clean again.
  ]

  #heading(depth: 2)[API and Wardrobe Lifecycle]
  #lvl_4_ab_lvl_2_dwn
  The client and server communicate through JSON HTTP endpoints. The API supports the following
  operations:
  #figure(
    table(
      columns: (0.8fr, 2fr, 2fr),
      table.header([*Method*], [*Path*], [*Purpose*]),
      [GET],
      [`/api/scenarios`, `/api/wardrobe`, `/api/profile`],
      [Load predefined application data.],

      [POST],
      [`/api/recommendations`],
      [Generate a recommendation for a scenario.],

      [POST],
      [`/api/recommendations/replacements`],
      [Replace an item in a specified category.],

      [POST],
      [`/api/recommendations/alternatives`],
      [Request a different complete outfit.],

      [POST],
      [`/api/wardrobe/worn`],
      [Mark clean recommended items worn and update last-worn date.],

      [PATCH],
      [`/api/wardrobe/:itemId/status`],
      [Move an item through valid laundry status transitions.],
    ),
    caption: [Main API operations],
  )<tab_api_operations>

  #heading(depth: 2)[Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter translated the context model into a context-aware interface design. The design
  elements show how a recognized situation becomes a visible recommendation. The design also
  preserves user control through explicit warnings. The next chapter presents the evaluation of this design.
]

#set document(title: chapter_title)

#chapter_page("3", chapter_title)[
  #chapter_body
]
