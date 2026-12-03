#import "../_templates/chapter.typ": *
#import "../constant.typ": *

#let chapter_title = [System Design, Implementation, and Evaluation]

#let chapter_body = [
  #text(size: 14pt, weight: "bold")[Introduction]
  #lvl_4_ab_lvl_2_dwn
  This chapter describes how the context model and task requirements are implemented. It presents
  the application components, request flow, scoring method, time simulation, wardrobe lifecycle,
  and verification results. The prototype is a web application with an Express backend and
  predefined JSON data; it does not connect to a live calendar, weather service, or database.

  #heading(depth: 2)[Component Architecture]
  #lvl_4_ab_lvl_2_dwn
  The browser interface communicates with the Express API. Routes dispatch requests to the
  controller, which invokes the recommendation service. The service coordinates the simulation
  clock, context interpreter, scoring functions, and JSON repositories. The repository provides
  scenario, profile, and wardrobe data; it is not a database server.

  #figure(
  image(
    "../assets/components.png",
    width: 65%,
    fit: "contain",
  ),
    kind: image,
    caption: [SmartDress component architecture],
  )<fig_component_architecture>

  #heading(depth: 3)[Responsibilities]
  #lvl_3_dwn_lvl_5_ab
  #figure(
    table(
      columns: (1.1fr, 2fr),
      table.header([*Component*], [*Responsibility*]),
      [Interface], [Displays the situation, outfit, status, warnings, and wardrobe actions; polls for updated recommendations.],
      [Routes and controller], [Expose HTTP endpoints, validate request data, invoke service operations, and return JSON responses.],
      [Recommendation service], [Coordinates inputs, time, interpretation, item selection, scoring, and warnings.],
      [Context interpreter], [Maps event, temperature, and rain probability to activity and clothing requirements.],
      [Scoring engine], [Scores wardrobe items, ranks category matches, and calculates outfit scores.],
      [Simulation clock], [Calculates the simulated date and time independently for each scenario.],
      [JSON repository], [Loads predefined JSON data and updates wardrobe status in memory.],
      [Recommendation logger], [Records recommendation snapshots and relevant simulation changes.],
    ),
    caption: [Responsibilities of the main implementation components],
  )<tab_component_responsibilities>

  #heading(depth: 2)[Recommendation Request Flow]
  #lvl_4_ab_lvl_2_dwn
  On startup, the interface requests the scenario list, wardrobe, and profile, then sends a
  recommendation request for the selected scenario. The backend obtains the current simulated
  time, loads scenario inputs, interprets context, filters and scores clothing, and returns a
  response containing the situation, outfit, score, status, warnings, and explanation. The
  interface renders the response. The same flow runs again when the interface polls or the user
  selects another scenario.

  #figure(
    table(
      columns: (0.55fr, 1.5fr, 2fr),
      table.header([*Step*], [*Component*], [*Action*]),
      [1], [Interface], [Loads initial data, then posts the selected scenario ID.],
      [2], [Controller], [Validates the request and calls the recommendation service.],
      [3], [Service and clock], [Gets this scenario's simulated date and time.],
      [4], [Interpreter], [Selects the current or next event and interprets available weather.],
      [5], [Scoring engine], [Ranks clean items, assembles the outfit, and calculates its score.],
      [6], [Service and interface], [Returns and displays the recommendation, including any warning.],
    ),
    caption: [Recommendation request sequence],
  )<tab_request_flow>

  #heading(depth: 2)[User Interface]
  #lvl_4_ab_lvl_2_dwn
  The interface presents the recommendation and the context used to produce it. The first
  screenshot should show the normal recommendation view; if space permits, include a second
  screenshot showing a degraded recommendation with its missing-weather warning.

  #figure(
    block(
      width: 100%,
      height: 6cm,
      stroke: 0.8pt + gray,
      inset: 12pt,
      align(center + horizon)[
        *Paste interface screenshot(s) here* \
        Normal view: show selected scenario, simulated date and time, event, weather/context,
        recommended outfit, status, and user actions. \
        Optional degraded view: show missing weather data and the warning styling.
      ],
    ),
    kind: image,
    caption: [SmartDress interface showing recommendation and context],
  )<fig_interface_screenshots>

  #heading(depth: 2)[Rule-Based Expert System]
  #lvl_4_ab_lvl_2_dwn
  SmartDress uses a deterministic, rule-based expert-system approach. Its knowledge is encoded
  as decision tables and conditional rules in the context interpretation and scoring modules;
  there is no separate machine-learning model or external inference engine. The context
  interpreter applies rules to scenario inputs to produce a situation and clothing requirements.
  The recommendation service then applies availability, ranking, outfit-construction, and
  warning rules.

  #figure(
    table(
      columns: (0.65fr, 2fr, 2.4fr),
      table.header([*Rule*], [*IF condition*], [*THEN action*]),
      [R1], [An agenda event is in progress at simulated time.], [Use that event as the reference event.],
      [R2], [No event is in progress, but a future event exists.], [Use the earliest upcoming event.],
      [R3], [No current or future event exists.], [Use everyday activity.],
      [R4], [Interpreted temperature is cold, mild, or hot.], [Prefer warm, medium, or light garments respectively; require an outer layer for cold, make it optional for mild, and omit it for hot weather.],
      [R5], [Interpreted precipitation is rainy.], [Require an outer layer and prioritize water-resistant clothing.],
      [R6], [Weather value is missing.], [Keep the value unknown; identify it in the warning and use remaining context.],
      [R7], [Clothing status is dirty or in laundry.], [Score the item for comparison, but exclude it from selection.],
      [R8], [Rainy context has no clean waterproof coat.], [Select the best available clean alternative and warn about protection.],
      [R9], [A required outfit category has no available item.], [Return an incomplete/blocked recommendation rather than claiming a complete outfit.],
    ),
    caption: [Examples of the expert system's context and recommendation rules],
  )<tab_expert_rules>

  Activity labels are also mapped by rules: interview to formal, lecture to casual, sport to
  sporty, and party to social activity. These interpreted values become the requirements used by
  the scoring engine. The rules are hand-authored and deterministic, so the same inputs produce
  the same decision.

  #heading(depth: 2)[Item Scoring and Outfit Compatibility]
  #lvl_4_ab_lvl_2_dwn
  Each wardrobe item is scored, including items marked dirty or in laundry, so that its
  suitability can be compared with the clean alternatives. Only clean items are eligible for
  selection. Six match factors are normalized from 0 to 1: formality (F), water resistance (R),
  warmth (W), style (S), color (C), and variety based on last-worn date (V). The item score is out
  of 100:

  #align(center)[
    ItemScore = 30F + 25R + 20W + 10S + 10C + 5V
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
      [Variety], [5 %], [Reduce the score of recently worn items without excluding them.],
    ),
    caption: [Factors and weights used to score an item],
  )<tab_scoring_factors>

  The values for these factors come from match tables. For example, when it is cold, a warm item
  receives a warmth match of 1, a medium item 0.6, and a light item 0.2. In rainy weather,
  waterproof, moderate, low, and no water resistance score 1, 0.7, 0.3, and 0 respectively.
  The user's saved style and selected colors affect these factors directly. An exact style match
  scores 1, a compatible style scores 0.7, and an incompatible style scores 0.2. If no style is
  selected or the garment has no style value, the style match is neutral at 0.5. A garment in a
  preferred color scores 1; an unselected neutral color (black, white, gray, navy, beige, or
  brown) scores 0.5; and another unselected color scores 0.2. If the user has selected no
  preferred colors, the color match is neutral at 0.5. These preferences can be changed in the
  interface and are used by subsequent recommendations. Recently worn items are penalized but
  remain eligible: wear within one day scores 0.2, two days scores 0.7, and older or never-worn
  items score 1.

  The outfit compatibility score K is computed from four integer sub-scores. Each sub-score
  checks the set of clothes in the outfit:

  #figure(
    table(
      columns: (1fr, 2.6fr, 0.8fr),
      table.header([*Sub-score*], [*Rule*], [*Points*]),
      [Formality (Fₒ)], [3 if all items share formality, or if both formal and classic occur; otherwise 1.5.],
      [Style (Sₒ)], [2 if all styles match; otherwise 1.5 if none are sporty; otherwise 0.5.],
      [Color (Cₒ)], [2 if there is at most one distinct non-neutral color; otherwise 1.],
      [Protection (Pₒ)], [2 if any item is waterproof; otherwise 1.5 if any is moderate; otherwise 1.],
    ),
    caption: [Sub-scores used to calculate outfit compatibility],
  )<tab_compatibility_parts>

  #align(center)[
    K = min(10, Fₒ + Sₒ + Cₒ + Pₒ)
  ]

  If fewer than three outfit items are present, K is zero. Otherwise K is normalized to the same
  0–100 scale as the item average. The final outfit score gives 90 % weight to the average item
  score and 10 % to compatibility:

  #align(center)[
    OutfitScore = 0.90 × ItemAverage + 0.10 × (10 × K)
  ]

  For example, suppose an outfit has an item average of 85 and its compatibility sub-scores are
  3 (formality), 2 (style), 2 (color), and 2 (protection). Then K = 9 and the final score is
  0.90 × 85 + 0.10 × 90 = 85.5. This example illustrates the calculation; it is not a fixed
  score assigned to a particular scenario.

  For each required clothing category, the backend calculates Q75 from the scores of all items in
  that category using linear interpolation. If the selected clean item scores below Q75, the
  recommendation includes a short warning that the clean selection is a weaker match and names
  up to two higher-scoring unavailable items. This makes a fallback visible when a better-matching
  garment is dirty or in laundry. Cold weather or rainy conditions can require an outer layer;
  hot conditions omit it. If a required category has no clean item, the response identifies that
  the outfit is incomplete or blocked.

  #heading(depth: 2)[Time Simulation and Adaptation]
  #lvl_4_ab_lvl_2_dwn
  The backend stores, per scenario, the real time when the scenario first receives a recommendation
  request and its configured simulated start time. It computes elapsed simulated minutes from the
  real elapsed time; the clock does not need a continuously running background timer. The default
  speed is ten simulated minutes per real second and may be changed with
  `SIM_MINUTES_PER_SECOND`.

  The browser requests an updated recommendation every three seconds. At the default speed, this
  is approximately thirty simulated minutes per update. Each request recalculates the event and
  weather for the current simulated time. In the changing-weather and changing-activity
  scenarios, weather entries are selected from the scenario timeline, so a change can update
  context and outfit. Each
  scenario has its own clock; clock state and wardrobe mutations are held in server memory and
  reset when the server restarts.

  #heading(depth: 2)[API and Wardrobe Lifecycle]
  #lvl_4_ab_lvl_2_dwn
  The browser and backend communicate through JSON HTTP endpoints. The API supports the following
  operations:

  #figure(
    table(
      columns: (0.8fr, 2fr, 2fr),
      table.header([*Method*], [*Path*], [*Purpose*]),
      [GET], [`/api/scenarios`, `/api/wardrobe`, `/api/profile`], [Load predefined application data.],
      [POST], [`/api/recommendations`], [Generate a recommendation for a scenario.],
      [POST], [`/api/recommendations/replacements`], [Replace an item in a specified category.],
      [POST], [`/api/recommendations/alternatives`], [Request a different complete outfit.],
      [POST], [`/api/wardrobe/worn`], [Mark clean recommended items worn and update last-worn date.],
      [PATCH], [`/api/wardrobe/:itemId/status`], [Move an item through valid laundry status transitions.],
    ),
    caption: [Main API operations],
  )<tab_api_operations>

  When an outfit is marked as worn, its items become dirty and their last-worn dates are updated
  using the simulated date. The user can transition an item from dirty to in laundry, then from
  in laundry to clean. These changes are stored only in process memory; the original JSON files
  are not rewritten.

  #heading(depth: 2)[Verification]
  #lvl_4_ab_lvl_2_dwn
  The backend test suite contains thirteen tests. They check scenario coverage, invalid requests,
  missing-weather warnings, Q75 calculation and unavailable-item fallback warnings, item
  replacement, complete alternatives, simulated-time updates, preference validation, and the
  wardrobe status and laundry lifecycle.

  #figure(
    table(
      columns: (1.2fr, 2.8fr),
      table.header([*Verification area*], [*Expected result*]),
      [Scenario coverage], [All seven scenarios return a valid recommendation status.],
      [Context quality], [Missing temperature or rain probability is identified and warned about.],
      [Time adaptation], [Advancing simulated time changes the selected event and timeline weather.],
      [Availability ranking], [All category items are scored; a clean selection below Q75 is explained with higher-ranked unavailable items.],
      [User control], [Replacement and alternative outfit endpoints return the requested result.],
      [Wardrobe lifecycle], [Worn items become dirty; valid laundry transitions restore availability.],
    ),
    caption: [Backend verification coverage],
  )<tab_verification>

  #heading(depth: 2)[Limitations and Future Work]
  #lvl_4_ab_lvl_2_dwn
  The prototype uses a small fixed wardrobe and predefined scenarios. Users can change their
  preferred style and colors, but profile and wardrobe changes are held in memory and are not
  persistent across a server restart. The system does not retrieve real calendar, weather, or
  location data. The scoring rules are hand-authored and should not be
  interpreted as a guarantee of comfort, fashion suitability, or weather safety. Demographic and
  body measurements are intentionally not used.

  Future work could connect trusted weather and calendar providers, persist profile and wardrobe
  changes, let users manage clothing, and evaluate recommendations with users. Such
  additions would require explicit privacy controls, validation of external data, and further
  testing of missing or conflicting context.

  #heading(depth: 2)[Conclusion]
  #lvl_4_ab_lvl_2_dwn
  SmartDress demonstrates an end-to-end context-aware recommendation flow: scenario data is
  interpreted, clothing is filtered and scored, and the interface presents an outfit with its
  context and limitations. The accelerated backend clock demonstrates that recommendations can
  adapt as time, events, and weather change. The prototype also models the clothing lifecycle
  and makes incomplete weather context visible. Its fixed data and simple rules make it suitable
  as a demonstrator, while also defining clear boundaries for future real-world development.
]

#set document(title: chapter_title)
#chapter_page("4", chapter_title)[
  #chapter_body
]
