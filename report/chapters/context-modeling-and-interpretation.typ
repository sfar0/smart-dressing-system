#import "../_templates/chapter.typ": *
#import "../constant.typ": *
#import "../_lib/utils.typ": (
  definition, figureref, figurerefnocap, note, tableref, titleref,
)

#let chapter_title = [Context Model]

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

#show table: set list(
  tight: true,
  indent: 0pt,
)

#set table(
  align: (col, row) => if row == 0 { center } else { left },
)

#let chapter_body = [
  #text(size: 14pt, weight: "bold")[Introduction]
  #lvl_4_ab_lvl_2_dwn
  This chapter defines the context SmartDress must handle. It identifies the relevant variables. It
  then shows how raw values become a dressing situation. It also defines the main task. It defines
  the scenarios that drive the prototype and the evaluation.

  #heading(depth: 2)[Context Dimensions and Sources]
  #lvl_4_ab_lvl_2_dwn
  #definition()[
    Context is information describing the user, the computing platform, or the user's situation
    and environment.\
    Context-aware systems use such  information to adapt their behavior to the current situation @dey2001.
  ]

  #figure(
    image(
      "../assets/context_pic.drawio.png",
      width: 65%,
      fit: "contain",
    ),
    kind: image,
    caption: [Context dimensions applied to SmartDress],
  )<fig_context_wheel>
  #figure(
    table(
      columns: (1fr, 1fr, 1fr, 1fr),
      table.header(
        [*Environment Wardrobe*],
        [*Activity and social*],
        [*Temporal and weather*],
        [*User Preference*],
      ),
      [
        - Clothing metadata (eg colors , warmth)
        - Clothing status and last-worn date
      ],
      [
        - Agenda event type
        - Interview, lecture, sport, party
        - Event start and end time
      ],
      [
        - date and current time
        - Temperature
        - Rain probability
      ],
      [
        - preferred style and colors
      ],
    ),
    caption: [Context dimensions represented in the prototype],
  )<ctx_dimensions>

  #figure(
    table(
      columns: (1fr, 1fr),
      table.header([*Relatively stable data*], [*Changing data*]),
      [
        - Preferred colors, style
        - Wardrobe attributes (name, category, color, water resistance, warmth, formality)
      ],
      [
        - Current time and date
        - The current or next event
        - Weather conditions
        - Clothing status and last-worn date
      ],
    ),
    caption: [Context information by variability],
  )<ctx_time>

  In a deployed system, events are fetched from a calendar created and modified by the user. An
  external service that requires location is used to obtain the weather. Clothes are created either
  by the user or by sensors and devices that extract clothing metadata. As in our proof of concept,
  we have all of this context predefined.
  #pagebreak()
  #heading(depth: 2)[Context Interpretation]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    Analyzing the raw information coming directly from different sources is somewhat challenging due
    to the unpredictable format of the values. With this in mind, we opted to transform the context
    input into a situation. In the following section, we will examine this process in detail,
    starting with weather and concluding with the wardrobe.
  ]
  #heading(depth: 3)[Weather]
  #figure(
    table(
      columns: (1.3fr, 1fr, 1fr),
      inset: 8pt,
      table.header([*Input Name*], [*Raw Value*], [*Situation*]),

      table.cell(rowspan: 3)[Temperature], [< 10 °C], [cold],
      [10 to 24 °C], [mild],
      [≥ 25 °C], [hot],

      table.cell(rowspan: 2)[Rain probability], [< 50 %], [dry],
      [≥ 50 %], [rainy],
    ),
    caption: [Weather],
  )<interp_weather>

  #heading(depth: 3)[Agenda]
  The agenda contains zero or more events. The system uses the event in progress at the current
  time. If none is in progress, it selects the next upcoming event. If no event is found, it uses
  the everyday activity. #tableref(<interp_event>, "Table") shows how each event is mapped to its
  respective activity and formality

  #figure(
    table(
      columns: (1fr, 1fr),
      inset: 8pt,
      table.header([*Event*], [*Situation*]),
      [interview], [formal],
      [party], [social],
      [lecture], [casual],
      [sport], [sporty],
    ),
    caption: [Event interpretation],
  )<interp_event>

  #heading(depth: 3)[User]
  #figure(
    table(
      columns: (1.3fr, 1fr, 1fr),
      inset: 8pt,
      table.header([*Input Name*], [*Raw Value*], [*Situation*]),

      [Style], [casual, classic, sporty], [The same style label],
      [Preferred colors], [List of colors], [Liked colors],
    ),
    caption: [User Preferences],
  )<interp_user>

  // #pagebreak()
  #heading(depth: 3)[Wardrobe]
  #lvl_3_dwn_lvl_5_ab
  #figure(
    table(
      columns: (1fr, 1fr),
      inset: 8pt,
      table.header([*Last worn date*], [*Situation*]),
      [0 or 1 day], [recently worn],
      [2 days], [worn two days ago],
      [more than 2 days], [not recent],
    ),
    caption: [Clothing worn state],
  )<interp_wardrobe>
  #note()[
    The other attributes of the clothes, such as status and colors, are already in the right format,
    which implies there is no need to transform them. The role of these metadata is to help calculate
    the score of the outfit.
  ]


  #heading(depth: 2)[Main Task]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    The main task is to obtain an outfit adapted to the current situation. When the application
    opens, the system fetches and interprets the context. With the resulting interpretation, it
    calculates clothing scores /*(#titleref(<item_score>))*/ and produces an outfit. The user can then
    replace an item, request another outfit, or mark the displayed outfit as worn. Marking it as worn
    updates the selected items' status and last-worn date.
  ]
  #note[
    The user can update the clothing status as items move through the laundry cycle.
  ]
  #heading(depth: 3)[Task decomposition]
  #lvl_3_dwn_lvl_5_ab
  #[
    #set par(
      justify: false,
    )
    #figure(
      table(
        align: center,
        columns: (3.5em, 1.2fr, 6em, 1.4fr, 1.3fr),
        table.header(
          [Task ID], [Subtask], [Actor], [Useful context], [Expected result]
        ),

        [T0],
        [Obtain an outfit adapted to the current situation.],
        [User and system],
        [Current context, preferences, wardrobe],
        [A suitable outfit is presented.],

        [T1],
        [Request an outfit recommendation.],
        [User],
        [Current situation],
        [A recommendation is requested.],

        [T2],
        [Collect the information needed for the recommendation.],
        [System],
        [Weather, agenda, user preferences, wardrobe],
        [Relevant context data is available.],

        [T2.1],
        [Retrieve weather information or identify missing values.],
        [System],
        [Weather data],
        [Weather values are interpreted or reported as missing.],

        [T2.2],
        [Identify a relevant active or upcoming agenda event.],
        [System],
        [User agenda],
        [The relevant event is identified.],

        [T2.3],
        [Retrieve user preferences and available clothing.],
        [System],
        [Preferred style, colors, wardrobe status],
        [Preferences and available items are identified.],

        [T2.4],
        [Refresh context when new information becomes available.],
        [System],
        [Updated weather, agenda, or wardrobe information],
        [The recommendation uses the latest available context.],

        [T3],
        [Interpret the collected context.],
        [System],
        [Weather and relevant agenda event],
        [A situation and outfit requirements are determined.],

        [T4],
        [Match and score available clothing items.],
        [System],
        [Requirements, preferences, wardrobe attributes],
        [A suitable outfit is selected, with warnings if needed.],

        [T5],
        [Review the recommended outfit.],
        [User],
        [Situation, outfit items, warnings],
        [The user understands the recommendation.],

        [T6],
        [Adjust the outfit, if desired.],
        [User],
        [Current recommendation],
        [The user chooses whether an adjustment is needed.],

        [T6.1],
        [Choose an adjustment.],
        [User],
        [Available interface actions],
        [One adjustment is selected.],

        [T6.1.1],
        [Replace one clothing item.],
        [User and system],
        [Category, available items, current outfit],
        [The selected category is updated.],

        [T6.1.2],
        [Request another complete outfit.],
        [User and system],
        [Current outfit, available wardrobe],
        [A different complete outfit is presented.],

        [T6.2],
        [Review the updated outfit.],
        [User],
        [Updated recommendation],
        [The user can review the result.],

        [T7],
        [Decide whether to mark the outfit as worn.],
        [User],
        [Final recommendation],
        [The user either finishes or records wearing the outfit.],

        [T7.1],
        [Mark the outfit as worn.],
        [User and system],
        [Selected clothing items and wear history],
        [Selected items are marked dirty and their wear history is updated.],

        [T7.2],
        [Update clothing status after laundry.],
        [User and system],
        [Current clothing status],
        [Items move from dirty to in laundry and back to clean.],

        [T8],
        [Finish the task.],
        [User],
        [Final recommendation and wardrobe state],
        [The user has completed the outfit task.],
      ),
      caption: [Decomposition of the Main User Task],
    )
  ]
  #note[
    Our prototype simulates the passage of time, which allowed us to demonstrate the adaptability of
    our system more quickly.
  ]
  #heading(depth: 2)[Scenarios]
  We defined six scenarios. Four demonstrate recommendations with available weather context (normal
  scenarios), and two demonstrate how the system responds when clothing or weather information is
  unavailable (degraded scenarios).

  #note()[
    Each scenario has multiple events. They also include changing weather timelines.
  ]
  // #pagebreak()
  #heading(depth: 3)[Normal scenarios]
  #[
    #set par(
      justify: false,
    )
    #figure(
      table(
        columns: (1fr, 1.7fr, 1.8fr),
        table.header(
          [*Scenario*], [*Initial context and event*], [*Expected adaptation*]
        ),
        align: center,

        [Rainy interview],
        [At 11:00, an interview is scheduled for 12:00. Weather is 7 °C with 80% rain. A lecture and a party follow.],
        [The context is cold. It is rainy. It is formal. An outer layer is required. The system warns if no clean waterproof coat is available.],

        [Hot lecture],
        [At 08:00, a lecture is scheduled for 09:00. Weather is 30 °C with 0% rain. Sport and a party follow.],
        [The context is hot. It is dry. It is casual. Light clothing is favored.],

        [Changing activity and weather],
        [At 08:00, a lecture is scheduled for 09:00. An interview follows at 14:00 and sport at 18:00. Weather goes from 18 °C and 10% rain to 7 °C and 80% at 14:00. It reaches 30 °C and 0% at 18:00.],
        [The system updates the activity requirements as time advances. It also updates the weather-dependent clothing.],
      ),
      caption: [Normal Usage Scenarios],
    )
  ]

  #heading(depth: 3)[Degraded scenarios]
  #lvl_3_dwn_lvl_5_ab
  #[
    #set par(
      justify: false,
    )
    #figure(
      table(
        columns: (1fr, 1.7fr, 1.8fr),
        table.header(
          [*Scenario*], [*Initial context and event*], [*Expected adaptation*]
        ),
        align: center,

        [Weather unavailable],
        [At 18:00, a party is scheduled for 20:00. Weather data is unavailable. Earlier lecture and interview events are on the agenda.],
        [The system does not invent weather values. It returns a recommendation with a missing-weather warning.],

        [Unavailable clothing item],
        [At 07:30, a lecture is scheduled for 09:00. Weather is 9 °C with 90% rain. The waterproof coat is dirty.],
        [The system excludes the dirty coat. It picks the best available alternative. It warns that no clean waterproof coat is available. Weather and agenda change later.],
      ),
      caption: [Degraded Usage Scenarios],
    )
  ]
  #heading(depth: 2)[User Journey]
  #lvl_4_ab_lvl_2_dwn
  #figure(
    image(
      "../assets/main_taskactivity_activity.png",
      width: 60%,
      fit: "contain",
    ),
    kind: image,
    caption: [User Journey],
  )<fig_user_journey>
  #fakepar
  This activity flow can represent the user's main journey: select a situation, review the
  recommendation, decide whether it is satisfactory, optionally replace an item or request another
  outfit, review the updated result, and confirm. The backend's automatic time and context updates
  occur while this interaction is in progress and are described in the implementation chapter.
  Marking clothes as worn and updating laundry status are separate wardrobe actions described in
  that chapter.
  #heading(depth: 2)[Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter structured the SmartDress context. It identified the relevant PUE variables. It
  separated stable information from changing information. It defined how raw values become a
  dressing situation. The task model and scenarios make this concrete. They also provide the basis
  for the adaptation rules. They also provide the basis for the simulation in the next chapters.
]

#set document(title: chapter_title)

#chapter_page("2", chapter_title)[
  #chapter_body
]
