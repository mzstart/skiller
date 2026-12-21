---
name: skiller-review
description: >-
  Run Skiller dual-axis review (Spec & Traceability Compliance vs Code Standards
  & Laziness) with bounded fix iterations and full verification, or run
  --drift to detect divergence between .skiller/specs/ and the current codebase.
  Use only in repositories configured with .skiller/ when asked for a Skiller
  review, /skiller-review, or --drift check.
---

# Skiller Review

Verify implementation quality, requirement traceability, and spec alignment.

- **Goal**: find what the diff gets wrong against the spec and the codebase standards, fix it within scope, and prove the result.
- **Done when**: no blocker remains, a `REVIEW-<n>` `PASS` entry is in `evidence.md`, and `state.yaml` has `phase: gate2` (or `archive` when `auto: true`).

## Mode Selection

- **Drift Check (`/skiller-review --drift [domain]`)**: Jump to **Drift Detection Mode** below.
- **Change Review (default)**: Review the active change in `.skiller/changes/<slug>/`.

---

## Standard Change Review Mode

### 0. Resolve Active Change
Resolve `<slug>` using `../skiller/references/skiller-core.md` (Section 2: Active Change Resolution: handle 0, 1, or >1 active changes) and read `.skiller/changes/<slug>/state.yaml`.
If `review_iteration >= limits.max_review_iterations` on entry because the user explicitly requested a re-review after an escalation (e.g., after manual fixes), reset `review_iteration: 0` first.
Increment `review_iteration` at the start of each pass so the first pass is `REVIEW-1` (`review_iteration: 1`), the second is `REVIEW-2`, etc.

### 1. Run Read-Only Review Lenses
Execute independent read-only review lenses (in parallel subagents if available; sequentially in degraded mode). Reviewers report and leave files unedited; the coordinator applies fixes in Step 3, which avoids concurrent edit conflicts.

- **Reviewer A — Spec & Traceability Compliance (Read-Only)**:
  - Read `.skiller/changes/<slug>/proposal.md`, `specs/*.md`, `tasks.md`, `evidence.md`, and `git diff <base_branch>...HEAD`.
  - Build a traceability matrix: every `REQ-*` and `Given/When/Then` scenario -> corresponding test(s) (or justified escape hatch) -> passing entry in `evidence.md`.
  - Flag any missing requirement, untested scenario, or unverified claim.
  - **State transitions**: for every state, status, or phase transition the diff introduces or changes (a status set, kept, or reopened; a `phase` moved; a flag flipped), check that a `REQ-*` covers it and that it agrees with the consistency rules already written in the specs, `design.md`, and the code. A transition without a requirement, or a new requirement about a state or status that no consistency rule enforces, is a blocker: missing invariants are the defects that line-by-line review misses.
  - **`refactor` variant**: replace the `REQ-*` matrix with an **invariant matrix** (invariant from `proposal.md` -> test from `design.md` -> green `evidence.md` entry), confirm public contracts listed in `design.md` are unchanged in the diff, and flag any modified test assertion beyond mechanical import/rename updates.

- **Reviewer B — Code Standards & Laziness Audit (Read-Only)**:
  - Read `AGENTS.md`, `GLOSSARY.md`, `design.md` (if present), [../skiller/references/codebase-standards.md](../skiller/references/codebase-standards.md), and `git diff <base_branch>...HEAD`.
  - For `refactor`: confirm the target structure from `design.md` was reached and no behavior edits are mixed into structural commits.
  - Check: adherence to `design.md` contracts, `GLOSSARY.md` naming, minimal diff (no dead code, unrelated edits, or speculative abstractions), error handling, types, and security/edge cases.
  - Apply every `STD-*` rule whose **Applied at** includes `review` to the lines added or modified in the diff only (moved-unchanged code and pre-existing code are out of scope). Cite each finding as `STD-NN` with `file:line`, and classify it by the rule's level: `MUST`/`AVOID` -> **blocker**, `SHOULD` -> **advisory**.

- **Reviewer C — UI/UX & Accessibility (Read-Only, conditional on UI diffs)**:
  - Launch **in parallel with A and B** when `git diff --name-only <base_branch>...HEAD` touches UI files (components, views, styles/CSS/tokens, HTML/templates) or any slice in `tasks.md` has `UI: true`. Skip completely on non-UI changes.
  - Read `.skiller/design-system.md` (if present), `design.md` (`## UI / UX Contract`), [../skiller-ui/resources/ui-checklist.md](../skiller-ui/resources/ui-checklist.md), and the UI portion of `git diff <base_branch>...HEAD`.
  - Apply `ui-checklist.md` to added or modified UI lines only. Cite each finding as `UI-NN` with `file:line`, classifying each by its severity in `ui-checklist.md`: objective `blocker` rules (design-system violations, missing required states, broken responsive layout, WCAG AA contrast/keyboard/focus/motion issues) -> **blocker**; subjective `advisory` polish rules -> **advisory**.
  - Confirm `evidence.md` records adaptive UI verification (static checklist + configured build/lint, plus browser/screenshot result or an explicit `browser check skipped` note when no browser tool/server is available).

