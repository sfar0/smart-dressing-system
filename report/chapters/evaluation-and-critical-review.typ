#import "../_templates/chapter.typ": *
#import "../constant.typ": *
#import "../_lib/utils.typ": (
  definition, figureref, figurerefnocap, note, tableref, titleref,
)

#let chapter_title = [Evaluation]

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
  This chapter evaluates the SmartDress prototype. It defines the protocol, the measures, and the
  scenarios used to check the system. The analysis separates context recognition from adaptation
  decision, then reviews errors, corrections, heuristic issues, and limits.

  #heading(depth: 2)[Evaluation Objective]
  #lvl_4_ab_lvl_2_dwn
  The protocol checks two things separately. First, it checks context recognition: does the system interpret the
  simulated situation correctly? Second, it checks adaptation decision: does the system produce
  an outfit and a message that fit that situation? This distinction is important because a
  correct recommendation can hide a wrong interpretation, and a correct interpretation can still
  lead to a poor adaptation.

  The evaluation combines automated API tests with scripted scenario runs. It also uses an expert
  inspection of the interface. No external participant study was conducted. The results validate
  the implemented behaviour and the interface logic. They do not measure real-user performance.

  #heading(depth: 2)[Evaluation Protocol]
  #lvl_4_ab_lvl_2_dwn
  #heading(depth: 3)[Participants and Conditions]
  #lvl_4_ab_lvl_2_dwn
  The target users are students and young adults who prepare outfits for changing daily activities.
  The evaluation was an expert inspection by the developer. It ran on a desktop browser against the
  local SmartDress prototype. The backend ran on the same machine as the browser interface. The
  simulator ran on the same machine as well. Network delay was not part of the test. Real sensor
  noise was not part of the test. Real calendar and weather providers were not part of the test.

  #heading(depth: 3)[Selected Scenarios]
  #lvl_4_ab_lvl_2_dwn
  Two scenarios were selected for detailed evaluation, as required by the test protocol. Four
  additional scenarios were executed as complementary scripted coverage.

  #figure(
    table(
      columns: (1.1fr, 1.7fr, 2.2fr),
      table.header([*Scenario*], [*Why selected*], [*Context to observe*]),
      [S1 --- Rainy interview],
      [Nominal case with a constraint conflict.],
      [Cold rainy weather. Formal interview event. Missing waterproof coat. Warning and fallback outfit.],

      [S2 --- Changing activity and weather],
      [Dynamic case with several context changes.],
      [Time advance. Event change. Weather change. Recommendation refresh. Stability when context does not change.],

      [Complementary scenarios],
      [Coverage of other risks.],
      [Hot lecture day. Busy agenda. Unavailable clothing. Weather unavailable.],
    ),
    caption: [Scenarios selected for evaluation],
  )<tab_eval_selected_scenarios>

  #pagebreak()
  #heading(depth: 3)[Evaluation Path]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (0.45fr, 1.6fr, 1.7fr, 1.7fr),
      table.header([Step], [Action], [Observation], [Evidence]),
      [1],
      [Load the selected scenario.],
      [Check that the situation and outfit are displayed.],
      [Screen state. API response.],

      [2],
      [Read the displayed context.],
      [Compare event and weather against the simulated data. Check the time. Check the missing fields.],
      [Recognition result.],

      [3],
      [Read the proposed outfit.],
      [Check the activity fit. Check the weather fit. Check the warning relevance.],
      [Adaptation result.],

      [4],
      [Trigger a user action.],
      [Replace an item. Request another option. Mark items as worn.],
      [UI update. API response.],

      [5],
      [Advance simulated time.],
      [Observe whether the recommendation changes only when context changes.],
      [Timeline states.],

      [6],
      [Inject an error or missing value.],
      [Observe the fallback. Observe the warning. Observe the rejection.],
      [Error-handling result.],

      [7],
      [Record correction.],
      [Link the observed problem to a fix or remaining limit.],
      [Validation table.],
    ),
    caption: [Evaluation path],
  )<tab_eval_path>
  #heading(depth: 2)[Measures]
  #lvl_4_ab_lvl_2_dwn
  #heading(depth: 3)[Quantitative Measures]
  #lvl_4_ab_lvl_2_dwn
  The quantitative measures are objective. They were collected from automated tests and scripted API requests.

  #figure(
    table(
      columns: (1.6fr, 2.8fr),
      table.header([Measure], [How it is measured]),
      [Test pass rate], [Passing tests in the Node.js suite.],

      [Scenario success],
      [Scenarios returning a valid HTTP 200 recommendation.],

      [Recognition accuracy],
      [States with a correct interpretation of the context.],

      [Adaptation relevance],
      [States where the outfit matches the recognized situation.],

      [API latency], [Median API response time for recommendation requests.],

      [Error handling],
      [Invalid cases producing the expected warning or HTTP error.],
    ),
    caption: [Quantitative measures],
  )<tab_eval_quantitative>

  #heading(depth: 3)[Qualitative Measures]
  #lvl_4_ab_lvl_2_dwn
  The qualitative measures are subjective. They were assessed through expert inspection and
  formulated as user questions for a later study.
  #pagebreak()
  #figure(
    table(
      columns: (1.6fr, 2.8fr),
      table.header([Measure], [How it is assessed]),
      [Understanding],
      [Can the user tell which situation was recognized and why the outfit was proposed?],

      [Trust],
      [Does the warning or explanation make the system decision credible?],

      [Control],
      [Can the user replace an item, ask for another option, or cancel an action?],

      [Usefulness],
      [Does the adaptation help the user prepare an outfit faster or with less effort?],

      [Timing],
      [Does the recommendation change at a useful moment, without unnecessary disruption?],

      [Accessibility and ergonomics],
      [Expert inspection using Nielsen heuristics, ISO 9241 principles, and WCAG 2.2 checks.],
    ),
    caption: [Qualitative measures],
  )<tab_eval_qualitative>

  #heading(depth: 2)[Results]
  #lvl_4_ab_lvl_2_dwn
  #heading(depth: 3)[Automated Results]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1.8fr, 1fr),
      table.header([Measure], [Value]),
      [Tests passed], [15 / 15],
      [Failures], [0],
      [Suite time], [1.3 s],
      [Scenarios with HTTP 200], [6 / 6],
      [Median latency], [4.8 ms],
      [Mean latency], [4.7 ms],
      [Latency range], [3.3--7.8 ms],
    ),
    caption: [Automated results],
  )<tab_eval_automated>
  #heading(depth: 3)[Detailed Scenario Results]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1fr, 1.2fr, 1.4fr, 1.2fr, 1.2fr),
      table.header(
        [Scenario],
        [Context produced],
        [Expected adaptation],
        [Observed result],
        [Decision],
      ),
      [S1 Rainy interview],
      [Cold rain. Formal interview. No clean waterproof coat.],
      [Formal outfit. Explicit compromise about missing waterproof protection.],
      [A formal outfit is proposed. The system warns that no clean waterproof coat is available.],
      [Relevant with warning],

      [S2 Changing activity and weather],
      [Lecture to interview to sport. Weather changes over time.],
      [Recommendation updates when the reference event or weather changes.],
      [The situation and outfit change across the timeline. The reset restores the initial state.],
      [Relevant],
    ),
    caption: [Detailed results],
  )<tab_eval_detailed>

  #heading(depth: 3)[Complementary Scenario Coverage]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1.05fr, 1.4fr, 0.55fr, 1.5fr, 0.85fr, 0.7fr),
      table.header(
        [*Scenario*],
        [*Status*],
        [*Score*],
        [*Observation*],
        [*Recognition*],
        [*Adaptation*],
      ),
      [Rainy interview],
      [acceptable with warning],
      [78],
      [No clean waterproof coat. A gray wool coat was chosen instead.],
      [Correct],
      [Relevant],

      [Hot lecture],
      [complete],
      [80],
      [Light outfit. No outer layer.],
      [Correct],
      [Relevant],

      [Busy agenda],
      [complete],
      [80],
      [Lecture interpreted as casual.],
      [Correct],
      [Relevant],

      [Unavailable clothing],
      [acceptable with warning],
      [74],
      [Waterproof warning and dirty-clothing substitution.],
      [Correct],
      [Partial],

      [Weather unavailable],
      [acceptable with warning],
      [74],
      [Weather missing. No temperature and no rain probability invented.],
      [Correct],
      [Relevant],

      [Changing activity],
      [complete],
      [80],
      [Initial state. The full timeline was also checked.],
      [Correct],
      [Partial],
    ),
    caption: [Complementary scripted scenario results],
  )<tab_eval_scenarios>

  The partial cases are useful. In the unavailable-clothing scenario, the initial state warns
  about the missing waterproof coat but does not also summarize the dirty-category substitution.
  In the changing-activity timeline, the 15:00 sport state is interpreted correctly but the
  outfit remains acceptable without a strong warning for the cold-and-rain sport conflict.

  #heading(depth: 2)[Recognition and Adaptation]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1.2fr, 1.5fr, 1.2fr, 1.9fr),
      table.header([*Dimension*], [*Question*], [*Result*], [*Interpretation*]),
      [Context recognition],
      [Did the system understand the situation?],
      [6/6 scenarios and 7/7 timeline states.],
      [The interpretation layer is reliable on the scripted inputs used by the prototype.],

      [Adaptation decision],
      [Did the system react appropriately?],
      [5/6 scenarios fully relevant; 6/7 timeline states relevant.],
      [The decision layer is good on nominal cases but needs stricter handling for some conflicts.],
    ),
    caption: [Recognition versus adaptation],
  )<tab_eval_recognition>

  This separation shows the main diagnosis. The project does not fail at reading the scripted
  context. It fails in a narrower set of adaptation decisions where the score is low or where
  several constraints conflict. A single success rate would hide this difference.

  #heading(depth: 2)[Context Errors and Corrections]
  #lvl_4_ab_lvl_2_dwn
  #heading(depth: 3)[Error Cases Tested]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1.4fr, 1.4fr, 1.8fr, 0.8fr),
      table.header(
        [*Error or limit*], [*Input case*], [*Expected reaction*], [*Result*]
      ),
      [Missing weather],
      [Weather unavailable scenario.],
      [Keep weather unknown, warn, do not invent values.],
      [Pass],

      [Missing clothing category],
      [No clean item in a category.],
      [Use fallback and warn the user.],
      [Pass],

      [Unknown scenario], [Invalid scenario ID.], [Return a 404 error.], [Pass],
      [Invalid replacement],
      [Wrong category or invalid item.],
      [Reject the request with a 400 error.],
      [Pass],

      [Invalid wardrobe status],
      [Unsupported status transition.],
      [Reject the request with a 400 error.],
      [Pass],

      [Conflicting constraints],
      [Cold, rain, and sport/activity constraints.],
      [Warn when the outfit is only a compromise.],
      [Partial],
    ),
    caption: [Context error and limit cases],
  )<tab_eval_errors>

  #heading(depth: 3)[Validation and Corrections]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    table(
      columns: (1fr, 1.3fr, 1.2fr, 1.1fr, 1.4fr),
      table.header(
        [*Scenario*],
        [*Expected adaptation*],
        [*Observed result*],
        [*Problem*],
        [*Correction*],
      ),
      [Rainy interview],
      [Warn about missing waterproof protection.],
      [The warning was mixed with weak-item messages.],
      [Warning noise.],
      [Exclude outerwear from the generic weak-item warning and emit one clear message.],

      [Unavailable clothing],
      [Show a clear wardrobe warning.],
      [The message said "top" and mixed causes.],
      [Unclear wording.],
      [Rename the category to "shirt" and use one generic wardrobe warning.],

      [Weather unavailable],
      [Do not invent weather.],
      [Missing values could be ambiguous.],
      [Silent assumptions risk.],
      [Report missing temperature and rain probability explicitly.],

      [Changing activity],
      [Keep the user's choice stable.],
      [A manual choice could be lost after refresh.],
      [Control loss.],
      [Keep the manual choice while the context key is unchanged.],

      [Changing activity],
      [Reset should restore the demo state.],
      [Clock and wardrobe state could remain changed.],
      [Demo inconsistency.],
      [Reset clock, wardrobe status, and wear dates.],

      [Any scenario],
      [Reject invalid preference input.],
      [Unsupported values needed stricter checks.],
      [Input validation gap.],
      [Validate colors and styles; accept an empty list.],
    ),
    caption: [Validation table with corrections],
  )<tab_eval_corrections>

  #heading(depth: 2)[User Questions]
  #lvl_4_ab_lvl_2_dwn
  The following questions were prepared for a user evaluation. They focus on adaptation, not only
  on visual preference.

  #figure(
    table(
      columns: (0.7fr, 2.1fr, 1.8fr),
      table.header([*Axis*], [*Question*], [*What it measures*]),
      [Utility],
      [Did the recommendation help you choose an outfit for this situation?],
      [Perceived usefulness.],

      [Timing],
      [Did the recommendation change at the right moment?],
      [Proactivity and disruption.],

      [Understanding],
      [Did you understand why this outfit was suggested?],
      [Explanation clarity.],

      [Trust],
      [Did you trust the recommendation when the weather or wardrobe was incomplete?],
      [Confidence under uncertainty.],

      [Control],
      [Did you feel able to keep, replace, or refuse the suggestion?],
      [User control.],

      [Adaptation],
      [When the context changed, was the new outfit better suited to the new situation?],
      [Perceived adaptation relevance.],
    ),
    caption: [Questions for a user study],
  )<tab_eval_questions>

  #heading(depth: 2)[Heuristic Inspection]
  #lvl_4_ab_lvl_2_dwn
  The expert inspection used Nielsen heuristics as the main grid, with WCAG 2.2 and ISO 9241 as
  complementary references.

  #figure(
    table(
      columns: (1.3fr, 0.7fr, 2.6fr),
      table.header([*Heuristic*], [*Verdict*], [*Evidence*]),
      [Visibility of system status],
      [Pass],
      [Date, time, event, weather, status badge, warnings, and refresh behaviour are visible.],

      [Match with the real world],
      [Partial],
      [Item names and weather labels are understandable, but "Needs attention" does not
        distinguish a blocked case from a compromise.],

      [User control and freedom],
      [Pass],
      [The user can replace an item, request another option, cancel, reset, change preferences, and manage laundry.],

      [Consistency and standards],
      [Partial],
      [The backend uses three statuses, while the interface exposes a simpler wording. Detailed
        scores are only visible in traces.],

      [Error prevention],
      [Partial],
      [Invalid actions are rejected, but marking clothes as worn has no confirmation and no undo.],

      [Recognition rather than recall],
      [Pass],
      [The situation, outfit, and actions are shown together on the same screen.],

      [Help and documentation],
      [Fail],
      [There is no onboarding or contextual help. The explanation remains generic.],

      [Accessibility],
      [Partial],
      [Labels, alt text, `aria-live`, and non-colour warnings are present, but no
        assistive-technology test was performed.],
    ),
    caption: [Expert heuristic appraisal],
  )<tab_eval_heuristics>

  #heading(depth: 2)[Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter evaluated SmartDress as a context-aware HMI prototype. The system recognizes the
  scripted context reliably and produces mostly relevant adaptations. The remaining issues lie in
  adaptation decisions under conflicting constraints and in the clarity of some interface messages.
  Overall, the evaluation confirms the feasibility of the approach and identifies the missing
  evidence.
]

#set document(title: chapter_title)

#chapter_page("4", chapter_title)[
  #chapter_body
]

