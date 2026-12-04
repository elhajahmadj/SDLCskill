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

## Technology stack (kept the same for every project)

- **Backend:** .NET 10 + Aspire, event-driven **microservices** (outbox→inbox over RabbitMQ), YARP API
  gateway, EF Core, Clean Architecture, SOLID/DRY/KISS/YAGNI.
- **Web:** Angular. **Mobile:** Expo / React Native.
- **Tests:** xUnit + FluentAssertions + Moq + Bogus (backend unit), Jest / jest-expo (frontend unit),
  over-the-wire xUnit (API/integration), NUnit + Playwright (functional/UI), NBomber (performance).
- **Docs registry:** `requirements.md`, `dependencies.md`, `handoff.md`, `memory.md`, and `docs/*`
  (featurePlans/featurePrompts/agent-suggestions/priorityReadyFeatures + the test docs), with the
  `F-###` / `D-###` / `AS-###` / `AF-###` / `PF-###` ID conventions.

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
| `prompt-skill` | Paired plan↔prompt registry (`PF-###`) |
| `priorityFeatures` | "What to build next" ranked view |
| `code-review-skill` | Final code-review quality gate |

## Install

Copy the `skills/` subfolders into a Claude Code skills location so they load as skills:

- **User scope (all projects):** copy each folder into `~/.claude/skills/`.
- **Project scope (one repo):** copy each folder into `<repo>/.claude/skills/`.

Then invoke the conductor — e.g. "scaffold a new project" (greenfield) or "implement feature X"
(existing) — and it drives the rest. Each skill also works standalone if invoked directly.

## Credits & license

Most skills here are **first-party** (written for the original project, then genericized) and are released
under the **MIT License** — see [`LICENSE`](LICENSE). A few are **third-party** components redistributed
under their own permissive licenses (claudekit's `design-system` — MIT; `VibeSec-Skill` — Apache-2.0),
with their notices preserved. Full attribution and provenance are in [`CREDITS.md`](CREDITS.md).

If you authored a bundled skill and want attribution corrected or a component removed, please open an
issue. Before relying on the third-party components commercially, verify their licenses for your use case.

## Contributing

Issues and PRs welcome — especially provenance corrections, new target stacks, and scaffolder
improvements.
