---
name: sdlc-skill
description: >-
  Master SDLC orchestration skill — the conductor for ALL software development on a project. Invoke it
  whenever the user requests: a new project, or new/add/create/implement/update/modify/enhance a
  feature, fix a bug/issue, refactor code, change or remove functionality, add support for something,
  or update application behavior. For a greenfield (empty) workspace it first scaffolds the whole
  project via project-scaffold; for an existing one it sequences every development skill through the
  full lifecycle (scope triage → requirements → backend → frontend → mobile → UI/UX → security →
  unit/API/UI testing → review → documentation → commit) so every change is correct, tested,
  documented, maintainable and production-ready. It does not replace other skills; it sequences them
  and enforces full-application impact analysis. Apply automatically to development requests unless
  the user explicitly overrides it. Triggers: new project, scaffold/bootstrap, new/add/implement/
  update/modify/enhance feature, fix bug, fix issue, refactor, change or remove functionality, add
  support for, update behavior, work on F-### / AS-###, run plan F-### / D-###.
---

# SDLC Skill — the conductor

This is the **master orchestration skill** for all software development on a project. It conducts the
whole engineering lifecycle and delegates each phase to a specialized skill. It does **not** replace
those skills — it ensures every change (and every new project) follows the complete lifecycle and all
project standards. Apply automatically unless the user explicitly overrides it.

> **Naming.** `App` is a **placeholder** for the real project name chosen at init (PascalCase for .NET
> namespaces — `App.Service.Identity`, `AppDbContext`, `App.sln` — kebab-case for folders). Substitute
> the real name everywhere.

## Primary goal

Every change is correct, consistent, tested, documented, maintainable, architecturally sound, and
production-ready. Every feature or bug fix considers **Backend, Frontend, Mobile, UI/UX, Security,
Testing, Documentation, and Final Code Review** — every area is considered; an area the change has no
surface in is recorded as N/A with a reason (Step 0), never silently ignored.

## Before you start — tooling check (run EVERY time, before Mode detection)

**graphify-first for codebase lookups — and auto-install it if missing.** graphify is the default way to
answer any codebase / architecture / impact question (`graphify query`, `graphify explain`,
`graphify path`) before reaching for grep/Read.

