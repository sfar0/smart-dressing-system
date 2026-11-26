# SmartDress Report

The report is written in Typst. Its source is organized into front matter and four
chapters, with figure placeholders for the user journey and component architecture.

## 1) Prerequisites

Choose one method:

- Docker (no local Typst install needed)
- Typst CLI installed locally

## 2) Run with Docker

Build once:

```bash
cd report
typst compile main.typ main.pdf
```

Live watch:

```bash
cd report
typst watch main.typ main.pdf
```

Or compile with Docker from the repository root:

```bash
docker run --rm -v "$(pwd):/work" ghcr.io/typst/typst:0.14.2 \
  compile /work/report/main.typ /work/report/main.pdf
```

## Source files

- Cover and institution details: `front/cover_page.typ`
- Abstract and front matter: `front/abstract.typ`, `front/navigation.typ`
- Project overview and requirements: `chapters/project-overview-requirements.typ`
- Context modeling and interpretation: `chapters/context-modeling-and-interpretation.typ`
- User tasks and usage scenarios: `chapters/user-tasks-and-scenarios.typ`
- System design, implementation, and evaluation: `chapters/system-design-implementation-evaluation.typ`
- References: `references.bib`
- Figure drawing instructions: `table-of-contents.md` and the placeholders in the chapters

Personal cover-page and jury fields still need to be filled in before submission.

## Reference helpers

Available helpers from `_lib/utils.typ`:

- `#figureref(<label>)`: clickable figure reference
- `#titleref(<label>)`: clickable section reference
- `#note[...]`: note callout
- `#definition[...]`: definition callout

Example:

```typst
#heading(depth: 2)[System Overview]<sec_overview>

#figure(
  image("../assets/example.png", width: 80%),
  caption: [Architecture],
)<fig_arch>

As shown in #figureref(<fig_arch>), the flow is introduced in #titleref(<sec_overview>).
```

## Troubleshooting

- `typst: command not found`: use Docker commands above.
- Broken image/logo: verify relative file paths.
- Chapter not shown: ensure it is included in `main.typ`.
