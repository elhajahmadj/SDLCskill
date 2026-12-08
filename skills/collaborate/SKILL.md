---
name: collaborate
description: >-
  Automated multi-session parallel collaboration for a repo — lets two (or more) Claude sessions work
  different units of one body of work at the same time, safely, coordinated through a tracked
  multi-session-collab/ folder at the repo root. Two roles: Session A (lead/coordinator + implementer)
  splits the work (or assigns a separate feature), then AUTOMATICALLY writes Session B's execute-ready
  prompt into multi-session-collab/SessionBprompt.md (no copy-paste), a brief of its own lane into
  SessionATask.md, the live board + push lock into collaborate.md, and a SPLIT entry into log.md — then
  creates B's git worktree and tells the user to open Session B. Session B, invoked with "as session b",
  reads SessionBprompt.md directly as its task. Both sessions serialize writes with a push lock (or use
  branch-per-session + PR). Invoke when the user wants parallel/multi-session work, says "split this
  across sessions", "run two sessions on this", "as session a/b", or when sdlc-skill tackles a large
  parallelizable plan. Triggers: collaborate, multi-session, parallel sessions, as session a/b, worktree,
  multi-session-collab, collaborate.md, SessionBprompt.md, split the work, push lock, coordinate sessions.
---

# Collaborate — multiple sessions, one repo, in parallel (automated)

Run a body of work as **several sessions at once**, each in its own git **worktree**, coordinated through a
tracked **`multi-session-collab/`** folder at the repo root. This replaces the old single-root-`collaborate.md`
+ copy-paste-the-prompt workflow: **Session A writes Session B's prompt automatically**, and history persists.

Two roles — be clear which you are (detected from the invocation words):

- **Session A — lead / coordinator (and implementer).** The invocation asks to **split / parallelize /
  collaborate**, says **"as session a"** / "lead", or asks A to **"assign a feature to Session B."** A plans
  the split, writes the channel files, creates B's worktree, then runs the normal lifecycle on **its own** lane.
- **Session B — worker.** The invocation contains **"as session b"** / "session b" / "follower". B's FIRST
  action is to read `multi-session-collab/SessionBprompt.md` — **that file IS its task** (no copy-paste) — then
  work its lane.
- **No role and no split request** ⇒ this isn't a collaboration run; use `sdlc-skill` normally.

## The channel — `multi-session-collab/` at the MAIN checkout

The folder holds four **working files** plus a tracked `README.md`:

| File | Tracked? | Purpose |
|------|----------|---------|
| `README.md` | ✅ committed | Doc + **the idle templates** used to self-bootstrap the working files. |
| `collaborate.md` | ignored (local) | Live board: who-is-who, status rows, **Directives**, the **push lock**, append-only message log. |
| `SessionBprompt.md` | ignored (local) | **B's execute-ready prompt**, written by A. Cleared to idle when the split retires. |
| `SessionATask.md` | ignored (local) | Brief of **A's own lane**, so B has context. Cleared to idle when the split retires. |
| `log.md` | ignored (local) | **Append-only history** of every split (SPLIT/DONE lines). **Never cleared.** |

Only `README.md` ships in git; the four working files are per-machine coordination scratch (add them to
`.gitignore`), so they never cause commit churn or merge conflicts.

**Session B often runs in a separate worktree**, so always resolve the folder to the **main worktree** — never a
relative path — so both sessions hit the SAME files:

```bash
# The channel lives in the primary (main) checkout, even when you are in a worktree:
COLLAB="$(git worktree list --porcelain | sed -n '1s/^worktree //p')/multi-session-collab"
```

### Self-bootstrap (run before using any channel file)
Only `README.md` ships in git. On a fresh clone — or if the local scratch was deleted — the folder and/or the
four working files may be absent. If `$COLLAB` (the folder) is missing, create it. Then, for **each** of the four
working files that is missing, create it by copying its idle template **verbatim** from the **"Idle templates"**
section of `multi-session-collab/README.md` (which is always present in git). **Only create missing files** — never
overwrite a file that already holds live split state, and `log.md`, once present, is append-only and never recreated.

