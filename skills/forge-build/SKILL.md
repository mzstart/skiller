---
name: forge-build
disable-model-invocation: true
description: >-
  Execute vertical slices from .forge/changes/<slug>/tasks.md sequentially with
  fresh slice subagents (or sequential fallback), strict TDD, Laziness Protocol,
  Prove It Works evidence logging, bounded retries, and one commit per slice.
  Explicitly invoked by /forge or /forge-build only.
---

# Forge Build

Implement `.forge/changes/<slug>/tasks.md` slice by slice under strict verification and bounded retry rules.

## Preconditions (Hard Checks)
1. Locate `.forge/changes/<slug>/state.yaml`.
2. Verify `gates.gate1_approved == true`. If false, **STOP** and instruct the user to approve Gate 1 via `/forge-spec`.
3. Verify current Git branch matches `state.yaml` (`branch`) and is **not** `base_branch` from `.forge/config.yaml`.

## Execution Loop (Sequential Vertical Slices)

Read `.forge/config.yaml`, `GLOSSARY.md`, `design.md`, `specs/*.md`, and `tasks.md`.

For each unchecked slice (`SLICE-01`, `SLICE-02`, ...):

1. **Prepare Slice Brief**:
   - Update `state.yaml`: `phase: build`, `current_slice: SLICE-XX`, `slice_attempts: 0`.
   - Construct the slice brief using [slice-brief.md.tmpl](./resources/slice-brief.md.tmpl) containing **only** what the fresh worker needs (slice goal, covered `REQ-*` + `Given/When/Then` scenarios, `design.md` interfaces, touched files, `config.yaml` commands, TDD mode / escape hatch, Laziness Protocol).

2. **Execute Slice (Fresh Subagent or Degraded Sequential Fallback)**:
   - **If subagents are available**: invoke a fresh coding subagent with the Slice Brief.
   - **If subagents are unavailable (degraded mode)**: execute the Slice Brief directly in the current session, strictly honoring its file scope and rules.
   - During execution:
     - Check **Promotion Triggers** (`quickfix` / `bugfix` outgrowing scope -> pause and consult `reclassification.md`).
     - Follow **Red -> Green -> Refactor** TDD (unless `design.md` documents a valid TDD Escape Hatch for this slice).
     - Run the slice's verification command (`Prove It Works`).

3. **Verify & Bounded Retry Check**:
   - On failure: increment `slice_attempts` in `state.yaml`.
   - If `slice_attempts >= limits.max_slice_attempts` (default `3`):
     - **STOP immediately**. Update `state.yaml`, summarize what failed across the attempts with exact error output, and ask the user how to proceed.
   - If `slice_attempts < max`: diagnose root cause and retry (do not repeat the exact same failing edit).

4. **Record Evidence & Commit Slice**:
   - Append verification result (command, exit code, concise output snippet) to `.forge/changes/<slug>/evidence.md` using [evidence.md.tmpl](./resources/evidence.md.tmpl).
   - Mark `- [x] **SLICE-XX**` in `tasks.md` and update `state.yaml` (`slice_attempts: 0`, `updated_at`).
   - Stage slice changes (`code`, `tests`, `tasks.md`, `evidence.md`, `state.yaml`) and create **1 Git commit** using the slice's commit message.

## Completion
When all slices in `tasks.md` are `[x]`:
- Update `state.yaml`: `phase: review`, `current_slice: null`, `updated_at`.
- Proceed to `/forge-review`.
