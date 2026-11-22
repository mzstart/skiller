---
name: forge-build
disable-model-invocation: true
description: >-
  Execute vertical slices from .forge/changes/<slug>/tasks.md sequentially with
  fresh slice subagents (or sequential fallback), strict TDD, Laziness Protocol,
  coordinator-verified Prove It Works evidence, bounded retries, and one commit
  per slice. Explicitly invoked by /forge or /forge-build only.
---

# Forge Build

Implement `.forge/changes/<slug>/tasks.md` slice by slice under strict verification and bounded retry rules.

## Preconditions (Hard Checks)
1. Locate `.forge/changes/<slug>/state.yaml`.
2. Verify `gates.gate1_approved == true`. If false, **STOP** and instruct the user to approve Gate 1 via `../forge-spec/SKILL.md` (or `/forge-spec`).
3. Verify current Git branch matches `state.yaml` (`branch`) and is **not** `base_branch` from `.forge/config.yaml`.

## Execution Loop (Sequential Vertical Slices)

Read `.forge/config.yaml`, `GLOSSARY.md`, `design.md`, `specs/*.md`, and `tasks.md`.

For each unchecked slice (`SLICE-01`, `SLICE-02`, ...):

1. **Prepare Slice Brief & Preserve Retry State**:
   - Check `state.yaml`:
     - If `current_slice != <SLICE-XX>`: set `phase: build`, `current_slice: <SLICE-XX>`, `slice_attempts: 0`, `updated_at`.
     - If resuming the **same** `current_slice`: **preserve** existing `slice_attempts` (only reset to `0` if the user explicitly asked to retry after an escalation).
   - If `slice_attempts >= limits.max_slice_attempts` (default `3`), **STOP** and ask the user how to proceed before retrying.
   - Construct the slice brief using [slice-brief.md.tmpl](./resources/slice-brief.md.tmpl) containing **only** what the fresh worker needs (slice goal, covered `REQ-*` + `Given/When/Then` scenarios, `design.md` interfaces, touched files, `config.yaml` commands, TDD mode / escape hatch, Laziness Protocol).

2. **Execute Slice (Fresh Subagent or Degraded Sequential Fallback)**:
   - **If subagents are available**: invoke a fresh coding subagent with the Slice Brief.
   - **If subagents are unavailable (degraded mode)**: execute the Slice Brief directly in the current session, strictly honoring its file scope and rules.
   - During execution:
     - Check **Promotion Triggers** (`quickfix` / `bugfix` outgrowing scope -> pause and consult `../forge/references/reclassification.md`).
     - Follow **Red -> Green -> Refactor** TDD (unless `design.md` documents a valid TDD Escape Hatch for this slice).

3. **Coordinator Verification & Bounded Retry (`Prove It Works`)**:
   - **Mandatory**: Do **not** trust a subagent's self-reported pass alone. **The coordinator itself MUST re-run the slice's verification command(s)** (plus configured typecheck/lint if applicable) directly in the workspace and observe the real exit code and output.
   - On failure:
     - Increment `slice_attempts` in `state.yaml` and update `updated_at`.
     - If `slice_attempts >= limits.max_slice_attempts` (default `3`):
       - **STOP immediately**. Summarize what failed across the attempts with exact observed error output, and ask the user how to proceed.
     - If `slice_attempts < max`: diagnose root cause and retry (do not repeat the exact same failing edit).

4. **Record Evidence & Commit Slice**:
   - Append the **coordinator-observed** verification result (command, exit code, concise output snippet) to `.forge/changes/<slug>/evidence.md` using [evidence.md.tmpl](./resources/evidence.md.tmpl).
   - Mark `- [x] **SLICE-XX**` in `tasks.md` and update `state.yaml` (`updated_at`).
   - Stage slice changes (`code`, `tests`, `tasks.md`, `evidence.md`, `state.yaml`) and create **1 Git commit** using the slice's commit message.

## Completion
When all slices in `tasks.md` are `[x]`:
- Update `state.yaml`: `phase: review`, `current_slice: null`, `slice_attempts: 0`, `updated_at`.
- Read and execute [../forge-review/SKILL.md](../forge-review/SKILL.md).