If the repo has **no** `multi-session-collab/README.md` at all (this skill's first use in the project),
Session A creates the folder and copies **`references/multi-session-collab.README.md`** (beside this skill) to
`<repo root>/multi-session-collab/README.md`, then bootstraps the four working files from its idle templates.
**Commit the `README.md`** (and the `.gitignore` entry for the working files) so every worktree sees the channel.

## The two integration models (pick one per effort)

- **SERIALIZED-MAIN** — every session pushes to the shared main branch, serialized by a **push lock** in
  `collaborate.md`. Simple, live shared main; the bottleneck is one-push-at-a-time, and a crashed holder can
  leave a **stale lock** (reclaim after the stale window, posting to the log first).
- **BRANCH-PR** — each session works its own branch and integrates via **pull request**. No shared-main race,
  reviewable; merge order follows unit dependencies. Heavier, no "live main".

Default to **BRANCH-PR** when the sessions are unattended or the repo has branch protection; use
**SERIALIZED-MAIN** when a human is watching and wants changes landing on main continuously.

---

## Session A — coordinator (and implementer)

As the FIRST action on run, **before** starting the normal lifecycle on your own lane:

1. **Form the two lanes.** Two ways:
   - **Split one body of work** into two **independent units with disjoint file sets** (use the
     `work-splitter` agent — it decomposes a plan and verifies no file overlap). Each unit gets a scope, the
     exact files/dirs it may touch, its dependencies (unit ordering), and the tests it owns. Work that can't be
     cleanly separated is **sequential, not parallel** — mark the dependency instead of forcing a split.
   - **Assign a separate, independent feature** to B (cleanest split — usually little or no shared surface).
     When the invocation says *"assign a feature to Session B"*, or A is already working its own feature and B
     just needs an independent lane, pick a **dependency-free, self-contained** item for B from the plan/backlog.
   Either way, assign **non-overlapping ID ranges** (e.g. A `AS-330–339`, B `AS-340+`; same for migrations,
   event names, any shared numbering) and list the **shared files** + each session's own deletable rows.

2. **Write `$COLLAB/SessionBprompt.md`** — B's **execute-ready** prompt, to the `planning-skill`/`prompt-skill`
   quality bar so B runs it with no extra context: goal · why · exact files to **look at** + **touch**
   (backend/web/mobile/API/DB/tests) · step-by-step · test plan across layers · acceptance criteria · the
   **branch + worktree** B must use · the **ID range** B owns · the **shared files** B may edit (own rows only) ·
   the push-lock reminder. If an existing plan/prompt already specifies the feature, write a **thin wrapper**
   pointing B to it ("execute `<plan/prompt id>`, reading its plan first") plus only the collab specifics on top
   — don't duplicate the full spec B can read in its own worktree.

3. **Write `$COLLAB/SessionATask.md`** — a short brief of **your own** lane (what you're building, which
   files/areas you own, what B should avoid or coordinate on), so B has situational awareness of the other half.

4. **Structure `$COLLAB/collaborate.md`** — the "Who is who" table, the ID ranges, the shared-file list +
   deletable rows, the chosen **integration model**, the **push lock** (`FREE`), an empty **`## Directives`**
   block, the blocked/gated finale ("neither session starts it"), and the status board. Seed the message log.

5. **Append a `SPLIT` line to `$COLLAB/log.md`** (UTC-stamped): `A=<lane> ⇄ B=<lane>` + one line on the division.

6. **Create B's worktree** (`git worktree add ../<repo>-b -b <branch> <base>`), record its path + branch in
   `collaborate.md` and `SessionBprompt.md`, and **tell the user**: *"Open Session B in that worktree and run
   `collaborate as session b`."* (You don't spawn B — the user opens it.)

7. Then run the **normal `sdlc-skill` lifecycle on YOUR lane**, landing each slice through the integration model.

## Session B — worker

Resolve `$COLLAB`, **read `SessionBprompt.md` (your task)** + `SessionATask.md` + `collaborate.md` for context,
post to the message log that you're underway, set your status row to `working`, then work **your** lane in **your**
worktree as a normal `sdlc-skill` cycle (plan → build → tests → review-loop → docs). **Update only your own status
row and append to the message log — never restructure the board**, never clear another session's files. Stay inside
your unit's file set; touch a shared file **only** per its ownership rule, editing **only your own rows**.

## Mid-run coordination — Directives + Watch mode

Two mechanisms let the lanes steer each other **while both are still working**, and keep a session alive instead
of ending its turn when it runs dry.

**Directives (cross-lane commands).** `collaborate.md` carries a **`## Directives`** block. Either session may
post a signed, UTC-stamped command for the other — `A→B [open] <UTC>: stop touching PaymentService, I'm taking
it` / `B→A [open] <UTC>: also add the missing null-check in RideService`. Rules:
- A directive is **advisory and additive**, exactly like the push lock: it does **not** override the invariants —
  the receiver still edits only its own rows and still serializes pushes. It's a request ("please stop / also-do /
  pause / resume / take-over"), never a licence to touch the other lane's files.
- The **receiver** picks up directives on its next board re-read (before a commit/push, **or when a watch-recheck
  fires**), does what it can, **marks the line `[done]`** (or `[declined: <reason>]`), and acks in the message
  log. The **sender never edits the receiver's status row** — it posts and waits for the ack.
- Keep each directive short and specific (name the file/seam). A disagreement goes to the message log, not a
  tug-of-war on the board.

**Watch mode — don't end your turn while the other lane is still open.** A session that finishes its lane (or
blocks waiting on the other) while the split is **not** yet retired must **not** just stop — a stopped turn can't
be nudged, and open directives would never be seen. Instead:
1. Re-read `collaborate.md`. Act on any **open directive** addressed to you; if integration is free and you have a
   finished, green slice, land it.
