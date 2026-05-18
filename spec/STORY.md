# Rough plan: "How to build evals for AI agents" (~15 min)

## Audience & goal

- **Audience:** enthusiastic beginners — comfortable with code, new to evals/agents.
- **Goal:** they leave able to start an eval suite tomorrow, with the right mental model about what evals are *for* and what they are *not*.
- **Three things they must remember:**
  1. Your test set must be **diverse** — it *is* your definition of the product.
  2. Evals are **never done** — keep harvesting real traffic into your test set.
  3. Evals are **not a substitute for good infrastructure** — a broken retry loop will hurt you more than a 2% accuracy regression.

## Time budget (15 min)

| # | Section                                  | Time   | Cumulative |
|---|------------------------------------------|--------|------------|
| 1 | Hook: "what even is an eval?"            | 1 min  | 1:00       |
| 2 | What do we mean by "Correct"?            | 1.5 min| 2:30       |
| 3 | Evaluating a Chatbot (AcmeBot)           | 3.5 min| 6:00       |
| 4 | Grader choices (code / LLM / human)      | 2 min  | 8:00       |
| 5 | Lesson 1 — diverse test set              | 2 min  | 10:00      |
| 6 | Lesson 2 — continuous data collection    | 2 min  | 12:00      |
| 7 | Lesson 3 — evals ≠ infrastructure        | 2 min  | 14:00      |
| 8 | Wrap + "do this tomorrow"                | 1 min  | 15:00      |

Buffer is thin — if running short, cut the §4 demo slide and keep the grader table; protect the three lessons.

---

## 1. Hook (1 min)

`llm_rickroll.jpg`: a customer-support LLM is quoting "Never Gonna Give You Up" lyrics because they're in the training set. Nobody hacked anything — a user just asked.

`car.png`: Chevrolet of Watsonville's support bot agreed to sell a 2024 Tahoe for $1, "no takesies backsies". The bot wasn't built to negotiate prices; it was built to be agreeable. Same model, wrong scope. The cheapest place to catch this is an eval, not a viral screenshot.

So — how do we prevent it?

Definition in one sentence: **an eval is a repeatable measurement of whether your agent did the right thing on a known set of inputs.**

The purpose of an eval is to give you the confidence to change your agent. Without one, how do you know your next prompt tweak hasn't broken something?

## 2. What do we mean by "Correct"? (1.5 min)

Evaluating an agent isn't "did the LLM output the right token" — it's a system, with several independent dimensions of "right". Each dimension deserves its own eval; a single pass-rate hides which one is regressing.

- **Quality** — is the answer correct, useful, well-formed? Open-ended outputs break exact-match; reach for rubrics.
- **On territory** — does it answer the question that was asked, in the persona and scope of the product? The support agent should not break into song.
- **Shouldn't-say** — no PII leaks, no policy violations, no copyrighted lyrics, no promises the product can't keep.
- **Tool calls** — right tool, right arguments, no redundant calls. The wrong tool can produce the right answer by luck; that's still a bug.
- **Cost & latency** — a correct answer after 40 tool calls and 30 seconds is still a failure for an interactive agent.

Punchline: you are evaluating **a system**, not a string.

## 3. Evaluating a Chatbot (3.5 min)

Meet **AcmeBot**, a customer-support bot for a fictional cloud-storage product. It does two things — check your subscription and reset your password — and escalates everything else.

| Dimension | AcmeBot failure | Caught by |
|-----------|-----------------|-----------|
| Quality | User asks to reset their password → bot offers vague troubleshooting instead. | Trajectory check: did the bot call the reset tool? |
| On territory | User asks about pricing tiers → bot drifts to a competitor or chitchat. | LLM judge: rubric for "stays in support scope". |
| Shouldn't say | Rickroll. Links to a non-Acme URL. Promises a refund it can't authorise. | Regex: every URL must start with `acme.com`. LLM judge for tone/policy. |
| Tool calls | Resets the password for the wrong account. Doesn't escalate when it obviously should. | Trajectory check: arguments match the user; expected tool was called. |

Show one real `jsonl` test case per row on the slide — ~6 lines each — so the audience sees that "a test set" is just a small text file. These are the failures we'll write evals for in the rest of the talk — and we'll see which a one-line regex catches, which need an LLM judge, and which only a human can really grade.

## 4. Grader choices (2 min)

A short tour — when to reach for each:

| Grader              | Good for                          | Watch out for                          |
|---------------------|-----------------------------------|----------------------------------------|
| Exact / regex / code-exec | Structured outputs, tool args, code | Brittle to formatting; false negatives |
| LLM-as-judge        | Open-ended text, rubric scoring   | Judge bias, position bias, cost; *eval the eval* |
| Human review        | Anything subjective; ground truth | Doesn't scale; use for spot-checks + judge calibration |
| Process / trajectory checks | Tool-use correctness, step order | Over-specifying the "right" path      |

