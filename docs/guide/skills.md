<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/skiller-logo-dark.svg">
  <img src="../../assets/skiller-logo-light.svg" alt="Skiller" width="160">
</picture>

# Skills

[← README](../../README.md) · [Getting started](getting-started.md) · [Concepts](concepts.md) · [Playbooks](playbooks.md) · **Skills** · [Configuration](configuration.md)

Skiller ships 12 skills. You mostly type `/skiller`; it orchestrates the phase skills by reading their `SKILL.md` directly, even those that disable auto-invocation. Every skill follows the shared core rules in `skills/skiller/references/skiller-core.md`.

## `/skiller`

The router and session manager.

- **`/skiller <task>`** classifies the task into one of the 7 [playbooks](playbooks.md), announces the playbook and mode, and loads only that playbook's reference.
- **`/skiller <playbook> <task>`** forces a playbook.
- **`/skiller`** with no argument resumes: it finds the active change in `.skiller/changes/` (or an unfinished blueprint), summarizes its state, checks out its branch, and continues at its `phase`.
- Flags: `--auto` (unattended after Gate 1, see [Concepts](concepts.md#--auto-mode)) and `--local` (local mode).

If `.skiller/config.yaml` is missing, it runs `/skiller-init` first.

## `/skiller-init`

Bootstraps a project.

- Detects the stack, `base_branch`, `user_language`, the GitHub remote and the verification commands, then stops for confirmation (a wrong base branch or command would silently break every later phase).
- Never overwrites existing files, and never bulk-writes specs for an existing codebase: living specs grow change by change.
- Writes `.skiller/config.yaml`, `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md`), `GLOSSARY.md`, `docs/adr/`.
- `--local` sets `local: true` and adds the Skiller paths to the repository's `info/exclude`.
- Runs the verification commands once and rejects a vacuous pass.
- On a greenfield repository, suggests `/skiller blueprint`.

## `/skiller-blueprint`

Maps a greenfield project before coding.

- **create** (`/skiller blueprint <pitch>`): nature grill, polygon of 1-10 domains (Mermaid and status table), Gate 1, then one target spec per domain in approved batches of 2-3.
- **resume** (no argument): continues an unfinished blueprint.
- **`--add-domain <name>`**: adds one vertex to an existing blueprint (10 at most).

Output: `.skiller/blueprint/blueprint.md`, `state.yaml`, `domains/<domain>/spec.md`. A consistency check runs before every commit.

## `/skiller-explore`

Read-only exploration with cited findings (`path:line`, commit hashes). It never edits a file.

- **`trace`**: callers, contracts, data flow and test coverage of an area.
- **`why`**: explains why code is the way it is, from Git history (`git log -S`, `git blame`).

Used by the spec phase, bugfix diagnosis, refactor mapping and discovery.

## `/skiller-grill`

The clarification interview, draft-first.

1. Explore before asking: never ask what the code, glossary, specs or history can answer.
2. Write a concise draft (10 bullets at most), each point tagged `request`, `found in path:line` or `assumption`.
3. Stress-test the assumptions against the playbook's blind-spot lenses and keep only high-risk tensions.
4. Ask sharp one-line trade-off questions (`<choice> — <gain / cost>`), recommended option first, multi-select when choices add up. In tools with a native multiple-choice UI, the whole round goes in one call.

Answer `ok` to accept every recommendation. Each playbook has a cap on rounds and questions (see [Playbooks](playbooks.md)); at the cap, one opt-in bonus round may address named high-risk assumptions. The output is a decision log.

## `/skiller-ui`

UI/UX specialist for both brownfield and greenfield interfaces.

- **Mode detection (`adopt` vs `create`)**: adopts existing tokens, typography, spacing and component primitives when a design exists; establishes a modern, cohesive visual direction when starting from a greenfield repo or unmodified framework boilerplate. Surfaces the detected mode so you can flip it in one word.
- **Persistent memory**: writes and refreshes `.skiller/design-system.md` so later UI changes stay visually consistent (kept out of Git in local mode).
- **Workflow integration** (zero cost on non-UI changes): writes `## UI / UX Contract` in `skiller-spec`, generates the Gate 1 interactive prototype in `prototype` mode (`.skiller/changes/<slug>/prototype/index.html`, self-contained HTML/CSS/JS with scripted `MOCK`/`FIXTURE` scenarios/states, always excluded from Git), guides `UI: true` slices in `skiller-build` (referencing the prototype read-only when present), and runs as conditional **Reviewer C** in `skiller-review` (objective `blocker` rules vs aesthetic `advisory` polish in `ui-checklist.md`).
- **Standalone modes**: `/skiller-ui audit [<target>]` (read-only report), `/skiller-ui extract` (alias `init`, generates `.skiller/design-system.md`), and `/skiller-ui <task>` (direct UI design or polish with adaptive verification).

## `/skiller-spec`

Writes the change and runs Gate 1.

- Explores (via `skiller-explore`), grills (via `skiller-grill`), attaches the change to a blueprint domain when one exists, and runs `skiller-ui` when the change touches UI.
- Generates a testable Gate 1 prototype (`.skiller/changes/<slug>/prototype/index.html`, excluded from Git per-slug via `info/exclude` so `discovery` prototypes stay trackable) via `skiller-ui` `prototype` mode automatically on UI/UX `feature`/`migration` changes (opt-in elsewhere), and previews it using the assisted local launch rules from `skiller-core.md` Section 13 (even under `--auto`).
- Creates `state.yaml`, `proposal.md`, delta `specs/`, `design.md`, `tasks.md`, `evidence.md` in `.skiller/changes/<slug>/` (plus `.skiller/design-system.md` for UI changes).
- At Gate 1: clean-tree check, branch creation, spec commit (skipped in local mode), and a GitHub issue opened or updated when `github.issues` is enabled.

## `/skiller-build`

Executes the slices, in order.

- Each slice runs inline or in a fresh subagent with a slice brief, depending on context weight, risk, whether it is a retry, or whether it is marked `UI: true` (delegated to a UI/UX-specialized subagent when available).
- TDD in the slice's mode (`strict`, `characterize`, `invariant`, or a justified `escape-hatch`), Laziness Protocol, and a file-scope check against the slice's allowed files.
- The coordinator re-runs verification itself (including adaptive UI verification on `UI: true` slices) and logs it in `evidence.md`.
- One commit per green slice; at most `max_slice_attempts` attempts before handing over.
- In `--auto`, stops at a slice boundary once the timebox is exceeded.

## `/skiller-review`

Two modes.

- **Change review** (default): Reviewer A (spec and traceability matrix), Reviewer B (code standards, laziness, `STD-*` rules on the diff), and — on UI diffs only — Reviewer C (UI/UX and WCAG AA accessibility via `ui-checklist.md`), read-only and independent; a full verification run (or reuse of a clean, identical run); a bounded fix loop where only the coordinator edits; then a **How to Test & Data Provenance** guide (local app entry point, auto-launched when safe and non-destructive in interactive mode with an offer to stop on decision, steps, and real vs mocked data sources) and `phase: gate2` (printed with the launch command, without starting a persistent server, in `--auto`).
- **`--drift [domain]`**: compares `.skiller/specs/` with the current code and reports requirements that are **Missing**, **Diverged**, or **Undocumented** behavior.

## `/skiller-archive`

Closes a change on its branch, before the PR.

1. Syncs with `base_branch` by **merge** (never rebase) and stops on a conflict.
2. Runs a `POST-SYNC` verification.
3. Merges delta specs into `.skiller/specs/`, renumbering colliding `REQ-*` IDs; updates blueprint statuses.
4. Suggests `GLOSSARY.md` entries and ADRs.
5. Moves the folder to `.skiller/archive/YYYY-MM-DD-<slug>/` (removing a Gate 1 prototype and its `info/exclude` line first when `local: false` and `playbook != discovery`, then using `git mv`; plain `mv` in local mode) and commits `chore(skiller): archive <slug> and sync living specs` (skipped in local mode).

## `/skiller-pr`

Writes a scannable PR title and body from `proposal.md`, the slices and `evidence.md` — including a concise **How to Test & Data Provenance** section (steps and real vs `MOCK`/`STUB`/`FIXTURE` sources) for code playbooks — linking the issue with `Closes #N` when there is one. It pushes and opens the PR only when you ask. When the change had friction, it offers a retro in one line.

## `/skiller-retro`

Post-change retrospective, run only on request.

- Mines friction signals: slice retries, extra review passes, reclassifications, Gate 2 rejections, `HARNESS-ISSUE` entries.
- Short grill (1 round, 3 questions), then `retro.md`.
- Proposes at most 3 changes per destination: **project rules** go to `AGENTS.md`, **workflow improvements** go to the Skiller repository as skill diffs.
- Applies nothing without your approval.

## Next

- Configure the commands these skills run: [Configuration](configuration.md).
- Back to the vocabulary: [Concepts](concepts.md).
