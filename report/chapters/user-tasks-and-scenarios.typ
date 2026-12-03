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



// #let lvl_2_ab = v(1.5em)
// #let lvl_4_ab_lvl_2_dwn = v(0.8em)
// #let lvl_3_ab = v(1em)
// #let lvl_3_dwn_lvl_5_ab = v(0.6em)
// #let lvl_4_dwn = v(0.4em)
// #let lvl_5_dwn = v(0.3em)



// ======================================================
// CUSTOMIZATION VARIABLES
// ======================================================

#let chapter_title = [User Tasks and Usage Scenarios]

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

#show table: set text(style: "normal")
// Chapter content
// Write your chapter sections here
#let chapter_body = [
  #text(size: 14pt, weight: "bold")[Introduction]
  #lvl_4_ab_lvl_2_dwn
  #fakepar
  This chapter describes the main user task, its decomposition, and the scenarios used to
  demonstrate the system. The scenarios show how the recommendation responds to normal and
  degraded context, including changes in simulated time. The chapter also presents the user
  journey and interface requirements.
  #heading(depth: 2)[Main Task]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    The main task is to obtain and review an outfit adapted to the current situation. When the
    application opens, the system loads the scenario, wardrobe, and profile, then interprets the
    current time, agenda, and weather before scoring available clothing. The user can replace an
    item, request another outfit, or mark the displayed outfit as worn. Marking it as worn updates
    the selected items' status and last-worn date. The user can later update clothing status as
    items move through laundry.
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
        [Current
          context, preferences, wardrobe],
        [A suitable outfit is presented.],

        [T1],
        [Request an outfit recommendation.],
        [User],
        [Current situation],
        [A recommendation is
          requested.],

        [T2],
        [Collect the information needed for the recommendation.],
        [System],
        [Weather, agenda,
          user preferences, wardrobe],
        [Relevant context data is available.],

        [T2.1],
        [Load scenario weather values or identify missing values.],
        [System],
        [Scenario weather data],
        [Weather values are interpreted or reported as missing.],

        [T2.2],
        [Identify the current or next event using simulated time.],
        [System],
        [Agenda and simulated current time],
        [The current or next event is identified.],

        [T2.3],
        [Retrieve user preferences and available clothing.],
        [System],
        [Preferred style,
          colors, wardrobe status],
        [Preferences and available items are identified.],

        [T2.4],
        [Advance the scenario clock and refresh context.],
        [System],
        [Scenario start time, elapsed real time, simulation speed],
        [Updated simulated time is used for event and weather selection.],

        [T3],
        [Interpret the collected context.],
        [System],
        [Weather and reference event],
        [A
          situation and outfit requirements are determined.],

        [T4],
        [Match and score available clothing
          items.],
        [System],
        [Requirements, preferences, wardrobe attributes],
        [A complete outfit is
          selected, with warnings if needed.],

        [T5],
        [Review the recommended outfit.],
        [User],
        [Situation, outfit items, warnings],
        [The
          user understands the recommendation.],

        [T6],
        [Adjust the outfit, if desired.],
        [User],
        [Current recommendation],
        [The user chooses
          whether an adjustment is needed.],

        [T6.1],
        [Choose an adjustment.],
        [User],
        [Available
          interface actions],
        [One adjustment is selected.],

        [T6.1.1],
        [Replace one clothing item.],
        [User and system],
        [Category, available items, current outfit],
        [The selected category is
          updated.],

        [T6.1.2],
        [Request another complete outfit.],
        [User and system],
        [Current outfit,
          available wardrobe],
        [A different complete outfit is presented.],

        [T6.2],
        [Review the updated
          outfit.],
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
        [Selected clothing items and simulated date],
        [Selected items become dirty and their last-worn dates are updated.],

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
  #heading(depth: 2)[Scenarios]
  #lvl_4_ab_lvl_2_dwn
  The prototype defines seven scenarios. Five demonstrate recommendations with available weather
  context (normal scenarios); two demonstrate how the system responds when clothing or weather
  information is unavailable (degraded scenarios). Each scenario has multiple agenda events;
  scenarios with available weather also include changing weather timelines.

  #heading(depth: 3)[Normal scenarios]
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

        [Rainy interview],
        [At 11:00, an interview is scheduled for 12:00. Initial weather is 7 °C and 80 % rain probability; later readings change at 14:00 and 20:00. The agenda also includes a lecture and party.],
        [The system interprets the initial context as cold, rainy, and formal, requires an outer layer, and warns if no clean waterproof coat is available. It updates as simulated time advances.],

        [Hot lecture],
        [At 08:00, a lecture is scheduled for 09:00. Initial weather is 30 °C and 0 % rain probability; later readings are provided at 13:00 and 18:00. Sport and party follow the lecture.],
        [The system interprets the initial context as hot, dry, and casual and favors light clothing without an outer layer. Context updates with the timeline.],

        [Busy agenda],
        [At 10:00, a lecture is in progress. An interview follows at 14:00 and sport at 18:00. Weather changes from 18 °C and 10 % rain at 10:00, to 7 °C and 80 % at 14:00, then 30 °C and 0 % at 18:00.],
        [The system selects the current or next agenda event and recalculates the outfit using the weather reading for the simulated time.],

        [Changing weather],
        [At 08:00, a lecture is scheduled for 09:00. Weather changes from 7 °C and 10 % rain at 08:00, to 18 °C and 35 % at 11:00, 7 °C and 80 % at 14:00, then 30 °C and 0 % at 18:00.],
        [The system adapts the recommendation to each weather change while following the lecture, interview, and sport agenda.],

        [Changing activity and weather],
        [At 08:00, a lecture is scheduled for 09:00, followed by an interview at 14:00 and sport at 18:00. Weather changes from 18 °C and 10 % rain at 08:00 to 7 °C and 80 % at 14:00, then 30 °C and 0 % at 18:00.],
        [The system updates both the activity requirements and weather-dependent clothing as simulated time advances.],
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
        [At 18:00, a party is scheduled for 20:00, but weather data is unavailable.],
        [The system identifies temperature and rain probability as missing, does not invent weather values, and returns a recommendation with a warning.],

        [Weather unavailable],
        [At 18:00, a party is scheduled for 20:00. Weather data is unavailable; the agenda also includes earlier lecture and interview events.],
        [The system does not invent temperature or precipitation values and returns a recommendation with a missing-weather warning.],

        [Unavailable clothing item],
        [At 07:30, a lecture is scheduled for 09:00. The temperature is 9 °C and rain probability is 90 %. The waterproof coat is dirty.],
        [The system excludes the unavailable waterproof coat, selects the best available alternative, and warns that no clean waterproof coat is available. Weather and agenda values change later in the day.],
      ),
      caption: [Degraded Usage Scenarios],
    )
  ]
  #heading(depth: 3)[Continuous time simulation]
  #lvl_3_dwn_lvl_5_ab
  The simulation clock is maintained by the backend, not by the browser. When a scenario receives
  its first recommendation request, the clock stores the real start time and the scenario's
  configured simulated start time. On later requests, elapsed real time is converted to simulated
  minutes:

  #align(center)[
    Simulated elapsed minutes = elapsed real seconds × 10 simulated minutes per second
  ]

  By default, one real second advances ten simulated minutes. The browser requests an updated
  recommendation every three seconds, so the displayed time typically advances by about thirty
  simulated minutes per update. For example, a scenario starting at 11:00 reaches 14:00 after
  approximately eighteen real seconds.

  Each scenario has an independent clock. For every request, the backend uses its current
  simulated time to identify the event in progress or the next event, selects the latest weather
  entry reached in that scenario's weather timeline, and recalculates the recommendation. The
  clock can be adjusted with `SIM_MINUTES_PER_SECOND`; it advances without a separate timer and
  resets when the server restarts.

  The user may also mark the recommended outfit as worn. The selected clothing items then become
  dirty and their last-worn date is updated to the simulated date. The user can subsequently move
  dirty items to laundry and mark them clean when available again.

]

#heading(depth: 2)[User Journey]
#lvl_4_ab_lvl_2_dwn
#figure(
  image(
    "../assets/main_taskactivity_activity.png",
    width: 65%,
    fit: "contain",
  ),
  kind: image,
  caption: [User activity flow representing the main user journey],
)<fig_user_journey>
This activity flow can represent the user's main journey: select a situation, review the
recommendation, decide whether it is satisfactory, optionally replace an item or request another
outfit, review the updated result, and confirm. The backend's automatic time and context updates
occur while this interaction is in progress and are described in the implementation chapter.
Marking clothes as worn and updating laundry status are separate wardrobe actions described in
that chapter.

#heading(depth: 2)[Chapter Conclusion]
#lvl_4_ab_lvl_2_dwn
This chapter described the user's goal, the steps for reviewing and adjusting an outfit, and the
normal and degraded scenarios used to demonstrate adaptation. The accelerated clock allows the
scenario's event and weather context to evolve during the demonstration, while the activity flow
shows the user's decisions separately from backend processing. The next chapter explains how
these behaviors are implemented and verified.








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
#chapter_page("3", chapter_title)[
  #chapter_body
]
