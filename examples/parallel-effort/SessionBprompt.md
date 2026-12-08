<!-- EXAMPLE SessionBprompt.md (filled). Session A writes this automatically into multi-session-collab/ when it
     splits the work — Session B reads it directly as its task (no copy-paste). Cleared to idle when the split
     retires. This sample shows the self-contained form; a thin-wrapper form just points B to a paired prompt. -->

# Session B prompt

**Your task: execute unit U2 — eliminate Fulfillment's cross-service reads.** Run the normal `sdlc-skill`
lifecycle on it, in `collaborate` worker mode. If a paired plan/prompt exists (e.g. `PF-ELIMINATE-XREADS` in
`docs/featurePrompts.md`), read its plan first and follow it; otherwise this prompt is self-contained below.

## Goal & why
Remove Fulfillment's **6 cross-service repository reads** and replace each with a Fulfillment-owned read model fed
by events (+ owner-side backfill where no snapshot exists), then drop the seam. This finishes schema-per-service
for Fulfillment so it reads only its own data. **Backend-only.** If an API contract would turn async, STOP and
record a decision — don't change it silently.

## Your lane (hard boundaries — two sessions share this repo)
- **Worktree:** `../App-fulfillment` on branch `effort/xreads-fulfillment` (from `origin/main @ a1b2c3d4`). **Work
  only in that directory** — Session A is working `../App` (Billing) at the same time; do not cd into or edit it.
- **ID range you own:** `AS-340–349`. Don't mint outside it.
- **Files to touch (disjoint):** `src/backend/App.Service.Fulfillment/**`,
  `src/backend/App.Infrastructure/Fulfillment/**`, `src/backend/App.Shared.Events/Fulfillment*.cs`,
  `tests/back-end unit/App.Service.Fulfillment.UnitTests/**`.
- **Shared files — edit narrowly:**
  - `tests/architecture/service-ownership-baseline.json` — delete **only your 6 Fulfillment rows**. Never touch,
    re-order, or resurrect Session A's 3 Billing rows.
  - `App.Infrastructure/Data/Migrations/AppDbContextModelSnapshot.cs` — **never hand-merge.** After any rebase,
    rebuild and let EF regenerate it; if a sibling migration landed, delete yours and re-add it so it sorts last.
- **Blocked:** unit **U3 (schema move)** is BLOCKED until both lanes land — do not start it.

## Step-by-step (one seam at a time; one commit + push per seam)
For each of the 6 reads: introduce the owned read-model table + repository → subscribe the Fulfillment event
handler that keeps it current → backfill from the owner where no snapshot exists → switch the consumer to the
owned read model → delete the cross-service read + its seam → add/adjust tests → land through the push lock.

## Test plan (all applicable layers, per seam)
- **Backend unit:** `App.Service.Fulfillment.UnitTests` — read-model projection, handler idempotency + stale-event
  safety, backfill correctness. **Run these and resolve failures before each push.**
- **API/integration + functional:** author + compile-verify any affected over-the-wire or UI tests (run in CI).
- Prove each new test bites (red before the change / green after).

## Acceptance criteria
All 6 Fulfillment cross-service reads removed; Fulfillment reads only its own tables; the ownership-ratchet
baseline has your 6 rows deleted and passes; unit suite green; docs updated for the change; each seam landed on
`main` through the push lock.

## Coordination
Read `collaborate.md` (in `multi-session-collab/` at the main checkout) in full **now**, and re-read it before
every commit and push. **SERIALIZED-MAIN** — claim the 🔒 push lock, run the commit gate, `git push origin
HEAD:main`, release, update "origin/main now at <SHA>", post to the message log so A rebases. If the lock is held
by A, keep working and wait. Post to the message log now confirming you're underway, and keep your Session B
status row current. Watch for **Directives** addressed to you. Commit trailer: the project's attribution
convention.
