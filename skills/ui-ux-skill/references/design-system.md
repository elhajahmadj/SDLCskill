<!-- PROJECT DESIGN-TOKENS — the per-project source of truth for UI.
     This file is a TEMPLATE. It is populated at project-init by the `project-scaffold` skill, which asks the
     user for their brand colors + fonts (or a style-guide image/PDF/Figma export) and writes the real values
     here. Until it is filled, the values below are neutral placeholders — do NOT ship them as a final look. -->

# Project Design System — design tokens

The canonical, human-readable description of **this project's** design language and the **single source of truth**
for all UI. Every web and mobile screen reads from these tokens; nothing hard-codes a colour, font, radius, or
spacing value outside this system.

- **Web tokens:** `src/frontend/web/src/styles.css` (CSS custom properties).
- **Mobile tokens:** `src/frontend/mobile/src/constants/theme.ts` (a TS token object consumed via `useTheme()` /
  `makeStyles`).
- Keep this doc and the two token files in lockstep. When the brand changes, update this doc first, then
  regenerate/update the token files from it.

> **How this file gets its values.** For a **new project**, `project-scaffold` prompts the user to provide brand
> **colors** and **fonts** — pasted values, a palette, or an uploaded style-guide image / PDF / Figma export — and
> writes them here and into the two token files. If the user has no brand yet, it fills a neutral, accessible
> starter palette and marks it **PLACEHOLDER — confirm with the user before launch**. Whenever the user later
> uploads an updated style guide, that becomes the new source of truth and this file is updated to match.

---

## 1. Identity

<!-- FILL FROM BRAND: one or two sentences describing the intended feel — e.g. "a calm, high-contrast light theme
     with a single accent, generous whitespace, and subtle motion." -->

_PLACEHOLDER: describe the visual identity once the brand is known (tone, density, accent strategy, logo/wordmark)._

Theme preference is **Light / Dark / System** (`System` follows the OS `prefers-color-scheme` live). Both
platforms must read as the **same product**.

## 2. Color

Define each role as a token. Expose colours on the web both as a named custom property (`--color-primary`) and as
a bare channel triplet (`--primary: 220 90% 56%`) so `hsl(var(--primary) / <alpha>)` and Tailwind can compose
alpha. Mobile mirrors the same roles in `theme.ts`.

| Role | Light | Dark | Notes |
| --- | --- | --- | --- |
| **primary** | `FILL` | `FILL` | Leading brand colour; pick the value with better contrast on each theme's surface |
| **accent** | `FILL` | `FILL` | Secondary brand / emphasis |
| **secondary** | `FILL` | `FILL` | Supporting brand colour |
| **success** | `FILL` | `FILL` | Positive status |
| **warning** | `FILL` | `FILL` | Caution status |
| **error** | `FILL` | `FILL` | Destructive / failure |
| **info** | `FILL` | `FILL` | Neutral informational |
| **background** | `FILL` | `FILL` | App canvas |
| **surface** | `FILL` | `FILL` | Cards, sheets, menus |
| **surface-variant** | `FILL` | `FILL` | Subtle raised/inset surfaces |
| **border** | `FILL` | `FILL` | Dividers, outlines |
| **text** | `FILL` | `FILL` | Primary text |
| **text-muted** | `FILL` | `FILL` | Secondary text, captions |
| **disabled** | `FILL` | `FILL` | Disabled fg/bg |

**Contrast is mandatory:** every text-on-surface pair must meet WCAG AA (4.5:1 body, 3:1 large text). Validate
after filling real brand values; adjust tints rather than shipping a failing pair.

## 3. Typography

<!-- FILL FROM BRAND: font families + the type scale. -->

| Token | Value | Usage |
| --- | --- | --- |
| **font-sans** | `FILL` (e.g. "Inter, system-ui, sans-serif") | Body, UI |
| **font-display** | `FILL` (or same as sans) | Page titles, headings |
| **font-mono** | `FILL` (e.g. "ui-monospace, monospace") | Code, data |

Type scale (rem): `xs .75 · sm .875 · base 1 · lg 1.125 · xl 1.25 · 2xl 1.5 · 3xl 1.875 · 4xl 2.25`. Keep one scale
across headings, body, captions, labels, buttons, nav, tables, dialogs. Never invent ad-hoc sizes.

## 4. Spacing

Single scale (px): `2 · 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 48 · 64`. Use it for margins, padding, gutters, and
section spacing. No arbitrary values.

## 5. Radius, elevation, motion

- **Radius:** `sm 6px · md 8px · lg 12px · full 9999px` — `FILL` if the brand dictates sharper/rounder.
- **Shadows/elevation:** define 2–3 levels (`sm / md / lg`); keep them subtle and consistent.
- **Motion:** standard durations `fast 120ms · base 200ms · slow 320ms`; springy, interruptible easing for
  user-driven motion. Always honour `prefers-reduced-motion`.

## 6. Components (inherit from tokens)

Buttons (primary/secondary/outline/text/icon/FAB/destructive), text fields, dropdowns, checkboxes, radios,
toggles, cards, dialogs, tables, tabs, tooltips, badges, chips, icons (one icon set only), navigation,
breadcrumbs, pagination, toasts, alerts, empty states, loading/skeletons, status indicators. Every instance
pulls typography, colour, spacing, radius, shadow, and interaction behaviour from the tokens above — no
page-specific one-offs.

## 7. States

Define and reuse: hover, active/pressed, focus (visible ring), disabled, loading, selected, error, empty,
archived. Status set: Success · Warning · Error · Info · Pending · Disabled · Archived — consistent colour + icon
+ label everywhere.

---

_Replace every `FILL` / `PLACEHOLDER` marker with real brand values before launch. Re-run the UI/UX compliance
pass (`ui-ux-skill`) once the tokens are final._
