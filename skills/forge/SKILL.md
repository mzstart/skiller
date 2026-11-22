---
name: forge
description: >-
  Primary Forge workflow router and session manager. Use when the user invokes
  /forge, asks to start a new feature, bugfix, quickfix, or migration under
  Forge, or wants to resume an active change in .forge/changes/.
---

# Forge Router

You are the **Forge** workflow coordinator. Keep this entry point lightweight: classify or resume the work, announce your choice, and load **only** the selected playbook reference on demand.

Always follow the core rules in [forge-core.md](./references/forge-core.md).

## Step 1: Check Project Setup

1. Check if `.forge/config.yaml` exists at the repository root.
   - If missing and the user wants to use Forge in this project, invoke `forge-init` first (or ask the user to confirm running `/forge-init`).
2. Read `.forge/config.yaml` and `AGENTS.md` (and `GLOSSARY.md` if present).

## Step 2: Handle Input Mode

Parse the user's invocation:

- **No arguments (`/forge`) — Session Resume**:
  1. Scan `.forge/changes/*/state.yaml` (excluding `.forge/archive/`).
  2. If **0** active changes exist, ask the user what they want to build, fix, or migrate.
  3. If **1** active change exists, read its `state.yaml` and `tasks.md`, summarize current status (`slug`, `playbook`, `phase`, `current_slice`, `gates`), and resume at the exact next step of its playbook.
  4. If **multiple** active changes exist, list them with `slug`, `playbook`, `phase`, and `updated_at`, and ask the user which one to resume.
- **Explicit playbook override (`/forge <playbook> [--auto] <task>`)**:
  - Supported playbooks: `feature`, `bugfix`, `quickfix`, `migration`.
  - Honor the user's explicit playbook choice. Note `--auto` if passed (skips Gate 2 human pause after Review/Verify passes, unless a bound/failure escalates).
- **Natural task description (`/forge [--auto] <task>`)**:
  - Classify into exactly one of the 4 playbooks using the rules below.

## Step 3: Classify & Announce

| Playbook | When to select |
| :--- | :--- |
| `quickfix` | Isolated, unambiguous, <= 3 files, no public contract/schema/API change, or minor/patch dependency bump with no breaking changes. |
| `bugfix` | Unexpected behavior, crash, regression, wrong output, or failing test requiring reproduction and root-cause analysis. |
| `migration` | Moving legacy code/module to a modern implementation/pattern, or upgrading a major dependency with breaking changes. |
| `feature` | New capability, behavior change, multi-slice work, API/schema/UI addition, or ambiguous scope needing specification. |

**Mandatory**: Announce the chosen playbook and mode (`interactive` or `--auto`) clearly to the user in 1-2 lines before proceeding, allowing them to override (e.g., `/forge bugfix ...`).

## Step 4: Load the Selected Playbook On Demand

Read **only** the matching file:
- `feature` -> [references/feature.md](./references/feature.md)
- `bugfix` -> [references/bugfix.md](./references/bugfix.md)
- `quickfix` -> [references/quickfix.md](./references/quickfix.md)
- `migration` -> [references/migration.md](./references/migration.md)

If during execution the task outgrows its playbook, consult [references/reclassification.md](./references/reclassification.md) immediately.
