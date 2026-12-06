<!-- EXAMPLE collaborate.md (filled). In a real effort this lives at the REPO ROOT and is created/
     maintained by the `collaborate` skill. Every session reads it in full before starting and re-reads
     it before every commit and every push. -->

# collaborate.md — parallel-session coordination

## Effort

- **Goal:** `P-ELIMINATE-XREADS` — eliminate remaining cross-service reads (Billing + Fulfillment)
- **Base:** `origin/main @ a1b2c3d4`
- **Integration model:** `SERIALIZED-MAIN`
- **Started (UTC):** 2026-12-06T18:40:00Z

## Sessions & worktrees

| Session | Worktree path | Branch | Current unit | State | Last update (UTC) |
|---------|---------------|--------|--------------|-------|-------------------|
| A | `../App-billing` | `effort/xreads-billing` | U1 — Billing reads | working | 2026-12-06T18:42Z |
| B | `../App-fulfillment` | `effort/xreads-fulfillment` | U2 — Fulfillment reads | working | 2026-12-06T18:42Z |

> State ∈ { working · blocked · gating · pushing · waiting-lock · done }. Update your own row as you go.

## Units — the parallel work breakdown (disjoint by design)

| Unit | Scope — disjoint file set | Depends on | Session | Status |
|------|---------------------------|-----------|---------|--------|
| U1 | `App.Service.Billing/**`, `App.Infrastructure/Billing/**`, `App.Shared.Events/Billing*.cs`, `App.Service.Billing.UnitTests/**` | — | A | in progress |
| U2 | `App.Service.Fulfillment/**`, `App.Infrastructure/Fulfillment/**`, `App.Shared.Events/Fulfillment*.cs`, `App.Service.Fulfillment.UnitTests/**` | — | B | in progress |
| U3 | schema move (both services → own schema) | U1, U2 | — | ⛔ BLOCKED until U1+U2 land |

## Shared-file ownership (co-edited files — obey exactly)

Edit **only your own rows/section** of a shared file. **Never hand-merge a generated file — regenerate it.**

| File | Rule |
|------|------|
| `tests/architecture/service-ownership-baseline.json` | A edits ONLY the 3 Billing rows; B edits ONLY the 6 Fulfillment rows. Never touch/re-order the other's. |
| `App.Infrastructure/Data/Migrations/AppDbContextModelSnapshot.cs` | **NEVER hand-merge.** After any rebase, rebuild and let EF regenerate it; if a sibling migration landed, delete yours and re-add it on top so it sorts last. |

---

## 🔒 Push lock — SERIALIZED-MAIN model

Both sessions push to `origin main`, so pushes are **serialized** by this lock.

```
STATUS: FREE
HELD BY: —
UNIT: —
SINCE (UTC): —
STALE-AFTER: 20 min   # if HELD longer and the holder is silent, any session may reclaim — post to the log first
```

**To push (SERIALIZED-MAIN):**
1. Re-read this file. If the lock is **HELD BY** someone else, keep working locally and **wait**.
2. **Claim it:** set `STATUS: HELD BY <you>`, `UNIT`, `SINCE (UTC)`; save.
3. **Commit gate:** `git fetch origin && git rebase origin/main` → rebuild (regenerate the snapshot;
   re-order your migration after a sibling's) → confirm your baseline edit is a pure deletion of **your
   own** rows → build green + run your service's unit suite + the ownership-ratchet guard + the
   Infrastructure suite.
4. **Push:** `git push origin HEAD:main`.
5. **Release:** `STATUS: FREE`; update **Base → `origin/main now at <SHA>`** + a one-line summary; post to
   the message log so the sibling rebases.
6. Stale lock (holder silent > STALE-AFTER): post "reclaiming stale lock" first, then claim.

---

## Message log (append-only · newest at bottom · UTC)

- 2026-12-06T18:40Z coordinator: effort created; U1→A (billing), U2→B (fulfillment); model SERIALIZED-MAIN.
- 2026-12-06T18:42Z A: underway on U1 (Billing reads) in ../App-billing.
- 2026-12-06T18:42Z B: underway on U2 (Fulfillment reads) in ../App-fulfillment.
