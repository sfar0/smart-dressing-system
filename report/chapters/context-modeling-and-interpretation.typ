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

#let chapter_title = [Context Modeling and Interpretation]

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
  In this chapter, we define the context of our application. We first identify the useful
  information in each context dimension (user, platform, and environment), then separate
  relatively static data from dynamic data. We finally show how raw context is interpreted
  and how the system reacts when some information is unavailable.

  #heading(depth: 2)[Context Dimensions and Sources]
  #lvl_4_ab_lvl_2_dwn
  Context is information describing the user, the computing platform, or the user's situation
  and environment. These are complementary classifications: a single item, such as simulated
  time, can be environmental context and also temporal context. Context-aware systems use such
  information to adapt their behavior to the current situation @dey2001.

  #figure(
  image(
    "../assets/context_pic.drawio.png",
    width: 65%,
    fit: "contain",
  ),
    kind: image,
    caption: [Context dimensions applied to SmartDress],
  )<fig_context_wheel>

  Use the following text in the corresponding sections of the wheel:

  #figure(
    table(
      columns: (1.1fr, 2.4fr),
      table.header([*Wheel section*], [*Text to place in the diagram*]),
      [Social], [Agenda: lecture, interview, sport, or party; event start and end time.],
      [Temporal], [Simulated date and time; current or next event. Day of week and season are not used by the prototype.],
      [Spatial], [City and physical location are not implemented.],
      [Computational], [Web interface, Express server, and predefined JSON data; no physical sensors are connected.],
      [Spatiotemporal], [Temperature, rain probability, and weather changes over simulated time.],
      [Center], [SmartDress context: information used to adapt an outfit recommendation.],
    ),
    caption: [Labels for the SmartDress context-dimensions diagram],
  )<tab_context_wheel_labels>

  User preferences and wardrobe data are also used by SmartDress. Since they do not appear as
  separate sections in the supplied wheel, show them as a small “User and wardrobe” box connected
  to the center: “Preferred colors and style; clothing category, warmth, water resistance,
  formality, status, and last-worn date.” Do not add age, height, gender, skin tone, city, or
  location as implemented inputs; they are outside the current prototype.

  #figure(
    table(
      columns: (1fr, 1fr, 1fr, 1fr),
      table.header([*Personal and wardrobe*], [*Activity and social*], [*Temporal and weather*], [*Platform and spatial*]),
      [
        - Preferred style and colors
        - Clothing attributes
        - Clothing status and last-worn date
      ],
      [
        - Agenda event type
        - Interview, lecture, sport, party
        - Event start and end time
      ],
      [
        - Simulated date and time
        - Temperature
        - Rain probability
        - Scenario weather timeline
      ],
      [
        - Browser interface and server
        - City/location are not implemented
        - Demographic/body measures are not used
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
        - Scenario event definitions
      ],
      [
        - Simulated time and date
        - Reference event as time advances
        - Weather selected from a timeline
        - Clothing status and last-worn date
      ],
    ),
    caption: [Context information by variability],
  )<ctx_time>

  In a deployed system, agenda, location, and weather could come from calendar, location, and
  weather providers. In this prototype, those values are predefined in JSON scenario data.
  Preferences and wardrobe are also read from JSON. The browser does not collect sensor data,
  location, age, height, gender, or skin tone.

  #heading(depth: 2)[Context Interpretation]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    The system transforms raw values into situation labels that can be used by the recommendation
    rules. The implemented transformations cover weather (@interp_weather), agenda
    (@interp_event), user preferences (@interp_user), and wardrobe availability and wear history
    (@interp_wardrobe).
  ]
  #heading(depth: 3)[Weather]
  #lvl_3_dwn_lvl_5_ab
  #figure(
    table(
      columns: (1.3fr, 1fr, 1fr),
      inset: 8pt,
      table.header([*Raw input*], [*Value*], [*Situation*]),

      table.cell(rowspan: 3)[Temperature], [< 10 °C], [cold],
      [10 to 24 °C], [mild],
      [≥ 25 °C], [hot],

      table.cell(rowspan: 2)[Rain probability], [< 50 %], [dry],
      [≥ 50 %], [rainy],
    ),
    caption: [Interpretation of the weather inputs],
  )<interp_weather>

  #heading(depth: 3)[Agenda]
  #lvl_3_dwn_lvl_5_ab
  The agenda contains zero or more events. The system uses the event in progress at the simulated
  current time. If none is in progress, it selects the next upcoming event. If no event is found,
  it uses the everyday activity. Event types map to activity and formality labels: interview to
  formal, lecture to casual, sport to sporty, and party to social activity.

  #figure(
    table(
      columns: (1.3fr, 1fr, 1fr),
      inset: 8pt,
      table.header([*Raw input (per event)*], [*Value*], [*Event situation*]),

      table.cell(rowspan: 4)[Event type], [interview], [formal],
      [party], [social],
      [lecture], [casual],
      [sport], [sporty],
    ),
    caption: [Interpretation of one event],
  )<interp_event>

  #heading(depth: 3)[User]
  #lvl_3_dwn_lvl_5_ab
  #figure(
    table(
      columns: (1.3fr, 1fr, 1fr),
      inset: 8pt,
      table.header([*Raw input*], [*Value*], [*Situation*]),

      [Style], [casual, classic, sporty], [The same style label],
      [Preferred colors], [List of colors], [Liked colors],
    ),
    caption: [Interpretation of the user inputs],
  )<interp_user>

  #heading(depth: 3)[Wardrobe]
  #lvl_3_dwn_lvl_5_ab

  #figure(
    table(
      columns: (1.3fr, 1fr, 1fr),
      inset: 8pt,
      table.header([*Raw input*], [*Value*], [*Situation*]),
      table.cell(rowspan: 3)[Last worn date], [0 or 1 day], [recently worn],
      [2 days], [worn two days ago],
      [more than 2 days], [not recent],
    ),
    caption: [Interpretation of the wardrobe inputs],
  )<interp_wardrobe>

  #heading(depth: 2)[Unavailable and Unknown Context]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    If all weather data is absent, temperature and precipitation are unknown. If only one value is
    absent, the other remains usable. The recommendation response lists the missing field or
    fields, and the interface displays a warning rather than suggesting that unknown weather is
    clear or mild. The system continues to use the available agenda, preferences, and wardrobe.

    Dirty and in-laundry items are excluded. If rainy context requires an outer layer but no clean
    waterproof coat is available, the system chooses the best available clean alternative and
    includes a warning that waterproof protection could not be provided.
  ]
  #heading(depth: 2)[Context Quality]
  #lvl_4_ab_lvl_2_dwn
  #text()[
    Scenario data is deterministic and predefined. The prototype does not measure source accuracy,
    freshness, confidence, or resolution. It does represent completeness for weather by
    identifying missing temperature and rain probability independently, then uses other available
    context without fabricating missing values.
  ]
  #heading(depth: 2)[Chapter Conclusion]
  #lvl_4_ab_lvl_2_dwn
  This chapter defined the context used by the prototype and how it is interpreted: events map to
  activities, weather maps to temperature and precipitation levels, and wardrobe status and wear
  history affect item availability and ranking. When weather is incomplete, the system preserves
  the known values and communicates what is missing. This model is the basis for the tasks,
  scenarios, and recommendation behavior described next.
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
#chapter_page("2", chapter_title)[
  #chapter_body
]
