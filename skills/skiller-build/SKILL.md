---
name: skiller-build
disable-model-invocation: true
description: >-
  Execute vertical slices from .skiller/changes/<slug>/tasks.md sequentially, each
  inline or in a fresh subagent chosen by context and risk, strict TDD, file-scope check,
  coordinator-verified Prove It Works evidence (pass & fail), bounded retries,
  and one commit per slice. Explicitly invoked by /skiller or /skiller-build only.
---

# Skiller Build

Implement `.skiller/changes/<slug>/tasks.md` slice by slice under strict verification and bounded retry rules.

- **Goal**: each slice implemented inside its `Allowed Files`, with behavior proven by commands the coordinator actually observed.
- **Done when**: every slice is `[x]` with a `PASS` entry in `evidence.md` and one commit, and `state.yaml` has `phase: review`.

## Preconditions
1. **Resolve active change** using `../skiller/references/skiller-core.md` (Section 2: Active Change Resolution: handle 0, 1, or >1 changes).
2. Read `.skiller/changes/<slug>/state.yaml`.
3. Verify `gates.gate1_approved == true`. If false, stop here: building without an approved Gate 1 means building an unapproved spec. Instruct the user to approve Gate 1 via `../skiller-spec/SKILL.md` (or `/skiller-spec`).
4. Verify current Git branch matches `state.yaml` (`branch`) and is not `base_branch` from `.skiller/config.yaml`.

## Execution Loop (Sequential Vertical Slices)

Read `.skiller/config.yaml`, `GLOSSARY.md`, `design.md` (if present — optional for trivial `bugfix`), `specs/*.md` (if present), and `tasks.md`.

For each unchecked slice (`SLICE-01`, `SLICE-02`, ...):

1. **Prepare Slice Brief & Preserve Retry State**:
   - Check `state.yaml`:
     - If `current_slice != <SLICE-XX>`: set `phase: build`, `current_slice: <SLICE-XX>`, `slice_attempts: 0`, `updated_at`.
     - If resuming the **same** `current_slice`: **preserve** existing `slice_attempts` (only reset to `0` if the user explicitly asked to retry after an escalation).
   - If `auto: true` and the elapsed time since `state.yaml.started_at` exceeds `timebox`, apply the Timebox stop of `skiller-core.md` Section 10 before starting this slice: the user set that budget to bound unattended work.
   - If `slice_attempts >= limits.max_slice_attempts` (default `3`), ask the user how to proceed before retrying: repeated failures usually mean the slice or the spec is wrong, not the code.
   - Construct the slice brief using [slice-brief.md.tmpl](./resources/slice-brief.md.tmpl) containing just what the fresh worker needs, since extra context dilutes its focus: slice goal, covered `REQ-*` + `Given/When/Then` scenarios, `design.md` interfaces, `Allowed Files`, `config.yaml` commands, TDD mode / escape hatch, Laziness Protocol, and `{{CODEBASE_STANDARDS_PATH}}` set to the absolute path of [../skiller/references/codebase-standards.md](../skiller/references/codebase-standards.md) resolved from this skill's directory. If the worker cannot read files outside the project workspace, the coordinator pastes the `MUST`/`AVOID` rules whose **Applied at** includes `review` from that file into the brief instead (at runtime only, never into skill files).
   - **UI slice context** (when the slice has `UI: true` in `tasks.md` or implements `## UI / UX Contract` from `design.md`): populate `## UI / UX Context` in the slice brief with the resolved path to [../skiller-ui/SKILL.md](../skiller-ui/SKILL.md), [../skiller-ui/resources/ui-checklist.md](../skiller-ui/resources/ui-checklist.md), `.skiller/design-system.md`, `## UI / UX Contract` from `design.md`, and — when `.skiller/changes/<slug>/prototype/index.html` exists locally — its path as a read-only reference (never import the prototype into production code). Omit `## UI / UX Context` on non-UI slices.

