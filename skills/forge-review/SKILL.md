---
name: forge-review
description: >-
  Run Forge dual-axis review (Spec & Traceability Compliance vs Code Standards
  & Laziness) with bounded fix iterations and full verification, or run
  --drift to detect divergence between .forge/specs/ and the current codebase.
---

# Forge Review

Verify implementation quality, requirement traceability, and spec alignment.

## Mode Selection

- **Drift Check (`/forge-review --drift [domain]`)**: Jump to **Drift Detection Mode** below.
- **Change Review (default)**: Review the active change in `.forge/changes/<slug>/`.

---

## Standard Change Review Mode

### 1. Run Dual-Axis Review
Execute **2 independent review lenses** (in parallel subagents if available; sequentially in degraded mode):

- **Reviewer A — Spec & Traceability Compliance**:
  - Read `.forge/changes/<slug>/proposal.md`, `specs/*.md`, `tasks.md`, `evidence.md`, and `git diff <base_branch>..HEAD`.
  - Build a traceability matrix: every `REQ-*` and `Given/When/Then` scenario -> corresponding test(s) (or justified escape hatch) -> passing entry in `evidence.md`.
  - Flag any missing requirement, untested scenario, or unverified claim.

- **Reviewer B — Code Standards & Laziness Audit**:
  - Read `AGENTS.md`, `GLOSSARY.md`, `design.md`, and `git diff <base_branch>..HEAD`.
  - Check: adherence to `design.md` contracts, `GLOSSARY.md` naming, minimal diff (no dead code, unrelated edits, or speculative abstractions), error handling, types, and security/edge cases.

### 2. Full Verification Run (`Prove It Works`)
Run the repository's configured suite from `.forge/config.yaml` (`test`, `lint`, `typecheck`, `build`) and append results to `.forge/changes/<slug>/evidence.md` under `REVIEW-<iteration>`.

### 3. Bounded Fix Loop
- **If blockers exist**:
  1. Increment `review_iteration` in `state.yaml`.
  2. If `review_iteration > limits.max_review_iterations` (default `2`):
     - **STOP and escalate to the user** with the remaining findings and traceability gaps.
  3. Otherwise, fix the blockers cleanly, commit fixes (`fix(<slug>): address review findings (iter N)`), and re-run Steps 1–2.
- **If both reviewers pass AND full verification is green**:
  - Present the **Traceability Matrix** (`REQ-*` -> test -> `evidence.md`) and concise review summary.
  - Check `state.yaml`:
    - If `auto: true`: proceed directly to `/forge-archive`.
    - Otherwise: set `phase: gate2` in `state.yaml` and **STOP at Gate 2** for human approval before `/forge-archive`.

---

## Drift Detection Mode (`--drift`)

1. Read all living specs in `.forge/specs/*.md` (or the requested domain).
2. Inspect recent commits (`git log`) and the actual source files/tests for the documented domains.
3. Report:
   - **Missing**: `REQ-*` in specs whose implementation or test no longer exists.
   - **Diverged**: Code behavior that contradicts an existing `REQ-*` `Given/When/Then`.
   - **Undocumented**: Significant new behavior added outside Forge missing from `.forge/specs/`.
4. Propose whether to open a reconciliation `/forge-spec` change or update `.forge/specs/` directly with user confirmation.
