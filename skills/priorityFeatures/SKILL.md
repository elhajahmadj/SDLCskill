---
name: priorityFeatures
description: >-
  Scans EVERY project backlog/status document, collects everything that is READY to be worked on
  (no external blocker, not already delivered), ranks each item High / Medium / Low, and writes
  the result to docs/priorityReadyFeatures.md. The single "what should I pick up next" view,
  regenerated on demand from the source docs. Invoke when the user says priorityFeatures,
  /priorityFeatures, "what's ready to work on", "prioritize the backlog", "what should I build
  next", "rank the ready features", or wants a fresh priorityReadyFeatures.md. Read-only against
  the source docs (it only writes the one output doc); it never changes requirements/plans/prompts.
---

# priorityFeatures

Produces a **prioritized, deduped list of everything that is ready to build right now**, gathered from
across the project's documentation and written to **`docs/priorityReadyFeatures.md`**. It is a *view* — it reads
the source-of-truth docs, decides what is "ready", ranks it, and (re)writes the one output doc. It must
**never** edit the source docs (requirements, plans, prompts, suggestions, flags); it only writes
`docs/priorityReadyFeatures.md`.

## When to use
- The user asks "what's ready to work on / what should I build next / prioritize the backlog / rank the
  ready features", or types `priorityFeatures` / `/priorityFeatures`.
- Before a planning session, to get a current, ranked pick-list.
- Re-run any time — it is **idempotent**: it overwrites `docs/priorityReadyFeatures.md` with the current state.

## Step 1 — Read every source document (all of these)
Read each in full; they are the inputs. If graphify-out/ exists, you may `graphify query` to verify an item's
current code state, but the docs are the backlog source of truth.

- **`docs/ready-for-dev.md`** — the curated "buildable now" backlog (the primary ready list).
- **`docs/featurePlans.md`** — every plan under **`# Ready for Dev`** is ready; everything under
  **`# Waiting on Dependencies`** is **blocked → exclude** (or mark blocked, not ready). Ignore the
  `## Completed / removed` section (already shipped).
- **`docs/featurePrompts.md`** — paired `PF-###`/`PD-###`/`PAF-###` prompts in **`# Active prompts`** are the
  execute-ready form of a ready plan; anything in **`# Executed`** is done → exclude. Record the paired prompt id
  for each ready item ("run prompt PF-### to build it").
