---
name: collaborate
description: >-
  Multi-session parallel collaboration for a repo — lets several Claude sessions work different units of
  one feature at the same time, safely. Two modes: COORDINATOR (split a plan into disjoint units via the
  work-splitter agent, create a git worktree per session, create/seed collaborate.md at the repo root,
  and emit a ready-to-run kickoff prompt per session) and PARTICIPANT (a session running its own unit:
  read collaborate.md, follow the push/commit gate, claim/release the push lock or open a PR, keep its
  status row + message log current). Supports two integration models (SERIALIZED-MAIN with a push lock,
  or BRANCH-PR). Invoke when the user wants parallel/multi-session work, "split this across sessions",
  "run two sessions on this", "set up collaborate.md", or when sdlc-skill tackles a large parallelizable
  plan. Triggers: collaborate, multi-session, parallel sessions, worktree, collaborate.md, split the
  work, push lock, two sessions, coordinate sessions.
---

# Collaborate — multiple sessions, one repo, in parallel

Run a large piece of work as **several sessions at once**, each in its own git **worktree**, coordinated
through a shared **`collaborate.md`** at the repo root. This skill has two modes — be clear which you are:

- **COORDINATOR** — you are setting up the parallel effort (split the plan, make worktrees, write
  `collaborate.md`, emit per-session kickoff prompts). Usually run once, up front.
- **PARTICIPANT** — you are one session executing one unit. You run the normal `sdlc-skill` cycle for your
  unit **plus** the collaboration protocol (read `collaborate.md`, obey the commit gate, use the lock/PR,
  keep the board + log current).

> `collaborate.md` lives at the **repo root**. If it doesn't exist (existing project, or first parallel
> effort), the **COORDINATOR creates it** from `references/collaborate.template.md` beside this skill.

## The two integration models (pick one per effort)

- **SERIALIZED-MAIN** — every session pushes to `origin main`, serialized by a **push lock** in
  `collaborate.md`. Simple, live shared main; the bottleneck is one-push-at-a-time, and a crashed holder
  can leave a **stale lock** (reclaim after `STALE-AFTER`, posting to the log first).
- **BRANCH-PR** — each session works its own branch and integrates via **pull request**. No shared-main
  race, reviewable; merge order follows unit dependencies. Heavier, no "live main".

Default to **BRANCH-PR** when the sessions are unattended or the repo has branch protection; use
**SERIALIZED-MAIN** when a human is watching and wants changes landing on `main` continuously.

---

## COORDINATOR mode — set up the effort

### 1. Pick the work and split it
Start from a plan in `docs/plans.md` (or the user's described feature). Invoke the **`work-splitter`**
agent to decompose it into **independent units with disjoint file sets**. The split MUST yield:
- Per unit: a scope, the **exact files/dirs it may touch**, its dependencies (unit ordering), and the
  tests it owns.
- A **shared-file ownership map** for any file two units must both touch (e.g. a shared registry/json, a
  generated snapshot/lockfile) with the per-session rule.
- Verification that **no two parallel units' file sets overlap** (except shared files governed by the
  ownership rule). If they can't be made disjoint, those units are **sequential, not parallel** — mark the
  dependency instead of forcing a split.

Do not parallelize work that can't be cleanly separated. Two or three units is the sweet spot.