1. **Check:** is the `graphify` CLI available (`graphify --help`)?
2. **If not installed, install it automatically** (don't just fall back to grep):
   - Ensure `uv` is present (`uv --version`). If missing, install it: Windows `winget install --id
     astral-sh.uv -e` (or `powershell -c "irm https://astral.sh/uv/install.ps1 | iex"`); macOS/Linux
     `curl -LsSf https://astral.sh/uv/install.sh | sh`.
   - Install graphify: **`uv tool install graphifyy`** (the PyPI package is `graphifyy`; the CLI is
     `graphify`). Re-check `graphify --help`.
   - If installation genuinely can't proceed (no network / no install rights), say so once and fall back
     to grep/Read for this session.
3. **Build/refresh the graph** for the project if absent or stale: `graphify install --project` (first
   time) or `graphify update .` (incremental, AST-only, no API cost; no-op if not installed). The graph
   lives in `graphify-out/` (git-ignored).
4. **Use it** as the default for codebase questions across every phase; fall back to grep/Read only for a
   single known-file lookup or if step 2 couldn't install it.

## Mode detection — new project vs existing (run FIRST)

Decide whether this is a **greenfield** workspace or an **existing** project:

- **Greenfield** = no solution/app yet (empty repo, no `*.sln`, no `src/`). → **Invoke
  `project-scaffold` first.** It gathers the project name, initial services, platforms, and the
  **brand (colors + fonts)**, then generates the full skeleton — backend microservices + gateway +
  Aspire AppHost, Angular web app, Expo/React Native mobile app, every test project, the design-tokens
  source of truth, and the documentation set — and verifies it builds and runs. Only once the skeleton
  is green do you proceed to feature work below. Do **not** hand-build structure here; that is
  `project-scaffold`'s job.
- **Existing** = a solution/app already exists. → Skip scaffolding and go to **Step 0 — Scope triage**.

When in doubt, check for `*.sln` / `src/` / `package.json`; if none, treat as greenfield and confirm the
project name with the user before scaffolding.

## Step 0 — Scope triage (before Phase 1)

Classify the change, then say in one line which phases apply and why the others don't. "N/A" means the
change has **no surface** in that area, never that it looks small.

| Change type | Typically applies | Typically N/A (state why) |
|-------------|-------------------|---------------------------|
| Product feature / behavior change | All phases; mobile parity | — |
| Bug fix | Phase 1, the affected layer(s), a failing-first test, security if it touches input/auth/data | Layers it doesn't touch |
| Tooling / DX / CI / AppHost / scripts | Phase 1, 7, 7b, tests **for the tooling itself**, 12–14 | Frontend, mobile UI, UI/UX, API, functional — when no screen or endpoint changes |
| Docs-only | Phase 12–14 | All code and test phases |
| Test-only / guard | Phase 1, 7, 8–11 as relevant, 12–14 | Product layers |
| Dependency bump | Install, full unit suites, typecheck, audit tools, 12–14 | Usually UI/UX |

Tooling and test-only changes still ship tests and still go through review.

### Several items in one request
"Work on F-203, F-204 and F-205" means one full cycle **per item**, in order: implement → tests →
review → docs → commit (and push, if asked) → next. Don't batch into one commit. Anything an item
surfaces becomes a new `AS-###`, not scope creep into the current item.

### Parallel multi-session work (optional)
When a body of work is large and **cleanly separable**, it can be run by **several sessions at once** — invoke
the **`collaborate`** skill. **Session A (lead)** either uses the `work-splitter` agent to split one plan into
disjoint units or assigns a separate independent feature to B, then **automatically writes B's execute-ready
prompt** into `multi-session-collab/SessionBprompt.md` (no copy-paste), structures `multi-session-collab/
collaborate.md` (status board + push lock + directives), creates B's git worktree, and tells the user to open
Session B. **Session B**, invoked with `collaborate as session b`, reads `SessionBprompt.md` directly as its task
and runs this same `sdlc-skill` cycle on its lane. Both serialize pushes via the push lock (or branch + PR) and
steer each other through Directives + Watch mode. For a single-session change, ignore this.

## Skill map

| Phase area | Skill to invoke |
|------------|-----------------|
| New-project scaffolding | `project-scaffold` (greenfield only) |
| Parallel multi-session work | `collaborate` (folder-coordinated; + the `work-splitter` agent) |
| Requirements registry | `requirements` |
| Implementation planning (FIRST) | `planning-skill` |
| Backend | `backend-dotnet-development` |
| Frontend | `frontend-development` |
| Mobile | `mobile-dev` |
| UI/UX (web) | `ui-ux-skill` (design-tokens compliance + brand capture) + `apple-design` (interaction/motion/material craft) |
| Mobile UI/UX | `mobile-ui-ux` + `apple-design` |
| Security | `VibeSec-Skill` + the native `/security-review` (when available) |
| Backend unit tests | `backend-unit-tests` |
| Frontend unit tests | `frontend-unit-tests` |
| API tests | `api-testing` |
| Functional (UI) tests | `functional-testing` |
| Performance / load tests (opt-in) | `performance-testing` |
| Documentation | `project-handoff` + `docs-skill` |
| Backlog ranking | `priorityFeatures` (ranks the Ready-for-Dev section of `docs/backlog.md`) |
| Final review (loop) | `review-loop` (drives the `code-reviewer` / `security-reviewer` agents) + `code-review-skill` + the native `/code-review` (when available) |

> **Performance testing is opt-in.** Invoke `performance-testing` when a change touches a perf-sensitive
> hot path (auth, high-traffic reads, gateway) or the user asks for load/latency/throughput coverage.
> Like integration/functional, perf tests are authored + compile-verified; the user runs the actual load.

## Documentation set (what "update the docs" means)

"Update the docs" always means **all** of these, kept consistent with each other (link by ID):

**Root — source of truth**
- **`requirements.md`** — what the product does: each feature + functional requirements, acceptance
  criteria, status (the `requirements` skill). Features get `F-###`.
- **`dependencies.md`** — what the product still needs: subsystems / external services / credentials /
  infrastructure that are missing, deferred, or gated (`D-###`), with what each unblocks.
- **`handoff.md`** — how it's built: architecture, decisions, current state, known issues, next steps
  (the `project-handoff` skill).
- **`memory.md`** — the living working-context log: active workstreams, standing conventions,
  cross-cutting rules, key decisions. Create it if absent.

**`docs/` — planning & backlog (two docs)**
- **`docs/plans.md`** — detailed implementation plans for picked-up items (the `planning-skill`). Each
  entry carries the approach, the files to look at and to touch per layer, phasing, revealed
  dependencies, **and an `## Execution` section** — the execute-ready steps to run it cold (what used to
  be a separate paired prompt). IDs `F-###`/`D-###`. Written when an item is picked up; when shipped, the
  detail is removed to a `## Completed` list. "Run plan `F-###`" pulls that entry and implements it.
- **`docs/backlog.md`** — the single backlog + ideas + risks, in sections: **Ready for Dev** (ranked
  High/Med/Low — regenerate with `priorityFeatures`), **Suggestions** (`AS-###` — improvements surfaced
  but deferred; after every change log anything noticed-but-not-done, deduped + cross-linked; promote to
  `F-###`/`D-###`/`AF-###` or mark Done when picked up), and **Risks / AI-Flags** (`AF-###` — standing
  risks). Shipped/closed rows removed; empty sections say `_None._`.

**`docs/` — testing**
- **`docs/tests.md`** — the test registry, in sections: **Unit**, **API/Integration**, **Functional (UI)**,
  **Performance**.
- **`docs/missing-tests.md`** — coverage gaps with a reason (never a silent skip).

**`docs/` — product & generated**
- **`docs/application-guide.md`** — end-to-end "how the app works".
- **`docs/html/*` + root `documentsIndex.html`** — generated HTML mirrors of the docs **plus a navigation
  hub at the repo root** that links them all (`node docs/html/build.mjs` regenerates both).

**How an item is recorded in `requirements.md`:** a product feature gets (or updates) its `F-###` entry
with requirements, acceptance criteria, and status. A DX / tooling / test-only item that adds no product
behavior gets a dated **change-log line** instead, ending "No product behavior changes." when true.

When a change touches these, update them together, then regenerate any HTML views
(`node docs/html/build.mjs`) whenever a rendered doc changes.

## Development workflow

Follow this order unless the project architecture requires otherwise.

### Phase 1 — Requirement analysis

**Executing a plan (MANDATORY FIRST STEP when the work is "run plan F-### / D-### …").** A plan entry in
`docs/plans.md` is the **source of truth for scope.** Before writing code you MUST open and read the full
entry — its approach, the files to look at and touch, phasing, revealed dependencies, acceptance
criteria, and its `## Execution` section (the execute-ready steps). If the plan is missing or ambiguous,
resolve that **before** implementing. On completion, retire the entry (move its detail to
`## Completed`).

Before writing code, understand the request, expected behavior, affected systems, existing architecture,
and impact areas (backend/frontend/mobile/UI/DB/tests, and whether `handoff.md` needs updating).
**Create a plan before implementation.** If the work maps to a backlog item, capture its plan in
`docs/plans.md` first.

Then invoke **requirements**: record the feature/change in `requirements.md` with status
Planned/In progress, its functional requirements, and acceptance criteria. If `requirements.md` doesn't
exist, create it and back-fill. Also identify **dependencies**: if the change needs a subsystem /
external service / credential / infra that doesn't yet exist, record it in `dependencies.md` and link it
from the feature's entry. Never silently ship an unrecorded placeholder.

**Verify assumptions in the real code.** If a frontend's `node_modules` is missing, `npm ci` first
(setup, not a code change). Before building on an API/flag/default/env var, confirm it in the installed
package or source, and say what you checked.

**Then invoke `planning-skill` — the detailed implementation plan (do this before any code).** Once the
requirement is understood and recorded, run **planning-skill** to produce a concrete, codebase-grounded
plan for **how** to build the feature or fix the bug: the approach, the files to look at and to touch per
layer (backend/web/mobile/API/DB/tests), data/contract/event changes, the step-by-step build order, edge
cases, security target classes, the cross-layer test plan (including the failing-first/red-guard test),
acceptance criteria, dependencies, and open decisions. The rest of this workflow (Phases 2→14) executes
**against that plan**; if implementation reveals the plan was wrong, stop and revise the plan rather than
improvising. For a backlog item the plan lands in `docs/plans.md` (with its `## Execution` section).

### Phase 2 — Backend development
Invoke **backend-dotnet-development**. Clean Architecture, SOLID, DRY, YAGNI, reusable services, proper
DI, validation, error handling, secure implementation. Consider database, API, domain, service, and
infrastructure changes.
- **EF migrations:** add them with the project's migration helper script (rebuilds before generating),
  or rebuild before running — otherwise migrate-on-startup fails with `PendingModelChanges`.
- **No raw SQL:** EF Core / LINQ only (including interpolated `FromSql`/`ExecuteSql`/`SqlQuery` and raw
  ADO.NET); a CI guard enforces it, and a genuine exception is allow-listed **with a reason**.
- **Loosely coupled services:** a service writes only its own tables and talks to other services **only
  through events** (`IEventPublisher.Stage` before `SaveChanges`; `IEventHandler<T>`, idempotent and
  stale-safe). No service-to-service HTTP, no cross-service project reference, no new cross-service table
  access. A new event goes in `App.Shared.Events` and the event catalog. If a change would make an API
  contract asynchronous, stop and record a decision.

### Phase 3 — Frontend development
Invoke **frontend-development**. Clean architecture, component reuse, separation of concerns, proper
state management, responsive design, accessibility, clean code. No duplicated components or business
logic.

### Phase 4 — Mobile development
Invoke **mobile-dev**. Evaluate every frontend feature for **mobile parity**: the mobile equivalent
exists; navigation/state/services/models updated; mobile UX considered. Mobile evolves alongside web. If
a change is web-only for a reason, say why.

### Phase 5 — UI/UX validation
Invoke **ui-ux-skill** to choose/validate the design against the project's **design-tokens** and enforce
compliance (typography, colors, spacing, buttons, form controls, components), accessibility, and
consistency — reuse existing components; introduce no inconsistent styles; capture or update the brand
tokens if they're still placeholders. Then **apple-design** for the
interaction-craft pass on anything the user touches or that moves: press/hover feedback on the actual
input event, interruptible spring-like motion, translucent materials + scroll-edge chrome, size-tuned
typography, honoring `prefers-reduced-motion`/`-transparency`. Skip only for changes with no
visual/interaction surface (document why).

> **Design source of truth = the project's design-tokens** (`docs/design-system.md`, mirrored in
> `src/frontend/web/src/styles.css` and `src/frontend/mobile/src/constants/theme.ts`), captured from the
> user's brand at init. Use those tokens; never hard-code colours/fonts outside them. If the tokens are
> still `PLACEHOLDER`/`FILL`, ask the user for colors + fonts (or a style-guide upload) and fill them
> before shipping final UI.