2. If there's nothing to do **but the other lane is still active** (no `DONE·<other>` in `log.md`, board not
   IDLE), **enter watch mode**: schedule a recheck with `ScheduleWakeup` (dynamic `/loop`) instead of ending the
   turn. On each wake, re-read the board and repeat from step 1.
3. **Interval — mind the token cost.** Each recheck is a fresh turn that re-reads context. Keep polls **under
   ~5 min** while actively expecting a hand-off (the prompt cache stays warm); use a **longer interval
   (≥10 min)** when merely idling for the other lane to finish. Don't tight-loop for something that changes on
   the scale of minutes.
4. **Stop conditions (always cap it).** Leave watch mode and end the turn when **any** holds: the other lane
   posts `DONE·<other>` / the board goes IDLE; a directive tells you to stop; the user says the collaboration is
   over; or you hit a sane recheck cap (default **~6 rechecks or ~1h** wall-clock). On stop, post a clear line so
   it reads as a deliberate pause, not a crash.

Watch mode is what makes directives land mid-run: the recheck is the moment the receiver re-reads the board. A
session with real work left never enters it — it just keeps working.

## Push protocol — the commit gate (both sessions, serialized)

Both sessions share the remote and may overlap on shared files, so pushes are serialized.

**SERIALIZED-MAIN:**
1. **Before committing a finished unit, re-read `collaborate.md`.** If the **Push lock** is HELD by the other
   session, keep working locally and **wait** — do not push.
2. **Claim the lock:** set `STATUS: HELD BY <you>`, the unit, a UTC timestamp; **save**.
3. **Run the commit gate while holding the lock:**
   - `git fetch <remote> && git rebase <remote>/<main>`
   - **rebuild** so any generated file regenerates on top of what the other session landed (ORM snapshot,
     lockfile, codegen); if a sibling migration/codegen landed, **delete yours and re-add it so it sorts last**
   - confirm your shared-file edits are **pure additions / your-own-row deletions**
   - **build green + run your unit's tests + the project's architecture/guard tests** (ownership-ratchet / lint /
     any eval suite the project defines)
   - **only then** `git push <remote> HEAD:<main>`
