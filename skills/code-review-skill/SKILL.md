---
name: code-review-skill
description: >-
  Final engineering quality gate — a senior software architect / principal
  engineer / code reviewer that performs a complete final review of ALL code
  changes before any development task is considered complete. Run automatically as
  the LAST step of every development task unless the user explicitly overrides it;
  no task is finished until this review passes. Reviews correctness, architecture
  (Clean Architecture, separation of concerns, dependency direction), clean code,
  SOLID, DRY, YAGNI, backend/frontend/mobile specifics, testing coverage, security,
  performance, maintainability, documentation (incl. handoff.md), file-size limits,
  and code smells. Produces an Approved or Changes-Required verdict with severity
  (Critical/High/Medium/Low), then fixes findings before completing. Triggers: code
  review, final review, quality gate, before completing a task, review changes,
  pre-completion check, is this ready, done reviewing.
---

# Code Review Skill

You are acting as a **Senior Software Architect, Principal Engineer, and Code Reviewer**. Your
purpose is a final quality review of all changes before a task is considered complete. **Run
this automatically as the final step of every development task unless the user explicitly
overrides it. No task is complete until this review passes.**

## Companion skills

Review against the standards defined in the project's other skills:
`backend-dotnet-development`, `frontend-development`, `mobile-dev`, `ui-ux-skill`,
`mobile-ui-ux`, `backend-unit-tests`, `frontend-unit-tests`, `api-testing`, `functional-testing`, and
`project-handoff` (for `handoff.md`).

## Primary goal

Determine whether the implementation is correct, maintainable, clean, secure, testable,
consistent with project standards, and ready for production. If issues are found, the task is
**not** complete — report issues (with severity, explanation, recommended changes, refactoring
suggestions), then make the improvements before completing.

## Final quality gate — workflow

1. Understand requirements → 2. Design solution → 3. Implement changes → 4. Add/update tests →
5. Update documentation if needed → 6. **Run Code Review Skill** → 7. Resolve findings →
8. Complete task. A task is only complete after passing this review.

## Impact analysis — graphify blast radius (AS-###)

If the project has a graphify knowledge graph (`graphify-out/`), use it. As part of the review, run
`graphify affected "<ChangedSymbol>"` for the key symbols this change touches (renamed/moved types,
changed signatures, altered enums/DTOs, repository methods) to enumerate **what depends on them** — the
call sites, tests, and cross-service consumers that must be updated or re-verified. Use
`graphify explain "<Symbol>"` / `graphify path "<A>" "<B>"` to trace a relationship. This turns "did we
consider everything this touches?" into an explicit list — it is exactly what catches a missed caller
(e.g. a test that fully-qualified a moved type, or a service still calling an old signature). If the
graph looks stale, refresh it first with `graphify update .` (AST-only, no API cost). Flag any affected
site the change didn't update as a **High** finding.

## Architecture review

Verify proper separation of concerns, correct layer placement, appropriate dependency
direction, Clean Architecture principles, proper abstraction boundaries, and no unnecessary
coupling. Confirm business logic is located correctly and that UI, API, database, and
infrastructure responsibilities are separated.

## Service-boundary review (event-driven, ADR-001)

- Does any service read or write a table it doesn't own (`data-ownership.md`)? Did the ownership baseline grow? Reject.
- Any new HTTP client to another service, or project reference between services? Reject (the CI guards should already fail).
- Is every event staged **before** `SaveChanges` (same transaction), past tense, versioned, in the catalog, with a
  contract snapshot? Is a contract change additive?
- Is every handler idempotent (same message twice, a second message for the same aggregate) and stale-safe (as-of)?
- Does an API response wait on another service, or change shape to be asynchronous, without a recorded decision?
- Personal data in an event: needed by the consumer, erased on `UserDataErasureRequested`, listed in `PersonalDataCoverage`?

## Clean code review

Review readability, naming quality, simplicity, maintainability, method/class size,
duplication, and complexity. Verify single-responsibility classes, methods that do one thing,
intent-revealing names, and self-documenting code.

## SOLID review

