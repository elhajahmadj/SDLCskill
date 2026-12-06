<!-- collaborate.md — multi-session coordination file. Created/maintained by the `collaborate` skill.
     Lives at the REPO ROOT. Every participating session MUST read this file in full before starting,
     and RE-READ it before every commit and every push. Keep edits small; the message log is append-only. -->

# collaborate.md — parallel-session coordination

Shared coordination for multiple Claude sessions working this repo at the same time (each in its own git
worktree). This file is the single source of truth for **who is doing what**, **how integration happens**,
and **the push/commit gate**. If you are a session joining this effort: read it top to bottom now.

## Effort

- **Goal:** <one line — the feature/epic being parallelized, e.g. its plan id in docs/plans.md>
- **Base:** `origin/main @ <SHA>`
- **Integration model:** `SERIALIZED-MAIN`  <!-- or BRANCH-PR — set once, see the matching protocol below -->
- **Started (UTC):** <timestamp>

## Sessions & worktrees

| Session | Worktree path | Branch | Current unit | State | Last update (UTC) |
|---------|---------------|--------|--------------|-------|-------------------|
| A | `<path to worktree A>` | `<branch>` | U1 — <short> | working | <ts> |
| B | `<path to worktree B>` | `<branch>` | U2 — <short> | working | <ts> |

> State ∈ { working · blocked · gating · pushing · waiting-lock · done }. Update your own row as you go.

## Units — the parallel work breakdown (disjoint by design)

| Unit | Scope — disjoint file set | Depends on | Session | Status |
|------|---------------------------|-----------|---------|--------|
| U1 | <files/dirs this unit may touch> | — | A | in progress |
| U2 | <files/dirs this unit may touch> | — | B | in progress |
| U3 | <...> | U1, U2 | — | ⛔ BLOCKED until U1+U2 land |

## Shared-file ownership (co-edited files — obey exactly)

Edit **only your own rows/section** of a shared file. **Never hand-merge a generated file — regenerate it.**

| File | Rule |
|------|------|
| `<shared registry/json>` | Each session edits/deletes ONLY its own rows; never touch/re-order a sibling's. |
| `<generated snapshot / lockfile>` | **NEVER hand-merge.** After any rebase, rebuild and let the tool regenerate it; if a sibling's migration/codegen landed, delete yours and re-add it on top so it sorts last. |

---

## 🔒 Push lock — SERIALIZED-MAIN model only

Both sessions push to `origin main`, so pushes are **serialized** by this lock.

```
STATUS: FREE
HELD BY: —
UNIT: —
SINCE (UTC): —
STALE-AFTER: 20 min   # if HELD longer and the holder is silent, any session may reclaim — post to the log first
```

**To push (SERIALIZED-MAIN):**
1. Re-read this file. If the lock is **HELD BY** someone else, keep working locally and **wait** — do not push.
2. **Claim it:** set `STATUS: HELD BY <you>`, `UNIT: <unit>`, `SINCE: <UTC now>`; save + (if the file is tracked) commit this change or coordinate out-of-band so the other session sees it.
3. **Commit gate:** `git fetch origin && git rebase origin/main` → rebuild (regenerate any generated file; re-order your migration/codegen after a sibling's) → confirm your shared-file edit is a pure change to **your own** rows → **build green + run your unit's tests + the ownership/ratchet guard + the relevant suite**.
4. **Push:** `git push origin HEAD:main`.
5. **Release:** set `STATUS: FREE`; update **Base → `origin/main now at <new SHA>`** with a one-line summary; post to the message log so siblings know to rebase.
6. If the lock was stale (holder silent > STALE-AFTER), post "reclaiming stale lock held by <X> since <ts>" to the log, then claim.

## BRANCH-PR model (alternative)

Each session works its own branch and integrates via pull request — no shared-main race, no push lock.

1. Work on your `<branch>`; commit normally.
2. When your unit is green: `git fetch origin && git rebase origin/main`, rebuild/regenerate, run tests.
3. `git push origin <branch>` and open a PR (`gh pr create`). Note the PR link in the message log + your row.
4. Merge order follows the **Units** dependency column; a session whose unit depends on another waits for
   that PR to merge, then rebases. Resolve shared-file collisions by the ownership rule above (regenerate
   generated files; keep only your own rows).

---

## Message log (append-only · newest at bottom · UTC)

- <ts> A: underway on U1.
- <ts> B: underway on U2.

<!-- Post here: when you start, before/after each push or PR, when you finish a unit, when you hit a
     blocker, and when you reclaim a stale lock. Keep each entry to one line. -->
