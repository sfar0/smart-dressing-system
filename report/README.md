# SmartDress Report

The report is written in Typst. Its source is organized into front matter and five chapters that
follow the course brief, plus an unnumbered bibliography at the end of Chapter 5.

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
- Chapter 1, problem setting: `chapters/project-overview-requirements.typ`
- Chapter 2, context model: `chapters/context-modeling-and-interpretation.typ`
- Chapter 3, HMI design: `chapters/hmi-design-and-adaptation.typ`
- Chapter 4, prototype: `chapters/prototype-and-simulator.typ`
- Chapter 5, evaluation: `chapters/evaluation-and-critical-review.typ`
- References: `references.bib`
- Chapter layout and page budget notes: `table-of-contents.md`

Personal cover-page and jury fields still need to be filled in before submission.

The chapter template uses the original full-page chapter divider: a title block, the chapter
outline with section page numbers, and 12 pt body text. The compiled report is 34 pages (A4) with
this style, which exceeds the 25-page limit; the original style was kept on purpose.

## Reference helpers

Available helpers from `_lib/utils.typ`:

- `#figureref(<label>)`: clickable figure reference
- `#tableref(<label>, "Table")`: clickable table reference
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
- Page count exceeded: reduce figure/table sizes or condense prose. The original full-page chapter
  dividers are kept intentionally, so the report currently exceeds the 25-page limit.
