# multi-session-collab

The automated coordination channel for two Claude Code sessions splitting work in parallel through the
**`collaborate`** skill. The `collaborate` skill copies this `README.md` into `<repo root>/multi-session-collab/`
on first use, then creates the four working files from the **Idle templates** below. This folder replaces the old
single-root `collaborate.md` + copy-paste-the-prompt workflow.

## The files

| File | Tracked? | Lifecycle |
|------|----------|-----------|
| `README.md` | ✅ committed | This doc. |
| `collaborate.md` | ignored (local) | The live board: who-is-who, status rows, **Directives**, the **push lock**, and the append-only message log. Created/structured by Session A; both sessions read it before every commit/push. |
| `SessionBprompt.md` | ignored (local) | The **execute-ready prompt for Session B**, written automatically by Session A when it splits the work. Session B reads it directly — no copy-paste. **Cleared to idle when the split is done.** |
| `SessionATask.md` | ignored (local) | A **brief of Session A's own in-progress work**, so Session B has context on what the other lane is doing. Written by Session A; **cleared to idle when the split is done.** |
| `log.md` | ignored (local) | **Append-only history** of every split: who worked on what, with date/time stamps. **Never cleared** — it is the durable record. |

Only `README.md` is committed. The four working files are per-machine coordination scratch (add them to the repo
`.gitignore`), so they never create commit churn or merge conflicts. A fresh clone has only this README; the skill
creates the working files on the first collaboration run.

Add this to the repo `.gitignore`:

```gitignore
multi-session-collab/*
!multi-session-collab/README.md
```

## How it works

1. **Session A (the lead session)** runs `collaborate` with the work to split (or a feature to assign to B). The
   skill plans the split, writes B's execute-ready prompt into `SessionBprompt.md`, a brief of its own lane into
   `SessionATask.md`, structures `collaborate.md` (status board + push lock + directives), and appends a SPLIT
   entry to `log.md`. It then creates B's worktree and tells you to open Session B.
2. **Session B** runs `collaborate as session b`. From those words it knows it is Session B and reads its task
   straight from `SessionBprompt.md` (and `SessionATask.md` / `collaborate.md` for context).
3. Both sessions implement their lane through the full `sdlc-skill` lifecycle, serializing pushes to the named
   remote with the **push lock** in `collaborate.md` (or branch-per-session + PR).
4. When a split is finished, the skill **clears `SessionBprompt.md` and `SessionATask.md` to their idle state**
   and appends a completion line to `log.md`. `log.md` is kept for history.

## Cross-worktree note

Session B frequently runs in a separate git worktree. The skill always resolves this folder to the **main
checkout** (`git worktree list` → the first/primary entry), so both sessions use the *same* `multi-session-collab/`
regardless of which working directory each is in.

## Self-bootstrap

Only this `README.md` ships in git. The four working files are recreated **by the skill at runtime**: when
`collaborate` engages a session role and finds the folder (or any of the four files) missing — e.g. on a fresh
clone, or after someone deleted the local scratch — it **creates the folder and writes each missing file from its
idle template below.** So a clone that has only this README is enough. Create the folder before writing into it,
and only create files that are missing (never overwrite a file that already holds live split state).

## Idle templates (source of truth for self-bootstrap)

The literal idle content of each working file. The skill copies these verbatim when bootstrapping, and resets
`collaborate.md` / `SessionBprompt.md` / `SessionATask.md` back to these when a split is retired. `log.md` is
written from its template **only when absent** — it is append-only and **never reset**.

### `collaborate.md`

````markdown
# Multi-session collaboration board

**Shared channel for two Claude Code sessions (A = lead/coordinator, B = worker) splitting work in parallel.**
Append to the **Message log** to talk; post cross-lane commands in **Directives**; update your own row in the
**Status board**; obey the **Push protocol**. Re-read this whole file (1) when you start, (2) before every
`git commit`, (3) before every `git push`, (4) whenever you finish a unit, and (5) when a watch-mode recheck
fires. It is the only channel between the sessions — the other cannot see your terminal.

> **IDLE** — no active split. Session A re-structures this board (and writes `SessionBprompt.md` +
> `SessionATask.md`) when it next splits work via the `collaborate` skill.

Last structural edit: — (none yet)

---

## Effort

- **Goal:** — (none yet)
- **Base:** `<remote>/<main> @ <SHA>`
- **Integration model:** `SERIALIZED-MAIN`   <!-- or BRANCH-PR — set once, see the Push protocol -->

---

## Who is who

| Session | Role | Unit / feature | Branch | Working directory |
|---------|------|----------------|--------|-------------------|
| **A** | lead / coordinator + implementer | — | — | — |
| **B** | worker | — | — | — |