- **`requirements.md`** — features whose **Status is Planned / In progress** (NOT `Done`) are candidates; skip
  every `Done`. (Requirements is also where you confirm something isn't already delivered.)
- **`docs/agent-suggestions.md`** — `AS-###` rows whose Status is **Open** (NOT `Done`, `Promoted → …`); these
  are ready improvements. Skip Done/Promoted.
- **`docs/AI-Flags.md`** — `AF-###` flags that are still **open/unaddressed** (a standing risk to act on).
- **`docs/dependencies.md`** — the blocker map. Cross-check EVERY candidate: if it depends on a `D-###` that is
  **not `Available`** (external service/credential/infra still missing), it is **blocked → NOT ready** (list it
  under a short "Blocked (waiting on a dependency)" note instead, so it isn't silently lost).
- **`docs/missing-tests.md`** — genuinely-blocked test gaps are usually NOT "features"; include only a test item
  if it's actionable now (not waiting on a seeded fixture / live stack). Otherwise leave it out.
- Also glance at **`handoff.md`** "known issues / next steps" and **`memory.md`** active workstreams for anything
  in flight that belongs on the list, and any other doc under `docs/` you find that carries actionable backlog.

## Step 2 — Decide what is "READY"
An item is **ready** when ALL of these hold:
1. **Not already delivered** — not `Done` (requirements/agent-suggestions), not in featurePlans `Completed /
   removed`, not in featurePrompts `# Executed`.
2. **Not blocked by a dependency** — every `D-###`/`DT-###` it needs is `Available` (or it has none). Items
   gated on an external service/credential/infra go in the separate "Blocked" note, not the ranked list.
3. **Actionable now** — enough of a plan exists to start (a featurePlans plan, a paired prompt, or a clear
   requirements/AS description). Vague ideas with no plan → note them as "needs a plan first", don't rank them.

Deduplicate: the same work often appears as a requirement + a plan + a prompt + an AS. Collapse to **one** entry,
listing all its IDs and the paired prompt to run.

## Step 3 — Rank each ready item High / Medium / Low
Use this rubric (pick the highest tier any factor triggers):

- **High** — security / data-integrity / privacy / auth / compliance fixes; correctness bugs or user-blocking
  gaps; anything that **unblocks other ready work**; a partially-shipped feature's remaining core slice; small
  effort + big user impact. (Deploy-blocking `F-###` items, open `AF-###` security flags, a broken
  user-facing flow all land here.)
- **Medium** — performance, meaningful UX/perceived-perf, notable DX/maintainability, feature completeness that
  isn't blocking, parity gaps (mobile/web) users would notice.
- **Low** — cosmetic polish, nice-to-have enhancements, cleanups/refactors with no user-visible effect, optional
  tooling/guards, speculative ideas.

Break ties within a tier by **effort** (smaller first) and by **leverage** (does it unblock or de-risk other
items?). Record the effort (S/M/L) from the source doc where given.

## Step 4 — Write `docs/priorityReadyFeatures.md`
Overwrite the file with this structure (Markdown). Keep it scannable — a table per tier, newest audit at top.

```markdown
# Priority — Ready Features

> Auto-generated by the **priorityFeatures** skill on <YYYY-MM-DD>. A ranked view of everything READY to build
> now, gathered from requirements.md, docs/ready-for-dev.md, docs/featurePlans.md, docs/featurePrompts.md,
> docs/agent-suggestions.md, docs/AI-Flags.md, docs/dependencies.md. Do NOT edit by
> hand — re-run the skill to refresh. Blocked/dependency-gated items are listed at the bottom, not ranked.

## 🔴 High priority
| Item | What / why | Effort | Source(s) | Run |
|------|------------|--------|-----------|-----|
| F-### / AS-### … | one line: what it is + why it's high | S/M/L | requirements / featurePlans / … | `run prompt PF-###` |

## 🟡 Medium priority
| … | … | … | … | … |

## 🟢 Low priority
| … | … | … | … | … |

## ⛔ Blocked (waiting on a dependency — not ready yet)
| Item | Blocked on | Note |
|------|-----------|------|
| F-### | D-### (…) | what unblocks it |

## Needs a plan first (idea, no actionable plan yet)
- short bullets for vague items that should get a featurePlans plan before they can be picked up
```

Rules for the output:
- One row per **deduped** item; list all its IDs in the Item cell and the paired prompt in the Run cell
  (`run prompt PF-###`, or "—" if none exists yet).
- Keep each "What / why" to one line; link IDs with `[[F-###]]`-style refs where the doc convention uses them.
- Put a one-line **methodology** note under the header (tiers + that it excludes Done/blocked).
- If a tier is empty, keep the heading with "_None._".

## Step 5 — Finish
- Regenerate the HTML views: `node docs/html/build.mjs` then `node docs/html/build.mjs --check`. If the new doc
  isn't picked up / `--check` flags it as unregistered, add `priorityReadyFeatures.md` to the doc registry in
  `docs/html/build.mjs` (mirror an existing entry) so it renders and the check passes.
- This skill writes **only** `docs/priorityReadyFeatures.md` (+ its generated HTML, + the build.mjs registry
  line if needed). It must not modify requirements/plans/prompts/suggestions/flags — it reflects them.
- Commit + push per the project convention.

## Notes
- **Read-only against sources.** If while scanning you spot something that *should* be a plan/suggestion but
  isn't recorded anywhere, don't invent a ranked entry — list it under "Needs a plan first" and suggest running
  the relevant skill (`requirements`/`prompt-skill`) separately.
- **Honesty over optimism.** Only rank an item ready if you verified it isn't Done and isn't dependency-blocked;
  when unsure whether a `D-###` is Available, treat it as blocked and say why.
