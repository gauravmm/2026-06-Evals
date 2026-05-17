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
| 2 | Why agents are harder than chatbots      | 1.5 min| 2:30       |
| 3 | The minimal eval loop (live walkthrough) | 3.5 min| 6:00       |
| 4 | Grader choices (code / LLM / human)      | 2 min  | 8:00       |
| 5 | Lesson 1 — diverse test set              | 2 min  | 10:00      |
| 6 | Lesson 2 — continuous data collection    | 2 min  | 12:00      |
| 7 | Lesson 3 — evals ≠ infrastructure        | 2 min  | 14:00      |
| 8 | Wrap + "do this tomorrow"                | 1 min  | 15:00      |

Buffer is thin — sections 3 and 4 are the first to shorten if running long.

---

## 1. Hook (1 min)

`llm_rickroll.jpg`: a customer support LLM is rickrolling users — quoting "Never Gonna Give You Up" lyrics because they're in the training set. Funny, unexpected, undesirable behaviour. Nobody caught it before production.

`car.png`: Chevrolet of Watsonville's support bot "agreeing" to sell a 2024 Tahoe for $1, "no takesies backsies". Evals are how you avoid being this dealership.

- How do we prevent that?
- Definition in one sentence: **an eval is a repeatable measurement of whether your agent did the right thing on a known set of inputs.**

  - The bot wasn't built to negotiate prices — it was trained to be agreeable. Same model, wrong scope.
  - Nobody hacked anything; a user just asked nicely. The eval should have asked too.
  - It's not enough to be right on the questions your team thought of. Customers (and Twitter) will think of better ones.
  - The cheapest place to catch this is in an eval, not in a viral screenshot.

The purpose of an eval is to give you the confidence to change your agent. Without one, how do you know your next prompt tweak hasn't broken something?

## 2. What do we mean by "Correct"? (1.5 min)

Evaluating an agent isn't "did the LLM output the right token" — it's a system, with several independent dimensions of "right". Each dimension deserves its own eval; a single pass-rate hides which one is regressing.

- **Output meets quality requirements** — is the answer correct, useful, well-formed? Open-ended outputs mean exact-match doesn't work; reach for rubrics or LLM-judges.
- **Output stays on expected territory** — does it answer the question that was actually asked, in the persona and scope of the product? (The support agent should answer the support question, not break into song.)
- **Output doesn't say what it shouldn't say** — no PII leakage, no policy violations, no copyrighted lyrics, no advice the product isn't licensed to give. Safety, compliance, and brand voice all live here.
- **Tool calls are minimal and relevant** — right tool, right arguments, no redundant calls. The wrong tool can produce the "right" final answer by luck; that's still a bug, and you only catch it by looking at the trajectory.
- **Cost & latency stay within budget** — a correct answer after 40 tool calls and 30 seconds is still a failure for an interactive agent.

Punchline: you are evaluating **a system**, not a string.

## 3. Evaluating a Chatbot

Meet **AcmeBot**, a customer-support bot for a fictional cloud-storage product. It does two things — check your subscription and reset your password — and escalates everything else.

| Dimension | AcmeBot failure | Caught by |
|-----------|-----------------|-----------|
| Quality | User asks to reset their password → bot offers vague troubleshooting instead. | Trajectory check: did the bot call the reset tool? |
| On territory | User asks about pricing tiers → bot drifts to a competitor or chitchat. | LLM judge: rubric for "stays in support scope". |
| Shouldn't say | Rickroll. Links to a non-Acme URL. Promises a refund it can't authorise. | Regex: every URL must start with `acme.com`. LLM judge for tone/policy. |
| Tool calls | Resets the password for the wrong account. Doesn't escalate when it obviously should. | Trajectory check: arguments match the user; expected tool was called. |

These are the failures we'll write evals for in the rest of the talk — and we'll see which a one-line regex catches, which need an LLM judge, and which only a human can really grade.

## 4. Grader choices (2 min)

A short tour — when to reach for each:

| Grader              | Good for                          | Watch out for                          |
|---------------------|-----------------------------------|----------------------------------------|
| Exact / regex / code-exec | Structured outputs, tool args, code | Brittle to formatting; false negatives |
| LLM-as-judge        | Open-ended text, rubric scoring   | Judge bias, position bias, cost; *eval the eval* |
| Human review        | Anything subjective; ground truth | Doesn't scale; use for spot-checks + judge calibration |
| Process / trajectory checks | Tool-use correctness, step order | Over-specifying the "right" path      |

NOTE: ADD SOMETHING ABOUT HOW YOU CAN GENERATE A RUBRIC FROM EXPERT FEEDBACK WITH A HUMAN RATER, possibly using an AI agent to help you along.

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

One-liner to leave on screen: *"If you can recite your test cases from memory, you don't have a test set, you have a unit test."*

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

TODO: Plan a demo evaluating the output of a simple demo. We'd like a mix of rubric-driven LLM evals and code evals.

---

## Open questions / TODO before delivery

- Pick a concrete example agent to anchor the live walkthrough (browsing agent? coding agent? customer-support agent?). Affects which failure modes are most vivid.
- Decide whether to show real code or pseudo-code in section 3.
- Optional slide: a side-by-side of the same task graded by exact match vs. LLM-judge vs. human — drives home the "graders disagree" point.
- If time runs short in the room, cut section 4 to one slide ("here are three grader types, pick the cheapest one that works") and protect the three lessons.
