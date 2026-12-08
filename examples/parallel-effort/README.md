# Worked example — an automated parallel multi-session effort

This is a **sample run of the `collaborate` skill**, showing the exact artifacts Session A produces in the
`multi-session-collab/` folder. Nothing here is executed — it's a reference for what the output looks like. The
project is a generic `App` event-driven microservices backend (the kind `project-scaffold` generates); `App` is a
placeholder for the real project name.

## The work being parallelized

> **`P-ELIMINATE-XREADS` (docs/plans.md)** — Finish schema-per-service: eliminate the remaining cross-service
> repository reads so each service reads only its own data (others only via events). Two services still have
> cross-service reads: **Billing** (3) and **Fulfillment** (6). Backend-only.

The plan is large but **cleanly separable by service**, so it runs as two sessions at once.

## How the user launches it (two one-liners)

```
Session A:  collaborate — split P-ELIMINATE-XREADS across two sessions; you take Billing, assign Fulfillment to B
Session B:  collaborate as session b          # opened in the worktree A creates, after A finishes setup
```

Session A does everything else automatically — no copy-paste of B's prompt.

## Step 1 — `work-splitter` agent output (A splits one plan into two disjoint units)

```
SPLIT: 2 units, 2 concurrent | NOT-PARALLELIZABLE: n/a

Units:
- U1 — Billing reads eliminated   (Session A)
    Scope: remove Billing's 3 cross-service reads; replace with Billing-owned read models fed by events.
    Files (disjoint): src/backend/App.Service.Billing/**, src/backend/App.Infrastructure/Billing/**,
           src/backend/App.Shared.Events/Billing*.cs, tests/back-end unit/App.Service.Billing.UnitTests/**
    Owns: App.Service.Billing.UnitTests; the Billing rows of the ownership-ratchet baseline. IDs AS-330–339.
- U2 — Fulfillment reads eliminated   (Session B)
    Scope: remove Fulfillment's 6 cross-service reads; same read-model + backfill pattern.
    Files (disjoint): src/backend/App.Service.Fulfillment/**, src/backend/App.Infrastructure/Fulfillment/**,
           src/backend/App.Shared.Events/Fulfillment*.cs, tests/back-end unit/App.Service.Fulfillment.UnitTests/**
    Owns: App.Service.Fulfillment.UnitTests; the Fulfillment rows of the baseline. IDs AS-340–349.

Shared files (co-edited — ownership rules):
- tests/architecture/service-ownership-baseline.json — each session deletes ONLY its own service's rows.
- src/backend/App.Infrastructure/Data/Migrations/AppDbContextModelSnapshot.cs — NEVER hand-merge; regenerate.

Concurrency: U1 and U2 run at once (no mutual dependency). A later "schema move" unit (U3) depends on both.
Disjointness check: PASS — the only co-edited files are the two above, both governed by a rule.
```

## Step 2 — worktree created for Session B

```
git worktree add ../App-fulfillment -b effort/xreads-fulfillment origin/main   # Session B's lane
# Session A stays on the main checkout (../App) for its Billing lane.
```

## Step 3 — the `multi-session-collab/` folder (what A writes)

Session A automatically populates the channel at the **main checkout**:

- [`collaborate.md`](collaborate.md) — the live board: who-is-who, ID ranges, shared-file ownership, the
  integration model (SERIALIZED-MAIN), the **push lock**, the **Directives** block, and the message log.
- [`SessionBprompt.md`](SessionBprompt.md) — **B's execute-ready prompt, written by A** (no copy-paste). B reads
  this file directly as its task.
- `SessionATask.md` — a short brief of A's own Billing lane, for B's situational awareness.
- `log.md` — the append-only history; A appends the opening `SPLIT` line.

Only `multi-session-collab/README.md` is committed; these four working files are git-ignored local scratch.

## Step 4 — the user opens Session B

A tells the user: *"Open Session B in `../App-fulfillment` and run `collaborate as session b`."* Session B reads
`SessionBprompt.md` and starts. Both sessions then run the normal `sdlc-skill` lifecycle for their lane, serialize
pushes through the push lock, and steer each other via Directives + Watch mode until both lanes land.
