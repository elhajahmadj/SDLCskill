# SDLC Skill Bundle

A portable, **project-agnostic** set of Claude Code skills for building and maintaining full-stack
applications end-to-end. Exported and genericized from a production workflow — all project-specific
references removed, the technology stack and architecture kept.

**Conductor:** [`sdlc-skill`](skills/sdlc-skill/SKILL.md) orchestrates everything. Point Claude Code at a
project and ask for a new project or any feature/fix/refactor; `sdlc-skill` sequences the rest.

## What it does

- **New (greenfield) project** → `sdlc-skill` detects the empty workspace and runs
  [`project-scaffold`](skills/project-scaffold/SKILL.md): it asks for the project name, initial services,
  platforms, and **brand (colors + fonts)**, then generates the whole skeleton — backend + apps + every
  test project + docs — and verifies it builds and runs.
- **Existing project** → `sdlc-skill` runs the full change lifecycle: scope triage → requirements →
  backend → frontend → mobile → UI/UX → security → unit/API/UI tests → review → documentation → commit.

## How it works

You interact with **one skill — the `sdlc-skill` conductor**. It doesn't do the work itself; it detects
the situation and calls the right specialist skills in a fixed order, enforcing tests, docs, and review at
every step.

```mermaid
flowchart TD
    A([Invoke sdlc-skill]) --> B{Empty workspace?}
    B -- yes --> S[project-scaffold<br/>build blank full-stack project]
    S --> P
    B -- no --> T[Scope triage]
    T --> R[requirements<br/>record feature + acceptance criteria]
    R --> P[planning-skill<br/>detailed plan BEFORE any code]
    P --> BK[backend-dotnet-development<br/>C# / .NET]
    BK --> FE[frontend-development<br/>TypeScript / Angular]
    FE --> MO[mobile-dev<br/>TypeScript / React Native · Expo]
    MO --> UX[ui-ux-skill · apple-design · mobile-ui-ux]
    UX --> SEC[VibeSec-Skill<br/>security pass]
    SEC --> TST[tests: unit · API · functional · perf]
    TST --> REV[review-loop<br/>code-reviewer + security-reviewer agents]
    REV -->|changes required| FIX[fix findings<br/>+ update tests]
    FIX --> REV
    REV -->|approved| DOC[project-handoff · docs-skill<br/>sync docs + backlog]
    DOC --> C([Commit — only when asked])
```

A typical run:

1. **Mode detection** — empty workspace → scaffold a new project (`project-scaffold`); otherwise continue
   with the change.
2. **Scope triage** — classify the change and state which layers it touches (and why others are N/A).
3. **Requirements** (`requirements`) — record what's being built + acceptance criteria.
4. **Plan** (`planning-skill`) — produce a detailed, codebase-grounded plan for *how* to build/fix it
   **before any code** (files to touch per layer, data/contract/event changes, build order, edge cases,
   test plan). Every later phase executes against this plan.
5. **Build** — backend → web → mobile (`backend-dotnet-development`, `frontend-development`, `mobile-dev`),
   then UI/UX craft (`ui-ux-skill`, `apple-design`, `mobile-ui-ux`).
6. **Harden** — security pass (`VibeSec-Skill` + an automated review).
7. **Test** — unit + API/integration + functional (+ performance when relevant) are written and the unit
   tests run green.
