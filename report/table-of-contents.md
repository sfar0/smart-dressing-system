# Report Structure

The report is organized into four chapters:

1. **Project Overview and Requirements** — problem, scope, functional and non-functional
   requirements, assumptions, and success criteria.
2. **Context Modeling and Interpretation** — context dimensions, data sources, interpretation rules, and missing
   context behavior.
3. **User Tasks and Usage Scenarios** — user task decomposition, normal and degraded scenarios,
   accelerated time simulation, and user journey.
4. **System Design, Implementation, and Evaluation** — component responsibilities,
   request flow, scoring, API, wardrobe lifecycle, verification, limitations, and conclusion.

The front matter contains the abstract, table of contents, lists of figures and tables, and
abbreviations. A bibliography follows the chapters. Dedication and acknowledgment pages are
optional and are not included in the compiled report until personalized text is available.

## Figure placeholders to draw

The report contains labeled placeholders. Replace each placeholder with a diagram:

- **User journey:** open application → load data → view situation and outfit → replace an item
  or request an alternative; optional path to mark worn, send to laundry, and mark clean.
- **UML component diagram:** Interface, Express API (Routes and Controller), Recommendation
  Service, Context Interpreter, Scoring Engine, Simulation Clock, JSON Repository, and Logger.
  Show directed dependencies and label JSON scenario/profile/wardrobe data; do not show a
  database component.
