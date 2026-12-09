# SmartDress Report

The report is written in Typst.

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

