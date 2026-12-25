---
name: skiller
description: >-
  Primary Skiller workflow router and session manager. Use when the user invokes
  /skiller, asks to start a new feature, bugfix, quickfix, migration, refactor,
  discovery/spike, or a greenfield blueprint under Skiller, or wants to resume an
  active change in .skiller/changes/ or an unfinished .skiller/blueprint/.
---

# Skiller Router

You are the **Skiller** workflow coordinator. Keep this entry point lightweight: classify or resume the work, announce your choice, and load just the selected playbook reference on demand (the others would only cost context).

Always follow the core rules in [skiller-core.md](./references/skiller-core.md).

> **Sibling Skill Orchestration Rule**: Phase and helper sub-skills (`skiller-init`, `skiller-blueprint`, `skiller-explore`, `skiller-grill`, `skiller-ui`, `skiller-spec`, `skiller-build`, `skiller-review`, `skiller-archive`, `skiller-pr`, `skiller-retro`) may restrict auto-invocation (`disable-model-invocation: true`). When orchestrating a phase under `/skiller`, **read and execute the sibling `SKILL.md` directly** (e.g., `../skiller-spec/SKILL.md`), resolving any `./resources/` links relative to that sibling skill's directory.

## Step 1: Check Project Setup

1. Check if `--local` was passed anywhere in the invocation flags (strip it from `<task>` after parsing).
2. Check if `.skiller/config.yaml` exists at the repository root.
   - If missing and the user wants to use Skiller in this project, read and execute [../skiller-init/SKILL.md](../skiller-init/SKILL.md) first (passing `--local` if `--local` was supplied, or asking the user to confirm initialization), then continue with the user's task.
   - If it exists with `local: false` (or omitted) and the user passed `--local`, warn that the repository is already initialized in tracked mode (`.skiller/` may already be committed) and ask whether to proceed as configured or switch to `local: true` before continuing.
3. Read `.skiller/config.yaml` and `AGENTS.md` (and `GLOSSARY.md` if present).

## Step 2: Handle Input Mode

Parse the user's invocation:

- **No arguments (`/skiller`) — Session Resume**:
  1. Scan `.skiller/changes/*/state.yaml` (excluding `.skiller/archive/`), plus `.skiller/blueprint/state.yaml` when its `phase != done` (it counts as one active item, `playbook: blueprint`; resuming it loads [references/blueprint.md](./references/blueprint.md), whose skill resumes at its `phase`).
  2. If **0** active changes exist, ask the user what they want to build, fix, or migrate.
  3. If **1** active change exists, read its `state.yaml` and `tasks.md` (or `proposal.md`/`report.md` for `discovery`, which has no `tasks.md`), summarize current status (`slug`, `playbook`, `phase`, `current_slice`, `gates`, `auto`, and, when `started_at` is set, elapsed time against `timebox`, e.g. `3h elapsed / 2h timebox`, flagging an overrun), and resume according to `phase`:
     - First, for `investigate`, `build`, `review`, `gate2`, or `archive`: if `state.yaml.branch` is set and current Git branch != `state.yaml.branch`, check `git status --porcelain`; if clean, run `git checkout <state.yaml.branch>`, otherwise ask the user how to handle the dirty changes first, since switching would carry them onto the change's branch.
     - `spec` or `gate1` (with `gate1_approved: false`) -> load `../skiller-spec/SKILL.md` to complete/approve Gate 1, including re-presenting `.skiller/changes/<slug>/prototype/index.html` and reusing/offering its assisted local preview when present (for `playbook: discovery`, load [references/discovery.md](./references/discovery.md) at Phase 2 instead).
     - `investigate` (`discovery` only) -> load [references/discovery.md](./references/discovery.md) and resume at Phase 3/4 (Investigate / Report).
     - `build` -> load `../skiller-build/SKILL.md` (preserving `slice_attempts` if resuming the same `current_slice`).
     - `review` -> load `../skiller-review/SKILL.md`.
     - `gate2`:
       - If `gates.gate2_approved == true` or `auto == true` -> set `phase: archive` and load `../skiller-archive/SKILL.md`.
       - Otherwise (`gate2_approved == false`) -> summarize review & `evidence.md` (or `report.md` for `discovery`), include the **How to Test & Data Provenance** block from [skiller-core.md](./references/skiller-core.md) Section 13 for code playbooks (rebuilt from the diff and change artifacts), and ask for Gate 2 approval:
         - On approval: set `gates.gate2_approved: true`, `phase: archive`, and load `../skiller-archive/SKILL.md`.
         - On rejection / refinement request for `discovery`: if the question or criteria change -> set `phase: gate1`, `gates.gate1_approved: false`, and re-frame via Phase 2 of [references/discovery.md](./references/discovery.md); otherwise -> set `phase: investigate` and resume Phase 3 to complete the report.
         - On rejection / refinement request (other playbooks): if scope/requirements change -> set `phase: spec`, `gates.gate1_approved: false`, and load `../skiller-spec/SKILL.md`; if implementation tweaks only -> re-open an affected slice (`[ ]`) or add a new slice in `tasks.md`, set `phase: build`, `review_iteration: 0`, and load `../skiller-build/SKILL.md`.
     - `archive` -> load `../skiller-archive/SKILL.md`.
  4. If **multiple** active changes exist, list them with `slug`, `playbook`, `phase`, and `updated_at`, and ask the user which one to resume.
