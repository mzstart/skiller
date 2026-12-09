# Playbook Reclassification & Promotion Rules

The router can misclassify initial scope. Reclassify immediately when any trigger fires instead of forcing a mismatched playbook.

## Promotion Triggers

| Current Playbook | Trigger Condition | Promote To | Required Action |
| :--- | :--- | :--- | :--- |
| `quickfix` | `> limits.quickfix_max_files` (default 3) files need edits, OR public API/schema/contract changes, OR fix exposes deeper design issue | `bugfix` or `feature` | Stop coding, keep your uncommitted diff, run `git checkout -b fix/<slug>` (or `feat/<slug>`) if on `base_branch`, and run `../skiller-spec/SKILL.md` to create `.skiller/changes/<slug>/` (`state.yaml` with `promoted_from: quickfix`). |
| `bugfix` | Root cause requires changing specified behavior, adding a new capability, or modifying > 1 module's contract | `feature` | Pause build, add delta `specs/` (`REQ-*`) and `design.md` via `/skiller-spec`, record `promoted_from: bugfix` in `state.yaml`, get Gate 1 approval. |
| `bugfix` | Root cause shows legacy module cannot be patched cleanly and needs replacement | `migration` | Stop patching, `git stash push -m "skiller-pre-migration-<slug>"` by default (never discard uncommitted edits without explicit user confirmation) so `SLICE-01` tests unmodified legacy behavior, record `promoted_from: bugfix`, switch to `migration` playbook (parity contract + characterization tests first). |
| `quickfix` | The change is really a behavior-preserving restructuring across more than `limits.quickfix_max_files` files | `refactor` | Stop, keep the uncommitted diff, `git checkout -b refactor/<slug>` if on `base_branch`, run `../skiller-spec/SKILL.md` with `promoted_from: quickfix` (invariants + coverage first). |
| `refactor` | An invariant cannot be preserved, a test assertion must change, or a public contract/living spec must change | `feature` (or `bugfix` if the old behavior was wrong) | Stop the structural slice, record `promoted_from: refactor`, add delta `specs/` (`REQ-*`) via `/skiller-spec`, get Gate 1 re-approval. Committed structural slices stay. |
| `refactor` | The restructuring turns into replacing the module/technology | `migration` | Stop, record `promoted_from: refactor`, switch to `migration` (parity contract; existing characterization tests from `SLICE-01` are reused as parity tests). |
| `discovery` | The investigation concludes a change is needed | *(no promotion)* | Finish and archive the report, then start a **new** change with the recommended playbook referencing `report.md`. Never turn a spike branch into an implementation branch. |
| any | The real question is unknown and cannot be answered by a short grill | `discovery` | Pause, keep any uncommitted diff aside (ask before stashing), and propose a `discovery` change to answer the question first. |
| `feature` | On a greenfield repo without `.skiller/blueprint/`, the grill shows the request is really "the whole product" (several unknown domains, no clear first feature) | `blueprint` | Stop before Gate 1 (nothing to keep: no change folder or branch yet), run `/skiller blueprint` with the request as pitch, then restart the original need as a `feature` attached to its domain. |
| `blueprint` | Meaningful application code turns out to exist (not a greenfield project) | `discovery` | Stop before Gate 1, ask before deleting the draft `.skiller/blueprint/`, and propose `/skiller discovery` to map the existing code (starter spec of current behavior). |
| `feature` | Discovery reveals an unexpected blocking legacy dependency that must be replaced first | Split: `migration` prereq + `feature` | Ask user whether to extract a prerequisite `migration` change or expand current change with characterization slices. |

## State Update on Promotion
1. Update `state.yaml`: set `playbook` to the new playbook, set `promoted_from` to the previous playbook, and reset `phase: spec` if Gate 1 is now required.
2. If the change branch already exists and has **not** been pushed to a remote (verify both `git rev-parse --abbrev-ref @{u}` fails **and** `git ls-remote --heads origin <branch>` returns empty when an `origin` remote exists), rename it to match the new playbook (`git branch -m <new_type>/<slug>`) and update `state.yaml.branch`; if already pushed, keep the existing branch name and note it.
3. Log the reclassification reason in `proposal.md` under `## Reclassification History`.
4. Announce the promotion and why it triggered clearly to the user.
