# Kickoff prompts (one per session)

These are the self-contained prompts the COORDINATOR emits for the user to paste into each session. Each
session runs the normal `sdlc-skill` lifecycle for its unit in `collaborate` PARTICIPANT mode.

---

## Session A — paste into session A

> You are **Session A** in a two-session parallel effort on this repo. Your git **worktree** is at
> `../App-billing` on branch `effort/xreads-billing` (from `origin/main @ a1b2c3d4`). **Work only in that
> directory** — Session B is working `../App-fulfillment` at the same time; do not cd into or edit it.
>
> Run **`sdlc-skill`** and execute **`P-ELIMINATE-XREADS` unit U1 (Billing reads)**. First read the plan
> in `docs/plans.md` (it's the source of truth for scope), then work in **`collaborate` PARTICIPANT
> mode**.
>
> **Your scope (U1):** eliminate Billing's 3 cross-service reads (`ICustomerReader`, `IPlanCatalogReader`,
> `IPaymentMethodReader`) — replace each with a Billing-owned read model fed by events (+ owner-side
> backfill where no snapshot exists), then drop the seam. **Backend-only.** If an API contract would turn
> async, STOP and record a decision. One full SDLC cycle + review-loop + one commit per seam.
>
> **Hard shared-file boundaries (two sessions share files):**
> - In `tests/architecture/service-ownership-baseline.json`, delete **only your 3 Billing rows**. Never
>   touch, re-order, or resurrect Session B's 6 Fulfillment rows.
> - Never hand-merge `AppDbContextModelSnapshot.cs`. After any rebase, rebuild and let EF regenerate it;
>   if a sibling migration landed, delete yours and re-add it on top so it sorts last.
> - Unit **U3 (schema move)** is BLOCKED until both of us finish — do not start it.
>
> **Coordination:** read **`collaborate.md`** (repo root) in full **now**, and re-read it before every
> commit and every push. Integration model is **SERIALIZED-MAIN** — both sessions push to `origin main`,
> serialized by the 🔒 push lock. Before pushing: claim the lock, run the commit gate (fetch → rebase
> origin/main → rebuild/regenerate snapshot → confirm your baseline edit is a pure deletion of your own
> rows → build green + Billing unit suite + ownership-ratchet + Infrastructure suite), push
> `HEAD:main`, then release the lock, update "origin/main now at <SHA>", and post to the message log so B
> rebases. If the lock is held by B, keep working and wait. **Post to the message log now** confirming
> you're underway, and keep your Session A row on the status board current. Commit trailer:
> `Co-Authored-By: <model> <noreply@anthropic.com>`. Push to `origin main`.

---

## Session B — paste into session B

> You are **Session B** in a two-session parallel effort on this repo. Your git **worktree** is at
> `../App-fulfillment` on branch `effort/xreads-fulfillment` (from `origin/main @ a1b2c3d4`). **Work only
> in that directory** — Session A is working `../App-billing` at the same time; do not cd into or edit it.
>
> Run **`sdlc-skill`** and execute **`P-ELIMINATE-XREADS` unit U2 (Fulfillment reads)**. First read the
> plan in `docs/plans.md`, then work in **`collaborate` PARTICIPANT mode**.
>
> **Your scope (U2):** eliminate Fulfillment's 6 cross-service reads — replace each with a
> Fulfillment-owned read model fed by events (+ owner-side backfill), then drop the seam. **Backend-only.**
> If an API contract would turn async, STOP and record a decision. One full SDLC cycle + review-loop + one
> commit per seam.
>
> **Hard shared-file boundaries:**
> - In `tests/architecture/service-ownership-baseline.json`, delete **only your 6 Fulfillment rows**.
>   Never touch, re-order, or resurrect Session A's 3 Billing rows.
> - Never hand-merge `AppDbContextModelSnapshot.cs` — rebuild and let EF regenerate it after a rebase;
>   re-order your migration after a sibling's so it sorts last.
> - Unit **U3 (schema move)** is BLOCKED until both of us finish — do not start it.
>
> **Coordination:** read **`collaborate.md`** (repo root) in full **now**, re-read before every commit and
> push. Model is **SERIALIZED-MAIN** — claim the 🔒 push lock, run the commit gate (fetch → rebase →
> rebuild/regenerate → confirm your baseline edit is a pure deletion of your own rows → build green +
> Fulfillment unit suite + ownership-ratchet + Infrastructure suite) → push `HEAD:main` → release the
> lock, update "origin/main now at <SHA>", post to the log. If the lock is held by A, keep working and
> wait. **Post to the message log now** confirming you're underway; keep your Session B row current.
> Commit trailer: `Co-Authored-By: <model> <noreply@anthropic.com>`. Push to `origin main`.

---

> **Note on `<model>` in the trailer:** replace with the model actually doing the work (per the project's
> attribution convention). The prompts are otherwise ready to paste as-is.
