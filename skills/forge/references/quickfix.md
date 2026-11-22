# Playbook: `quickfix`

Use **only** for trivial, isolated, unambiguous changes (<= 3 files, no public contract/API/schema change, or minor/patch dependency bumps with zero breaking changes).

## Guardrails (Mandatory Promotion Triggers)
STOP immediately and promote (see `reclassification.md`) if ANY of these occurs:
- More than **3 files** need modification.
- A public API, database schema, CLI flag, or `.forge/specs/` requirement changes.
- A test fails unexpectedly and reveals a deeper root cause.

## Phases

1. **Scope Check (No Heavy Spec)**:
   - Do **not** create `.forge/changes/<slug>/` unless promoted.
   - Confirm in 1-2 lines which <= 3 files will change and what check will prove it works.
   - Create a branch (`fix/<slug>` or `chore/<slug>`) if currently on `base_branch` and the repo uses PRs (or ask if user wants a branch vs working tree for a 1-line fix).
2. **Minimal Implementation (Laziness Protocol)**:
   - Apply the minimal change directly (write/update test if a behavioral tweak has a test seam).
3. **Prove It Works (Mandatory)**:
   - Run the relevant lint, typecheck, build, or targeted tests from `.forge/config.yaml`.
   - Never skip verification even for a "trivial" fix.
4. **Concise Report**:
   - Summarize: files changed, exact verification command(s) run, exit code, and output snippet.