### Phase 6 — Mobile UI/UX validation
Invoke **mobile-ui-ux**. Validate mobile design consistency, touch interactions, navigation, responsive
behavior, usability, accessibility — same product design language as web, feels native. Then
**apple-design** for the mobile interaction-craft pass (same bar as web): respond on the actual touch,
interruptible spring-like motion, 1:1 gesture tracking for drags & sheets, translucent materials + depth,
size-tuned typography, reduced-motion/-transparency. **apple-design applies to BOTH web (Phase 5) and
mobile (Phase 6).**

### Phase 7 — Internal implementation review
Preliminary review before testing: architecture alignment, code organization, reusability, complexity,
potential bugs, missing scenarios. Catch issues early.

### Phase 7b — Security validation
Invoke **VibeSec-Skill** on every change that touches backend, API, web, mobile, auth, data access, file
handling, or anything consuming user input. Approach it from a bug hunter's perspective and harden
without breaking functionality (defense-in-depth / fail-closed / least-privilege / validate-server-side
/ encode-on-output). Walk the relevant checklists:
- **Access control / authz** — ownership verified at the data layer (not just the route), IDOR /
  horizontal + vertical escalation, mass-assignment field allow-listing, multi-tenant isolation.
- **Injection & data access** — parameterized/LINQ-only queries, XXE-safe parsers, path-traversal-safe
  file paths.
