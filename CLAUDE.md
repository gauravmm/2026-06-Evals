# Repo notes

Typst slide deck for a 15-minute lecture, "How to build evals for AI agents."

## Layout

- `spec/STORY.md` — the lecture plan: time budget, section-by-section talking points, lessons. Treat it as the source of truth for content decisions; keep it aligned with `slides.typ`.
- `slides.typ` — the deck. Uses the metropolyst theme on top of touying, adapted from the sibling repo `../rmts`.
- `.fonts/` — bundled Roboto, Lobster, and Noto Color Emoji. CI compiles with `--ignore-system-fonts`, so any new typeface must live here.
- `.github/workflows/release.yml` — builds `slides.pdf` and attaches it to a GitHub release on tags matching `v*` or `N.N.N`.
- `slides.pdf`, `slides-*.png` — build/preview artifacts; gitignored.

## Build

```sh
typst compile slides.typ slides.pdf --font-path .fonts
```

For a single page preview while iterating: `typst compile slides.typ "slides-{p}.png" --font-path .fonts --pages N --ppi 110`.

## Typst conventions

- Theme constants: accent `#1c58a1`, off-white background `#fcfcfa`, callout fill `#ddeeff`. Helpers defined inline near the top: `accent`, `callout`, `shadow-image`, `plain-focus-slide`.
- Progressive reveals on table rows use the `pause-rows(start: 2, ..rows)` helper — wraps each cell in `only("N-", cell)`. Tables get `align: (... + top, ...)` and the slide body ends with `#v(1fr)` so revealed rows don't shift.
- Speaker notes use `pdfpc.speaker-note(...)`. It only accepts strings or raw blocks — not content `[...]` blocks. Strip markup when moving callouts into notes.
- The conclusion slide's QR URL is centralised in `#let TALK-URL = ...` near the top of `slides.typ`.

## When the user asks for changes

Edits usually arrive in small, fast iterations. Common patterns:

- "Change X to Y in section §N" — find the section, make the edit, recompile, render the affected page to PNG to verify, clean up `slides-*.png`.
- Style tweaks should preserve the metropolyst look-and-feel; don't introduce new colours or font sizes unless asked.
- Tables can overflow easily when text grows; the user prefers to cut text rather than shrink table fonts.
