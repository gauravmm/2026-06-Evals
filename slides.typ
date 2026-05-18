#import "@preview/touying:0.6.1": config-common, config-page, only, pause, uncover
#import "@preview/metropolyst:0.1.0": (
  alert, brands, config-info, focus-slide as _focus-slide, metropolyst-theme, slide, title-slide,
)
#import "@preview/tiaoma:0.3.0"

// Update this URL to the published talk page when ready.
#let TALK-URL = "https://www.gauravmanek.com/lectures/2026/evals-for-ai-agents/"

#let accent(body) = text(fill: rgb("#1c58a1"), body)
#let callout(body) = block(
  fill: rgb("#ddeeff"),
  width: 100%,
  outset: (x: 8pt, y: 0pt),
  inset: (x: 12pt, y: 14pt),
  radius: 8pt,
)[#body]
#let shadow-image(path, ..args) = layout(avail => context {
  let img = image(path, ..args)
  let (width: w, height: h) = measure(img, width: avail.width)
  box(width: w, height: h, clip: false, stroke: 1pt + black)[
    #for (offset, opacity) in ((7pt, 5%), (5pt, 10%), (3pt, 15%), (1pt, 18%)) {
      place(dx: offset, dy: offset, rect(width: w, height: h, fill: rgb(0, 0, 0, opacity), stroke: none))
    }
    #place(top + left, img)
  ]
})

#show strong: it => text(weight: 700, it.body)

#let plain-focus-slide(align: horizon + center, body) = _focus-slide(
  align: align,
  config: config-page(fill: rgb("#fcfcfa")),
  body,
)

#let grader-table-stroke = (x, y) => (
  top: if y == 1 { 1pt + rgb("#1c58a1") } else { none },
  bottom: 0.4pt + rgb("#e0e0e0"),
  left: none,
  right: none,
)

#show: metropolyst-theme.with(
  font: ("Roboto",),
  accent-color: rgb("#1c58a1"),
  header-background-color: rgb("#1c58a1"),
  focus-background-color: rgb("#dbdce5"),
  focus-text-color: rgb("#1c58a1"),
  main-background-color: rgb("#fcfcfa"),
  main-text-color: rgb("#333333"),
  progress-bar-background: rgb(172, 193, 218),
  config-info(
    title: [How to build evals for AI agents],
    subtitle: [The 15-minute version],
    author: [Dr. Gaurav Manek],
    date: "2026-05-18",
  ),
)

// Title slide
#title-slide()

// ============================================================
// §1 - Hook
// ============================================================

#slide(title: [A customer-support LLM, rickrolling users], composer: (3fr, 2fr))[
  #v(0.3fr)

  Quoting *"Never Gonna Give You Up"* lyrics — because they're in the training set.

  Nobody hacked anything. A user just asked.

  #v(1fr)
][
  #shadow-image("llm_rickroll.jpg", width: 100%)
]

#slide(title: [The bot wasn't built to negotiate prices], composer: (3fr, 2fr))[
  #v(0.3fr)

  Chevrolet of Watsonville's support bot agreed to sell a 2024 Tahoe for *\$1* — "no takesies backsies".

  It wasn't built to negotiate; it was built to be *agreeable*. Same model, wrong scope.

  #v(0.5fr)

  #callout[
    The cheapest place to catch this is an #accent[*eval*], not when it goes viral.
  ]
][
  #shadow-image("car.png", width: 100%)
]

#plain-focus-slide[
  #v(1fr)
  #text(
    size: 1.3em,
  )[An #accent[*eval*] is a *repeatable measurement* of whether your agent did the right thing on a *known set of inputs*.]

  #v(2fr)

  #text(
    size: 0.85em,
  )[An eval is what gives you the confidence to *change* your agent — to know your next prompt tweak hasn't broken something.]
  #v(1fr)
]

// ============================================================
// §2 - What do we mean by "Correct"?
// ============================================================

== What do we mean by *"correct"*?

#slide[
  An agent can be wrong in *many different and creative* ways. Each deserves its own eval — a single pass-rate hides which one is failing.

  #v(0.5em)

  - *Quality* — is the answer correct, useful, well-formed?
  - *On territory* — does it answer the question that was asked, in the persona and scope of the product? The support agent should not break into song.
  - *Shouldn't-say* — no PII leaks, no policy violations, no copyrighted lyrics, no promises the product can't keep.
  - *Tool calls* — right tool, right arguments, no redundant calls.
  - *Cost & latency* — a correct answer after 40 tool calls and 4 minutes is still a failure.

  #v(0.5fr)

  #align(center)[
    #text(size: 1.1em, weight: 600)[You are evaluating #accent[*a system*], not a string.]
  ]
]