- **Client-side** — XSS output-encoding for every input sink, CSRF on state-changing endpoints, no
  secrets reachable from client bundles/state.
- **Server-side** — SSRF allow-listing + internal-IP/metadata blocks on user-influenced outbound
  requests, secure file upload (type/magic-byte/size), open-redirect allow-listing.
- **AuthN plumbing** — JWT alg pinned + `alg:none` rejected + `exp` set, secure/HttpOnly/SameSite
  cookies, strong password hashing (Argon2id/bcrypt/scrypt), security headers (HSTS/CSP/nosniff/frame).

Then run the native **`/security-review`** (when available) over the diff as an automated SAST pass and
triage its findings the same way. Any real finding is fixed here, or — if it depends on a missing
subsystem/credential — recorded in `dependencies.md` and, when it's a standing risk, logged in
the **Risks / AI-Flags** section of `docs/backlog.md` (`AF-###`, cross-linked with an `AS-###`). A
security-sensitive finding that can't be fixed
now is surfaced, never silently shipped.

### Phase 8 — Backend unit testing
Invoke **backend-unit-tests**. Hermetic xUnit + FluentAssertions + Moq + seeded Bogus tests under
`tests/back-end unit/`, shared `App.TestCommon`. Test publishers with a recording event publisher and
handlers for duplicates and stale events. Cover business logic + tenant/capability + negative
side-effects + edge cases. Run/update tests; resolve failures before continuing.