8. **Review loop** (`review-loop`) — sends the change to independent reviewer **agents**
   (`code-reviewer`, and `security-reviewer` when it's security-sensitive); they return APPROVED or
   CHANGES-REQUIRED with ranked findings. On changes-required it **fixes the issues, updates the tests,
   and re-submits** — looping until approved (or a cap, then it surfaces the remainder to you).
9. **Document & commit** — a full docs sweep (`docs-skill`), then commit only when you ask.

It leans on **graphify** (a code knowledge graph) to plan and reason about the real codebase, not from
memory, and on **subagents** (`code-reviewer` / `security-reviewer`) to check the work independently.

## Technology stack & languages (kept the same for every project)

| Tier | Language(s) | Framework / stack |
|------|-------------|-------------------|
| **Backend** | **C# (.NET 10)** | .NET Aspire, event-driven **microservices** (outbox→inbox over RabbitMQ), YARP API gateway, EF Core, Clean Architecture, SOLID/DRY/KISS/YAGNI |
| **Web frontend** | **TypeScript** | **Angular** (SCSS/CSS, design-tokens) |
| **Mobile** | **TypeScript** | **React Native** via **Expo** (managed workflow) |
| **Backend tests** | C# | xUnit + FluentAssertions + Moq + Bogus (unit); over-the-wire xUnit (API/integration); NUnit + Playwright (functional/UI); NBomber (performance) |
| **Frontend tests** | TypeScript | Jest (web), jest-expo (mobile) |
| **Infra / tooling** | YAML / PowerShell / Node | Docker Compose, Aspire AppHost, `scripts/*`, `docs/html/build.mjs` |

- **Docs registry:** `requirements.md`, `dependencies.md`, `handoff.md`, `memory.md`, and `docs/*` —
  `plans.md` (plans + execution), `backlog.md` (ready/suggestions/risks), `tests.md` (all test layers),
  `missing-tests.md`, `application-guide.md` — with the `F-###` / `D-###` / `AS-###` / `AF-###` ID
  conventions. HTML mirrors + a root `documentsIndex.html` nav hub are generated by `docs/html/build.mjs`.

> The stack is intentionally fixed so every project the bundle produces looks and builds the same way.
> Adapting it to another stack (e.g. a different backend language or web framework) is possible but is a
> deliberate fork of the skills, not a per-project toggle.

## Branding per project

There is **no baked-in theme**. At init, `project-scaffold` prompts the user for colors + fonts (pasted,
a palette, or an uploaded style-guide image/PDF/Figma export) and writes them into a **design-tokens**
source of truth: `docs/design-system.md` + `src/frontend/web/src/styles.css` +
`src/frontend/mobile/src/constants/theme.ts`. All UI skills read from those tokens. The template lives at
[`skills/ui-ux-skill/references/design-system.md`](skills/ui-ux-skill/references/design-system.md).

## Tooling

`sdlc-skill` uses **graphify** (a code knowledge graph) as its default way to answer codebase /
architecture / impact questions. If graphify isn't installed, the skill **installs it automatically**
(`uv tool install graphifyy`, installing `uv` first if needed) and builds the project graph, falling back
to plain search only if it can't install.

## Naming placeholder

`App` is a placeholder for the real project name chosen at init (PascalCase .NET namespaces —
`App.Service.Identity`, `AppDbContext`, `App.sln`; kebab-case folders). Substitute the real name.

## Skills in this bundle

| Skill | Role |
|-------|------|
| `sdlc-skill` | **Conductor** — orchestrates the whole lifecycle (start here) |
| `project-scaffold` | Greenfield: build the blank full-stack project + all test projects + docs |
| `requirements` | Feature/requirements registry (`requirements.md`) |
| `planning-skill` | **Detailed implementation plan** before any code (the first substantive step) |
| `backend-dotnet-development` | .NET backend standards (Clean Arch, DI, EF, events) |
| `frontend-development` | Angular web standards |
| `mobile-dev` | Expo / React Native mobile + parity |
| `ui-ux-skill` | Design-tokens compliance + brand capture (the single UI/UX design skill) |
| `apple-design` | Interaction / motion / material craft |
| `mobile-ui-ux` | Mobile design consistency + touch/native feel |
| `design-system` | Design-token architecture reference |
| `VibeSec-Skill` | Secure-coding + security-audit checklists |
| `backend-unit-tests` | xUnit backend unit-test conventions |
| `frontend-unit-tests` | Jest / jest-expo frontend unit-test conventions |
| `api-testing` | Over-the-wire API/integration tests |
| `functional-testing` | NUnit + Playwright UI tests |
| `performance-testing` | NBomber load/latency tests (opt-in) |
| `project-handoff` | `handoff.md` maintenance |
| `docs-skill` | Final documentation-sweep (DAG reconciliation) |
| `priorityFeatures` | Ranks the Ready-for-Dev section of `backlog.md` |
| `review-loop` | **Check → fix → re-check loop** — drives the reviewer agents until APPROVED |
| `code-review-skill` | Final code-review quality standards/checklist |
| `collaborate` | **Automated multi-session parallel work** — Session A splits the work & auto-writes B's prompt into a `multi-session-collab/` folder, worktree per session, push lock / PR gate, directives + watch mode |

## Agents (subagents)

Installed to `.claude/agents/`. `review-loop` sends each change to the **read-only** reviewers (they
return `APPROVED` / `CHANGES-REQUIRED` with ranked findings; the loop fixes + re-tests + re-submits until
they approve). `collaborate` uses `work-splitter` to split a plan into non-overlapping parallel units.

| Agent | Role |
|-------|------|
| `code-reviewer` | Correctness, architecture, Clean Code/SOLID/DRY, reuse, tests, perf |
| `security-reviewer` | OWASP-style: authz/IDOR, injection, XSS/CSRF, SSRF, secrets, auth/session |
| `work-splitter` | Decomposes a plan into **disjoint, concurrently-buildable units** (verifies no file overlap) |

## Parallel multi-session work

For a large, cleanly-separable body of work, the **`collaborate`** skill runs it across **two (or more) sessions
at once** — each in its own git **worktree**, coordinated through a tracked **`multi-session-collab/`** folder at
the repo root. It replaces the old single-`collaborate.md` + copy-paste workflow with an automated one:

- **Session A (lead)** either uses the `work-splitter` agent to split one plan into **disjoint units**, or assigns
  a separate independent feature to B. It then **automatically writes B's execute-ready prompt** into
  `multi-session-collab/SessionBprompt.md` (no copy-paste), a brief of its own lane into `SessionATask.md`, the
  live board + push lock into `collaborate.md`, and a SPLIT entry into the append-only `log.md`; it creates B's
  worktree and tells the user to open Session B.
- **Session B (worker)**, invoked with `collaborate as session b`, reads `SessionBprompt.md` directly as its task.
- Both run the normal lifecycle on their lane under a shared commit gate, serialize pushes via a **push lock**
  (or branch-per-session + **PR**), and steer each other mid-run via **Directives** + **Watch mode**.

Only `multi-session-collab/README.md` is committed (it self-bootstraps the four local working files on any clone);
the working files are git-ignored per-machine scratch, so there's no commit churn. `log.md` persists as history.

```mermaid
flowchart LR
    P[work / plan in docs/plans.md] --> A0[Session A<br/>split via work-splitter<br/>OR assign a separate feature]
    A0 --> CH[multi-session-collab/<br/>SessionBprompt.md + SessionATask.md<br/>collaborate.md + log.md]
    A0 --> WT[git worktree for B]
    CH --> A[Session A<br/>full sdlc-skill lifecycle on lane A]
    CH --> B[Session B<br/>reads SessionBprompt.md<br/>full sdlc-skill lifecycle on lane B]
    A --> INT[integrate<br/>push lock → main  /  branch → PR]
    B --> INT
    INT --> M([origin/main])
```

Each session runs the **same single-session lifecycle** shown above (in "How it works") on its own lane —
collaboration is the wrapper, not a new phase. See a complete worked example — the `work-splitter` split, the
auto-written `SessionBprompt.md`, and the filled `collaborate.md` board — in
[`examples/parallel-effort/`](examples/parallel-effort/).

## Install

### PowerShell (recommended, Windows)

Install for **all projects** (into `~/.claude/skills/`) without cloning — one line:

```powershell
irm https://raw.githubusercontent.com/elhajahmadj/SDLCskill/main/install.ps1 | iex
```

Or clone and run [`install.ps1`](install.ps1) with options:

```powershell
git clone https://github.com/elhajahmadj/SDLCskill.git; cd SDLCskill

./install.ps1                                      # all skills -> ~/.claude/skills (user scope)
./install.ps1 -Scope project -ProjectPath C:\src\my-app   # into one project's .claude/skills
./install.ps1 -Skills sdlc-skill,project-scaffold  # install a subset only
```

The installer is **idempotent** — re-run it any time to update. It copies from the local `skills/`
folder when run from a clone, or downloads the bundle from GitHub when run standalone (the one-liner).

### Bash (macOS / Linux)

Install for **all projects** without cloning — one line:

```bash
curl -fsSL https://raw.githubusercontent.com/elhajahmadj/SDLCskill/main/install.sh | bash
```

Or clone and run [`install.sh`](install.sh) with options:

```bash
git clone https://github.com/elhajahmadj/SDLCskill.git && cd SDLCskill
chmod +x install.sh

./install.sh                                        # all -> ~/.claude/skills (user scope)
./install.sh --scope project --project-path ~/src/my-app   # into one project's .claude/skills
./install.sh --skills sdlc-skill,project-scaffold   # install a subset only
```

Idempotent; copies from the local `skills/` when run from a clone, or downloads the bundle (needs
`curl` + `unzip`) when run standalone. Both installers also place the reviewer agents into
`.claude/agents/`.

### Manual (any OS)

Copy the `skills/` subfolders into a Claude Code skills location:

- **User scope (all projects):** copy each folder into `~/.claude/skills/`.
- **Project scope (one repo):** copy each folder into `<repo>/.claude/skills/`.

Then invoke the conductor — e.g. "scaffold a new project" (greenfield) or "implement feature X"
(existing) — and it drives the rest. Each skill also works standalone if invoked directly.

## Credits & license

Most skills here are **first-party** (written for the original project, then genericized) and are released
under the **MIT License** — see [`LICENSE`](LICENSE). A few are **third-party** components redistributed
under their own permissive licenses (claudekit's `design-system` — MIT; `apple-design` by Peilin Wu —
MIT; `VibeSec-Skill` — Apache-2.0), with their notices preserved. Full attribution and provenance are in [`CREDITS.md`](CREDITS.md).

If you authored a bundled skill and want attribution corrected or a component removed, please open an
issue. Before relying on the third-party components commercially, verify their licenses for your use case.

## Contributing

Issues and PRs welcome — especially provenance corrections, new target stacks, and scaffolder
improvements.
