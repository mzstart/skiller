---
name: skiller-spec
disable-model-invocation: true
description: >-
  Explore impacted code, run a capped clarification interview, and produce the
  change specification folder (.skiller/changes/<slug>/) with state.yaml,
  proposal, delta specs (REQ-* + Given/When/Then), design contracts, and
  vertical slices. Explicitly invoked by /skiller or /skiller-spec only.
---

# Skiller Spec

Create or refine `.skiller/changes/<slug>/` and lock down intent before any production code is written (**Gate 1**).

- **Goal**: a change folder the user can approve without guessing: scope, testable `REQ-*` with scenarios, design contracts, and vertical slices small enough to verify one by one.
- **Done when**: the user approved Gate 1, `state.yaml` has `gates.gate1_approved: true` and `phase: build`, and the change branch exists.

## Inputs
- Playbook (`feature`, `bugfix`, `migration`, or `refactor`; `discovery` only borrows Step 4's issue sync, see its playbook), `auto_mode` (`true` if `--auto` was passed to `/skiller`, else `false`), and user goal (or existing `<slug>` to refine).
- `.skiller/config.yaml`, `AGENTS.md`, `GLOSSARY.md`, `.skiller/specs/*`, `docs/adr/*`, and `.skiller/blueprint/` (`blueprint.md` + domain specs) when it exists.

## Steps

### 1. Read-Only Exploration (`trace` & `why`)
- Run [../skiller-explore/SKILL.md](../skiller-explore/SKILL.md) on the affected area and keep its cited summary for `design.md`.
- Inspect relevant modules, existing `.skiller/specs/`, `GLOSSARY.md`, and recent Git history (`git log` / `git blame`) for the affected area.
- For `bugfix`: reproduce the bug **first** and capture the failing command, exit code, and output snippet in context so you can write it into `evidence.md` as soon as `.skiller/changes/<slug>/` is created in Step 3.
- For `migration`: map all callers of the legacy module and identify parity invariants.
- For `refactor`: map public contracts and the tests covering them; run the full test suite once and keep the output as the `BASELINE` entry for `evidence.md`; if it is red, stop before Gate 1 (see `refactor.md`).
- Leave production code untouched in this phase: until Gate 1 approves the spec, code would implement an unapproved contract.

### 1b. Blueprint Domain Attachment (only when `.skiller/blueprint/blueprint.md` exists)
The blueprint is the root of all work (`blueprint > domain > spec > tasks`, see the **Blueprint Rule** in `../skiller/references/skiller-core.md`).
- **`feature`**:
  - When the target domain from `## Domains` is **obvious**, list it as an `assumption` in the grill's draft (user-correctable without consuming a question slot); if left unchanged, set `state.yaml.domain: <domain>`.
  - Only ask *which domain does this change belong to?* in the grill's first round when **2+ domains genuinely compete** or when cross-cutting (`none`) vs a new vertex is ambiguous.
  - Resolution options (whether assumed or asked):
    - **An existing domain** -> `state.yaml.domain: <domain>`. If its status is `todo` or `deferred`, first run the domain loop of [../skiller-blueprint/SKILL.md](../skiller-blueprint/SKILL.md) for that domain only (a batch of one domain: draft spec + `blueprint-domain` grill + approval), without its commit.
    - **A new vertex** -> run [../skiller-blueprint/SKILL.md](../skiller-blueprint/SKILL.md) `--add-domain <name>` (called mode: no commit), then `state.yaml.domain: <name>`.
    - **No specific domain** (cross-cutting change) -> `domain: none`; the change follows the usual `feature` flow and never edits `.skiller/blueprint/`.
- **Other playbooks**: set `state.yaml.domain` only when the domain is obvious from the touched area; never ask a blocking question (leave `null` otherwise).
- When `state.yaml.domain` names a domain, read `.skiller/blueprint/domains/<domain>/spec.md`: its decisions are settled (never re-ask them in the grill) and its `planned` requirements are the candidates for this change.

### 2. Capped Clarification Interview (Grill)
Run [../skiller-grill/SKILL.md](../skiller-grill/SKILL.md) with the current playbook's cap (`bugfix`, `refactor`, `migration`, or `feature`) — `skiller-grill` is the single source of truth for the draft-first format, blind-spot lenses, caps, and adaptive bonus round. Copy its decision log into `proposal.md` under `## Decisions`.

### 2b. UI / UX Design Contract (conditional — UI changes only)
When the change touches user interfaces (views, UI components, styles/tokens, or an explicit UI goal), run [../skiller-ui/SKILL.md](../skiller-ui/SKILL.md) in `spec` mode before finalizing `design.md` and `tasks.md`:
- Detect `adopt` (existing design tokens/theme/styled components) vs `create` (greenfield or default framework boilerplate) and surface the detected mode visibly in the grill draft or Gate 1 summary so the user can flip it in one word.
- Create or refresh `.skiller/design-system.md`, fill `## UI / UX Contract` in `design.md` (mode, reused tokens/components, required states `default`/`loading`/`empty`/`error`/`disabled`, responsive and WCAG AA bar, adaptive verification plan), and mark affected slices with `UI: true` in `tasks.md`.
- Skip this step completely on backend/CLI/non-UI changes so they pay zero context or artifact cost.

### 3. Generate `.skiller/changes/<slug>/`
Choose a concise kebab-case `<slug>` **without** playbook prefixes (`fix-` / `migrate-` / `refactor-`), so branches are cleanly `feat/<slug>`, `fix/<slug>`, `migrate/<slug>`, or `refactor/<slug>`.

Write the required files from `./resources/` (keeping structural keywords `ADDED`/`MODIFIED`/`REMOVED`, `REQ-*`, `SHALL`/`MUST`, `Given`/`When`/`Then` in English and all prose in `user_language` from `.skiller/config.yaml`):
- `state.yaml` ([state.yaml.tmpl](./resources/state.yaml.tmpl)) — initialize `phase: gate1`, `gates.gate1_approved: false`, `domain` from Step 1b (else `null`), `started_at` (now), `timebox` (a budget the user gave, else `null`), and **set `auto: true` if `--auto` was passed to `/skiller` (otherwise `false`)**.
- `proposal.md` ([proposal.md.tmpl](./resources/proposal.md.tmpl)) — Why, Scope, Out-of-scope, Risks (or Symptom & Root Cause for `bugfix`).
- `specs/<domain>.md` ([delta-spec.md.tmpl](./resources/delta-spec.md.tmpl)) — Delta specs (`ADDED` / `MODIFIED` / `REMOVED`) with unique `REQ-<domain>-<NNN>` IDs, `SHALL`/`MUST` statements, and `Given`/`When`/`Then` scenarios. Check `.skiller/specs/<domain>.md` and active `.skiller/changes/*/specs/<domain>.md` so newly added `REQ-*` IDs start above the highest existing number. *(Optional for `bugfix` when no documented contract changes. Not used for `refactor`: requirements do not change; if one must, reclassify.)*
  - **Blueprint-attached change** (`state.yaml.domain` names a domain): write `specs/<domain>.md` and, under `ADDED`, copy the domain spec's `planned` requirements this change delivers **with their IDs unchanged** (statement + scenarios, refined if the grill sharpened them — mirror the refinement into the domain spec). A requirement the grill uncovers is **first** appended to `.skiller/blueprint/domains/<domain>/spec.md` (next free `REQ-<DOMAIN>-NNN`, `Status: planned`, `Implemented by: —`), then copied. Never mint an ID that exists only in the delta spec. For `domain: none` or no blueprint, the usual numbering above applies (also counting IDs reserved in `.skiller/blueprint/domains/<domain>/spec.md` when that file exists).
- `design.md` ([design.md.tmpl](./resources/design.md.tmpl)) — Types, interfaces, data flow (`architect` sketch), touched files, **Code Placement** (feature folder, bulky static data, contract source of truth: `STD-01`, `STD-03`, `STD-09` of [codebase-standards.md](../skiller/references/codebase-standards.md)), **Test Seams**, and explicit **TDD Escape Hatch** justification if any slice has no reasonable unit/integration seam. *(Minimal for trivial `bugfix`.)*
- `tasks.md` ([tasks.md.tmpl](./resources/tasks.md.tmpl)) — Ordered **vertical end-to-end slices** (`SLICE-01..NN`), each listing `Covers: REQ-...`, dependencies, exact verification command, and `{{COMMIT_TYPE}}` (`feature` -> `feat`, `bugfix` -> `fix`, `migration` -> `refactor`, `refactor` -> `refactor`, `discovery` -> `docs`). When `promoted_from` is set (except promotions into `migration`, where partial code edits are stashed before `SLICE-01` characterization tests), include all files from the existing uncommitted promoted diff in `SLICE-01`'s `Files` (`Allowed Files`) so `skiller-build` does not treat them as out-of-scope. For `migration`, `SLICE-01` MUST be legacy characterization/parity tests (`TDD Mode: characterize`). For `refactor`, `SLICE-01` (`TDD Mode: characterize`) adds characterization tests for uncovered invariants (unless `design.md` proves full coverage) and every later slice is one structural move with `TDD Mode: invariant`; `Covers:` lists invariant names instead of `REQ-*`.
- `evidence.md` — Initialize with header (and write the captured initial bug reproduction output if `bugfix`, or the `BASELINE` full-suite run if `refactor`).

Check `../skiller/references/reclassification.md` if exploration reveals the task belongs in a different playbook.

### 3b. Testable Gate 1 Prototype (Step 2c — conditional)
Run this step right after Step 3 creates `.skiller/changes/<slug>/` so the prototype reflects the actual `Given/When/Then` scenarios and `design.md`:
- **When to run**: automatically when the change touches UI/UX on `feature` or `migration` (i.e. Step 2b ran), or on explicit user opt-in for non-UI changes, `bugfix`, or `refactor`. Skip completely on non-UI changes and on `bugfix`/`refactor` changes without explicit opt-in so unrelated work pays zero cost.
- **Git exclusion first**: before writing any file under `prototype/`, ensure `/.skiller/changes/<slug>/prototype/` (per-slug, so `discovery` spike prototypes remain trackable when `local: false`) is present in `"$(git rev-parse --git-common-dir)/info/exclude"` (append it idempotently if absent; never edit `.gitignore`, never `git add -f`). This keeps Gate 1 prototypes out of Git even when `local: false`.
- **Generate**: invoke [../skiller-ui/SKILL.md](../skiller-ui/SKILL.md) in `prototype` mode to write the self-contained interactive file `.skiller/changes/<slug>/prototype/index.html` (inline HTML/CSS/JS, zero external requests, `MOCK`/`FIXTURE` data, required UI states, scenario/state switcher linked to `Given/When/Then`, zero edits to production code).

### 4. 🛑 Gate 1 — Human Approval, Clean-Tree Check, Branch Creation & Spec Commit
1. Present a concise summary of:
   - Chosen playbook, `auto` mode, & `<slug>`
   - Key `REQ-*` requirements (or invariants for `refactor`) & out-of-scope boundaries
   - `design.md` contracts, detected UI mode (`adopt` / `create`) when UI applies, & any TDD escape hatches
   - Vertical slices in `tasks.md`
   - When `.skiller/changes/<slug>/prototype/index.html` exists: its path, the testable scenarios/states (flagging simulated `MOCK`/`FIXTURE` data), and immediate access by reusing the **assisted local launch** and **process lifecycle** rules from [../skiller/references/skiller-core.md](../skiller/references/skiller-core.md) Section 13 (safe local HTTP preview server or reuse, manual fallback if unsafe/unsupported, still offered in `--auto` because Gate 1 remains a human stop).
2. **STOP at Gate 1** and wait for explicit human approval (or refinement feedback) before touching application code.
   - If a background preview server was launched for the prototype, note that it is running (URL/port) and offer to stop it when the user approves or rejects Gate 1.
3. Once approved:
   - **GitHub Issue Sync** (only if `github.enabled == true` and `github.issues != false` in `.skiller/config.yaml`; a missing `issues` key counts as enabled). Run this **first**, before branching/committing, so `state.yaml.issue` lands in the spec commit below. Gate 1 approval is the authorization for this step — do not ask again:
     - Build the issue from the approved artifacts, prose in `user_language`:
       - **Title**: `<COMMIT_TYPE>(<domain>): <short goal>` (same convention as the future PR title).
       - **Body**: Why (2–3 lines from `proposal.md`), Scope / Out-of-scope bullets, the `REQ-*` IDs with their one-line `SHALL` statement (the invariants for `refactor`), a task list of slices (`- [ ] SLICE-01 — <title>`), the branch name (`state.yaml.branch` if set, else the `feat|fix|migrate|refactor|spike/<slug>` about to be created), and the spec path `.skiller/changes/<slug>/`. Write it to a temp file (never inline shell-quoted markdown).
     - If `state.yaml.issue` is `null`: `gh issue create --repo <github.repo> --title "<title>" --body-file <tmpfile>`, parse the issue number from the returned URL, and set `state.yaml.issue: <number>`.
     - If `state.yaml.issue` is already set (Gate 1 re-approval after refinement): `gh issue edit <issue> --repo <github.repo> --title "<title>" --body-file <tmpfile>` instead of creating a duplicate.
     - **Failure is non-blocking**: if `gh` is missing, unauthenticated, or the call fails, leave `issue: null`, tell the user the exact error, append a `GITHUB-ISSUE: skipped (<reason>)` line to `evidence.md`, and continue.
     - Report the issue URL to the user.
   - **Blueprint update** (when `state.yaml.domain` names a blueprint domain): in `.skiller/blueprint/blueprint.md`, set that domain's status to `in-progress` if it is `specced` or `built` (a `built` domain reopens because this change adds or modifies its requirements; keep `in-progress` as is, add the row if `--add-domain` just created it), run the **Consistency Check** of `../skiller-blueprint/SKILL.md`, and in both commit cases below also stage `.skiller/blueprint/` (`git add .skiller/changes/<slug>/ .skiller/blueprint/`); the clean-tree check tolerates changes under `.skiller/blueprint/`.
   - **Check if a change branch already exists** (`state.yaml.branch` is already set, or current branch is already `feat/<slug>`, `fix/<slug>`, `migrate/<slug>`, or `refactor/<slug>` — e.g. promoted `quickfix`, promoted `bugfix`, or Gate 2 scope refinement; **or, when `local: true` in `.skiller/config.yaml`, any existing dedicated non-`base_branch` branch**):
     - **If yes**: stay on that existing branch (never recreate it from `base_branch`; if `promoted_from` is set and the branch has not been pushed yet, `git branch -m <new_type>/<slug>` may already have renamed it). Allow any promoted uncommitted diff when `promoted_from` is set, update `state.yaml` (`gates.gate1_approved: true`, `branch: <existing_branch>`, `phase: build`, `current_slice` if unset, `updated_at`), and — unless `local: true` — commit `.skiller/changes/<slug>/` plus `.skiller/design-system.md` when created or updated (`git add .skiller/changes/<slug>/` and `.skiller/design-system.md` if changed, then `git commit -m "docs(skiller): update spec <slug>"`; `.skiller/changes/<slug>/prototype/` stays ignored via `info/exclude` and is never staged or committed).
     - **If no (fresh change)**: run `git status --porcelain` and verify no unrelated modified or untracked files exist (outside `.skiller/changes/<slug>/` and `.skiller/design-system.md` when touched by Step 2b; `.skiller/changes/<slug>/prototype/` stays ignored via `info/exclude` and is never staged or committed); if dirty, ask the user whether to stash, commit, or discard them before branching, so their work does not leak into the new branch. Then create and checkout `feat/<slug>`, `fix/<slug>`, `migrate/<slug>`, or `refactor/<slug>` from `base_branch`, update `state.yaml` (`gates.gate1_approved: true`, `branch: <branch>`, `phase: build`, `current_slice: SLICE-01`, `updated_at`), and — unless `local: true` — commit `.skiller/changes/<slug>/` plus `.skiller/design-system.md` when created or updated (`git commit -m "docs(skiller): spec <slug>"`). When `local: true`, skip staging/committing Skiller files (including `.skiller/blueprint/` and `.skiller/design-system.md`).
   - Read and execute [../skiller-build/SKILL.md](../skiller-build/SKILL.md).
