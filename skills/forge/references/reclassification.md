# Playbook Reclassification & Promotion Rules

The router can misclassify initial scope. Reclassify immediately when any trigger fires instead of forcing a mismatched playbook.

## Promotion Triggers

| Current Playbook | Trigger Condition | Promote To | Required Action |
| :--- | :--- | :--- | :--- |
| `quickfix` | `> limits.quickfix_max_files` (default 3) files need edits, OR public API/schema/contract changes, OR fix exposes deeper design issue | `bugfix` or `feature` | Stop coding, keep your uncommitted diff, run `git checkout -b fix/<slug>` (or `feat/<slug>`) if on `base_branch`, and run `../forge-spec/SKILL.md` to create `.forge/changes/<slug>/` (`state.yaml` with `promoted_from: quickfix`). |
| `bugfix` | Root cause requires changing specified behavior, adding a new capability, or modifying > 1 module's contract | `feature` | Pause build, add delta `specs/` (`REQ-*`) and `design.md` via `/forge-spec`, record `promoted_from: bugfix` in `state.yaml`, get Gate 1 approval. |
| `bugfix` | Root cause shows legacy module cannot be patched cleanly and needs replacement | `migration` | Stop patching, `git stash push -m "forge-pre-migration-<slug>"` by default (never discard uncommitted edits without explicit user confirmation) so `SLICE-01` tests unmodified legacy behavior, record `promoted_from: bugfix`, switch to `migration` playbook (parity contract + characterization tests first). |
| `feature` | Discovery reveals an unexpected blocking legacy dependency that must be replaced first | Split: `migration` prereq + `feature` | Ask user whether to extract a prerequisite `migration` change or expand current change with characterization slices. |

## State Update on Promotion
1. Update `state.yaml`: set `playbook` to the new playbook, set `promoted_from` to the previous playbook, and reset `phase: spec` if Gate 1 is now required.
2. If the change branch already exists and has **not** been pushed to a remote (verify both `git rev-parse --abbrev-ref @{u}` fails **and** `git ls-remote --heads origin <branch>` returns empty when an `origin` remote exists), rename it to match the new playbook (`git branch -m <new_type>/<slug>`) and update `state.yaml.branch`; if already pushed, keep the existing branch name and note it.
3. Log the reclassification reason in `proposal.md` under `## Reclassification History`.
4. Announce the promotion and why it triggered clearly to the user.
