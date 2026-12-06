# Worked example — a parallel multi-session effort

This is a **sample run of the `collaborate` skill in COORDINATOR mode**, showing the exact artifacts it
produces. Nothing here is executed — it's a reference for what the output looks like. The project is a
generic `App` event-driven microservices backend (the kind `project-scaffold` generates); `App` is a
placeholder for the real project name.

## The plan being parallelized

> **`P-ELIMINATE-XREADS` (docs/plans.md)** — Finish schema-per-service: eliminate the remaining
> cross-service repository reads so each service reads only its own data (others only via events).
> Two services still have cross-service reads: **Billing** (3) and **Fulfillment** (6). Backend-only.

The plan is large but **cleanly separable by service**, so it can run as two sessions at once.

## Step 1 — `work-splitter` agent output

```
SPLIT: 2 units, 2 concurrent | NOT-PARALLELIZABLE: n/a

Units:
- U1 — Billing reads eliminated
    Scope: remove Billing's 3 cross-service reads (ICustomerReader, IPlanCatalogReader,
           IPaymentMethodReader); replace with Billing-owned read models fed by events + owner-side backfill.
    Files (disjoint): src/backend/App.Service.Billing/**, src/backend/App.Infrastructure/Billing/**,
           src/backend/App.Shared.Events/Billing*.cs, tests/back-end unit/App.Service.Billing.UnitTests/**
    Owns tests: App.Service.Billing.UnitTests; the Billing rows of the ownership-ratchet test
    Depends on: none
- U2 — Fulfillment reads eliminated
    Scope: remove Fulfillment's 6 cross-service reads; same read-model + backfill pattern.
    Files (disjoint): src/backend/App.Service.Fulfillment/**, src/backend/App.Infrastructure/Fulfillment/**,
           src/backend/App.Shared.Events/Fulfillment*.cs, tests/back-end unit/App.Service.Fulfillment.UnitTests/**
    Owns tests: App.Service.Fulfillment.UnitTests; the Fulfillment rows of the ownership-ratchet test
    Depends on: none

Shared files (co-edited — ownership rules):
- tests/architecture/service-ownership-baseline.json — each session deletes ONLY its own service's rows
  (U1 → the 3 Billing rows; U2 → the 6 Fulfillment rows). Never touch/re-order the other's rows.
- src/backend/App.Infrastructure/Data/Migrations/AppDbContextModelSnapshot.cs — NEVER hand-merge.
  After any rebase, rebuild and let EF regenerate it; if a sibling migration landed, delete yours and
  re-add it on top so it sorts last.

Concurrency: U1 and U2 run at once (no mutual dependency). A later "schema move" unit would depend on both.
Disjointness check: PASS — the only co-edited files are the two shared files above, both governed by a rule.
Recommended sessions: 2 — Session A → U1 (branch effort/xreads-billing), Session B → U2 (branch effort/xreads-fulfillment)
```

## Step 2 — worktrees created

```
git worktree add ../App-billing     -b effort/xreads-billing     origin/main   # Session A
git worktree add ../App-fulfillment -b effort/xreads-fulfillment origin/main   # Session B
```

## Step 3 — [`collaborate.md`](collaborate.md) written at the repo root

See the filled file in this folder. It carries the integration model (SERIALIZED-MAIN), the sessions +
worktrees, the units table, the shared-file ownership map, the push lock, and the message log.

## Step 4 — [kickoff prompts](session-prompts.md) emitted (one per session)

See `session-prompts.md` — two self-contained prompts the user pastes into Session A and Session B. Each
session then runs the normal `sdlc-skill` lifecycle for its unit in `collaborate` PARTICIPANT mode.
