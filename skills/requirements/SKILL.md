---
name: requirements
description: >-
  Maintains a living, authoritative requirements & feature registry
  (requirements.md) at the project root — the same location as handoff.md. It is
  the single source of truth for WHAT the product does and must do: every feature
  the app already has, plus every feature/change worked on during development, each
  recorded with its functional requirements, acceptance criteria, scope
  (backend/web/mobile/API), status, and date. Create requirements.md if missing;
  if it exists, update it intelligently and never delete historical entries — mark
  status transitions instead. Invoked automatically by the sdlc-skill
  orchestrator at the start of every change (capture the requirement) and at
  completion (finalize status/acceptance), and applies to any feature work. Where
  handoff.md answers "what is the state of the project", requirements.md answers
  "what features exist and what are their requirements". Apply automatically to
  every feature/change unless the user explicitly overrides it. Triggers:
  requirements, feature list, feature registry, requirements.md, acceptance
  criteria, record feature, spec, functional requirements, what does the app do,
  scope, user story.
---

# Requirements Skill

Maintain a living document named **`requirements.md`** at the **project root** (the same
directory as `handoff.md`). It is the authoritative registry of **every feature the
application has and every feature/change worked on during development**, together with each
feature's requirements. This applies automatically to all feature/change work and is invoked
by the `sdlc-skill` orchestrator, unless the user explicitly overrides it.

- If `requirements.md` does not exist, **create it** — and on first creation, back-fill it with
  **all features that already exist** in the project (survey the codebase and `handoff.md`).
- If it exists, **update it intelligently**. **Never delete** a feature entry or its history —
  when something changes, update the entry and record the transition (e.g. `Planned → In
  progress → Done`, or `Changed`, `Deprecated`, `Removed`) with a date.
- The objective: a reader should be able to open **only this document** and know exactly what
  the product does, what each feature requires, and the status of everything in flight.

## Relationship to other docs

- `handoff.md` (project-handoff skill) = **state of the project** (architecture, how it's built,
  decisions, next steps).
- `requirements.md` (this skill) = **what the product does / must do** (features + their
  requirements + acceptance criteria + status).
- Keep them consistent but do not duplicate: link by feature name. Requirements describe intent
  and acceptance; handoff describes implementation and current state.

## When to record (every single feature/change)

Record or update an entry **for every feature or change worked on** — new features, changes,
enhancements, removals, and non-trivial bug fixes that alter behavior:

1. **At the start of the work** (full-stack Phase 1 — requirement analysis): add the entry with
   status **Planned/In progress**, its functional requirements, and acceptance criteria, before
   implementation begins.
2. **At completion** (full-stack Phase 12 — documentation): update the entry to **Done**,
   confirm the acceptance criteria were met, and fill in the final scope (what changed in
   backend/web/mobile/API/db) and any deviations from the original requirement.

No feature is considered complete until its `requirements.md` entry is present and current.

## Document structure

Keep `requirements.md` scannable. Maintain:

- **Title + short intro** — what the product is, one paragraph.
- **Feature index** — a table: ID, Feature, Status, Area(s), Last updated. One row per feature.
- **Feature entries** — one section per feature, in the format below.
- **Change log** — a short reverse-chronological list of dated entries ("2026-07-19 — Added
  Registration & Onboarding (Done)").

### Feature entry format

For each feature use this structure:

```
### <ID> — <Feature name>
- **Status:** Planned | In progress | Done | Changed | Deprecated | Removed
- **Area:** Backend / Web / Mobile / API / DB (list all that apply)
- **Added:** <date>   **Last updated:** <date>
- **Summary:** one or two sentences on what it does and who it's for (role).
- **Functional requirements:** bullet list of what it must do (the "shall" statements).
- **Acceptance criteria:** bullet list of verifiable conditions that mean it's correct/done.
- **Scope / key elements:** notable endpoints, entities, screens, guards, or services involved.
- **Notes / decisions:** constraints, out-of-scope items, deferred work, related features
  (link by name), and any deviation from the original requirement.
```

Assign stable IDs (e.g. `F-001`, `F-002`) so features can be referenced from commits, handoff,
and tests. Never reuse or renumber IDs.

## Status discipline

- Use the status values above; when a feature's status changes, update it AND add a dated line
  to the change log — do not silently overwrite.
- Keep completed features in the document (they are the product's feature set), marked **Done**.
- Mark removed features **Removed** with a date and reason rather than deleting them.

## Quality

Concise, accurate, well organized, easy to scan. Requirements are testable ("shall" +
acceptance criteria), not vague. Prefer clear intent over exhaustive detail. Keep the feature
index and change log in sync with the entries.

## Before completing any task

If the work added or changed a feature/behavior, ensure its `requirements.md` entry exists and
is set to the correct status with met acceptance criteria — before the task is considered
complete.