### 2. Full Verification Run (`Prove It Works`)
Run the suite only when something changed since the last full run:
- **Reuse** when all of these hold: the working tree is clean outside `.skiller/`, HEAD is still the final slice's commit (`git log -1 --format=%s` matches its commit message in `tasks.md`), and the latest `evidence.md` entry for that slice is a `PASS` covering every configured command (`test`, `lint`, `typecheck`, `build` from `.skiller/config.yaml`). Append a `REVIEW-<iteration>` entry with `HEAD` (`git rev-parse --short HEAD`) and `Reused: <entry heading>` instead of re-running.
- **Run** otherwise (a review fix commit, a dirty tree, or a slice entry that covered only part of the suite): the coordinator runs the configured suite directly and appends the results, with `HEAD`, to `.skiller/changes/<slug>/evidence.md` under `REVIEW-<iteration>`.

### 3. Bounded Fix Loop & Gate 2 Transition
Advisory findings (`SHOULD` rules of `codebase-standards.md` and `advisory` polish rules of `ui-checklist.md`) never count as blockers: they are listed in the review summary and never trigger or consume a fix iteration.

- **If blockers exist**:
  1. Check `state.yaml.review_iteration` (already incremented at Step 0 for this pass):
     - If `review_iteration >= limits.max_review_iterations` (default `2`):
       - Escalate to the user with the remaining findings and traceability gaps: a third pass of the same fixes rarely converges.
  2. Otherwise, **the coordinator** fixes the blockers sequentially (strictly within the change's scope under Laziness Protocol), stages the fixed files by name plus `state.yaml` and `evidence.md` (no `git add -A`, which would sweep in unrelated work; when `local: true` in `.skiller/config.yaml`, stage just the fixed code/test files and omit `.skiller/`), commits (`fix(<slug>): address review findings (iter N)`), and re-runs from Step 0 (which increments `review_iteration` and records the new `REVIEW-N` verification in `evidence.md`).
- **If all active reviewers pass AND full verification is green**:
  - Present the **Traceability Matrix** (`REQ-*` -> test -> `evidence.md`), a concise review summary (including any `STD-*` or `UI-*` advisories), and the **How to Test & Data Provenance** block defined in [../skiller/references/skiller-core.md](../skiller/references/skiller-core.md) Section 13 (local app entry point, assisted launch when safe and non-destructive in interactive mode, concise steps, and real vs `MOCK`/`STUB`/`FIXTURE`/`HARDCODED` data sources) so the user can try the change right away and see where its data comes from.
  - Check `state.yaml.auto`:
    - If `auto: true`: keep the summary (including **How to Test & Data Provenance** with the ready-to-run command, without launching a persistent background server) visible without stopping for approval, update `state.yaml` (`phase: archive`, `updated_at`), and read and execute [../skiller-archive/SKILL.md](../skiller-archive/SKILL.md).
    - Otherwise (`auto: false`): update `state.yaml` (`phase: gate2`, `gates.gate2_approved: false`, `updated_at`), note any background app process launched for testing (offering to stop it upon decision), and **STOP at Gate 2** for human approval.
  - **Upon user approval of Gate 2**: if Skiller launched a background process for Gate 2, ask whether to stop it so no port is left occupied; immediately update `state.yaml` (`gates.gate2_approved: true`, `phase: archive`, `updated_at`), then read and execute [../skiller-archive/SKILL.md](../skiller-archive/SKILL.md).
  - **Upon user rejection / refinement request at Gate 2**:
    - If Skiller launched a background process for Gate 2, offer to stop it (or keep it running if the user plans to keep checking).
    - If requirements or scope changed: update `state.yaml` (`phase: spec`, `gates.gate1_approved: false`, `review_iteration: 0`) and return to `../skiller-spec/SKILL.md` to update specs/slices and re-approve Gate 1.
    - If implementation tweaks only (within existing `REQ-*`): add/re-open the affected slice in `tasks.md` (if needed), set `state.yaml` (`phase: build`, `review_iteration: 0`), and return to `../skiller-build/SKILL.md`.

---

## Drift Detection Mode (`--drift`)

1. Read all living specs in `.skiller/specs/*.md` (or the requested domain).
2. Inspect recent commits (`git log`) and the actual source files/tests for the documented domains.
3. Report:
   - **Missing**: `REQ-*` in specs whose implementation or test no longer exists.
   - **Diverged**: Code behavior that contradicts an existing `REQ-*` `Given/When/Then`.
   - **Undocumented**: Significant new behavior added outside Skiller missing from `.skiller/specs/`.
4. Propose whether to open a reconciliation `/skiller-spec` change or update `.skiller/specs/` directly with user confirmation.
