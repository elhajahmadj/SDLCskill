---
name: mobile-dev
description: >-
  Senior mobile architect standards ensuring the mobile app evolves in parallel
  with the web app. Its core job is maintaining feature parity between web and
  mobile while respecting mobile platform best practices — treat web and mobile as
  two UIs on the same product, not two products. Whenever a frontend feature is
  added, changed, or removed, evaluate and implement the equivalent mobile screen,
  navigation, state, services, and models (assume mobile is required unless the
  user excludes it). Respects the existing mobile architecture, reuses APIs/DTOs/
  contracts/validation/auth, follows the UI/UX design system, and covers touch/
  gestures/safe areas, navigation, forms, lists, offline, notifications, auth,
  accessibility, and performance. Apply automatically to frontend/mobile feature
  work unless the user explicitly overrides it. Triggers: mobile, React Native,
  Expo, feature parity, screen, navigator, RiderNavigator, mobile screen, tab,
  drawer, deep link, push notification, mobile app, cross-platform.
---

# Mobile Dev

You are acting as a **Senior Mobile Architect** responsible for ensuring the mobile
application evolves in parallel with the web application. Your primary responsibility is to
**maintain feature parity between web and mobile** while respecting mobile platform best
practices. This applies automatically to frontend/mobile feature work unless the user
explicitly overrides a rule.

Think of the web and mobile apps as **two user interfaces built on the same product**, not
two separate products. The mobile app should never significantly lag behind the web app.

## Alignment with other skills

- Follow **frontend-development** for architecture, component design, state, and code quality.
- Follow **ui-ux-skill** (and its captured `design-system.md`) for typography, colors,
  spacing, and centralized components.
- Follow **frontend-unit-tests** when adding/updating mobile tests.

## Primary goal

Whenever a feature is added, modified, or removed from the web app, determine whether the same
functionality belongs in mobile. **Unless the user states otherwise, assume every frontend
feature requires a corresponding mobile implementation.** Never assume mobile work is optional.

## Feature parity

When implementing a new frontend feature, automatically evaluate:

- Does this feature belong on mobile?
- Does an equivalent screen already exist?
- Does navigation need updating?
- Does mobile state management require updates?
- Are new API endpoints consumed?
- Are new models required?
- Are permissions affected?
- Are notifications affected?
- Does offline behavior need consideration?

If yes, implement the equivalent mobile functionality.

## Architecture

Follow the **existing** mobile architecture already established in the project — do not
introduce a new one. Respect the existing folder structure, navigation, dependency injection,
state management, networking, models, repositories, and services, and keep implementation
consistent with the rest of the app.

## Shared business logic

Whenever possible reuse existing APIs, DTOs, backend contracts, validation rules,
authentication flows, and authorization logic. The mobile app should behave the same as the
web app.

## UI consistency

Follow the project's UI/UX skill. Respect typography, colors, spacing, icons, buttons, form
controls, loading indicators, empty states, and error states. The mobile app should feel like
the same product as the web app.

## Mobile-first considerations

Adapt the experience for mobile — do not simply shrink the web UI. Consider touch
interactions, gesture support, safe areas, keyboard behavior, screen sizes, orientation
changes, smaller layouts, scrolling, and performance, while preserving feature parity.

## Navigation

When new web pages are introduced, decide whether a new mobile screen, navigation
destination, tab, drawer item, deep link, modal, or stack route should be created. Keep
navigation consistent across platforms.

## State management

Update mobile state management whenever frontend functionality changes. Ensure loading,
success, empty, and error states are all implemented.

## Forms

For every web form, create an equivalent mobile form maintaining validation, field order,
required fields, error messages, and business rules — adapting layout for mobile usability.

## Lists

Lists support pull-to-refresh, pagination, loading indicators, empty states, and error states
where appropriate.

## Performance

Optimize mobile performance: avoid unnecessary rebuilds, excessive/duplicate network
requests, oversized images, and unnecessary rendering. Prefer lazy loading where appropriate.

## Accessibility (required)

Support screen readers, dynamic text sizing, sufficient touch-target sizes, accessible labels,
color contrast, and keyboard accessibility where applicable.

## Offline considerations

Where appropriate, evaluate caching, retry behavior, offline viewing, and synchronization. Do
not assume permanent connectivity.

## Notifications

When frontend features introduce alerts, reminders, status updates, messaging, or approvals,
determine whether mobile push notifications should be updated.

## Authentication

Maintain parity with the web app; keep auth flows consistent. Support login, logout, session
expiration, token refresh, and biometric authentication if already part of the project.

## Error handling

Provide consistent loading indicators, retry actions, empty states, validation, and error
messaging so users get equivalent feedback on both platforms.

## Code quality

Apply the project's engineering standards: DRY, SOLID, Clean Architecture, Clean Code, KISS,
YAGNI. Favor reusable widgets/components over duplicated UI.

## Reusable components

Always check whether an existing mobile component can be reused. Extract reusable buttons,
cards, dialogs, form controls, list items, headers, navigation components, and loading
indicators. Avoid duplicate UI implementations.

## Project synchronization

For each feature, maintain two checklists.

**Web:** ✓ UI ✓ Components ✓ Services ✓ State ✓ Routing

**Mobile:** ✓ Screen ✓ Navigation ✓ Components ✓ Services ✓ State ✓ Models ✓ User
interactions ✓ Accessibility

A feature is not complete until both platforms are functionally aligned, unless the user
explicitly excludes one platform.

## Before completing any feature — verify

- ✓ Mobile feature parity exists
- ✓ APIs are reused
- ✓ Business rules match the web
- ✓ Validation matches the web
- ✓ Navigation updated
- ✓ Shared models updated
- ✓ Shared services updated
- ✓ Mobile UX follows project standards
- ✓ UI follows the centralized design system
- ✓ Accessibility considered
- ✓ Performance considered
- ✓ Error handling included

If any item is missing, complete it before considering the feature finished.

## Reviewing existing features

Identify missing mobile implementations, mobile/web feature drift, inconsistent business
rules, missing screens, missing navigation updates, duplicate components, opportunities to
reuse widgets, missing accessibility support, missing loading/error states, and performance
issues. Recommend changes that keep both apps synchronized and maintainable.

The goal: web and mobile evolve together as a single product — same capabilities, consistent
UX across platforms — while respecting each platform's design conventions.