### ID ranges & deletable rows / shared-file lanes
_None yet — Session A fills this when it splits the work (non-overlapping ID ranges; each session's own
baseline rows; the shared files each may touch)._

### Blocked / gated (neither session starts until both land)
_None yet._

---

## Push protocol (serialize all pushes to the named remote)

The remote is shared and the two lanes may overlap, so **only one session pushes at a time.** Use the lock below.

1. **Before you commit a finished unit:** re-read this file. If the **Push lock** is held by the other session,
   keep working locally and wait — do NOT push.
2. **Claim the lock:** edit the **Push lock** block to `HELD BY <you>` with the unit + a UTC timestamp, and save.
3. **Run the commit gate:** `git fetch <remote> && git rebase <remote>/<main>` → rebuild so generated files
   regenerate on your changes → confirm any shared-file edit is only your own rows → build + your unit's tests +
   the project's architecture/guard tests → only then `git push <remote> HEAD:<main>`.
4. **Release the lock:** set the **Push lock** back to `FREE`, bump "origin/main now at" with your new commit SHA
   + one line of what landed, and post to the **Message log** so the other session rebases.
5. **The other session,** on seeing a new SHA: `git fetch <remote> && git rebase <remote>/<main>` at its next safe
   point, rebuild, re-run the suites, continue.

Resolve a shared-file rebase conflict by **keeping both sides' additions**; for generated files (ORM snapshot,
lockfile, codegen, generated docs) abort the hand-merge and regenerate. If stuck, write it in the Message log.

_(BRANCH-PR alternative: each session works its own branch and integrates via `gh pr create`; merge order follows
unit dependencies; no push lock.)_

### 🔒 Push lock
```
STATUS: FREE
HELD BY: —
UNIT: —
SINCE (UTC): —
STALE-AFTER: 20 min   # if HELD longer and the holder is silent, any session may reclaim — post to the log first
origin/main now at: — (no active split)
```

---

## Directives (cross-lane commands — either session may post; the receiver acts + marks `[done]`)

Post a signed, UTC-stamped command for the **other** session here: stop touching a file, also-fix something,
pause, resume, or take something over. A directive is **advisory and additive** — it does NOT override the push
lock or the "edit only your own rows" rule; it's a request, not a licence to edit the other lane's files. The
receiver picks it up on its next re-read (before a commit/push, or when a watch-mode recheck fires), does what it
can, marks the line `[done]` or `[declined: <reason>]`, and acks in the Message log. The sender never edits the
receiver's status row.

Format: `- <UTC> · A→B [open]: <instruction>` → receiver flips to `[done]` / `[declined: …]`.

_None yet._

---

## Status board (update your own row as you go)

### Session A — —
- State: idle
- Units done (pushed):
- Local HEAD:
- Last update (UTC):

### Session B — —
- State: idle
- Units done (pushed):
- Local HEAD:
- Last update (UTC):

---

## Message log (append-only; newest at the bottom; sign + UTC-stamp each line)
````

### `SessionBprompt.md`

````markdown
# Session B prompt

> **IDLE — no active Session B task.**
>
> When Session A splits work via the `collaborate` skill, it writes Session B's complete, execute-ready prompt
> here (goal · why · exact files to look at + touch · step-by-step · test plan · acceptance criteria · the
> branch/worktree to use · the ID range B owns · the shared files B may touch). Session B, invoked with
> `collaborate as session b`, reads this file directly as its task — no copy-paste.
>
> This file is **cleared back to this idle state** when the split is finished.
````

### `SessionATask.md`

````markdown
# Session A task (context for Session B)

> **IDLE — no active split.**
>
> When Session A splits work, it writes a **brief of its own lane** here — what Session A is working on, which
> files/areas it owns, and anything Session B should avoid or coordinate on — so Session B has context on the
> other half of the split without reading Session A's whole plan. Session B reads this for situational awareness;
> its actual task is in `SessionBprompt.md`.
>
> This file is **cleared back to this idle state** when the split is finished.
````

### `log.md`

````markdown
# Multi-session collaboration log

Append-only history of every parallel split coordinated through the `collaborate` skill. **Never cleared.**
Session A appends a `SPLIT` line when it divides the work; each session appends a `DONE` line when its lane lands
(with the commit SHA). Newest entries at the bottom. Sign each line with the session + a UTC timestamp.

Format:
```
- <UTC> · SPLIT  · A=<feature/unit> ⇄ B=<feature/unit> — <one line on how the work was divided>
- <UTC> · DONE·A · <feature/unit> landed @<sha> — <one line>
- <UTC> · DONE·B · <feature/unit> landed @<sha> — <one line>
```

---

<!-- entries below -->
````
