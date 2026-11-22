---
name: forge-archive
disable-model-invocation: true
description: >-
  Sync delta specs from .forge/changes/<slug>/ into living .forge/specs/,
  resolve REQ ID collisions, update GLOSSARY.md / docs/adr/ if needed, and
  archive the change folder on the change branch before /forge-pr. Explicitly
  invoked by /forge or /forge-archive only.
---

# Forge Archive

Finalize a verified change **on its dedicated change branch (`feat|fix|migrate/<slug>`) before creating a PR**, so living specs and archival travel in the same PR as the code.

## Preconditions
1. Read `.forge/changes/<slug>/state.yaml`, `tasks.md`, and `evidence.md`.
2. Verify all slices in `tasks.md` are `[x]`, `evidence.md` has passing review/verification entries, and `(state.yaml.gates.gate2_approved == true || state.yaml.auto == true)`.
   - If neither `gate2_approved` nor `auto` is `true`, **STOP** and request Gate 2 approval first.
3. Verify current branch is the change branch (not `base_branch`).

## Steps

1. **Sync Delta Specs into `.forge/specs/` (with Collision Check)**:
   - For each `.forge/changes/<slug>/specs/<domain>.md`:
     - If `.forge/specs/<domain>.md` does not exist, create it cleanly from the `ADDED` requirements (removing delta scaffolding headers).
     - If it exists:
       - **Collision check**: Before inserting `ADDED` requirements, check if any `REQ-*` ID already exists in `.forge/specs/<domain>.md` (e.g., from another concurrent change merged earlier). If a collision exists, renumber the incoming `REQ-*` ID to the next free number, update references in the change's `tasks.md` / `evidence.md`, and note the renumbering in `proposal.md`.
       - Apply `ADDED` (append new `REQ-*`), `MODIFIED` (replace matching `REQ-*` in place), and `REMOVED` (delete or mark deprecated per spec) sections accurately.
   - For `bugfix` without delta specs: skip spec merge if no contract changed.

2. **Prompt / Apply Long-Term Domain Updates**:
   - Check if new domain concepts were introduced -> suggest or add rows to `GLOSSARY.md` (`Domain Term -> Code Identifier`).
   - Check if significant architectural trade-offs were made in `design.md` -> suggest or create `docs/adr/ADR-NNN-<slug>.md` (if not already created).

3. **Archive Change Folder**:
   - Update `state.yaml`: `gates.gate2_approved: true`, `phase: done`, `updated_at: <ISO-8601>`.
   - Move `.forge/changes/<slug>/` -> `.forge/archive/YYYY-MM-DD-<slug>/` (preserving `state.yaml`, `proposal.md`, `specs/`, `design.md`, `tasks.md`, `evidence.md` as an audit trail).

4. **Commit on Change Branch**:
   - Stage `.forge/specs/`, `.forge/changes/`, `.forge/archive/YYYY-MM-DD-<slug>/`, and any `GLOSSARY.md` / `docs/adr/` updates, then commit:
     `chore(forge): archive <slug> and sync living specs`
   - Inform the user that the branch is ready for `/forge-pr` (or read and execute [../forge-pr/SKILL.md](../forge-pr/SKILL.md) if running under `/forge`).