2. **Execute Slice (Fresh Subagent or Inline)**:
   - **Fresh subagent** with the Slice Brief when one of these holds: the coordinator's context is already heavy (several slices done, long exploration), the slice is long or risky (many files, data, security, migration), the slice is a UI slice (`UI: true` or implementing `## UI / UX Contract`, so a UI/UX-specialized subagent keeps design-system focus), or this is a retry (a cold context does not repeat the failed reasoning).
   - **Inline** otherwise: execute the Slice Brief in the current session, honoring its file scope and rules. A short, low-risk slice gains nothing from a cold start, which re-reads the context and costs tokens and time.
   - Announce the choice in one line. Without a subagent tool (degraded mode), always run inline.
   - Require the worker to report the **Red** failing test command + the failing line of each scenario's test (unless `escape-hatch` is documented in `design.md`, or the slice is `TDD Mode: characterize` — green on current code + vacuity check instead — or `TDD Mode: invariant`).
   - **Invariant slices (`refactor`)**: before dispatching, the coordinator runs the full test suite and logs it as `SLICE-XX PRE`; it must be green, otherwise stop and report: the previous slice or the baseline is broken, and refactoring on red hides the cause.
   - Check **Promotion Triggers** (`quickfix` / `bugfix` outgrowing scope -> pause and consult `../skiller/references/reclassification.md`).

3. **Coordinator Scope Check, Verification & Bounded Retry (`Prove It Works`)**:
   - **Scope Check**: Run `git status --porcelain` and `git diff --name-only` and compare against the slice's `Allowed Files` (plus `tasks.md`, `evidence.md`, `state.yaml`). If out-of-scope files were modified, either revert accidental edits or pause to update `design.md` / reclassify before proceeding.
   - **Assertion freeze (`invariant` slices)**: inspect `git diff` of test files; any modification or deletion of an existing assertion (beyond import paths/renamed symbols) is a `FAIL` — new tests are allowed (the refactor changed behavior or weakened a test) -> revert it, or stop and consult `../skiller/references/reclassification.md`.
   - **Coordinator Verification**: for a delegated slice, re-run every verification command required by `tasks.md` and `design.md` (including every alternative proof for `escape-hatch` slices, plus configured typecheck/lint if applicable) directly in the workspace and observe the real exit code and output: a subagent's self-reported pass is a claim, not evidence. For UI slices (`UI: true` or implementing `## UI / UX Contract`), also confirm the adaptive UI verification (`blocker` rules from `../skiller-ui/resources/ui-checklist.md` + configured build/lint, plus browser/screenshot check when a browser tool and local render target are available, logging `browser check skipped` when unavailable). For an inline slice, the runs the coordinator executed and observed itself are the evidence; running them a second time adds nothing.
   - **Log Every Run**: Append the coordinator-observed verification result (both `PASS` and `FAIL`) to `.skiller/changes/<slug>/evidence.md` using [evidence.md.tmpl](./resources/evidence.md.tmpl), pasting the verbatim command (no `<...>` placeholders) and an output snippet covering every check mentioned in the entry. Log each `HARNESS-ISSUE` item a worker returns as its own entry (`skiller-core.md` Section 12).
   - **On `FAIL`**:
     - Increment `slice_attempts` in `state.yaml` and update `updated_at`.
     - If `slice_attempts >= limits.max_slice_attempts` (default `3`):
       - Stop and hand over to the user, since another blind retry would burn budget without new information. Summarize what failed across the attempts with exact observed error output (now audited in `evidence.md`), and ask the user how to proceed.
     - If `slice_attempts < max`: diagnose root cause from the observed failure output and retry via Step 2 in a fresh slice subagent (inline in degraded mode), passing the exact failure context in the brief (do not repeat the exact same failing edit).

4. **Commit Validated Slice**:
   - Append both the **Red** failing test proof (command + the failing line of each scenario's test, unless `escape-hatch`; for `characterize` log the green run and the vacuity check; for `invariant` the `PRE` green run takes its place) and the **coordinator-observed** Green verification output to `.skiller/changes/<slug>/evidence.md` (if not already logged in Step 3).
   - Mark `- [x] **SLICE-XX**` in `tasks.md` and update `state.yaml` (`updated_at`).
   - Stage files by name, never with `git add -A` (it would sweep unrelated work into the commit): the slice's scoped files plus `.skiller/changes/<slug>/{tasks.md,evidence.md,state.yaml}` — or, when `local: true` in `.skiller/config.yaml`, just the slice's scoped code and test files, since `.skiller/` stays out of Git in local mode. Create 1 Git commit using the slice's commit message.

## Completion
When all slices in `tasks.md` are `[x]`:
- Update `state.yaml`: `phase: review`, `current_slice: null`, `slice_attempts: 0`, `review_iteration: 0`, `updated_at`.
- Read and execute [../skiller-review/SKILL.md](../skiller-review/SKILL.md).
