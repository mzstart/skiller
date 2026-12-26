---
name: skiller-ui
description: >-
  UI/UX specialist for Skiller: detects existing design codes (adopt mode) or
  establishes a modern, accessible visual system (create mode), persists it in
  .skiller/design-system.md, and guides UI spec, build, review, and standalone
  audit/extract/polish tasks. Use when invoked by /skiller phases on UI work or
  directly via /skiller-ui.
---

# Skiller UI

Ensure every user interface matches the project's existing design system when one exists, or delivers a cohesive, modern, accessible experience when starting fresh.

- **Goal**: visually faithful brownfield UI (`adopt`) or intentional modern greenfield UI (`create`), backed by `.skiller/design-system.md` and verified adaptively.
- **Done when**: the design contract is aligned, every objective check in [ui-checklist.md](./resources/ui-checklist.md) passes, and adaptive verification is recorded.

Follow [../skiller/references/skiller-core.md](../skiller/references/skiller-core.md). User-facing dialogue and prose use `user_language` from `.skiller/config.yaml`; tokens, code identifiers, and structural keywords stay in English. When `local: true` in `.skiller/config.yaml`, keep `.skiller/design-system.md` out of Git (excluded with `.skiller/`).

## Modes

- **Workflow — `spec`** (called by `skiller-spec` when the change touches UI): inspect the repo, create or refresh `.skiller/design-system.md`, populate `## UI / UX Contract` in `design.md`, and flag UI slices (`UI: true`) in `tasks.md`.
- **Workflow — `prototype`** (called by `skiller-spec` at Gate 1: automatically for UI/UX changes in `feature`/`migration`, opt-in otherwise): generate a self-contained interactive prototype at `.skiller/changes/<slug>/prototype/index.html` so the user can test UI/UX and behavior before approving Gate 1 and before any production code is edited.
- **Workflow — `build`** (loaded into UI slice briefs by `skiller-build`): implement the slice strictly within `Allowed Files`, honoring `.skiller/design-system.md` and `design.md`, then run adaptive verification.
- **Workflow — `review`** (Reviewer C lens in `skiller-review`, read-only): evaluate UI files in `git diff <base_branch>...HEAD` against `.skiller/design-system.md` and [ui-checklist.md](./resources/ui-checklist.md), reporting objective `blocker` findings separately from subjective `advisory` polish.
- **Standalone — `/skiller-ui audit [<target>]`**: read-only audit of the target (or UI files in the repo). Leave every file untouched and output a structured report citing `path:line` with `blocker` vs `advisory` items.
- **Standalone — `/skiller-ui extract`** (alias `init`): scan the repository, determine `adopt` vs `create`, and create or update `.skiller/design-system.md`.
- **Standalone — `/skiller-ui <task>`**: design or polish the requested interface directly without Gate 1 / Gate 2 ceremony. Ensure `.skiller/design-system.md` exists (creating or refreshing it first), apply Laziness Protocol (edit only scoped UI files), and run adaptive verification before concluding.

## Step 1: Detect Mode (`adopt` vs `create`)

Inspect existing styling and UI artifacts before choosing a direction, so established products keep visual consistency while fresh scaffolds are not trapped in starter CSS:

1. **Check `.skiller/design-system.md`**: if it already exists, read it and verify it still matches the codebase (refresh if tokens or components changed).
2. **Scan codebase signals**: styling config (`tailwind.config.*`, CSS variables/themes, SCSS/Sass tokens, theme objects for MUI/Chakra/Mantine/Vuetify/Angular Material), shared UI primitives (`components/ui/`, `design-system/`, Storybook), and existing styled views/pages.
3. **Classify the mode**:
   - **`adopt`**: custom theme/tokens exist, a styled component library is configured with project conventions, or at least two views/components share intentional project styling. Extract the real values verbatim (colors, typography, spacing, radii, shadows, layout patterns, component primitives) and reuse them strictly without introducing a competing visual language.
   - **`create`**: greenfield repository with no UI yet, or only unmodified framework boilerplate (such as default Vite, Next.js, Create React App, or Angular starter CSS). Define an intentional, modern visual direction: clear typographic hierarchy, a cohesive palette with semantic roles and WCAG AA contrast, disciplined spacing and surface rhythm, crisp borders/elevation, responsive layout, and complete interactive states. Avoid generic "AI slop" patterns (unmotivated purple-on-white gradients, repetitive uniform card grids, low-contrast muted text, or decorative clutter that obscures primary actions).
