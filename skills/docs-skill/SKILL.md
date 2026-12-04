---
name: docs-skill
description: >-
  Documentation-sweep skill that runs as the FINAL step of every sdlc-skill
  workflow (and on demand for "update the docs" / "run docs-skill" / "sync the
  docs"). It reconciles EVERY project document with the code + tests just produced,
  in a fixed dependency order (a DAG), so nothing is ever forgotten: Phase 1
  (parallel) api-tests + ui-tests + performance-tests + unit-tests → Phase 2
  missing-tests → Phase 3 (parallel) requirements + dependencies + AI-Flags →
  Phase 3b application-guide (after requirements) → Phase 3c ready-for-dev +
  featurePlans (after requirements+dependencies+AI-flags) → Phase 4 pre-release
  checklist + legal-reminders → Phase 5 memory + handoff. Then it regenerates the
  HTML views (node docs/html/build.mjs), emits a per-doc coverage checklist
  (updated | no-change-needed for every doc), and commits + pushes. Idempotent and
  safe to re-run. Triggers: end of sdlc-skill, update the docs, sync docs,
  docs-skill.
---

# Docs Skill

The **documentation-sweep skill** that runs as the **final step of every `sdlc-skill`
workflow** — a deterministic pass that brings **every** project document up to date so nothing is
ever forgotten. It does not implement features or write tests; it **reconciles the docs** with the
code + tests that the full-stack workflow just produced, in a fixed dependency order, then
regenerates the HTML views and reports a coverage checklist.

Invoke it automatically at the end of `sdlc-skill` (Phase 13 code review passed), or on
demand when the user says "update the docs", "run docs-skill", or "sync the docs". It is
**idempotent** — running it when a doc genuinely needs no change is expected; that doc is confirmed
"no change" rather than edited.

## Why this skill exists

The full-stack workflow touches many docs, and under time pressure some get skipped. This skill
turns "remember to update all the docs" into a **repeatable ordered process** so the user never has
to re-remind. Every run either updates a doc or explicitly records "no change needed" — no doc is
silently left behind.

## The document set (all paths relative to project root)

| Doc | Path | Owner concept |
|-----|------|---------------|
| API tests | `docs/api-tests.md` | per-service API/integration coverage backlog |
| UI tests | `docs/ui-tests.md` | per-page functional (Playwright) coverage backlog |
| Performance tests | `docs/performance-tests.md` | NBomber load scenarios + SLO catalog |
| **Unit tests** | `docs/unit-tests.md` | hermetic unit-test coverage registry (backend xUnit + web/mobile Jest) |
| Missing tests | `docs/missing-tests.md` | outstanding test gaps by layer, with reasons |
| Requirements | `requirements.md` | what the product does — every feature + status |
| Dependencies | `dependencies.md` | what the product still needs (external creds/infra/subsystems) |
| AI flags | `docs/AI-Flags.md` | AI-flagged findings/decisions that must not be forgotten |
| Application guide | `docs/application-guide.md` | narrative product/feature guide (**hand-crafted HTML** — see below) |
| Ready for dev | `docs/ready-for-dev.md` | buildable-now + blocked backlog |
| Feature plans | `docs/featurePlans.md` | forward implementation plans; delivered plans move to `## Completed / removed` |
| Feature prompts | `docs/featurePrompts.md` | execute-ready AI prompt paired 1:1 with each plan (`PF-`/`PD-`); delivered prompts move to `# Executed` (prompt-skill) |
| Pre-release checklist | `docs/pre-release-checklist.md` | ship gates |
| Legal reminders | `docs/legal-reminders.md` | legal topics to cover before launch |
| Memory | `memory.md` | living working-context log (conventions, decisions, active workstreams) |
| Handoff | `handoff.md` | architecture, decisions, current state, next steps |
| **Agent suggestions** | `docs/agent-suggestions.md` | assistant-proposed improvements (features/fixes/refactors/security/perf/test/DX) with rationale, effort, and graphify-graph backing |

> `replit.md` is a static Replit-convention file at project root — **not** part of this sweep; leave it.

## Execution order (a DAG — respect the dependencies)

Run the phases in this order. Within a phase, the docs are **independent — update them
concurrently**. A later phase may **read** the docs an earlier phase just updated, so never reorder
across a phase boundary.

### Phase 1 — Test docs (parallel: 4 docs)
Concurrently update, from what the workflow just added/changed:
- `docs/api-tests.md` — mark suites authored; adjust the per-service backlog.
- `docs/ui-tests.md` — mark pages/flows covered; adjust the backlog.
- `docs/performance-tests.md` — add/adjust scenarios + SLOs if a perf-sensitive path changed.
- `docs/unit-tests.md` — record new unit specs (backend/web/mobile) and any newly-closed area.

### Phase 2 — Missing tests (depends on Phase 1)
Using the freshly-updated Phase-1 docs, reconcile `docs/missing-tests.md`: remove gaps that were
just closed, add any newly-discovered gap (with a reason), keep the file-precise backlog accurate.
This is **after** Phase 1 because it is the "what's still missing" complement of the coverage docs.

### Phase 3 — Product docs (parallel: 3 docs)
Concurrently update:
- `requirements.md` — finalize the feature entry (status → Done, acceptance criteria met, final
  scope), add the change-log line; or add a Planned entry for newly-identified work.
- `dependencies.md` — add any dependency the change revealed/deferred; mark provisioned ones
  Available. Link by feature ID.
- `docs/AI-Flags.md` — log any AI-flagged finding/decision from this change. **AI-Flags and
  agent-suggestions are kept in lockstep:** whenever you add an `AF-###` here, add a **paired
  `AS-###` row** in `docs/agent-suggestions.md` in Phase 3d (cross-linked by id, `[[AF-###]]` ↔
  `[[AS-###]]`) so every flagged finding also lives in the assistant-suggestion register — and vice
  versa (a new suggestion that is a genuine risk/gap also gets an `AF-###`). When the flag resolves,
  retire its paired suggestion too (mark it `Done`/`Promoted`). The only exceptions are a pure
  non-actionable *decision record* (an AF with no follow-up work → no AS) and a suggestion that is a
  plain enhancement carrying no risk/gap (an AS with no AF); note which case applies when you skip the pairing.

### Phase 3b — Application guide (depends on Phase 3: requirements)
After `requirements.md` is updated, update `docs/application-guide.md` with the latest delivered
feature **and any previously-delivered feature missing from the guide** (catch-up sweep).
**Cover mobile parity explicitly:** the guide documents both the web and mobile apps as two UIs on
one product — its §2 "Platform availability — web & mobile" subsection lists what's shared,
mobile-only (biometric login, push, SMS OTP), and web-only-with-a-planned-follow-up. When a feature
lands on only one platform (or a planned parity follow-up ships), update that subsection **and** the
relevant role walkthrough so a reader always knows where each capability runs.
**`application-guide.html` is HAND-CRAFTED — `node docs/html/build.mjs` does NOT generate it** (it is
in the script's `notRendered` set, so `--check` won't flag it). When the guide's content changes,
hand-edit `docs/application-guide.html` to match (or note it as a follow-up in the run report); do not
assume the build script covers it.

### Phase 3c — Backlog docs (depends on Phase 3: requirements + dependencies + AI flags)
After all three Phase-3 docs are updated, use them to reconcile:
- `docs/ready-for-dev.md` — remove shipped items; add newly-identified buildable/blocked items.
- `docs/featurePlans.md` — **when a feature shipped, REMOVE its plan body and log a one-line entry
  in `## Completed / removed`** (never delete without logging); write/refresh plans for picked-up or
  newly-identified items. (See the `feature-plans-lifecycle` convention.)
- `docs/featurePrompts.md` — **kept in lockstep with featurePlans (via `prompt-skill`):** when a plan
  is added/refreshed here, author/refresh its paired `PF-`/`PD-` prompt; when a plan moves to
  featurePlans `## Completed / removed`, **move its prompt to the featurePrompts `# Executed` section**
  (one-liner, newest first); trim both to the remainder for a partial delivery. Every active plan has
  exactly one paired prompt and vice-versa.

### Phase 3d — Agent suggestions (depends on Phase 3 + 3c)
After requirements, dependencies, AI-flags, ready-for-dev, and featurePlans are reconciled, update
`docs/agent-suggestions.md` — the living register of **assistant-proposed improvements** surfaced
while working in the codebase (features, fixes, refactors, security/perf/test/DX ideas):
- **Add** any new suggestion this change surfaced but did not fully implement, with a stable id
  (`AS-###`), a one-line rationale, rough effort (S/M/L), category, and — when a graphify graph
  exists at `graphify-out/` — a backing pointer (a `graphify query`/`explain`/god-node reference).
- **Retire** a suggestion when it graduates: mark it `Promoted → F-###/D-###/AF-###` (or `Done`) and
  link the target, so this doc never duplicates an item already tracked as a plan/dependency/flag.
- Keep it de-duplicated against `ready-for-dev.md`, `featurePlans.md`, `AI-Flags.md` — cross-link by
  id rather than restating. This doc is **advisory/forward-looking**; the moment an item is real work
  it lives in the backlog docs and is only *referenced* here.
- **Pair every `AF-###` with an `AS-###` (lockstep with Phase 3's AI-Flags rule).** For each AI-flag
  logged (or already open) in `docs/AI-Flags.md`, ensure a paired agent-suggestion row exists here,
  cross-linked `[[AF-###]]` ↔ `[[AS-###]]`, and retire the pair together when the flag resolves. Skip
  only the two noted exceptions (a non-actionable AF decision record; a pure-enhancement AS with no
  risk/gap) and say which applies. This guarantees the two "don't-forget" registers never drift apart.
- If a graphify graph exists, run `graphify update .` first (AST-only, no API cost) so suggestions
  cite a current graph; note in the run report whether the graph was refreshed.

### Phase 4 — Release gates (parallel: 2 docs — check-if-needed)
Decide whether this change adds anything to:
- `docs/pre-release-checklist.md` — a new secret, migration, page, security/privacy/observability gate.
- `docs/legal-reminders.md` — a new legal surface (payments, data, TNC, TCPA, ToS/privacy).
If nothing applies, record "no change needed" for each — do not force an edit.

### Phase 5 — Working context (last: 2 docs)
Finally update:
- `memory.md` — new/changed standing convention, decision, or in-flight direction; refresh the
  active-workstream status so the next session starts current.
- `handoff.md` — architecture/decision/current-state/next-steps changes so it reflects the present.

## After the phases — finalize (always)

1. **Regenerate HTML:** run `node docs/html/build.mjs` from the project root (never from
   `src/frontend/web`/`src/frontend/mobile` — the working dir can persist; `cd` to root first). This renders every doc
   in its FILES list **and regenerates the consolidated hub `docs/html/index.html`** (the tabbed
   site over all docs). **A new doc must be registered in `build.mjs`** — the `generated` basenames set,
   the `sources` array, **and a `groups` entry** (which tab it appears under in the hub) — **and** in
   `docs/README.md`'s index, or it won't render / won't appear in the hub. The hub needs no manual upkeep:
   build.mjs regenerates it every run (i.e. every docs sweep), so it never drifts.
1b. **Enforce registration:** run `node docs/html/build.mjs --check` (exit 1 on any problem). It
   fails if a registered source is missing, if a `docs/*.md` isn't registered (a new doc someone
   forgot to wire up), if a rendered doc is absent from the link-rewrite set, if a rendered doc
   has no generated HTML sibling (build not re-run), **or if a doc is missing from a hub `groups`
   entry / the hub `index.html` wasn't generated** (hub drift-guard). A hand-crafted doc that this script does not
   render (e.g. `application-guide`) must be listed in the script's `notRendered` set to pass. **The
   sweep is not done until `--check` exits 0.**
2. **Application guide reminder:** if Phase 3b changed the guide's content, confirm the hand-crafted
   `docs/application-guide.html` was updated too (build.mjs will not do it).
3. **Coverage checklist:** report every doc in the set as `updated` / `no-change-needed`, plus
   `HTML regenerated`. Every doc must appear — that is the guarantee this skill exists to provide.
4. **Commit + push** the doc changes per the project's push convention; keep local env/config files
   (e.g. the project's `env` file) uncommitted. Skills and auto-memory live outside the project and are
   not committed.

## Coverage checklist (emit at the end of every run)

```
Phase 1  api-tests ........ [updated|no-change]   ui-tests ......... [updated|no-change]
         performance-tests  [updated|no-change]   unit-tests ....... [updated|no-change]
Phase 2  missing-tests .... [updated|no-change]
Phase 3  requirements ..... [updated|no-change]   dependencies ..... [updated|no-change]
         AI-Flags ......... [updated|no-change]
Phase 3b application-guide  [updated|no-change]  (+ web & mobile sections + .html hand-edit? [done|n/a])
Phase 3c ready-for-dev .... [updated|no-change]   featurePlans ..... [updated|no-change]
         featurePrompts ... [updated|no-change]  (prompt-skill: paired PF-/PD-, → Executed on ship)
Phase 3d agent-suggestions  [updated|no-change]  (graphify refreshed? [yes|n/a]; AF↔AS paired? [yes|n/a])
Phase 4  pre-release ...... [updated|no-change]   legal-reminders .. [updated|no-change]
Phase 5  memory ........... [updated|no-change]   handoff .......... [updated|no-change]
Final    HTML regenerated . [yes]   --check ... [pass]   committed+pushed . [yes|deferred]
```

## Rules

- **Every doc is considered every run.** "No change needed" is a valid, explicit outcome — silence is not.
- **Respect the DAG.** Phase 2 reads Phase 1; Phase 3b reads requirements; Phase 3c reads
  requirements+dependencies+AI-flags. Never update a downstream doc before its upstream inputs.
- **Link by feature ID** across docs so they stay consistent.
- **featurePlans lifecycle:** delivered → remove body + log in `## Completed / removed`. Never leave
  a "SHIPPED"/"DONE" stub; never delete without logging.
- **Idempotent + safe to re-run.** Re-running after a partial run just re-confirms already-current docs.
- **HTML + hand-crafted guide:** always regen via `build.mjs`; remember `application-guide.html` is
  hand-crafted and not covered by it.
