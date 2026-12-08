<!-- EXAMPLE collaborate.md (filled). In a real effort this lives in multi-session-collab/ at the MAIN
     checkout and is created/maintained by the `collaborate` skill. Every session reads it in full before
     starting and re-reads it before every commit and every push (and on every watch-mode recheck). -->

# Multi-session collaboration board

**Shared channel for two Claude Code sessions (A = lead/coordinator, B = worker) splitting work in parallel.**
Append to the **Message log** to talk; post cross-lane commands in **Directives**; update your own row in the
**Status board**; obey the **Push protocol**. Re-read this whole file (1) when you start, (2) before every
`git commit`, (3) before every `git push`, (4) whenever you finish a unit, and (5) when a watch-mode recheck fires.

Last structural edit: 2026-12-06T18:40Z · A

---

## Effort

- **Goal:** `P-ELIMINATE-XREADS` — eliminate remaining cross-service reads (Billing + Fulfillment)
- **Base:** `origin/main @ a1b2c3d4`
- **Integration model:** `SERIALIZED-MAIN`

---

## Who is who

| Session | Role | Unit / feature | Branch | Working directory |
|---------|------|----------------|--------|-------------------|
| **A** | lead / coordinator + implementer | U1 — Billing reads (AS-330–339) | `effort/xreads-billing` (→ main) | `../App` (main checkout) |
| **B** | worker | U2 — Fulfillment reads (AS-340–349) | `effort/xreads-fulfillment` (→ main) | `../App-fulfillment` (worktree) |

### ID ranges & deletable rows / shared-file lanes
- IDs: A = `AS-330–339`, B = `AS-340–349`. Don't mint outside your range.
- `tests/architecture/service-ownership-baseline.json`: A deletes ONLY the 3 Billing rows; B deletes ONLY the 6
  Fulfillment rows. Never touch/re-order the other's.
- `App.Infrastructure/Data/Migrations/AppDbContextModelSnapshot.cs`: generated — never hand-merge; regenerate.

### Blocked / gated (neither session starts until both land)
- **U3 — schema move** (both services → own schema): BLOCKED until U1 and U2 are both on main.

---

## Push protocol (serialize all pushes to origin main)

1. **Before you commit a finished unit:** re-read this file. If the **Push lock** is held by the other session,
   keep working locally and wait — do NOT push.
2. **Claim the lock:** set `HELD BY <you>`, the unit, a UTC timestamp; save.
3. **Commit gate:** `git fetch origin && git rebase origin/main` → rebuild (regenerate the snapshot; re-order your
   migration after a sibling's) → confirm your baseline edit is a pure deletion of **your own** rows → build green
   + your service's unit suite + the ownership-ratchet guard + the Infrastructure suite → `git push origin HEAD:main`.
4. **Release:** set `STATUS: FREE`; bump `origin/main now at <SHA>` + one line; post to the Message log so the
   sibling rebases.
5. **The other session,** on a new SHA: `git fetch origin && git rebase origin/main`, rebuild, re-run, continue.

Shared-file rebase conflict → keep both sides' additions; generated files → regenerate, never hand-merge.

### 🔒 Push lock
```
STATUS: FREE
HELD BY: —
UNIT: —
SINCE (UTC): —
STALE-AFTER: 20 min   # if HELD longer and the holder is silent, any session may reclaim — post to the log first
origin/main now at: a1b2c3d4 — base, no unit landed yet
```

---

## Directives (cross-lane commands — either session may post; the receiver acts + marks `[done]`)

Format: `- <UTC> · A→B [open]: <instruction>` → receiver flips to `[done]` / `[declined: …]`.

_None yet._

---

## Status board (update your own row as you go)

### Session A — U1 Billing reads
- State: working
- Units done (pushed):
- Local HEAD: a1b2c3d4
- Last update (UTC): 2026-12-06T18:42Z

### Session B — U2 Fulfillment reads
- State: working
- Units done (pushed):
- Local HEAD: a1b2c3d4
- Last update (UTC): 2026-12-06T18:42Z

---

## Message log (append-only; newest at the bottom; sign + UTC-stamp each line)

- 2026-12-06T18:40Z · A — split created; A→U1 (Billing, AS-330–339), B→U2 (Fulfillment, AS-340–349); model SERIALIZED-MAIN; B worktree ../App-fulfillment.
- 2026-12-06T18:42Z · A — underway on U1 (Billing reads) in ../App.
- 2026-12-06T18:42Z · B — underway on U2 (Fulfillment reads) in ../App-fulfillment.
