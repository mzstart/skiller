# UI / UX & Accessibility Checklist

Single source of truth for UI quality checks across `skiller-ui` (build, audit) and `skiller-review` (Reviewer C). Other skills cite `UI-NN` IDs and this path rather than copying the rules.

## Scope & Severity
- Apply only to UI files **added or modified** by the current change (or explicitly targeted by `/skiller-ui audit <target>`). Leave pre-existing untouched UI outside the diff alone (Laziness Protocol).
- **`blocker` (`UI-01`..`UI-07`)**: objective design-system, state, responsive, or WCAG AA accessibility defects. In `skiller-review`, blockers enter the bounded fix loop.
- **`advisory` (`UI-08`..`UI-10`)**: subjective aesthetic or polish suggestions. Listed in the review/audit summary; never triggers or consumes a review fix iteration.

| ID | Severity | Check |
| :--- | :--- | :--- |
| UI-01 | blocker | Design-system token fidelity |
| UI-02 | blocker | Reuse existing UI primitives |
| UI-03 | blocker | Complete interactive and async states |
| UI-04 | blocker | Responsive layout integrity |
| UI-05 | blocker | WCAG AA contrast and legibility |
| UI-06 | blocker | Semantic HTML, keyboard, and focus accessibility |
| UI-07 | blocker | Respect `prefers-reduced-motion` |
| UI-08 | advisory | Visual hierarchy and scannability |
| UI-09 | advisory | Modern craft and anti-clutter |
| UI-10 | advisory | Micro-interactions and microcopy polish |

## Objective Checks (Blockers)

### UI-01 [blocker] Design-system token fidelity
- **Rule**: Use the colors, typography, spacing, radii, and surface tokens defined in `.skiller/design-system.md` (or the existing codebase theme in `adopt` mode). Avoid hardcoded hex colors, rogue font families, or ad-hoc styles that contradict the theme.
- **Check**: every color, font, and spacing value added in the diff maps to a project token/utility or extends `.skiller/design-system.md` explicitly.

### UI-02 [blocker] Reuse existing UI primitives
- **Rule**: In `adopt` mode (or once primitives exist in `create` mode), reuse existing buttons, inputs, modals, cards, and layout wrappers instead of reimplementing conflicting custom markup.
- **Check**: no new hand-rolled control duplicates an existing project primitive with divergent styling or behavior.

### UI-03 [blocker] Complete interactive and async states
- **Rule**: Every interactive or data-driven view handles the states relevant to its contract: `default`, `loading`, `empty`, `error`, and `disabled`.
- **Check**: async views do not flash broken blank screens on loading/empty/error; form controls reflect disabled and validation error states cleanly.

### UI-04 [blocker] Responsive layout integrity
- **Rule**: Layouts adapt cleanly across desktop and mobile viewports (down to 375px wide) without horizontal overflow, clipped text, or unreachable controls.
- **Check**: no fixed pixel widths that overflow small screens; containers wrap, stack, or scroll intentionally (`scrollWidth <= viewportWidth` when verified in browser).

### UI-05 [blocker] WCAG AA contrast and legibility
- **Rule**: Text and interactive controls meet WCAG AA contrast ratios (>= 4.5:1 for normal text, >= 3:1 for large text and UI components/borders) in every supported theme (light and dark).
- **Check**: no muted text on low-contrast surfaces, no white text on pale accents, and body font size remains readable (>= 14px / 0.875rem for primary copy).

### UI-06 [blocker] Semantic HTML, keyboard, and focus accessibility
- **Rule**: Interactive controls use semantic elements (`button`, `a`, `input`, `select`, or properly labeled ARIA widgets), remain operable by keyboard (`Tab`, `Enter`/`Space`, `Esc` for overlays), expose a visible `:focus-visible` indicator, and provide labels (`<label>`, `aria-label`, `alt`).
- **Check**: no clickable `<div>`/`<span>` without keyboard handling and role; no `outline: none` without a visible replacement focus style; icon-only buttons have accessible names.

### UI-07 [blocker] Respect `prefers-reduced-motion`
- **Rule**: When the diff introduces CSS animations, smooth scrolling, or motion transitions, neutralize or reduce them under `@media (prefers-reduced-motion: reduce)` (or the framework's reduced-motion utility).
- **Check**: newly added `@keyframes` or non-trivial transitions are paired with reduced-motion handling.

## Subjective Checks (Advisories — Polish Only)

### UI-08 [advisory] Visual hierarchy and scannability
- **Guidance**: Primary actions stand out clearly from secondary ones; headings, grouping, and whitespace let a user scan the screen in seconds.

### UI-09 [advisory] Modern craft and anti-clutter
- **Guidance**: In `create` mode, maintain an intentional, cohesive aesthetic (balanced density, crisp alignment, purposeful accents) without generic boilerplate gradients, repetitive card walls, or decorative noise.

### UI-10 [advisory] Micro-interactions and microcopy polish
- **Guidance**: Hover/active feedback feels responsive and subtle; empty states and error messages guide the user toward the next action clearly.