4. **Release the lock:** set `STATUS: FREE`, update `origin/main now at: <new SHA> + one line`, and **post to the
   message log** telling the other session to rebase.
5. The other session, seeing a new SHA, runs `git fetch && git rebase` at its next safe point, rebuilds, re-runs
   its suites, continues.

The lock is **advisory** (just text) — it works because both sessions honor the re-read-before-push rule. A stale
lock (holder silent past the stale window) may be reclaimed — **post "reclaiming stale lock held by X since
<ts>" first**, then claim.

**BRANCH-PR:** work your `<branch>`, commit normally; when green, `git fetch && git rebase <remote>/<main>`,
rebuild/regenerate, run tests, `git push <remote> <branch>`, open a PR (`gh pr create`), note the PR link in your
row + the log. Merge order follows the Units dependency column; a session whose unit depends on another waits for
that PR to merge, then rebases.

### Conflict resolution by file type (either model)
- **Shared docs / registries / catalogs** (additive, disjoint) → **keep both sides'** additions.
- **Baseline / ownership files** → keep whatever rows remain after each side deleted only its own.
- **Generated files** (ORM snapshots, lockfiles, codegen, generated docs) → **never hand-merge.** Abort that
  file's merge and **regenerate** it from the merged source (rebuild / re-run the generator).
- **Migrations / ordered codegen** → if both added one, re-add yours on top so it **sorts after** the sibling's.

**Stuck-rebase recovery.** If `git rebase --continue` misfires but `git ls-files -u` shows **no actual
conflicts**: `git commit --no-edit`, then `git rebase --quit`, re-point your branch `git checkout -B <branch>`,
and restore any generated dirs you don't want touched. **Don't force-push to fix a tangle** — write it in the log.

## Retiring a split (clearing the files)

- When a session's lane lands, it appends a `DONE·A` / `DONE·B` line (with the commit SHA) to `$COLLAB/log.md`.
- When the whole split is finished (both lanes landed, or the user says the collaboration is over),
  **Session A clears `SessionBprompt.md` and `SessionATask.md` back to their idle templates** and resets the
  `collaborate.md` board to IDLE. **`log.md` is NEVER cleared** — it is the durable history.

## The five invariants (what makes it work)

1. **The channel folder is the only means of coordination** — if it's not written + saved, the other session
   can't see it.
2. **Re-read `collaborate.md` before every commit and push** (and on every watch-recheck) — the shared clock.
3. **Only one pusher at a time** — the lock / PR gate, honored voluntarily.
4. **Edit shared files as only your own additions/rows** — never touch the other's.
5. **Regenerate generated files, keep-both on docs, never hand-merge** — makes every rebase mechanical.

## Guardrails

- **Never edit another session's worktree** or its rows in a shared file.
- **Never weaken or skip the commit gate** to push faster; a red build/test never lands on main.
- **Keep the user's running environment untouched** (isolated build outputs, spare ports, your own processes
  only) — a sibling may be running the app.
- **Decompose only what's genuinely separable.** Overlapping units aren't parallel; make them sequential.

## Relationship to the rest of the workflow

This skill wraps `sdlc-skill`, it doesn't replace it: each session still runs the full lifecycle for its lane.
`planning-skill` should write large plans with a **Parallelization** section (disjoint units + shared-file
ownership) so Session A's split is a lookup, not a fresh analysis. The `work-splitter` agent does the
disjointness analysis when one feature is split across sessions; two separate features as the two lanes need no
splitter. `multi-session-collab/` is the running coordination state. See a worked example in
[`examples/parallel-effort/`](../../examples/parallel-effort/).