4. **Announce the mode visibly**: state `UI mode: adopt` or `UI mode: create` along with the observed signals (at Grill/Gate 1 in `/skiller`, or up front in standalone) so the user can flip the mode in one word before implementation starts.

## Step 2: Persist `.skiller/design-system.md`

Create or update `.skiller/design-system.md` using [design-system.md.tmpl](./resources/design-system.md.tmpl):
- In `adopt` mode, record actual token names, CSS variables, utility patterns, and reusable component paths (`path:line`) found in the repository.
- In `create` mode, define the complete starter token set, typography, breakpoints, component state conventions, and aesthetic guardrails so later features stay visually unified.
- Skip creating `.skiller/design-system.md` when a change has no UI surface (zero cost for backend/CLI work).

## Step 3: Execute the Active Mode

- **In `spec` mode**: fill `## UI / UX Contract` in `.skiller/changes/<slug>/design.md` with the detected mode (`adopt` | `create`), reused tokens/components, required view states (`default`, `loading`, `empty`, `error`, `disabled` as applicable), responsive breakpoints, WCAG AA expectations, and adaptive verification plan. Mark UI slices with `UI: true` in `tasks.md`.
- **In `prototype` mode** (Gate 1 testable preview):
  - Write a single self-contained file `.skiller/changes/<slug>/prototype/index.html` using inline HTML, CSS, and JS (zero external requests, zero dependency installs, and zero edits to production code).
  - Apply the tokens, typography, spacing, surface rhythm, and component conventions from `.skiller/design-system.md` (`adopt` or `create`), or a clean neutral WCAG AA baseline when running opt-in on a non-UI change without a design system.
  - Simulate **scripted interactive behavior** in memory from the change's `Given/When/Then` scenarios: clickable actions that mutate local state, visibly labeled `MOCK` / `FIXTURE` data, support for the required view states (`default`, `loading`, `empty`, `error`, `disabled` as applicable), and a compact **scenario / state switcher** so the user can test the happy path and edge cases directly.
  - Keep basic accessibility and layout guardrails intact: WCAG AA contrast, keyboard navigation and visible focus, `prefers-reduced-motion`, and responsive layout from desktop down to ~375px.
  - Treat the prototype as a throwaway, Git-excluded reference (`skiller-core.md` Section 7): never import it into production code.
- **In `build` or standalone `<task>` mode**:
  - Follow `.skiller/design-system.md` and `design.md` (`## UI / UX Contract` when present).
  - Implement all required states (`default`, `hover`/`focus-visible`, `loading`, `empty`, `error`, `disabled`) relevant to the component or screen.
  - Check every item in [ui-checklist.md](./resources/ui-checklist.md) before finishing, fixing all `blocker` rules.
- **In `review` or standalone `audit` mode** (read-only):
  - Apply [ui-checklist.md](./resources/ui-checklist.md) to the diff (in `review`) or target files (in `audit`).
  - Cite each finding as `UI-NN` with `path:line` and classify it by its severity in [ui-checklist.md](./resources/ui-checklist.md) (`blocker` vs `advisory`). Subjective taste suggestions stay advisory so review iterations converge cleanly.

## Step 4: Adaptive Verification (*Prove It Works*)

Every UI implementation (`build` slice or standalone `<task>`) uses adaptive verification:
1. **Always required**:
   - Verify all `blocker` rules in [ui-checklist.md](./resources/ui-checklist.md) against the changed files.
   - Run the configured verification commands (`lint`, `typecheck`, `build`, `test`) from `.skiller/config.yaml` (skipping any empty/`null` command).
2. **Opportunistic browser check** (when a browser tool, Playwright, or headless Chrome AND a local server or static HTML target are available):
   - Render the affected view at desktop (~1280px) and mobile (~375px) viewports, check for console errors and horizontal overflow (`scrollWidth <= innerWidth`), and capture/inspect a screenshot or DOM check.
   - When no browser tool or runnable render target is available in the environment, log `browser check skipped (no browser tool/server available)` alongside the passing static and build/lint results rather than failing the check.