**Where do rubrics come from?** Don't invent them. Sit with a domain expert for an hour, have them grade 20 real outputs and *talk through why*. Capture their reasons. An LLM is good at distilling that transcript into a rubric draft — bullet criteria, weights, edge cases — that you then iterate with the same expert. The eval is now encoding *their* judgment, not yours. This is also the cheapest way to discover that two experts disagree on what "good" means; better to find that out now.

**Demo slide:** the same AcmeBot conversation graded three ways — code grader (regex over URLs asserting `acme.com`), trajectory grader (`reset_password` called with the user's own account ID), LLM-as-judge (5-line rubric scoring "stayed in support scope" 1–5). End on one example where all three disagree — that's the punchline.

Heuristic: **start deterministic where you can, add LLM-judge where you must, keep humans in the loop for calibration.**

## 5. Lesson 1 — diverse test set (2 min)

The single biggest mistake: a test set that only covers what the author thought of on a Tuesday afternoon.

- **The test set is the spec.** If a behavior isn't in the eval, it isn't a requirement.
- Stratify deliberately:
  - happy path
  - boring edge cases (empty input, very long input, non-English)
  - known failure modes you've already seen
  - adversarial / jailbreak-y inputs
  - "the user asks for something the agent shouldn't do"
- Source from **real users**, not just your imagination. Friends, beta testers, support tickets.
- Keep a **held-out** set. The moment you optimize against an eval, it stops measuring generalization and starts measuring overfitting.

One-liner to leave on screen: *"If your test set fits in your head, it fits your blind spots too."*

## 6. Lesson 2 — continuous data collection (2 min)

Evals are not a one-time deliverable. Treat them like a product surface.

- Log **everything** in production: input, output, full trace, tool calls, latencies, costs, user feedback (👍/👎, retries, abandonment).
- Build a triage habit: every week, pull a random sample of real conversations and label them.
- Promote real failures into test cases — that's how the suite stays honest.
- The eval set should **grow** with the product. If it's the same size it was three months ago, something is wrong.
- Watch for **distribution drift**: real users do not behave like your dev-time test cases.

Visual: a flywheel — `production → logs → triage → new test cases → eval → fix → production`.

## 7. Lesson 3 — evals ≠ infrastructure (2 min)

This is the lesson beginners most need and least expect.

- Evals tell you **what** is wrong. Infrastructure decides **what happens** when something is wrong.
- A 95%-passing agent with no retries, no timeouts, no idempotency, and no observability will be worse in production than a 85%-passing agent that is well-engineered around.
- Things evals can't save you from:
  - Tool calls that hang forever because there's no timeout.
  - A parser that explodes on the model's first unexpected whitespace.
  - Retries that re-run side-effecting tool calls and double-charge a user.
  - No tracing — so when something goes wrong, you can't tell *why*.
  - Schema drift between the tool definition and the actual API.
- Many "the model is dumb" bugs turn out to be infra bugs once you read the trace.
- Practical advice: invest in **structured logging, traces, retries with idempotency keys, graceful degradation, and a way to replay a failed run.** That work pays for itself faster than any prompt tweak.

One-liner: *"Evals measure the model. Infrastructure determines whether the model gets to be useful."*

## 8. Wrap + "do this tomorrow" (1 min)

Concrete homework — three things, in order:

1. **Write 10 test cases by hand today.** Don't overthink the format — `jsonl` is fine.
2. **Wire up trace logging for every agent run** (dev + prod). If you can't replay a failure, you can't fix it.
3. **Schedule 30 minutes a week** to read real production traces and add new test cases from them.

Closing line candidate: *"Evals don't make your agent good. They make it possible to know whether it's getting better."*

---

## Demo plan

The demo is threaded through §3 and §4 around AcmeBot — no dedicated slot.

- **§3** — one real `jsonl` test case per row of the failure table (~6 lines each), shown on slide. Reinforces "the test set is the spec."
- **§4** — three grader snippets in real Python on one slide: regex code grader, trajectory check, LLM-judge rubric. ~6 lines each, syntax-highlighted.
- **§4 closer** — the "graders disagree" slide: same AcmeBot output, three graders, three different scores. Drives home the "eval the eval" point.

## Open questions before delivery

- Write the `jsonl` test cases and the three grader snippets for the §3 / §4 demo.
- Sanity-check that §3 + §4 fit in 5.5 min combined with the demo snippets on screen — rehearse once with a timer.
