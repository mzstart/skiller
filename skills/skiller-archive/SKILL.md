---
name: skiller-archive
disable-model-invocation: true
description: >-
  Merge/sync with base_branch, resolve REQ ID collisions, merge delta specs
  into living .skiller/specs/, update GLOSSARY.md / docs/adr/ if needed, and
  archive the change folder via git mv on the change branch before /skiller-pr.
  Explicitly invoked by /skiller or /skiller-archive only.
---

# Skiller Archive

Finalize a verified change **on its dedicated change branch (`feat|fix|migrate|refactor|spike/<slug>`) before creating a PR**, so living specs and archival travel in the same PR as the code.

- **Goal**: the change's delta specs merged into `.skiller/specs/` and its folder archived, on a branch in sync with `base_branch`.
- **Done when**: living specs are updated, the folder is under `.skiller/archive/`, `state.yaml` has `phase: done`, and `/skiller-pr` can run.

## Preconditions
1. **Resolve active change** using `../skiller/references/skiller-core.md` (Section 2: Active Change Resolution: handle 0, 1, or >1 changes).
2. Read `.skiller/changes/<slug>/state.yaml`, `tasks.md` (absent for `discovery`: read `report.md` instead), and `evidence.md`.
3. Verify (except `discovery`, see its variant below) all slices in `tasks.md` are `[x]`, `evidence.md` has passing review/verification entries, and `(state.yaml.gates.gate2_approved == true || state.yaml.auto == true)`.
   - If neither `gate2_approved` nor `auto` is `true`, present the review summary and the **How to Test & Data Provenance** block from [../skiller/references/skiller-core.md](../skiller/references/skiller-core.md) Section 13 (for code playbooks), **STOP at Gate 2**, and request approval first.
   - **`discovery` variant**: there are no slices or review passes. Instead verify `report.md` exists with a filled `## Recommendation`, and `git diff --name-only <base_branch>...HEAD` touches only `.skiller/changes/<slug>/`, plus `docs/adr/` and `.skiller/specs/` files the user approved in the report phase. Skip Step 2's delta merge (an approved starter spec is already written in `.skiller/specs/`).
4. Verify current branch is the change branch (not `base_branch`) — except for `discovery` when `local: true` in `.skiller/config.yaml`, which runs without a branch.

## Steps

1. **Sync with Latest `base_branch` Before Spec Merge**:
   - Check if `base_branch` (or `origin/<base_branch>`) has advanced since the branch was created.
   - If `base_branch` is ahead, run `git merge <base_branch>` by default (never `git rebase` unless the user explicitly asks, to avoid rewriting history).
   - **Conflict rule**: If `git merge <base_branch>` produces a merge conflict, stop, even when `auto: true`, and ask the user to resolve it before resuming `/skiller-archive`: conflict resolution decides whose behavior wins, which is the user's call.
   - **Post-sync verification**: If `git merge <base_branch>` brought in new commits, re-run the full verification suite (`test`, `lint`, `typecheck`, `build` from `.skiller/config.yaml`) and append a `POST-SYNC` entry to `evidence.md` before archiving. If verification fails, fix or escalate before archiving: an archived change claims a green build.

2. **Sync Delta Specs into `.skiller/specs/` (with Collision Check)**:
   - For each `.skiller/changes/<slug>/specs/<domain>.md`:
     - If `.skiller/specs/<domain>.md` does not exist, create it cleanly from the `ADDED` requirements (removing delta scaffolding headers).
     - If it exists:
       - **Collision check**: Before inserting `ADDED` requirements, check if any `REQ-*` ID already exists in `.skiller/specs/<domain>.md` (from concurrent changes merged into `base_branch`). If a collision exists, renumber the incoming `REQ-*` ID to the next free number, update references in the change's `tasks.md` / `evidence.md`, and note the renumbering in `proposal.md`.
       - Apply `ADDED` (append new `REQ-*`), `MODIFIED` (replace matching `REQ-*` in place), and `REMOVED` (delete or mark deprecated per spec) sections accurately.
   - For `bugfix` without delta specs: skip spec merge if no contract changed.
   - For `refactor` and `discovery`: no delta specs, skip spec merge.
   - **Blueprint propagation** (when `state.yaml.domain` names a domain of `.skiller/blueprint/`; skip for `none` / `null`):
     - In `.skiller/blueprint/domains/<domain>/spec.md`, for each `REQ-*` of the change's `ADDED` / `MODIFIED` sections, set `**Status**: implemented` and `**Implemented by**: <slug>` (mirror any renumbering done by the collision check above, and note it in the domain spec).
     - Recompute the domain status in the `## Domains` table of `.skiller/blueprint/blueprint.md`: `built` when every `REQ-*` of the domain spec is `implemented`, otherwise `in-progress`.
     - Run the **Consistency Check** of `../skiller-blueprint/SKILL.md` and fix any gap before committing.

3. **Prompt / Apply Long-Term Domain Updates**:
   - Check if new domain concepts were introduced -> suggest or add rows to `GLOSSARY.md` (`Domain Term -> Code Identifier`).
   - Check if significant architectural trade-offs were made in `design.md` -> suggest or create `docs/adr/ADR-NNN-<slug>.md` (if not already created).

4. **Archive Change Folder (`git mv`, or `mv` when `local: true`)**:
   - Update `state.yaml`: `phase: done`, `updated_at: <ISO-8601>` (keep `issue` unchanged so `/skiller-pr` can link it). Leave `gates.gate2_approved` as it is when `auto: true` and no human approved Gate 2: the field is the audit trail of human approval.
   - Move the change folder:
     - Default (`local: false`): when `playbook != discovery` and `.skiller/changes/<slug>/prototype/` exists, remove that ignored directory (and its `/.skiller/changes/<slug>/prototype/` line from `"$(git rev-parse --git-common-dir)/info/exclude"`, if present) first so no throwaway prototype blocks `git mv` or remains orphaned in `.skiller/changes/` (`discovery` spike prototypes stay untouched and trackable). Then preserve Git history with `git mv .skiller/changes/<slug> .skiller/archive/YYYY-MM-DD-<slug>`.
     - Local mode (`local: true`): move locally with `mv .skiller/changes/<slug> .skiller/archive/YYYY-MM-DD-<slug>`.

5. **Commit on Change Branch** *(skipped when `local: true`)*:
   - When `local: false`: stage `.skiller/specs/`, `.skiller/archive/YYYY-MM-DD-<slug>/`, `.skiller/blueprint/` (when the blueprint propagation changed it), and any `GLOSSARY.md` / `docs/adr/` updates, then commit:
     `chore(skiller): archive <slug> and sync living specs`
   - When `local: true`: do not commit Skiller artifacts (living specs, archive, and untracked `GLOSSARY.md`/`docs/adr/` remain local only).
   - Check `git stash list` for `skiller-pre-migration-<slug>`; if present, remind the user that the pre-migration stash still exists (`git stash drop` or inspect if no longer needed).
   - Inform the user that the branch is ready for `/skiller-pr` (or read and execute [../skiller-pr/SKILL.md](../skiller-pr/SKILL.md) if running under `/skiller`, skipping `/skiller-pr` for `discovery` when `local: true` and no tracked files changed).