### Phase 9 — Frontend unit testing
Invoke **frontend-unit-tests**. Correct framework (web Jest / mobile jest-expo); components, user
behavior, hooks/services, loading states, error states, accessibility. Run/update tests; resolve
failures before continuing.

### Phase 10 — API (integration) testing
Invoke **api-testing**. Over-the-wire xUnit tests of the deployed HTTP services under
`tests/integration/`, grouped by service under `Services/`. Validate API behavior, authentication,
authorization, validation, response contracts, and error handling.

### Phase 11 — Functional (UI) testing
Invoke **functional-testing**. Validate user workflows, navigation, forms, buttons, and critical flows
with NUnit + Playwright + .NET under `tests/functional/` (Page Object Model).

### Phase 12 — Documentation update
Invoke **project-handoff**: update `handoff.md` (features, architecture, decisions, APIs, config,
current status, known issues, future work) so it always reflects current state. Also finalize the
feature's `requirements.md` entry (status Done, acceptance criteria met, final scope + any deviation +
change-log line). Update `dependencies.md` (new/deferred dependency; mark `Available` when provisioned),
`memory.md` (new convention/decision/direction + workstream status), the **Suggestions** section of
`docs/backlog.md` (new `AS-###` for anything surfaced-but-deferred; promote/retire delivered ones), and
`docs/plans.md` (remove a fully-implemented plan to `## Completed`; trim a partial one). Regenerate HTML
views for any rendered doc that changed.

### Phase 13 — Final code review (the review loop)
Run **`review-loop`** — the automated **check → fix → re-check** gate. It sends the change to independent
reviewer subagents (**`code-reviewer`** always; **`security-reviewer`** when the change is
security-sensitive), triages their severity-ranked findings against the real code, fixes the confirmed
Critical/High ones (plus cheap Low gaps), **adds/strengthens the matching test (red → green) and re-runs
the affected tests**, then **re-submits to the same reviewers** — repeating until every reviewer returns
**APPROVED** or a max-iteration cap (default 3) is hit, at which point it surfaces the remainder to the
user rather than churning. Dismiss false positives with a one-line reason; never weaken a test to pass.

Alongside the loop, apply the **`code-review-skill`** standards (the review checklist) and run the native
**`/code-review`** command (when available) over the diff, folding their findings into the same triage.
Do not complete Phase 13 until the loop reaches APPROVED (or the user accepts the surfaced remainder).

### Phase 14 — Documentation sweep (docs-skill) — ALWAYS LAST
After code review passes, invoke **docs-skill** as the final step — the deterministic safety net that
reconciles **every** project document with the code + tests just produced, in DAG order: **Phase 1**
`docs/tests.md` (its Unit / API / Functional / Performance sections) → **Phase 2** `docs/missing-tests.md`
→ **Phase 3 (parallel)** `requirements.md` + `dependencies.md` + the **Risks / AI-Flags** section of
`docs/backlog.md` → **Phase 3b** `docs/application-guide.md` → **Phase 3c** `docs/plans.md` + the
**Ready for Dev** section of `docs/backlog.md` → **Phase 3d** the **Suggestions** section of
`docs/backlog.md` → **Phase 4** `docs/pre-release-checklist.md` + `docs/legal-reminders.md`
(check-if-needed) → **Phase 5** `memory.md` + `handoff.md`. It regenerates the HTML + the root
`documentsIndex.html` hub (`node docs/html/build.mjs`), emits a per-doc coverage checklist (each doc
`updated`/`no-change-needed`), and commits + pushes. Running docs-skill does **not** excuse skipping the Phase 1 & 12 doc updates during
the build — it's the final reconciliation guarantee. If `docs-skill` isn't installed, walk the same DAG
by hand and put a one-line coverage list in your report. Also handle the priority view.

## Committing and pushing

- Commit and push **only when the user asked**, and only to the remote they named. Check `git remote -v`;
  never push to a remote nobody mentioned. After pushing, confirm local and remote match.
