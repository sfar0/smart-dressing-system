#import "../_templates/chapter.typ": *
#import "../constant.typ": *
#import "../_lib/utils.typ": (
  definition, figureref, figurerefnocap, note, tableref, titleref,
)

#let chapter_title = [Prototype]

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
#show table: set text(style: "normal", size: 8.5pt)
#show table: set par(justify: false)
#set table(inset: 3.5pt)
#show figure: set block(breakable: true)

#let chapter_body = [
  #text(size: 14pt, weight: "bold")[Introduction]
  #lvl_4_ab_lvl_2_dwn
  This chapter presents the implemented SmartDress prototype and the simulation setup used to test it. It shows how the design was realized in an Express/web prototype, how outfits are scored, and how simulated scenarios make context changes observable. It also identifies the gaps between the intended design and the current implementation.

  #heading(depth: 2)[Realized Scope]
  #lvl_4_ab_lvl_2_dwn
  The prototype is a mobile-first web application. An Express backend serves four screens. The browser polls every three seconds. It never interprets context locally.

  #figure(
    table(
      columns: (1.1fr, 2.3fr, 1.6fr),
      table.header([*Layer*], [*Components*], [*Role*]),
      [Presentation], [Four views. Card rendering. Polling.], [Display. User action.],
      [Application], [Routes. Controller. Recommendation service.], [Coordinate requests.],
      [Domain], [Context interpreter. Scoring engine. Rules.], [Interpret. Score. Warn.],
      [Data], [JSON repositories. In-memory wardrobe.], [Load data. Track state.],
    ),
    caption: [Realized layers],
  )<tab_realized_layers>

  #heading(depth: 3)[Operations]
  #lvl_4_ab_lvl_2_dwn
  The backend exposes six operations.

  #figure(
    table(
      columns: (1.2fr, 2.8fr),
      table.header([*Operation*], [*Effect*]),
      [Recommend], [Build one outfit from the current situation.],
      [Replace], [Swap one category.],
      [Alternative], [Build a different complete outfit.],
      [Wear], [Update last-worn dates.],
      [Laundry], [Move status through valid transitions.],
      [Preferences], [Store style. Store colors.],
    ),
    caption: [Implemented operations],
  )<tab_operations>

  #heading(depth: 3)[Tests]
  #lvl_4_ab_lvl_2_dwn
  The suite has fifteen tests.

  #figure(
    table(
      columns: (1.4fr, 2.6fr),
      table.header([*Area*], [*Covered behaviour*]),
      [Scenarios], [All six load.],
      [Missing context], [Weather stays unknown. Warning shown.],
      [Requests], [Invalid requests rejected.],
      [Replacement], [One category changes.],
      [Alternatives], [Current items excluded.],
      [Time], [Event transitions.],
      [Warnings], [Rank-based fallback.],
      [Preferences], [Validated updates.],
      [Wardrobe], [Lifecycle transitions.],
    ),
    caption: [Test coverage],
  )<tab_test_coverage>

  #heading(depth: 2)[Scoring]
  #lvl_4_ab_lvl_2_dwn
  Each clean item is scored out of 100.

  #heading(depth: 3)[Weights]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1.8fr, 0.8fr),
      table.header([*Factor*], [*Weight*]),
      [Formality], [30 %],
      [Water resistance], [25 %],
      [Warmth], [20 %],
      [Style], [10 %],
      [Color], [10 %],
      [Variety], [5 %],
    ),
    caption: [Item score weights],
  )<tab_score_weights>

  #heading(depth: 3)[Compatibility]
  #lvl_4_ab_lvl_2_dwn
  The outfit score gives 90 % to the mean item score. It gives 10 % to compatibility. Compatibility rewards coherent formality. It rewards coherent style. It rewards coherent color. It rewards coherent protection.

  #heading(depth: 3)[Tie-break]
  #lvl_4_ab_lvl_2_dwn
  Ties use a fixed order.

  #figure(
    table(
      columns: (0.6fr, 2fr),
      table.header([*Rank*], [*Criterion*]),
      [1], [Activity],
      [2], [Weather],
      [3], [Temperature],
      [4], [Compatibility],
      [5], [Color],
      [6], [Style],
      [7], [Variety],
      [8], [Wardrobe order],
    ),
    caption: [Tie-break order],
  )<tab_tiebreak>

  The same situation gives the same outfit.

  #heading(depth: 2)[Simulator]
  #lvl_4_ab_lvl_2_dwn
  The simulator replaces the real context providers.

  #heading(depth: 3)[Clock]
  #lvl_4_ab_lvl_2_dwn
  Each scenario stores a start time. It stores at least three agenda events. It stores a weather timeline. The clock converts elapsed real seconds into simulated minutes.

  #align(center)[
    $
      "simulated minutes" = "elapsed real seconds" times "SIM_MINUTES_PER_SECOND"
    $
  ]

  The default rate is 10 simulated minutes per real second. The `SIM_MINUTES_PER_SECOND` environment variable changes it. The tests use 60. Each scenario has its own clock. Switching scenarios does not mix their timelines.

  #heading(depth: 3)[Selection]
  #lvl_4_ab_lvl_2_dwn
  On every request the backend selects the latest weather entry whose time is not after the current time. It selects the event in progress. If none is in progress, it selects the earliest upcoming event. If none is upcoming, the activity is everyday. The response contains the situation. It contains the outfit. It contains the score. It contains warnings. It contains the explanation. The server trace shows the same data.

  #heading(depth: 3)[Controls]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1.2fr, 2.2fr, 1.6fr),
      table.header([*Control*], [*Effect*], [*Access*]),
      [Scenario selector],
      [Changes the active scenario. Starts a new per-scenario clock.],
      [Header select. `POST /api/recommendations`],

      [Reset (↺)],
      [Restarts the scenario clock. Restores the initial wardrobe status. Restores the initial wear dates.],
      [`POST /api/scenarios/reset`],

      [Mark as worn],
      [Updates the selected items' last-worn date. Keeps them clean. Advances the clock beyond the reference event.],
      [`POST /api/wardrobe/worn`],

      [Another option],
      [Excludes the current items. Returns a different complete outfit.],
      [`POST /api/recommendations/alternatives`],

      [Replace an item],
      [Keeps the situation. Keeps the other items. Changes one category.],
      [`POST /api/recommendations/replacements`],

      [Wardrobe status],
      [Moves an item through the valid laundry transitions.],
      [`PATCH /api/wardrobe/:itemId/status`],

      [Preferences],
      [Updates the preferred style. Updates the preferred colors. Later recommendations use them.],
      [`PATCH /api/profile`],

      [`SIM_MINUTES_PER_SECOND`],
      [Sets the simulation speed. The default is 10. The tests use 60.],
      [Server environment],
    ),
    caption: [Simulator controls],
  )<tab_simulator_commands>

  #heading(depth: 2)[Walkthrough]
  #lvl_4_ab_lvl_2_dwn
  #tableref(<tab_temporal_sequence>, "Table") reports a real run of the *Changing activity* scenario. The values are the responses returned by the application.

  #heading(depth: 3)[Seven States]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (0.55fr, 1.05fr, 1.25fr, 2.1fr, 0.95fr),
      table.header(
        [*Time*],
        [*Reference event*],
        [*Weather → situation*],
        [*Selected outfit with visible effect*],
        [*Score / status*],
      ),
      [08:00],
      [Lecture, upcoming 09:00],
      [18 °C. 10 %. Mild. Dry. Casual.],
      [Blue cotton T-shirt. Blue jeans. White sneakers. The context card is mild. The event label is *Lecture · 09:00*.],
      [80 / complete],

      [09:00],
      [Lecture, in progress],
      [18 °C. 10 %. Mild. Dry. Casual.],
      [Same outfit. Same context card. Only the event state changes.],
      [80 / complete],

      [11:00],
      [Interview, upcoming 14:00],
      [18 °C. 35 %. Mild. Dry. Formal.],
      [The event label becomes *Interview · 14:00*. The outfit changes to white Oxford shirt. Dark formal trousers. Black formal shoes.],
      [81 / complete],

      [14:00],
      [Interview, in progress],
      [7 °C. 80 %. Cold. Rainy. Formal.],
      [The weather tag becomes *7 °C · rainy*. The card turns cold. A gray wool coat appears. The badge becomes *Needs attention*. The warning *No clean waterproof coat was available* is shown.],
      [78 / acceptable with warning],

      [15:00],
      [Sport, upcoming 18:00],
      [7 °C. 80 %. Cold. Rainy. Sporty.],
      [The event label becomes *Sport · 18:00*. The outfit remains a wool sweater. Jeans. Ankle boots. A lightweight sport jacket. The weather dominates the sporty requirement. No warning is shown.],
      [62 / complete],

      [18:00],
      [Sport, in progress],
      [30 °C. 0 %. Hot. Dry. Sporty.],
      [The card turns hot. The weather tag becomes *30 °C · dry*. The outfit changes to sport performance T-shirt. Black sport trousers. Running shoes.],
      [75 / complete],

      [20:00],
      [No event. Everyday.],
      [30 °C. 0 %. Hot. Dry. Casual.],
      [The event label becomes *Free day*. The interface returns to a casual outfit. Blue T-shirt. Blue jeans. White sneakers.],
      [80 / complete],
    ),
    caption: [Seven-state walkthrough of the changing-activity scenario],
  )<tab_temporal_sequence>

  #heading(depth: 3)[Recognition]
  #lvl_4_ab_lvl_2_dwn
  Recognition is stable. Each row has the expected event. It has the expected temperature. It has the expected precipitation. It has the expected activity.

  #heading(depth: 3)[Adaptation]
  #lvl_4_ab_lvl_2_dwn
  Adaptation is visible. The outfit changes at 11:00. It changes at 14:00. It changes at 18:00. It changes at 20:00. The warning appears at 14:00.

  #heading(depth: 3)[Limitation]
  #lvl_4_ab_lvl_2_dwn
  The 15:00 row exposes a limitation. A sporty activity meets cold rain. The outfit scores 62. No warning appears. The rules prefer weather protection. They prefer warmth. The status logic does not warn on a weak score.

  #heading(depth: 2)[Failures]
  #lvl_4_ab_lvl_2_dwn
  Degradation is an expected situation. It is not a crash.

  #heading(depth: 3)[Cases]
  #lvl_4_ab_lvl_2_dwn
  #tableref(<tab_context_cases>, "Table") summarizes the observed behaviour.

  #figure(
    table(
      columns: (0.9fr, 1.3fr, 2fr, 1.6fr),
      table.header([*Case*], [*Example*], [*Observed behaviour*], [*Response*]),
      [Missing weather],
      [Weather-unavailable scenario],
      [Temperature stays `unknown`. Rain probability stays `unknown`. No value is invented. The activity is still used. The preferences are still used. The warning *Weather missing* is shown.],
      [200. Acceptable with warning.],

      [Missing required category],
      [All clean tops marked dirty],
      [The category is absent from the outfit. Warning: *No clean shirt is available.*],
      [200. Blocked.],

      [Inconsistent requirements],
      [Sport at 7 °C. Rain probability is 80 %.],
      [The weighted score keeps warmth. It keeps protection. The outfit is not fully sporty. The score falls to 62. No warning is shown.],
      [200. Complete.],

      [Unknown scenario],
      [`scenarioId: "nope"`],
      [The controller returns an explicit error. No recommendation is produced.],
      [404. `SCENARIO_NOT_FOUND`. ],

      [Invalid replacement],
      [Dirty waterproof coat requested],
      [The item is not available in the category. The request is rejected.],
      [400. `INVALID_REQUEST`. ],

      [Invalid status transition],
      [Clean → in laundry],
      [Only three transitions are allowed. Clean to dirty. Dirty to in laundry. In laundry to clean.],
      [400. `INVALID_ITEM_STATUS`. ],
    ),
    caption: [Handling of context failures],
  )<tab_context_cases>

  #heading(depth: 3)[Policy]
  #lvl_4_ab_lvl_2_dwn
  A degraded situation returns a usable outfit. It explains the limitation. An erroneous request returns no outfit. It returns an error code. An inconsistent situation is resolved by priority.

  #figure(
    table(
      columns: (0.6fr, 2fr),
      table.header([*Rank*], [*Criterion*]),
      [1], [Availability],
      [2], [Required categories],
      [3], [Activity],
      [4], [Weather],
      [5], [Comfort],
      [6], [Compatibility],
      [7], [Preferences],
      [8], [Variety],
    ),
    caption: [Conflict priority],
  )<tab_conflict_priority>

  #heading(depth: 2)[Gaps]
  #lvl_4_ab_lvl_2_dwn
  The implementation departs from the documentation in several places.

  #figure(
    table(
      columns: (1.1fr, 1.6fr, 2.1fr),
      table.header([*Gap*], [*Documentation*], [*Observed behaviour*]),
      [Score thresholds], [Weak band 50–64. Minimum 50 for automatic recommendation.], [The status ignores thresholds. A score of 62 is labelled `complete`.],
      [Explanations], [Reasons cite rain protection. Reasons cite preferred color. Reasons cite variety.], [The response says "An outfit was selected." Detailed reasons stay in the server trace.],
      [Status vocabulary], [Three backend statuses.], [The badge shows two labels. A blocked outfit looks like a compromise.],
      [Unavailable clothing], [The initial state demonstrates dirty-category substitution.], [The initial state triggers a coat warning. The generic fallback note needs two weak categories.],
      [Malformed scenario data], [A bad event time returns a domain error.], [A `RangeError` becomes HTTP 500. A 400 with a domain code would be correct.],
      [Hysteresis], [The design describes stable adaptation.], [The outfit is recomputed on every poll. A small weather change can flip it.],
      [Persistence], [Wardrobe state survives a restart.], [Wardrobe state lives in memory. Preference state lives in memory.],
      [Providers], [Real calendar. Real weather. Real location.], [All three are simulated.],
      [Tests], [The tests cover the interface.], [The fifteen tests cover the API. They do not cover browser rendering.],
    ),
    caption: [Realization gaps],
  )<tab_realization_gaps>

  #heading(depth: 2)[Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter showed that the SmartDress design can be implemented as a working prototype. The simulator, scoring engine, API, and interface make the context-to-recommendation chain observable and testable. The walkthrough confirms that the prototype reacts to context changes, but the identified gaps also show that the implementation is still a demonstrator. These gaps motivate the evaluation protocol in the next chapter.
]

#set document(title: chapter_title)

#chapter_page("4", chapter_title)[
  #chapter_body
]
