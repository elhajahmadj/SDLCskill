---
name: project-handoff
description: >-
  Maintains a living, authoritative project handoff document (handoff.md) at the
  project root so any developer or AI can read it alone and immediately understand
  the project's current state, architecture, progress, conventions, decisions,
  known issues, and next steps. Create handoff.md if missing; if it exists, update
  it intelligently without removing valuable historical context — never overwrite
  useful information. Covers project overview, tech stack, structure, architecture,
  coding standards, features, APIs, database, auth, frontend, mobile, testing,
  design system, configuration, dependencies, architectural decisions, known
  issues, current focus, next steps, and developer notes. Apply automatically
  whenever modifying, implementing, refactoring, or reviewing the project, and
  update handoff.md before considering meaningful work complete, unless the user
  explicitly overrides it. Triggers: handoff, project status, onboarding, project
  documentation, handoff.md, project state, architecture decisions, roadmap.
---

# Project Handoff

Maintain a living project document named **`handoff.md`** at the project root. It is the
authoritative project handoff for developers and AI assistants. This applies automatically
whenever modifying, implementing, refactoring, or reviewing the project unless the user
explicitly overrides it.

- If `handoff.md` does not exist, **create it**.
- If it exists, **update it intelligently** without removing valuable historical context.
  Never overwrite useful information — always preserve and improve the document.
- The objective: another developer or AI should be able to read **only this document** and
  immediately understand the current state of the project.

## Primary goals

The document should answer: What is this project? What architecture? How is it organized?
What technologies? What's built? What's in progress? What still needs building? What important
design decisions were made? What conventions must be followed? What known issues exist? What
should the next developer work on?

## Keep it updated

Whenever significant work is completed — new features, refactors, architecture changes, new
APIs/services/pages/mobile screens, database changes, auth changes, testing changes,
infrastructure changes, or major bug fixes — update `handoff.md`. The document evolves
alongside the project.

## Sections to maintain

Keep these sections current, concise, and easy to scan:

- **Project Overview** — purpose, business goals, current development status, high-level
  architecture.
- **Technology Stack** — backend, frontend, mobile, database, cloud, authentication, testing
  frameworks, CI/CD, infrastructure, third-party integrations.
- **Project Structure** — folder structure and the purpose of major directories (e.g. `src/`,
  `tests/`, `docs/`, `scripts/`, `infrastructure/`, `mobile/`); how the solution is organized.
- **Architecture** — Clean Architecture, layer responsibilities, microservices, shared
  libraries, dependency flow, communication patterns, and documented architectural decisions.
- **Coding Standards** — SOLID, DRY, Clean Code, Clean Architecture, KISS, YAGNI; reference
  reusable components and centralized styling.
- **Features** — running list of implemented features, organized by module/microservice; per
  feature: status, brief description, related services/APIs, mobile support, testing status.
- **API Summary** — important APIs: purpose, consumers, auth requirements, key behaviors
  (avoid documenting every endpoint unless necessary).
- **Database** — technologies, major entities, relationships, high-level migration history,
  important constraints.
- **Authentication & Authorization** — login flow, roles, permissions, token handling,
  security considerations.
- **Frontend** — application structure, routing, state management, shared components, design
  system, feature organization.
- **Mobile** — mobile architecture, navigation, shared UI components, feature-parity status,
  platform-specific considerations.
- **Testing** — backend (unit approach, shared fixtures, organization), frontend (framework,
  shared render helpers, utilities), mobile (approach, shared infrastructure); high-level
  coverage.
- **Design System** — typography, colors, reusable components, shared buttons/controls,
  accessibility standards; reference uploaded design assets when appropriate.
- **Configuration** — environment variables, secrets (never actual values), feature flags,
  connection strings (descriptions only), external services.
- **Dependencies** — important libraries and why they're used (skip trivial ones).
- **Architectural Decisions** — for each important decision record the decision, reason,
  alternatives considered, and date (if known). Prevents future devs undoing intentional
  architecture.
- **Known Issues** vs **Future Improvements** — running lists, clearly distinguished (bugs,
  technical debt, performance concerns, planned refactors).
- **Current Focus** — features in development, in-progress refactors, open tasks; remove
  completed work as it finishes.
- **Next Steps** — prioritized, actionable roadmap (High / Medium / Low priority).
- **Developer Notes** — anything another developer or AI would benefit from: why something was
  done a certain way, performance considerations, known workarounds, future plans, deployment
  considerations — anything that would otherwise be lost between sessions.

## Documentation quality

Keep it concise, accurate, well organized, easy to scan, and continuously updated. Avoid
duplicated or outdated information. Prefer summaries over exhaustive detail.

## Before completing any task

Determine whether the completed work changes the project meaningfully. If yes, update
`handoff.md` before considering the task complete.

## Reviewing existing handoff

When reviewing `handoff.md`, identify missing sections, outdated information, missing
features/decisions/testing info/mobile updates/configuration details/future work, and
recommend improvements. `handoff.md` is the single source of truth for the project's current
state.