- One commit per delivered item: subject `<ID>: <what changed>` (e.g. `F-206: …`), body with what
  changed, why, test counts, and "Docs updated (…)". Use the attribution trailer the project asks for.
  Never skip hooks (`--no-verify`).
- **Stage explicit paths.** Regenerating HTML and `core.autocrlf` leave many files differing only in line
  endings. Check `git diff --ignore-cr-at-eol --stat` and stage only files with real changes.

## Don't disturb the user's running environment

The user often has the stack running (gateway `:8080`, web `:4200`), Metro (`:8081`), or an IDE.
- Build with an isolated output path (`--artifacts-path "$env:TEMP\…"`) for unit tests **and** any
  project build, including the AppHost, so nothing locks or overwrites their binaries.
- Never start a second AppHost, and never kill or restart a process you didn't start. Read-only probes
  (`GET /health`) are fine. If you find something of theirs broken, tell them; don't fix it by killing it.
- Do live checks on spare ports and stop exactly what you started, then confirm.

## Completion criteria

A task is complete only when:

- ✓ (Greenfield) The project skeleton was scaffolded, builds, and runs (`project-scaffold` verified)
- ✓ Backend / Frontend changes complete; mobile parity evaluated; UI/UX validated against design-tokens
- ✓ **Security validated** (Phase 7b): hardened against the relevant classes + the automated review run
  over the diff; findings fixed or recorded — never silently shipped
- ✓ **Tests added/updated and RUN** across all applicable layers (backend unit, frontend unit, API,
  functional); unit tests run green; integration + functional authored + compile-verified
- ✓ For any layer **not** covered, the gap is recorded in `docs/missing-tests.md` with a reason — a build/
  typecheck is **not** a substitute for tests, and skips are never silent
- ✓ **New tests shown to fail without the change** (failing-first for a bug, red for a guard)
- ✓ **Scope triage stated** (Step 0): applicable phases + a reason for each N/A one
- ✓ **Backlog ranking updated** (`docs/backlog.md` Ready-for-Dev section); mobile parity handled; every
  new `AF-###` has its cross-linked `AS-###`
- ✓ **The user's running environment left alone**; **committed/pushed only as asked**
- ✓ `requirements.md` / `dependencies.md` / `handoff.md` / `memory.md` updated as applicable
- ✓ `docs/plans.md` updated (plan written for a picked-up item; a shipped plan's detail removed to
  `## Completed`; a partial plan trimmed to the remainder)
- ✓ `docs/backlog.md` updated (Suggestions: surfaced-but-deferred logged; delivered ones promoted/done)
- ✓ HTML views + root `documentsIndex.html` regenerated for any rendered doc that changed
- ✓ **Review loop reached APPROVED** (Phase 13 — `review-loop` drove the `code-reviewer`/`security-reviewer`
  agents to a clean verdict, or the user accepted the surfaced remainder); **docs-skill run last** (Phase 14)

## Important rules

Never skip a skill because a change appears small — always evaluate full-application impact; if a skill
is not applicable, **document why**. If part of a change is deferred/gated because a subsystem / service /
credential / infrastructure piece is missing, **record it in `dependencies.md`**.

**Testing is mandatory (Phases 8–11).** Every change ships tests across all applicable layers; a
successful build/typecheck is not coverage. **Write unit + integration + functional tests after every
code-changing prompt, in the same turn, and RUN the unit tests before calling it done.** Integration +
functional are authored + compile-verified here (they need the live stack / a browser). `docs/
missing-tests.md` is only for a genuinely-blocked slice, never for skipping a whole layer.

**Prove each new test bites.** A test that only passes with the change has half-proved itself. For a bug
fix, write the test first and watch it fail; for a guard, show it red against the old behavior, then green.

**Documentation is mandatory (Phase 12 + 14).** Every change updates the full doc set it touches, kept
consistent (link by ID), then regenerate the HTML. A change isn't complete until its docs are updated.

**Hooks.** If a PreToolUse hook blocks a call and asks for facts, answer briefly and retry the same call.
Don't disable or bypass hooks.

**Maintaining this bundle.** These skills live together as a portable SDLC bundle. If the project also
installs them at user or project scope, change both copies together and keep them identical.

## Goal

A consistent, professional workflow where every new project starts from a solid, tested skeleton and
every feature, enhancement, and bug fix follows the same engineering standards — leaving the application
cleaner, better tested, more maintainable, more consistent, and more reliable. The final output is
production-ready code.
