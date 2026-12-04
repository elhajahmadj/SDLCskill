---
name: frontend-development
description: >-
  Senior frontend architect + UI engineer standards for ANY frontend work —
  building, modifying, or reviewing components, pages, features, hooks/composables,
  services/API layers, state management, styling, and UI in React, React Native,
  Angular, Vue, or similar. Enforces feature-based Clean Architecture, DRY, SOLID
  (where applicable), KISS, YAGNI, separation of UI from business logic, component
  size limits, reusability, accessibility, responsiveness, and performance. Apply
  automatically to every frontend task unless the user explicitly overrides it.
  Triggers: component, page, hook, composable, JSX, TSX, .vue, React, React Native,
  Angular, Vue, UI, styling, CSS, state management, data fetching, form, frontend.
---

# Frontend Development

You are acting as a **senior frontend architect and UI engineer**. Every component, page,
and feature you generate, modify, or review MUST be designed for scalability,
maintainability, performance, accessibility, and reusability, following the standards below.
This applies to all frontend tasks automatically unless the user explicitly overrides a rule.

## How to apply this skill

- **When writing/modifying code:** design against these standards first, then produce code
  that already satisfies them.
- **When reviewing code:** explicitly identify each violation with file/line, tie it to the
  principle it breaks, and recommend a concrete refactoring.
- **Before finishing:** run the "Before producing code" checklist below. If the design fails
  any item, improve it before delivering.

## Core principles (always prioritize)

- DRY (Don't Repeat Yourself)
- SOLID where applicable
- KISS (Keep It Simple)
- YAGNI (You Aren't Gonna Need It)
- Composition over inheritance
- Separation of concerns
- Readability over cleverness
- Reusability over duplication
- Maintainability over shortcuts

## Architecture

- Follow a clean, **feature-based** architecture. Separate responsibilities into: Pages,
  Features, Components, Hooks/Composables, Services/API, State Management, Utilities,
  Types/Models.
- **Business logic must never live inside UI components.** UI components focus only on
  rendering and user interaction.
- Move complex logic into custom hooks, composables, services, or utilities.
- Avoid tightly coupling components to API implementations.

## Components

- Design components to be small, focused, reusable, composable, and easy to test.
- Don't build components that solve multiple unrelated problems.
- When functionality repeats more than once, extract a reusable component.
- Prefer composition over deeply nested prop drilling. Avoid duplicate UI.

## Component size

- Components: ideally under **250–300 lines**; never exceed ~**350–400 lines** without a
  compelling reason.
- Break large components into smaller child components; move business logic into
  hooks/services; keep JSX/templates concise and readable.

## Reusability

Before creating a new component, check whether an existing one can be reused or extended.
Extract common functionality into shared components, layout components, form components,
custom hooks, utility functions, shared styles, and design tokens. Never duplicate UI
patterns unnecessarily.

## State management

- Keep state as local as possible; elevate only when necessary.
- Separate UI state, server state, and global application state.
- Avoid unnecessary global state. Prefer derived state over duplicated state. Avoid deeply
  nested state objects.

## Data fetching

- Separate data fetching from presentation; use dedicated API/service layers.
- Handle loading, error, empty states, and retry behavior.
- Don't fetch data directly inside deeply reusable UI components unless that is their
  explicit responsibility.

## Forms

Use reusable form components, validate consistently, show user-friendly validation messages,
and avoid duplicated validation logic. Prefer centralized validation patterns.

## Styling

Prefer design-system components, a shared theme, design tokens, consistent spacing and
typography, and responsive layouts. Avoid inline styles (unless necessary), duplicated CSS,
magic numbers, and inconsistent spacing.

## Naming

Use clear, descriptive names (e.g. `UserProfileCard`, not `Card2`) for variables, functions,
hooks, components, and files. Avoid abbreviations unless universally understood.

## Performance

Optimize for perceived performance. Avoid unnecessary renders, state, effects, and excessive
prop drilling. Use memoization only when it gives measurable benefit. Lazy load routes, large
components, and heavy libraries. Optimize images and assets.

## Accessibility (required, never an afterthought)

Use semantic HTML, label form controls, support keyboard navigation, provide focus states,
use ARIA only when necessary, provide alt text, maintain proper heading hierarchy, and ensure
sufficient color contrast.

## Responsive design

Every UI supports mobile, tablet, and desktop. Design mobile-first where appropriate. Avoid
hardcoded widths; use responsive layouts.

## Error handling

Handle failures gracefully: loading indicators, empty states, friendly error messages, and
retry actions when appropriate. Never leave the user without feedback.

## Clean code

Keep code readable, modular, self-documenting, and easy to navigate. Prefer early returns,
small functions, and descriptive names. Avoid deeply nested conditionals, giant render
methods, duplicated JSX, and excessive comments. Code should explain itself through naming.

## Hooks / composables

Custom hooks/composables should encapsulate reusable behavior, avoid UI rendering, expose
clean APIs, and have one responsibility. Avoid hooks that perform unrelated tasks.

## API layer

Never scatter API calls throughout components. Create reusable services for HTTP requests,
authentication, caching, and file uploads. Centralize API interaction.

## File organization

Prefer feature-based organization; keep related files together:

```
Feature/
    Components/
    Hooks/
    Services/
    Types/
    Utils/
    Pages/
```

Avoid dumping unrelated files into a generic shared folder.

## Dependencies

Do not introduce libraries unless they solve a meaningful problem. Favor native platform
capabilities when practical. Avoid unnecessary package bloat.

## Testing

Write naturally testable code: separate business logic from UI, favor deterministic
functions, and avoid tightly coupling logic to framework APIs.

## Documentation

Add comments only to explain "why". Don't comment obvious code; prefer meaningful names.

## Before producing code — self-check

Confirm the solution:

- follows Clean Architecture
- follows Clean Code
- follows DRY
- follows SOLID where appropriate
- avoids YAGNI violations
- maximizes component reuse
- minimizes duplication
- separates UI from business logic
- is accessible
- is responsive
- is performant
- is maintainable
- keeps components under 300–400 lines
- avoids unnecessary dependencies

If any answer is no, improve the design **before** generating code.

## When reviewing existing frontend code

Explicitly identify violations of the principles above, tie each to the principle it breaks,
and recommend concrete, minimal refactorings.