### 2. Create a worktree per session
For each session that will run concurrently (keep the first on the main checkout if you like):
```
git worktree add <path-sibling-to-repo> -b <branch> origin/main
```
Use sibling paths (e.g. `../repo-b`) and short branch names tied to the unit. Record each in the Sessions
table of `collaborate.md`. (For SERIALIZED-MAIN the branch is a staging branch they push from to `main`;
for BRANCH-PR it's the PR branch.)

### 3. Create `collaborate.md`
Copy `references/collaborate.template.md` to `<repo root>/collaborate.md` and fill in: the effort goal
(+ plan id), base `origin/main @ <SHA>`, the chosen integration model, the Sessions/worktree rows, the
Units table (from the split), and the Shared-file ownership map. Leave the push lock `FREE` and seed the
message log. **Commit `collaborate.md`** so every worktree/session sees it (`git add collaborate.md`).

### 4. Emit a kickoff prompt per session
For each unit, produce a self-contained prompt the user pastes into that session. It must state: the
worktree path + branch (and "work ONLY there"), "run `sdlc-skill` and execute `<plan/unit id>` — read its
plan first", the unit's scope and **hard shared-file boundaries**, the integration model, and "read
`collaborate.md` in full now and re-read before every commit/push; follow its commit gate; post to the
message log that you're underway." Include the commit trailer/push target the project uses.

Hand the prompts to the user (you don't spawn the other sessions — the user opens them). Then stop; the
participants take over.

---

## PARTICIPANT mode — execute your unit

You were given a worktree, a branch, and a unit. **Work only in your worktree directory.**

1. **Read `collaborate.md` in full.** Note the integration model, your unit's scope + shared-file rules,
   the push protocol, and the current board/lock state. **Post to the message log** that you're underway
   and set your Sessions-row State to `working`.
2. **Do the work** as a normal `sdlc-skill` cycle for your unit (plan → build → tests → review-loop →
   docs). Stay inside your unit's file set; touch a shared file **only** per its ownership rule, editing
   **only your own rows**. Never hand-merge a generated file — regenerate it.
3. **Before every commit and every push, RE-READ `collaborate.md`** (it changes as siblings push).
4. **Integrate** per the model:
   - **SERIALIZED-MAIN:** if the push lock is HELD by someone else, keep working and wait. Else claim it
     (STATUS: HELD BY you, unit, UTC), run the **commit gate** → `git fetch origin && git rebase
     origin/main` → rebuild + regenerate generated files (re-order your migration/codegen after a
     sibling's so it sorts last) → confirm your shared-file edit is a pure change to **your own** rows →
     build green + run your unit's tests + the ownership/ratchet guard + the relevant suite → `git push
     origin HEAD:main` → release the lock (STATUS: FREE), update "origin/main now at `<SHA>`", and post to
     the log so siblings rebase.
   - **BRANCH-PR:** rebase on `origin/main`, rebuild/regenerate, test, `git push origin <branch>`, open a
     PR (`gh pr create`), and note the PR link in your row + the log. Wait on dependency-ordered merges.
5. **Update your board row** at each transition (working → gating → pushing → working; or → done).
6. **Blocked?** If your unit depends on a sibling's unit that hasn't landed, set State `blocked`, post why,
   and do what you can locally until it lands, then rebase.
7. **Done:** set your row `done`, post a final log entry, and (SERIALIZED-MAIN) make sure the lock is FREE.

## Guardrails (both modes)

- **Never edit another session's worktree** or its rows in a shared file.
- **Never hand-merge generated files** (snapshots, lockfiles, codegen) — rebuild/regenerate after a rebase.
- **Never weaken or skip the commit gate** to push faster; a red build/test never gets pushed to `main`.
- **Cooperative lock, not a mutex:** honor it; handle a stale lock by the reclaim rule (post first). Keep
  the window between claim and release short.
- **Keep the user's running environment untouched** (isolated build outputs, spare ports, your own
  processes only) — a sibling may be running the app.
- **Decompose only what's genuinely separable.** Overlapping units aren't parallel; make them sequential.

## Relationship to the rest of the workflow

This skill wraps `sdlc-skill`, it doesn't replace it: each participant still runs the full lifecycle for
its unit. `planning-skill` should write large plans with a **Parallelization** section (disjoint units +
shared-file ownership) so COORDINATOR setup is a lookup, not a fresh analysis. The `work-splitter` agent
does the disjointness analysis; `collaborate.md` is the running coordination state.
