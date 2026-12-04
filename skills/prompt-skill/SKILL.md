---
name: prompt-skill
description: >-
  Builds and maintains execute-ready AI implementation PROMPTS that pair 1:1 with
  the plans in docs/featurePlans.md, stored in docs/featurePrompts.md (+ the
  generated .html). For each plan section it writes a detailed, self-contained
  prompt — goal, why, exact files to look at + touch (backend/web/mobile/API/DB/
  tests), contracts, step-by-step, test plan across all layers, acceptance
  criteria — so an AI can implement the feature vividly with no extra digging.
  Prompt IDs are "P" + the plan's ref: F-121 → PF-121, D-015 → PD-015, AF-004 →
  PAF-004, a named plan → P-<SLUG>. Invoke it (a) whenever a plan is added/changed
  in featurePlans.md to author/refresh its paired prompt in parallel; (b) to
  backfill prompts for existing plans; and (c) when the user says "run prompt
  PF-###" — pull that prompt from docs/featurePrompts.md and execute it via
  sdlc-skill, then on delivery move the plan to featurePlans "Completed /
  removed" AND move the prompt to the featurePrompts "Executed" section. Triggers:
  run prompt PF-/PD-/PAF-/P-, write a prompt for a plan, refresh prompts, backfill
  prompts, plan added to featurePlans.
---

# Prompt Skill

The skill that keeps a **paired, execute-ready prompt** for every plan in
`docs/featurePlans.md`. Plans describe *what/why + where*; prompts turn that into a **vivid, fully
referenced directive an AI can run cold** — no re-discovery needed. Prompts live in
`docs/featurePrompts.md` (+ the build.mjs-generated `docs/html/featurePrompts.html`).

## Why this exists

A plan is a blueprint; a prompt is the *build order*. By authoring a prompt beside every plan (and
keeping the two in lockstep), a future session — or the user typing "run prompt PF-121" — can
implement a feature immediately, with all the file references, contracts, and the test/acceptance
bar already spelled out. Plans and prompts are **written and retired together**.

## Prompt IDs (the naming rule)

`P` + the plan's own reference:

| Plan ref | Prompt ID |
|----------|-----------|
| `F-121`  | `PF-121`  |
| `D-015`  | `PD-015`  |
| `AF-004` | `PAF-004` |
| a named plan (no number), e.g. "Performance test suite build-out" | `P-<SLUG>` (e.g. `P-PERF`) |