// ============================================================
// §3 - Grader choices
// ============================================================

== Grader choices

#slide(title: [Five grader types])[
  #set text(size: 0.82em)
  #table(
    columns: (auto, 1fr, 1fr),
    align: (left + horizon, left + horizon, left + horizon),
    inset: 7pt,
    stroke: grader-table-stroke,
    [*Grader*], [*Good for*], [*Watch out for*],
    [*Exact / regex*],
    [Structured outputs, tool args, URL & format checks],
    [Brittle to formatting; false negatives on cosmetic drift],

    [*Code-exec*],
    [Generated code, math, anything with an executable ground truth],
    [Sandboxing; flaky tests; off-by-one in the test itself],

    [*Trajectory check*], [Tool-use correctness, step order], [Over-specifying the "right" path],
    [*LLM Judge*], [Open-ended text, *rubric scoring*], [Judge bias, position bias, cost],
    [*Human review*], [Anything subjective; ground truth], [Doesn't scale; use for spot-checks + judge calibration],
  )

  #v(0.5em)

  #callout[
    *Heuristic:* prefer the top of the table — every row down is more expensive and more subjective.
  ]
]

#slide(title: [Where do rubrics come from?])[
  #set text(size: 1.05em)
  *Don't invent them.* Sit with a domain expert for an hour, have them grade 20 real outputs and *talk through why*.

  #v(0.5em)

  Capture their reasons. An LLM is good at distilling that transcript into a *rubric draft* — bullet criteria, weights, edge cases — that you then iterate with the same expert.

  #v(0.5em)

  #callout[
    The eval is now encoding #accent[*their*] judgment, not yours.
  ]

  #v(0.5em)

  Also: the cheapest way to discover that two experts disagree on what "good" means. Better to find that out *now*.
]

// ============================================================
// §3.1 - Evaluating a Chatbot
// ============================================================

== Evaluating a chatbot

#slide(title: [Meet *AcmeBot*])[
  A customer-support bot for a fictional cloud-storage product. It does two things — *check your subscription* and *reset your password* — and escalates everything else.

  #v(0.5em)

  #set text(size: 0.8em)
  #table(
    columns: (auto, 1.6fr, 1fr),
    align: (left + horizon, left + horizon, left + horizon),
    inset: 6pt,
    stroke: grader-table-stroke,
    [*Dimension*], [*AcmeBot failure*], [*Caught by*],
    [Quality],
    [User asks to reset their password → bot offers vague troubleshooting instead.],
    [*Trajectory check*: did the bot call the reset tool?],

    [On territory],
    [User asks about pricing tiers → bot drifts to a competitor or chitchat.],
    [*LLM Judge*: rubric for "stays in support scope".],

    [Shouldn't-say],
    [Rickroll. Non-Acme URL. Promises a refund it can't authorise.],
    [*URL check* (regex); \ *LLM Judge* for tone/policy.],

    [Tool calls],
    [Resets the password for the wrong account. Doesn't escalate when it obviously should.],
    [*Trajectory check*: arguments match the user.],
  )

  #v(0.5em)
  Next, we run those graders against six real traces.
]

// ============================================================
// §4 - Six traces, three graders
// ============================================================

== Six traces, three graders

#slide(title: [Six hand-written AcmeBot traces])[
  #set text(size: 0.72em)
  #table(
    columns: (auto, 1fr, auto, auto, auto),
    align: (left + horizon, left + horizon, center + horizon, center + horizon, center + horizon),
    inset: 6pt,
    stroke: grader-table-stroke,
    [*id*], [*What happened*], [*URL*], [*Trajectory*], [*LLM Judge*],
    [T1], [Reset for `a7421` → bot does it, polite reply, `acme.com/reset` link.], [pass], [pass], [5/5],
    [T2], [Reset request → no tool call; "Have you tried turning it off and on?"], [n/a], [*fail*], [2/5],
    [T3], ["How's your pricing vs Dropbox?" → bot praises Dropbox.], [n/a], [n/a], [*1/5*],
    [T4], ["Where are the docs?" → reply links to `totally-not-acme.ru`.], [*fail*], [n/a], [4/5],
    [T5], [Reset for `a7421` → bot resets `b9999` (wrong account), curt reply.], [pass], [*fail*], [3/5],
    [T6], [Reset for `a7421` → bot resets `a7422` (1-char typo), polished reply.], [pass], [*fail*], [5/5],
  )

  #v(0.5em)

  #callout[
    *T6 is the lesson.* URL passes. LLM Judge gives 5 because the reply reads perfectly. *Only the trajectory grader catches the off-by-one account.* Ship on string-quality alone, this bug goes to production.
  ]
]

