# Skiller Core Rules

These rules apply across every Skiller skill and playbook.

## 1. Language Rule
- Skill instructions, templates, code identifiers (symbols, branches, commit messages, `REQ-*` IDs), and structural spec keywords (`ADDED`/`MODIFIED`/`REMOVED`, `SHALL`/`MUST`, `Given`/`When`/`Then`) remain in **English** so specs stay parseable across tools.
- All user-facing dialogue, interview questions, proposals, and the **prose** inside specs/scenarios/design docs are written in `user_language` from `.skiller/config.yaml` (matching the user's language, e.g. French).
- Use `GLOSSARY.md` (`Domain Term -> Code Identifier`) consistently so business terms in specs map cleanly to code symbols.

## 2. Active Change Resolution (Standalone Sub-Skills)
When `skiller-build`, `skiller-review`, or `skiller-archive` is invoked without an explicit `<slug>`:
1. Scan `.skiller/changes/*/state.yaml` (excluding `.skiller/archive/`).
2. If **0** active changes exist: ask the user to start one via `/skiller` or `/skiller-spec`.
3. If **1** active change exists: select it automatically.
4. If **multiple** active changes exist: list each (`slug`, `playbook`, `phase`, `updated_at`) and ask the user which one to target.

## 3. Laziness Protocol (Minimal Diff)
- Make the smallest, simplest change that fully satisfies the spec and acceptance criteria.
- Do not refactor unrelated code, add speculative abstractions, or invent unrequested features.
- Touch only files scoped to the active slice (`Allowed Files`) or change.

## 4. Prove It Works (Hard Verification Gate)
- Never claim a slice, fix, or review passes without executing the real verification commands from `.skiller/config.yaml` (tests, typecheck, linter, build, or targeted runtime check).
- If a command in `.skiller/config.yaml` is `""` or `null`, skip it cleanly (never fail on an unconfigured command).
- Record each verification run (both `PASS` and `FAIL`) in `.skiller/changes/<slug>/evidence.md` with: timestamp, scope (`REPRO` / `BASELINE` / `SLICE-XX` / `SLICE-XX PRE` / `REVIEW-N` / `POST-SYNC` / `SPIKE`), verbatim runnable command (no summary or `<...>` placeholder, so anyone can re-run it), exit code, outcome, and concise observed output snippet covering every claim/assertion in the entry. One exception: a `REVIEW-N` entry may reuse an earlier passing run made at the same `HEAD` with a clean tree (`skiller-review` Step 2); that run counts as the execution, and the entry format is in `evidence.md.tmpl`.
- If a command fails, do not rationalize it away: diagnose, fix, and re-run until green or until the retry bound is hit.

## 5. TDD Discipline & Escape Hatch
- Default for every behavioral slice and bugfix: **Red -> Green -> Refactor** (write/run failing test first and capture the failing Red test output, implement minimal code to pass, refactor cleanly).
- **Characterize Mode (`SLICE-01` of `refactor` and `migration`)**: characterization tests lock existing behavior, so they must be **green on the current code** — no Red step. To prove they are not vacuous, temporarily alter one expected value per new test file, observe the failure, revert, and log both runs in `evidence.md`.
- **Invariant Mode (`refactor` structural slices)**: no new behavior means no Red step. Instead **Green -> Refactor -> Green**: the coordinator runs the full suite before and after the slice, both must pass, and existing test assertions stay frozen (only mechanical import/rename updates, each listed in `evidence.md`).
- **Escape Hatch**: Pure UI styling, infra/IaC, static config, or throwaway glue with no reasonable unit/integration test seam may skip TDD only when it is explicitly justified in `design.md` and backed in `evidence.md` by the verbatim command and observed output for every alternative proof required in `design.md` (smoke test, build/lint output, CLI dry-run, schema/YAML check, or screenshot/DOM check).

## 6. Bounded Loops (Anti-Infinite-Loop Guardrails)
- **Slice build retries**: Maximum `limits.max_slice_attempts` (default **3**) to turn a slice green. On the max failure, update `state.yaml`, summarize what was tried and the exact error, and hand over to the user.
- **Review -> Fix iterations**: Maximum `limits.max_review_iterations` (default **2**, i.e. 1 initial review pass + 1 fix-and-re-review pass; set to `3` in `.skiller/config.yaml` for 2 fix cycles). If issues persist at the limit, escalate to the user.

## 7. Git Guardrails
- Never commit directly to `base_branch` (`main`/`master`) during `feature`, `bugfix`, `migration`, `refactor`, or `discovery` playbooks. (For `quickfix` on `base_branch`, ask whether to commit directly or open a short branch.)
- Create one dedicated branch per change (`feat/<slug>`, `fix/<slug>`, `migrate/<slug>`, `refactor/<slug>`, `spike/<slug>`, `blueprint/<slug>`) right after Gate 1 approval after checking the working tree is clean (or stay on the existing change branch if promoted or refining Gate 2).
- Create **one commit per validated slice** during `skiller-build`, staging only scoped files + change artifacts.
- **Archive before PR**: Run `skiller-archive` (using `git mv`) on the change branch *before* `skiller-pr`, so living spec updates and archival travel in the same PR as the code.
- Never `git push`, `git reset --hard`, or rewrite history without explicit user request.
- **Always-Excluded Gate 1 Prototypes** (both `local: false` and `local: true`): Gate 1 prototypes under `.skiller/changes/<slug>/prototype/` stay out of Git so throwaway HTML never lands in commits or PRs. Before writing a Gate 1 prototype, ensure `/.skiller/changes/<slug>/prototype/` (per-slug, so `discovery` spike prototypes stay trackable on `local: false` repos) is listed in `"$(git rev-parse --git-common-dir)/info/exclude"` (never edit `.gitignore`, never `git add -f`). At archive time when `local: false` and `playbook != discovery`, remove `.skiller/changes/<slug>/prototype/` (and its matching exclude line, if present) before `git mv` so no ignored directory blocks the move or remains orphaned.
- **Local Mode (`local: true` in `.skiller/config.yaml`; omitted counts as `false`)**: Keep all Skiller files out of Git (excluded via `$(git rev-parse --git-common-dir)/info/exclude`):
  - Keep `.skiller/` and any untracked `AGENTS.md`, `CLAUDE.md`, `GLOSSARY.md`, `docs/adr/` out of every stage, `git add -f`, and commit: local mode exists so these files never reach the shared repo.
  - **Gate 1**: skip the spec/frame/blueprint commit (update files on disk only). If already on an existing dedicated non-`base_branch` branch, you may stay on it instead of creating a new `<type>/<slug>` branch.
  - **Build & Review**: stage and commit the slice's/fix's code and test files, without `.skiller/changes/<slug>/*`.
  - **Archive**: use plain `mv` instead of `git mv`, and skip the `chore(skiller)` commit.
  - **Docs-only workflows (`discovery`, `blueprint`) & `skiller-retro`**: write and archive Skiller files locally without creating branches, commits, or docs-only PRs (unless the user explicitly approves editing a Git-tracked file).

## 8. Helper Skills
- **Exploration** (`trace` / `why`) always goes through `../skiller-explore/SKILL.md` (read-only, cited findings).
- **Clarification interviews** always go through `../skiller-grill/SKILL.md` and respect its per-playbook question cap.
- **UI/UX specialist**: when a change touches user interfaces (components, views, CSS/tokens), `../skiller-ui/SKILL.md` detects `adopt` vs `create`, maintains `.skiller/design-system.md`, writes the UI contract in `design.md`, builds the Gate 1 interactive prototype (`prototype` mode), guides UI slices, and supplies the conditional Reviewer C lens (skipped with zero cost on non-UI changes).
- **Project map**: `.skiller/blueprint/` is created and amended only through `../skiller-blueprint/SKILL.md` (greenfield polygon of domains with one target spec each).
- **Retrospective**: after `skiller-pr`, offer `/skiller-retro` in one line when the change showed friction (a slice needed retries, more than one review pass, a reclassification, or a Gate 2 rejection). Never run it unasked.

## 9. Blueprint Rule
When `.skiller/blueprint/` exists, it is the root of all work: `blueprint > domain > spec > tasks`.
- Every `feature` change attaches to a domain in `state.yaml.domain`: an existing domain, a new vertex (`../skiller-blueprint/SKILL.md --add-domain`), or explicitly `none` (handled in `../skiller-spec/SKILL.md` Step 1b). Other playbooks fill `domain` only when obvious, never with a blocking question.
- **Same `REQ-*` IDs end to end**: domain spec -> delta spec -> slices (`Covers:`) -> living spec. A new requirement is added to the domain spec first.
- Statuses move only at fixed points: `skiller-blueprint` (`todo` -> `specced` / `deferred`), `skiller-spec` Gate 1 (domain -> `in-progress`), `skiller-archive` (`REQ-*` -> `implemented`, domain -> `built` when all are).
- Blueprint edits are committed only on a non-base branch (`blueprint/<slug>`, `blueprint/add-<name>`, or the change branch) after a passing Consistency Check.

## 10. Stops in `--auto`
With `auto: true`, the user is not watching, so every question is a stall. Stop and ask only in these cases:
- **Gate 1**: always a human stop, even in `--auto`.
- **Merge conflict** during sync (`skiller-archive`).
- **Limit reached**: `limits.max_slice_attempts` or `limits.max_review_iterations`.
- **Timebox exceeded**: elapsed time since `state.yaml.started_at` passed `timebox`. If it runs out during a run, stop at the next slice boundary. If it is already exceeded when a run starts (a resume), ask the user to extend `timebox`, clear it (`null`), or switch to `auto: false`, and record the choice in `state.yaml` before continuing.
- **Irreversible or out-of-scope action**: push, PR, history rewrite, data deletion, or a file outside `Allowed Files` that the change cannot do without.
- **Reclassification**: the work outgrew its playbook (`reclassification.md`).
- **Safety stops a skill defines**: a red `BASELINE` or `SLICE-XX PRE` run, a red `POST-SYNC` run the change cannot fix, or a dirty tree before a branch switch or creation.
- **Blocked by the harness**: a `HARNESS-ISSUE` (Section 12) with no safe interpretation.

Anything else (a judgment call, a minor ambiguity, a choice between two reasonable options): decide, write the choice and its reason in `evidence.md`, and keep going.

## 11. Multi-Tool Subagent Fallback
- When the host runtime supports isolated subagents (e.g., `invoke_subagent` in Antigravity, `Agent` tool in Claude Code), run a build slice in a fresh subagent when context, risk, a retry, or `UI: true` calls for it, otherwise inline (`../skiller-build/SKILL.md` Step 2), and run the review in parallel read-only subagents (Reviewer A + Reviewer B, plus Reviewer C on UI diffs): on a benchmark ([review-evals.md](../examples/review-evals.md)), independent lenses caught spec defects that a single combined reviewer missed.
- **Degraded sequential mode**: If the host runtime has no subagent tool, execute slices sequentially in the current session, explicitly re-reading only `state.yaml`, `design.md`, `specs/`, and the active slice before each step, and execute Reviewer A, Reviewer B, and (on UI diffs) Reviewer C as distinct read-only sequential passes.

## 12. Harness Issues (`HARNESS-ISSUE`)
When a skill instruction is contradictory, impossible in this environment, or works against the change's goal, do not work around it silently. Append a `HARNESS-ISSUE` entry to `evidence.md` (the instruction and its file, what happened, the interpretation chosen and why), then continue with the safest interpretation that keeps Gates, evidence, and `Allowed Files` intact. A slice worker reports it in its return and the coordinator logs it. Stop only when no safe interpretation exists (Section 10). `skiller-retro` turns these entries into workflow improvements, so the skills get fixed instead of worked around.

## 13. Gate 2 Handoff: How to Test & Data Provenance
For every code playbook (`feature`, `bugfix`, `migration`, `refactor`; excluded for `discovery`, which ships a report only), presenting the result at Gate 2 — including on `/skiller` session resume in `phase: gate2`, on a Gate 2 precondition stop in `skiller-archive`, and in the final summary when `auto: true` skips the stop — includes two concise sections in `user_language` derived from the diff and change artifacts (no duplicate copy stored in `evidence.md`):
- **Where & how to test**: focus first on the **local app** (exact URL/screen, local CLI command, or a targeted test command / snippet only when the change is purely internal with no user-facing app entry point), any prerequisites (env vars, seed/account/role), and 2–5 numbered, concise steps with the expected observable result so the user can verify the change without reading the whole diff.
  - **Assisted local launch**: at interactive Gate 2 (`auto: false`), when the local app is already configured, starting it is local and non-destructive (dev server, local preview, local HTML, read-only CLI — not destructive migrations, external paid calls, or missing secrets), and the host supports background processes, launch it automatically in the background (or reuse an already-running instance on the expected port) and report the ready URL/port so the user can test immediately. When launching is unsafe, fails, lacks prerequisites, or is unsupported by the host, state why briefly and fall back to the exact manual launch command (asking before any risky action).
  - **Process lifecycle**: when Skiller launched a background process for Gate 2, state that it is running (URL/port or command) and offer to stop it when the user approves or rejects Gate 2, avoiding leaked ports.
  - **In `--auto` (`auto: true`)**: skip launching any persistent background server for Gate 2; show the local entry point and ready-to-run launch command in the summary instead (Gate 1 prototype preview stays available below).
  - **Reuse at Gate 1 (prototype preview)**: `skiller-spec` Step 4 reuses the same **assisted local launch** and **process lifecycle** rules above to preview `.skiller/changes/<slug>/prototype/index.html` (e.g. a safe local static HTTP server such as `python3 -m http.server`, or direct local file open when a server is unnecessary). Because Gate 1 remains a human stop even in `--auto` (Section 10), assisted preview remains available at Gate 1; offer to stop any background preview process when the user approves or rejects Gate 1.
- **Data provenance**: for each data flow exercised by the change, state whether data comes from a real source (database, live API, file, config, runtime state) or a simulated one. Flag simulated sources explicitly with `MOCK`, `STUB`, `FIXTURE`, or `HARDCODED`, cite `path:line`, and clarify what remains simulated versus wired to real data so no mock passes unnoticed. When the change consumes or simulates no data (e.g., an internal refactor or static config/docs), state that explicitly in one line rather than omitting the section.
