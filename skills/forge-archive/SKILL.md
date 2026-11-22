---
name: forge-archive
disable-model-invocation: true
description: >-
  Sync delta specs from .forge/changes/<slug>/ into living .forge/specs/,
  update GLOSSARY.md / docs/adr/ if needed, and archive the change folder on
  the change branch before /forge-pr. Explicitly invoked by /forge or
  /forge-archive only.
---

# Forge Archive

Finalize a verified change **on its dedicated change branch (`feat|fix|migrate/<slug>`) before creating a PR**, so living specs and archival travel in the same PR as the code.

## Preconditions
1. Read `.forge/changes/<slug>/state.yaml`, `tasks.md`, and `evidence.md`.
2. Verify all slices in `tasks.md` are `[x]`, `evidence.md` has passing review/verification entries, and `phase` is `gate2` (approved) or `auto: true` with passing review.
3. Verify current branch is the change branch (not `base_branch`).

## Steps

1. **Sync Delta Specs into `.forge/specs/`**:
   - For each `.forge/changes/<slug>/specs/<domain>.md`:
     - If `.forge/specs/<domain>.md` does not exist, create it cleanly from the `ADDED` requirements (removing delta scaffolding headers).
     - If it exists, apply `ADDED` (append new `REQ-*`), `MODIFIED` (replace matching `REQ-*` in place), and `REMOVED` (delete or mark deprecated per spec) sections accurately.
   - For `bugfix` without delta specs: skip spec merge if no contract changed.

2. **Prompt / Apply Long-Term Domain Updates**:
   - Check if new domain concepts were introduced -> suggest or add rows to `GLOSSARY.md` (`Domain Term -> Code Identifier`).
   - Check if significant architectural trade-offs were made in `design.md` -> suggest or create `docs/adr/ADR-NNN-<slug>.md` (if not already created).

3. **Archive Change Folder**:
   - Update `state.yaml`: `gates.gate2_approved: true`, `phase: done`, `updated_at: <ISO-8601>`.
   - Move `.forge/changes/<slug>/` -> `.forge/archive/YYYY-MM-DD-<slug>/` (preserving `state.yaml`, `proposal.md`, `specs/`, `design.md`, `tasks.md`, `evidence.md` as an audit trail).

4. **Commit on Change Branch**:
   - Commit the synced `.forge/specs/`, archived folder `.forge/archive/YYYY-MM-DD-<slug>/`, and any `GLOSSARY.md` / `docs/adr/` updates:
     `chore(forge): archive <slug> and sync living specs`
   - Inform the user that the branch is ready for `/forge-pr`.