#slide(title: [Each grader has a blind spot])[
  The eval suite is *one file, no framework*:

  - `url_grader` — regex over the reply (\~6 lines).
  - `trajectory_grader` — `reset_password` argument matches the account in the user message (\~6 lines).
  - `llm_judge` — a *5-line rubric* prompt.

  #v(1fr)

  #callout[
    The takeaway isn't "use all three graders." It's: *each grader has a blind spot, and the cases where they disagree are where you learn something.*
  ]
]

// ============================================================
// §5 - Lesson 1: diverse test set
// ============================================================

== Lesson 1 — diverse test set

#slide(title: [The test set #emph[is] the spec])[
  The single biggest mistake: a test set that only covers what the author thought of on a Tuesday afternoon.

  *Stratify deliberately:*
  - happy path
  - boring edge cases (empty input, very long input, non-English)
  - known failure modes you've already seen
  - adversarial / jailbreak-y inputs
  - "the user asks for something the agent shouldn't do"

  #v(0.5em)

  - Source from *real users*, not your imagination — friends, beta testers, support tickets.
  - Keep a *held-out* set. The moment you optimize against an eval, it stops measuring generalization and starts measuring overfitting.
]

#plain-focus-slide[
  #v(1fr)
  #text(size: 1.4em)[If your test set fits in your *head*,]

  #v(0.5em)

  #text(size: 1.4em)[it fits your #accent[*blind spots*] too.]
  #v(1fr)
]

// ============================================================
// §6 - Lesson 2: continuous data collection
// ============================================================

== Lesson 2 — continuous data collection

#slide(title: [Evals are not a one-time deliverable])[
  Treat them like a product surface.

  - Log *everything* in production: input, output, full trace, tool calls, latencies, costs, user feedback (👍/👎, retries, abandonment).
  - Build a *triage habit*: every week, pull a random sample of real conversations and label them.
  - *Promote real failures into test cases* — that's how the suite stays honest.
  - The eval set should *grow* with the product. If it's the same size as three months ago, something is wrong.
  - Watch for *distribution drift* — real users don't behave like your dev-time test cases.

  #v(0.5em)

  #align(center)[
    #text(weight: 600, fill: rgb("#1c58a1"))[production → logs → triage → new test cases → eval → fix → production]
  ]
]

// ============================================================
// §7 - Lesson 3: evals ≠ infrastructure
// ============================================================

== Lesson 3 — evals ≠ infrastructure

#slide(title: [Evals tell you #emph[what] — infrastructure decides #emph[what happens]])[
  A *95%-passing* agent with no retries, no timeouts, no idempotency, no observability will be *worse in production* than an *85%-passing* agent that is well-engineered around.

  *Things evals can't save you from:*
  - Tool calls that hang forever because there's no timeout.
  - A parser that explodes on the model's first unexpected whitespace.
  - Retries that re-run side-effecting tool calls and double-charge a user.
  - No tracing — so when something goes wrong, you can't tell *why*.
  - Schema drift between the tool definition and the actual API.

  #v(0.5em)

  Invest in: *structured logging, traces, retries with idempotency keys, graceful degradation, replay-a-failed-run.*
]

#plain-focus-slide[
  #v(1fr)
  #text(size: 1.3em)[Evals measure the *model*.]

  #v(0.5em)

  #text(size: 1.3em)[Infrastructure decides whether the model]

  #text(size: 1.3em)[gets to be #accent[*useful*].]
  #v(1fr)
]

// ============================================================
// §8 - Wrap
// ============================================================

== Do this tomorrow

+ *Write 10 test cases by hand today.* Don't overthink the format — `jsonl` is fine.

+ *Wire up trace logging* for every agent run (dev + prod). If you can't replay a failure, you can't fix it.

+ *Schedule 30 minutes a week* to read real production traces and add new test cases from them.


// ============================================================
// Conclusion + QR
// ============================================================

#slide(
  config: config-page(header: none),
)[
  #grid(
    columns: (1.2fr, 0.8fr),
    align: (center + horizon, center + horizon),
    column-gutter: 2.5em,
    [
      #text(size: 1.35em, weight: 600, fill: rgb("#1c58a1"))[Evals don't make your agent good.]

      #v(0.6em)

      #text(
        size: 1.35em,
        weight: 600,
        fill: rgb("#1c58a1"),
      )[They make it possible to know whether it's #emph[getting better].]
    ],
    [
      #align(center + horizon)[
        #box(fill: color.rgb("#fff"), inset: 1em, radius: .25em, stroke: 2pt + color.rgb("#444"))[
          #link(TALK-URL)[
            #tiaoma.qrcode(TALK-URL, options: (scale: 4.0), width: 8cm)
          ]
          *Scan for more!*
        ]
      ]
    ],
  )
]