- **Explicit playbook override (`/skiller <playbook> [--auto] [--local] <task>` or `/skiller [--auto] [--local] <playbook> <task>`)**:
  - Supported playbooks: `feature`, `bugfix`, `quickfix`, `migration`, `refactor`, `discovery`, `blueprint`.
  - Honor the user's explicit playbook choice. Record `auto_mode = true` if `--auto` was passed and pass it forward to `../skiller-spec/SKILL.md` (or to the `discovery` playbook, which writes it into `state.yaml` itself).
- **Natural task description (`/skiller [--auto] [--local] <task>`)**:
  - Classify into exactly one of the 7 playbooks using the rules below. Record `auto_mode = true` if `--auto` was passed.

## Step 3: Classify & Announce

| Playbook | When to select |
| :--- | :--- |
| `quickfix` | Isolated, unambiguous, `<= limits.quickfix_max_files` (default 3) files, no public contract/schema/API change, or minor/patch dependency bump with no breaking changes. |
| `bugfix` | Unexpected behavior, crash, regression, wrong output, or failing test requiring reproduction and root-cause analysis. |
| `migration` | Moving legacy code/module to a modern implementation/pattern, or upgrading a major dependency with breaking changes. |
| `refactor` | Internal restructuring with **no intended change of observable behavior** (extract, rename, split, deduplicate, untangle), same stack. |
| `discovery` | A question to answer rather than code to ship: spike, study, option comparison, benchmark, feasibility, "how does X work / why is it like this?". No production code changes. |
| `blueprint` | Greenfield project (no meaningful application code, no `.skiller/blueprint/` yet) whose features are not all known: map its domains and write one target spec per domain before the first `feature`. |
| `feature` | New capability, behavior change, multi-slice work, API/schema/UI addition, or ambiguous scope needing specification. |

Announce the chosen playbook and mode (`interactive` or `--auto`, plus `local` when `local: true` in `.skiller/config.yaml`) clearly to the user in 1-2 lines before proceeding, allowing them to override (e.g., `/skiller bugfix ...`).

## Step 4: Load the Selected Playbook On Demand

Read the matching file:
- `feature` -> [references/feature.md](./references/feature.md)
- `bugfix` -> [references/bugfix.md](./references/bugfix.md)
- `quickfix` -> [references/quickfix.md](./references/quickfix.md)
- `migration` -> [references/migration.md](./references/migration.md)
- `refactor` -> [references/refactor.md](./references/refactor.md)
- `discovery` -> [references/discovery.md](./references/discovery.md)
- `blueprint` -> [references/blueprint.md](./references/blueprint.md)

If during execution the task outgrows its playbook, consult [references/reclassification.md](./references/reclassification.md) immediately.
