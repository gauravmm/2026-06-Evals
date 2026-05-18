# How to build evals for AI agents

Slides for a 15-minute lecture on building eval suites for AI agents — covering what evals are, the dimensions of "correct" you need to measure, grader types (code / LLM judge / human / trajectory), three durable lessons, and a concrete homework checklist.

The plan and outline live in [`spec/STORY.md`](spec/STORY.md). The deck itself is `slides.typ`.

## Build

```sh
typst compile slides.typ slides.pdf --font-path .fonts
```

Compiled PDFs are also published as GitHub release artifacts on tag — see [Releases](https://github.com/gauravmm/2026-06-Evals/releases).
