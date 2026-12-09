# Playbook: `quickfix`

Use for trivial, isolated, unambiguous changes (`<= limits.quickfix_max_files` from `.skiller/config.yaml`, default `3`; no public contract/API/schema change; or minor/patch dependency bumps with zero breaking changes).

## Guardrails (Mandatory Promotion Triggers)
Promote (see `reclassification.md`) as soon as one of these occurs, because quickfix skips the spec and review that such work needs:
- More than `limits.quickfix_max_files` (default `3`) files need modification.
- A public API, database schema, CLI flag, or `.skiller/specs/` requirement changes.
- A test fails unexpectedly and reveals a deeper root cause.

## Phases

1. **Scope Check (No Heavy Spec)**:
   - Do **not** create `.skiller/changes/<slug>/` unless promoted.
   - Confirm in 1-2 lines which files will change (`<= limits.quickfix_max_files`) and what check will prove it works.
   - If currently on `base_branch`, ask whether to create a short branch (`fix/<slug>` or `chore/<slug>`) or apply directly on `base_branch`.
2. **Minimal Implementation (Laziness Protocol)**:
   - Apply the minimal change directly (write/update test if a behavioral tweak has a test seam).
3. **Prove It Works** (kept even for a one-line fix: it is the only record that the fix ran):
   - Run the relevant lint, typecheck, build, or targeted tests from `.skiller/config.yaml`.
   - Never skip verification even for a "trivial" fix.
4. **Commit & Concise Report**:
   - If working on a dedicated branch (or if the user confirms committing on `base_branch`), stage only the changed files and create 1 concise commit (`fix: ...` or `chore: ...`).
   - Summarize: files changed, exact verification command(s) run, exit code, output snippet, and commit hash (if committed).