One prompt per plan **section** (a `##` heading in featurePlans; a multi-feature dependency section
with `###` sub-plans gets one prompt per sub-plan, keyed to the sub-plan's ref). Each prompt links
back to its plan: `Plan: [F-121](featurePlans.md#f-121)`.

## The document — `docs/featurePrompts.md`

Two parts (mirrors featurePlans):

- **`# Active prompts`** — one `## PF-### — <title>` block per active plan, grouped `## Ready for Dev`
  / `## Waiting on Dependencies` to match featurePlans. A "Waiting" prompt still carries as much as
  can be written; where the external piece dictates unknowable detail, mark it **⚠ INCOMPLETE** (same
  as the plan).
- **`# Executed`** — prompts whose plan shipped, moved here **newest first** with a one-line entry
  (date + prompt ID + one-liner + "→ delivered, see requirements.md/handoff.md"). Never delete a
  prompt without logging it here; never leave a run prompt in Active once its feature is delivered.

### What every prompt block contains (the template)

```
## PF-### — <feature title>
> **Plan:** [<ref>](featurePlans.md#<anchor>) · **Status:** Ready | ⚠ Waiting on <dep> · **Area:** …

**Goal.** One or two sentences: what to build and the user-visible outcome.
**Why / context.** The problem, the design decision(s) already made, links to related features by ID.
**Look at first.** Exact files/paths + symbols to read before writing (the orientation set).
**Build — files to touch.** A checklist by layer: Backend (entities/enums/migrations/services/
  controllers/DTOs), Web, Mobile, API, DB — each with the specific file + what changes.
**Contracts.** Exact routes, request/response shapes (camelCase over the wire), enum string values,
  SignalR events + payloads — everything an implementer would otherwise have to re-derive.
**Step-by-step.** The ordered increments (mirror the plan's phasing).
**Tests (all applicable layers).** Backend unit / web Jest / mobile jest-expo / API integration /
  functional — what to assert; what is genuinely blocked (seed/browser/device) and belongs in
  docs/missing-tests.md with a reason.
**Acceptance.** Verifiable done-conditions.
**On completion.** Move the plan to featurePlans "Completed / removed" (one-liner) AND move this
  prompt to the Executed section here; regenerate HTML; run `docs/html/build.mjs --check`.
**Dependency.** New external dep this reveals (→ dependencies.md), or "none".
```

Prompts are **vivid and self-contained**: prefer naming the actual files, routes, and symbols over
vague guidance. Reuse the plan's "Look at / Touch / Test plan" as the spine and enrich it.

## Modes

### Mode A — author/refresh a prompt (a plan was added or changed)
When a plan is written or edited in `featurePlans.md`, author (or refresh) its paired prompt in
`featurePrompts.md` **in the same turn** — read the plan + the code it references, fill the template,
place it under the matching Ready/Waiting group. This runs as part of the docs lifecycle (see
"Integration"), so plans and prompts never drift.

### Mode B — backfill
Given existing plans with no prompt, walk every active plan section in `featurePlans.md` and author
its prompt. Group to match; skip nothing active. (One-liner "Deferred / backlog" items get a short
prompt too — concise is fine.)

### Mode C — run a prompt ("run prompt PF-###")
1. Open `docs/featurePrompts.md`, find the `## PF-###` block, and read it as the directive.
2. Execute it via **sdlc-skill** (it is a normal feature build — backend → frontend → mobile →
   UI/UX → tests → review → docs-skill), following the prompt's files/contracts/test plan.
3. When the feature is **fully delivered**: the docs sweep moves the plan to featurePlans
   "Completed / removed"; **this skill additionally moves the prompt to the featurePrompts
   "Executed" section** (one-liner, newest first). If only partially delivered, trim both the plan
   and the prompt to the remainder (do not move to Executed yet).
4. Regenerate HTML (`node docs/html/build.mjs`) and confirm `--check` passes.

## Integration (keep prompts in lockstep with plans)

- **`docs-skill` Phase 3c** updates `featurePlans.md`; it now updates **`featurePrompts.md` in the
  same step** — add a prompt when a plan is added, trim when partially delivered, and **move the
  prompt to Executed when the plan moves to Completed/removed**. Both docs are regenerated + covered
  by the `--check` gate and the coverage checklist.
- **`sdlc-skill`** treats `featurePrompts.md` as part of the doc set: when a plan is written
  (Phase 1) its prompt is written; when a feature ships (Phase 12/14) its prompt moves to Executed.
- **Registration:** `featurePrompts` must be in `docs/html/build.mjs` (both the `generated`
  basenames set and the `sources` array) and in `docs/README.md`'s index, or `--check` fails.

## Rules

- **1:1 with plans.** Every active plan has exactly one paired prompt; every prompt has a live plan
  (or has been moved to Executed). The `--check`-adjacent invariant: no active prompt for a
  Completed/removed plan, and no active plan without a prompt.
- **Written + retired together.** Never add a plan without its prompt; never ship a feature without
  moving both the plan (→ Completed/removed) and the prompt (→ Executed).
- **Self-contained + vivid.** A prompt must be runnable cold — real file paths, routes, contracts,
  and the full test/acceptance bar. If reading the plan alone would leave an implementer digging,
  the prompt is not done.
- **HTML + check.** Regenerate `docs/html/build.mjs` after any change and keep `--check` green.