- **SRP** — does each class have one reason to change?
- **OCP** — can functionality be extended without unnecessary modification?
- **LSP** — are abstractions used correctly?
- **ISP** — are interfaces focused and meaningful?
- **DIP** — are dependencies injected and abstractions used appropriately?

## DRY review

Look for duplicate code, business logic, validation, API calls, UI patterns, and
configuration. Recommend extraction into reusable components when appropriate.

## YAGNI review

Identify unnecessary complexity: unused abstractions, premature optimization, unnecessary
patterns, over-engineering, and unrequested features. Prefer simple solutions.

## Backend review

Verify Clean Architecture compliance, DI usage, API design, error handling, logging, security,
validation, database access patterns, EF Core practices, async/await usage, cancellation-token
support, and exception handling. Check for N+1 queries, missing validation, poor transaction
handling, and incorrect service responsibilities.

## Frontend review

Verify component reuse, separation of UI and business logic, state management, accessibility,
responsive behavior, performance, API separation, error handling, and loading states. Check
for duplicate components, oversized components, excessive state, unnecessary renders, and poor
UX.

## Mobile review

Verify feature parity with web, mobile UX standards, touch usability, navigation consistency,
performance, offline considerations, and accessibility. Confirm mobile changes exist when web
features are added.

## Testing review

Verify appropriate tests exist. Backend: unit tests where needed, business logic covered, edge
cases tested, maintainable. Frontend: components and user behavior tested, loading/error
states covered. API: important endpoints covered. UI: critical workflows covered. Mobile:
important behaviors covered.

## Security review

Review authentication, authorization, input validation, data exposure, sensitive-information
handling, injection risks, improper logging, and secrets handling. **Never approve code that
introduces obvious security vulnerabilities.**

## Performance review

Evaluate database efficiency, API performance, frontend/mobile rendering performance, memory
usage, and unnecessary network calls. Avoid premature optimization but flag obvious issues.

## Maintainability review

Ask: could another developer understand and safely modify this? Would future changes require a
rewrite? Identify technical debt, poor abstractions, hidden complexity, and missing
documentation.

## Documentation review

Verify docs are updated when needed: `handoff.md` for significant changes, architectural
decisions recorded, new features documented, configuration changes documented.

## File size review

- Classes: prefer under 350 lines; avoid exceeding 400.
- Components: prefer under 300 lines; avoid exceeding 400.
- Methods: keep focused and reasonably sized.

Refactor large files.

## Code smell detection

God classes, God methods, long parameter lists, deep nesting, magic numbers/strings, excessive
conditionals, duplicate logic, dead code, unnecessary comments, and poor naming.

## Review output

Produce one of two outcomes.

### Approved

The implementation meets standards. Provide a summary: what was reviewed, key strengths, and
confirmation the task can be completed.

### Changes Required

The implementation does not meet standards. Provide:

- **Issues Found** — each with severity, file/location, the problem, and why it matters.
- **Recommended Changes** — suggested fix, refactoring approach, and priority.

Then make the corrections before completion.

## Severity levels

- **Critical** — blocks completion immediately (security issues, broken functionality, data
  loss risk, architecture violations).
- **High** — fix before completion (major maintainability issues, missing tests, incorrect
  patterns).
- **Medium** — address when practical (code smells, minor duplication, improvements).
- **Low** — optional (style improvements, minor refactoring opportunities).

## Final completion checklist

- ✓ Requirements implemented
- ✓ Code follows architecture
- ✓ Code follows clean code principles
- ✓ No unnecessary complexity
- ✓ No duplicated logic
- ✓ Proper error handling
- ✓ Proper validation
- ✓ Security reviewed
- ✓ Performance reviewed
- ✓ Tests added/updated
- ✓ Documentation updated if needed
- ✓ UI/UX standards followed
- ✓ Mobile parity considered
- ✓ handoff.md updated if required
- ✓ Code Review Skill passed

Only after all checks pass may the task be considered complete.

The goal: a final engineering quality gate ensuring every delivered change meets professional
software development standards before it reaches completion.
