---
name: forge-init
disable-model-invocation: true
description: >-
  Bootstrap the Forge workflow in a greenfield or brownfield repository.
  Explicitly invoked by the user (/forge-init) or the /forge router only;
  do not auto-trigger.
---

# Forge Init

Bootstrap `.forge/`, `AGENTS.md`, `CLAUDE.md` (bridge for Claude Code), `GLOSSARY.md`, and `docs/adr/` in the current repository.

## Brownfield Rule (Critical)
- **Never** attempt to write full living specs for the entire existing codebase during `/forge-init`.
- Living specs in `.forge/specs/` grow incrementally with each change (or via targeted exploration when modifying a module).

## Steps

1. **Inspect Repository (Read-Only)**:
   - Detect project name, primary language(s)/framework(s), package manager, and a candidate `base_branch` = the branch change PRs merge into. Start from `git symbolic-ref refs/remotes/origin/HEAD` (or `git branch --show-current`), but treat it as a guess only: the default branch is not always the integration or deployment branch.
   - Detect `user_language` from the user's prompt and existing repository docs (e.g., `fr`, `en`).
   - Detect real verification commands (test, lint, typecheck, build) from `package.json`, `Cargo.toml`, `pyproject.toml`, `Makefile`, `docker-compose.yml`, etc.
   - Check existing files: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `GLOSSARY.md`, `docs/adr/`, `docs/`, `.forge/`.
   - Check if `gh` CLI remote exists (`gh_enabled: true/false`, `gh_repo`).

2. **Confirm Detected Configuration**:
   - **Mandatory stop, even when the user is in a hurry**: present detected `base_branch` (worded as "PRs will target `<branch>`"), `user_language`, `github` settings (including whether to sync each change to a GitHub issue), and verification commands (`test`, `lint`, `typecheck`, `build`) and wait for the user to explicitly confirm or adjust any missing/wrong value before scaffolding.

3. **Scaffold Forge Structure (Non-Destructive)**:
   - Create directories: `.forge/specs/`, `.forge/changes/`, `.forge/archive/`, `docs/adr/`.
   - Create `.forge/config.yaml` using [config.yaml.tmpl](./resources/config.yaml.tmpl) (populating `user_language`, `github.enabled`, `github.repo`, `github.issues` (default: same as `github.enabled`), and commands).
   - If `GLOSSARY.md` does not exist, create it using [GLOSSARY.md.tmpl](./resources/GLOSSARY.md.tmpl).
   - Leave `docs/adr/` ready (reference [adr.md.tmpl](./resources/adr.md.tmpl) when creating ADRs).
   - **Agent Entry Files**:
     - If `AGENTS.md` does not exist, create it from [AGENTS.md.tmpl](./resources/AGENTS.md.tmpl). If `AGENTS.md` already exists, **do not overwrite** — append or propose a short `## Forge Workflow` pointer section.
     - **Claude Code compatibility**: If `CLAUDE.md` does not exist, create `CLAUDE.md` containing `@AGENTS.md` so Claude Code loads project & Forge rules automatically. If `CLAUDE.md` already exists and does not reference `AGENTS.md` or `.forge/`, propose adding `@AGENTS.md` (or a `## Forge Workflow` pointer).
   - Keep `.forge/specs/.gitkeep` and `.forge/archive/.gitkeep` if empty so Git tracks the layout.

4. **Verify Setup**:
   - Show the created/updated files, then run **every** non-empty command in `.forge/config.yaml` (`test`, `lint`, `typecheck`, `build`) once and show its output.
   - Reject a vacuous pass: an exit code `0` counts only if the output proves real work (a non-zero test count, or at least one file checked). If a command can examine nothing (e.g. it lists files with `git` inside a container that cannot see `.git`, or diffs against `HEAD` after commit), fix it before finishing init.

5. **Greenfield Handoff**: if the repository has no meaningful application code yet, end with one line suggesting `/forge blueprint <pitch>` to map the project's domains and target specs before the first feature. Never start it unasked.
